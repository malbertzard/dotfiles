#!/usr/bin/env bash
# Post-WIPE half of install-fresh.sh: stub nix/age/disko/nixos-install/
# rsync/chown, run the real script against a fake /mnt, assert the wiring
# (host key placement, repo target, owner, flake path, DisplayLink-off
# flip when no zip is staged) is right.
# Env overrides: INSTALL_SCRIPT, REPO. Runs standalone and in `nix flake check`.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
INSTALL_SCRIPT="${INSTALL_SCRIPT:-$here/install-fresh.sh}"
REPO="${REPO:-$(cd "$here/.." && pwd)}"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

fake_disk=$work/fake-disk.img
touch "$fake_disk"
# Fake passphrase blob; the stub age "decrypts" it to stub key material.
fake_blob=$work/ssh-host-key.age
touch "$fake_blob"
calls=$work/calls.log
: >"$calls"
fake_mnt=$work/fake-mnt
live_home=$work/live-home
mkdir -p "$live_home"
real_ssh_keygen=$(command -v ssh-keygen)

stubbin=$work/stubbin
mkdir -p "$stubbin"

# Fake pinned disko script: log the run, create the boot entry the
# installer's final `ls` expects.
cat >"$work/fake-disko" <<EOF
#!/usr/bin/env bash
echo "disko ran" >>"$calls"
mkdir -p "$fake_mnt/boot/loader/entries"
touch "$fake_mnt/boot/loader/entries/test.conf"
EOF
chmod +x "$work/fake-disko"

cat >"$stubbin/nix" <<'EOF'
#!/usr/bin/env bash
case "$*" in
  *disko.devices.disk.main.device*) echo "$STUB_DISK" ;;
  *diskoScript*) echo "$STUB_DISKO" ;;
  *home-manager.users*) echo "testuser:1000:1000" ;;
  *"#age"*) exit 0 ;;
  *) echo "stub nix: unexpected call: $*" >&2; exit 1 ;;
esac
EOF

cat >"$stubbin/lsblk" <<'EOF'
#!/usr/bin/env bash
echo "WRONG-SERIAL-XYZ"
EOF

# The installer prefers a system age over the pinned nix-shell fallback;
# without this stub the test result depends on whether the host has age
# installed (a real age would reject the test keypair and abort).
cat >"$stubbin/age" <<'EOF'
#!/usr/bin/env bash
# Blob decrypt (stdout -> TMPKEY) and trial decrypts both land here.
echo "stub-age-decrypted-key"
EOF

cat >"$stubbin/ssh-keygen" <<'EOF'
#!/usr/bin/env bash
if [ "${1:-}" = "-y" ]; then
  cut -d' ' -f1,2 "$STUB_REPO/devices/ssh/ssh_host_ed25519_key.pub"
else
  exec "$STUB_REAL_SSH_KEYGEN" "$@"
fi
EOF

cat >"$stubbin/nixos-install" <<'EOF'
#!/usr/bin/env bash
echo "nixos-install $*" >>"$STUB_CALLS"
EOF

cat >"$stubbin/rsync" <<'EOF'
#!/usr/bin/env bash
echo "rsync $*" >>"$STUB_CALLS"
dest=""; src=""
for a in "$@"; do src="$dest"; dest="$a"; done
mkdir -p "$dest"
# The installer's no-zip path patches devices/hosts.nix in the target
# copy; stage the real file so that sed has something to work on.
if [ -f "$src/devices/hosts.nix" ]; then
  mkdir -p "$dest/devices"
  cp "$src/devices/hosts.nix" "$dest/devices/hosts.nix"
fi
EOF

cat >"$stubbin/chown" <<'EOF'
#!/usr/bin/env bash
echo "chown $*" >>"$STUB_CALLS"
EOF

chmod +x "$stubbin"/*

# The Nix sandbox has no /usr/bin/env; point stub shebangs at this bash.
sed -i "1s|.*|#!$(readlink -f /proc/$$/exe)|" "$stubbin"/* "$work/fake-disko"

# Same script, fake /mnt prefix (the only rewrite).
test_script=$work/install-fresh-test.sh
sed "s|/mnt|$fake_mnt|g" "$INSTALL_SCRIPT" >"$test_script"

# The installer demands root; outside the Nix sandbox map ourselves to
# fake-root in a user namespace so the test also runs as a normal user.
runner=(bash "$test_script" private-daedalus-host)
if [ "$EUID" -ne 0 ]; then
  runner=(unshare --user --map-root-user bash "$test_script" private-daedalus-host)
fi

if ! printf 'WIPE\n' | env \
  PATH="$stubbin:$PATH" \
  REPO="$REPO" \
  DISK_ID="$fake_disk" \
  EXPECTED_SERIAL=WRONG-SERIAL-XYZ \
  LIVE_HOME="$live_home" \
  HOST_KEY_AGE="$fake_blob" \
  DISPLAYLINK_ZIP="" \
  STUB_DISK="$fake_disk" \
  STUB_DISKO="$work/fake-disko" \
  STUB_CALLS="$calls" \
  STUB_REPO="$REPO" \
  STUB_REAL_SSH_KEYGEN="$real_ssh_keygen" \
  "${runner[@]}" \
  >"$work/out.log" 2>&1; then
  cat "$work/out.log" >&2
  echo "postwipe test FAILED: installer exited nonzero" >&2
  exit 1
fi

fail() {
  echo "postwipe test FAILED: $1" >&2
  echo "--- calls.log ---" >&2
  cat "$calls" >&2
  echo "--- out.log ---" >&2
  cat "$work/out.log" >&2
  exit 1
}

grep -q "disko ran" "$calls" || fail "disko script never ran"
grep -qF "rsync -a" "$calls" || fail "rsync never ran"
grep -qF "$fake_mnt/home/testuser/code/proj/dotfiles/" "$calls" \
  || fail "repo rsynced to the wrong target home"
grep -qF "chown -R 1000:1000 $fake_mnt/home/testuser/code/proj" "$calls" \
  || fail "chown owner/target wrong"
grep -qF "nixos-install --root $fake_mnt --flake $fake_mnt/home/testuser/code/proj/dotfiles#nixosConfigurations.private-daedalus-host" "$calls" \
  || fail "nixos-install flake path wrong"
test -f "$fake_mnt/persist/etc/ssh/ssh_host_ed25519_key" \
  || fail "host key missing in persist"
test -f "$fake_mnt/etc/ssh/ssh_host_ed25519_key" \
  || fail "host key missing in etc/ssh underlay"
grep -q "displaylink = false;" "$fake_mnt/home/testuser/code/proj/dotfiles/devices/hosts.nix" \
  || fail "displaylink not disabled in target copy when zip missing"
grep -q "Done. Remove USB media and reboot." "$work/out.log" \
  || fail "installer did not reach the end"

echo "postwipe installer wiring OK"
