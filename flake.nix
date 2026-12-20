{
  description = "Dotfiles monorepo (personal + devices)";

  inputs = {
    # Only for the root-level checks below (formatting + shellcheck);
    # follows personal/nixpkgs so no second nixpkgs rev enters the lock.
    nixpkgs.follows = "personal/nixpkgs";
    personal.url = "path:./personal";
    devices = {
      url = "path:./devices";
      inputs.personal.follows = "personal";
      inputs.nixpkgs.follows = "personal/nixpkgs";
      inputs.home-manager.follows = "personal/home-manager";
      inputs.plasma-manager.follows = "personal/plasma-manager";
      inputs.stylix.follows = "personal/stylix";
    };
  };

  outputs =
    {
      nixpkgs,
      personal,
      devices,
      ...
    }:
    let
      mergeChecks =
        a: b: builtins.mapAttrs (system: _: (a.${system} or { }) // (b.${system} or { })) (a // b);
      mergedChecks = mergeChecks (personal.checks or { }) (devices.checks or { });
      # Root-tree checks the child flakes cannot see (their sources are
      # subtrees): this flake.nix itself and the top-level scripts.
      # The root nixpkgs input follows personal/nixpkgs (same rev), and
      # personal exposes no reusable package set - legacyPackages there
      # carries only homeManagerModules - so importing it here is the
      # smallest way to get nixfmt/shellcheck/coreutils for these checks.
      rootPkgs = import nixpkgs { system = "x86_64-linux"; };
      rootChecks = {
        formatting-root =
          rootPkgs.runCommand "nixfmt-root-check"
            {
              nativeBuildInputs = [ rootPkgs.nixfmt ];
            }
            ''
              nixfmt --check ${./flake.nix}
              touch $out
            '';

        shellcheck-scripts =
          rootPkgs.runCommand "shellcheck-scripts"
            {
              nativeBuildInputs = [ rootPkgs.shellcheck ];
            }
            ''
              shellcheck --shell=bash \
                ${./scripts/install-fresh.sh} \
                ${./scripts/install-fresh-postwipe-test.sh} \
                ${./scripts/setup-nix.sh} \
                ${./scripts/update-ventoy-iso.sh} \
                ${./scripts/update-overlays.sh} \
                ${./devices/tests/impermanence-rollback.sh} \
                ${./devices/nixos/features/system/rollback-parser.sh} \
                ${./.githooks/pre-commit}
              # Negative control: an unquoted expansion must be caught,
              # so a silently-broken shellcheck can never go green.
              bad=$PWD/bad.sh
              printf '#!/usr/bin/env bash\nx=$1\necho $x\n' > $bad
              if shellcheck --shell=bash $bad >/dev/null 2>&1; then
                echo "shellcheck negative control FAILED (SC2086 not reported)" >&2
                exit 1
              fi
              touch $out
            '';

        # The installer's pre-WIPE guardrails must keep aborting, and its
        # post-WIPE wiring must keep targeting the right paths. All cases
        # use stubs/fake disks, so this is sandbox-safe (no real disk,
        # host-key blob, or nix daemon involved).
        install-fresh-guardrails =
          rootPkgs.runCommand "install-fresh-guardrails"
            {
              nativeBuildInputs = [
                rootPkgs.coreutils
                rootPkgs.nix
                rootPkgs.openssh
                rootPkgs.util-linux
              ];
            }
            ''
              script=${./scripts/install-fresh.sh}
              repo=${./.}
              # Sandbox builders run as uid 1000; the installer now checks
              # EUID early, so map to fake-root for each case.
              run_case() {
                if [ "$(id -u)" -eq 0 ]; then
                  "$@"
                else
                  unshare --user --map-root-user "$@"
                fi
              }
              expect_fail() {
                desc="$1"; local needle="$2"; shift 2
                msg=$(run_case "$@" 2>&1) && {
                  echo "guardrail regressed (expected failure): $desc" >&2
                  exit 1
                }
                case "$msg" in
                  *"$needle"*) echo "ok: $desc" ;;
                  *)
                    echo "guardrail regressed (wrong abort point): $desc" >&2
                    echo "  expected message containing: $needle" >&2
                    echo "  got: $msg" >&2
                    exit 1
                    ;;
                esac
              }

              fake_blob=$PWD/fake-host-key.age
              touch $fake_blob
              decrypt_fail_blob=$PWD/decrypt-fail-marker.age
              touch $decrypt_fail_blob
              fake_disk=$PWD/fake-disk.img
              touch $fake_disk
              # A real (wrong) keypair the stub age "decrypts" the blob to:
              # the pubkey comparison must reject it against
              # devices/ssh/ssh_host_ed25519_key.pub, before any secret
              # decrypt is attempted. Key material exists only in sandbox.
              wrong_key=$PWD/wrong-key
              ssh-keygen -t ed25519 -N "" -q -f $wrong_key
              # Stub nix so the device eval returns the fake disk: serial
              # and pubkey comparisons then actually execute. lsblk on a
              # regular file yields an empty serial.
              stubbin=$PWD/stubbin
              mkdir -p $stubbin
              # Fake age (reached via stub nix "#age"): blob decrypt emits
              # $STUB_KEY_OUT; trial decrypts (with -i) succeed silently.
              cat > $stubbin/fake-age <<'EOF3'
              #!PLACEHOLDER_BASH
              case " $* " in
                *" -i "*) exit 0 ;;
                *) [ -n "$STUB_KEY_OUT" ] && cat "$STUB_KEY_OUT" ;;
              esac
              EOF3
              sed -i "s|PLACEHOLDER_BASH|${rootPkgs.bash}/bin/bash|" $stubbin/fake-age
              cat > $stubbin/nix <<'EOS'
              #!PLACEHOLDER_BASH
              case "$*" in
                *disko.devices.disk.main.device*)
                  dev=$STUB_DEVICE
                  if [ -z "$dev" ]; then dev=PLACEHOLDER_DISK; fi
                  echo "$dev" ;;
                *decrypt-fail-marker*) exit 1 ;;
                *"#age"*) exec PLACEHOLDER_FAKEAGE "$@" ;;
                *) exec PLACEHOLDER_NIX "$@" ;;
              esac
              EOS
              sed -i "s|PLACEHOLDER_BASH|${rootPkgs.bash}/bin/bash|; s|PLACEHOLDER_DISK|$fake_disk|; s|PLACEHOLDER_NIX|${rootPkgs.nix}/bin/nix|; s|PLACEHOLDER_FAKEAGE|$stubbin/fake-age|" $stubbin/nix
              cat > $stubbin/lsblk <<EOS2
              #!${rootPkgs.bash}/bin/bash
              # Sandbox has no /sys/dev/block; emit a fixed wrong serial.
              echo "WRONG-SERIAL-XYZ"
              EOS2
              chmod +x $stubbin/nix $stubbin/lsblk $stubbin/fake-age
              expect_fail "missing host-key blob" "encrypted host key not found" \
                env REPO=$repo HOST_KEY_AGE=/nonexistent-host-key.age \
                bash $script private-daedalus-host
              expect_fail "nonexistent disk" "does not exist" \
                env REPO=$repo PATH=$stubbin:$PATH STUB_DEVICE=/nonexistent-disk-xyz \
                HOST_KEY_AGE=$fake_blob DISPLAYLINK_ZIP="" \
                DISK_ID=/nonexistent-disk-xyz \
                bash $script private-daedalus-host
              expect_fail "config device mismatch" "does not match the config device" \
                env REPO=$repo PATH=$stubbin:$PATH STUB_DEVICE=/some/other-device \
                HOST_KEY_AGE=$fake_blob DISPLAYLINK_ZIP="" \
                DISK_ID=$fake_disk \
                bash $script private-daedalus-host
              expect_fail "wrong disk serial" "disk serial" \
                env REPO=$repo PATH=$stubbin:$PATH HOST_KEY_AGE=$fake_blob \
                DISPLAYLINK_ZIP="" DISK_ID=$fake_disk \
                EXPECTED_SERIAL=wrong-serial-xyz \
                bash $script private-daedalus-host
              expect_fail "wrong passphrase" "could not decrypt" \
                env REPO=$repo PATH=$stubbin:$PATH HOST_KEY_AGE=$decrypt_fail_blob \
                DISPLAYLINK_ZIP="" DISK_ID=$fake_disk \
                EXPECTED_SERIAL=WRONG-SERIAL-XYZ \
                bash $script private-daedalus-host
              expect_fail "decrypted key does not match committed pubkey" \
                "decrypted host key does not match" \
                env REPO=$repo PATH=$stubbin:$PATH HOST_KEY_AGE=$fake_blob \
                DISPLAYLINK_ZIP="" DISK_ID=$fake_disk \
                EXPECTED_SERIAL=WRONG-SERIAL-XYZ STUB_KEY_OUT=$wrong_key \
                bash $script private-daedalus-host
              # Post-WIPE wiring: stubbed disko/install side effects, fake
              # /mnt; asserts key placement, rsync/chown targets, flake path.
              REPO=$repo INSTALL_SCRIPT=$script bash ${./scripts/install-fresh-postwipe-test.sh}
              touch $out
            '';
      };
    in
    {
      # Prefer this facade:
      #   home-manager switch --flake .#malbertzard@private-daedalus-host
      #   sudo nixos-rebuild switch --flake .#private-daedalus-host
      #   nix flake check
      inherit (personal) homeConfigurations;
      inherit (devices) nixosConfigurations;
      inherit (personal) overlays;
      inherit (personal) packages;
      inherit (personal) devShells;
      inherit (personal) formatter;
      inherit (personal) legacyPackages;
      inherit (personal) lib;

      checks = mergedChecks // {
        x86_64-linux = (mergedChecks.x86_64-linux or { }) // rootChecks;
      };
    };
}
