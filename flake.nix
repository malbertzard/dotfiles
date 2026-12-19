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
                ${./scripts/setup-nix.sh} \
                ${./scripts/update-ventoy-iso.sh} \
                ${./scripts/update-overlays.sh} \
                ${./devices/tests/impermanence-rollback.sh} \
                ${./devices/nixos/features/system/rollback-parser.sh} \
                ${./.githooks/pre-commit}
              touch $out
            '';

        # The installer's pre-WIPE guardrails must keep aborting. Every
        # case below exits before the WIPE prompt, so this is sandbox-safe
        # (no real disk, bundle, or nix daemon involved).
        install-fresh-guardrails =
          rootPkgs.runCommand "install-fresh-guardrails"
            {
              nativeBuildInputs = [ rootPkgs.coreutils ];
            }
            ''
              script=${./scripts/install-fresh.sh}
              repo=${./.}
              expect_fail() {
                desc="$1"; shift
                if "$@" >/dev/null 2>&1; then
                  echo "guardrail regressed (expected failure): $desc" >&2
                  exit 1
                fi
                echo "ok: $desc"
              }

              bundle_missing_zip=$PWD/bundle-no-zip
              mkdir -p $bundle_missing_zip
              touch $bundle_missing_zip/ssh_host_ed25519_key
              bundle_ok=$PWD/bundle-ok
              mkdir -p $bundle_ok
              touch $bundle_ok/ssh_host_ed25519_key $bundle_ok/displaylink-630.zip

              expect_fail "missing bundle" \
                env REPO=$repo bash $script private-daedalus-host /nonexistent-bundle
              expect_fail "missing zip" \
                env REPO=$repo bash $script private-daedalus-host $bundle_missing_zip
              expect_fail "nonexistent disk" \
                env REPO=$repo DISK_ID=/nonexistent-disk-xyz \
                bash $script private-daedalus-host $bundle_ok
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
