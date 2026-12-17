#!/usr/bin/env bash
# Fresh-install a host from a live ISO in one run:
#   verify disk -> disko -> place host key + DisplayLink zip -> nixos-install
# Usage: sudo scripts/install-fresh.sh [HOST] [BUNDLE_DIR]
#   HOST        flake host (default: private-daedalus-host)
#   BUNDLE_DIR  dir with ssh_host_ed25519_key + displaylink-630.zip
#               (default: auto-detect on a mounted USB stick)
# Env overrides: REPO, DISK_ID, EXPECTED_SERIAL, LIVE_HOME
set -euo pipefail

HOST="${1:-private-daedalus-host}"
DISK_ID="${DISK_ID:-/dev/disk/by-id/nvme-WD_BLACK_SN770_500GB_24160G800944}"
EXPECTED_SERIAL="${EXPECTED_SERIAL:-24160G800944}"
LIVE_HOME="${LIVE_HOME:-/home/malbertzard}"

# --- locate repo (script-relative first, then the usual clone path) ---
if [[ -z "${REPO:-}" ]]; then
  cand="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  if [[ -f "$cand/flake.nix" && -d "$cand/scripts" ]]; then
    REPO="$cand"
  elif [[ -f "$LIVE_HOME/code/proj/dotfiles/flake.nix" ]]; then
    REPO="$LIVE_HOME/code/proj/dotfiles"
  else
    echo "error: repo not found; set REPO=/path/to/dotfiles (clone it first)" >&2
    exit 1
  fi
fi

# --- locate bundle (host key + DisplayLink zip) ---
BUNDLE="${2:-}"
if [[ -z "$BUNDLE" ]]; then
  for d in /run/media/*/*; do
    [[ -f "$d/ssh_host_ed25519_key" ]] && BUNDLE="$d" && break
  done
fi
[[ -n "$BUNDLE" && -f "$BUNDLE/ssh_host_ed25519_key" ]] || {
  echo "error: bundle with ssh_host_ed25519_key not found; pass BUNDLE_DIR as 2nd argument" >&2
  exit 1
}
[[ -f "$BUNDLE/displaylink-630.zip" ]] || {
  echo "error: $BUNDLE/displaylink-630.zip missing" >&2
  exit 1
}

# --- verify target disk (nothing destructive has happened yet) ---
[[ -e "$DISK_ID" ]] || { echo "error: $DISK_ID does not exist" >&2; exit 1; }
SERIAL="$(lsblk -dn -o SERIAL "$DISK_ID" | tr -d '[:space:]')"
[[ "$SERIAL" == "$EXPECTED_SERIAL" ]] || {
  echo "error: disk serial $SERIAL != expected $EXPECTED_SERIAL; aborting" >&2
  exit 1
}

# --- one-command install ---
[[ $EUID -eq 0 ]] || { echo "error: run with sudo" >&2; exit 1; }
echo "About to WIPE $DISK_ID (serial $SERIAL) and install $HOST."
read -r -p "Type WIPE to continue: " CONFIRM
[[ "$CONFIRM" == "WIPE" ]] || { echo "aborted"; exit 1; }

echo "== disko: partition and mount at /mnt (pinned script from the flake) =="
DISKO_SCRIPT="$(nix build "$REPO#nixosConfigurations.$HOST.config.system.build.diskoScript" \
  --no-link --print-out-paths)"
"$DISKO_SCRIPT"

echo "== host key into target (persist + etc/ssh underlay for first activation) =="
install -d -m 700 /mnt/persist/etc/ssh /mnt/etc/ssh
install -m 600 "$BUNDLE/ssh_host_ed25519_key" /mnt/persist/etc/ssh/ssh_host_ed25519_key
install -m 600 "$BUNDLE/ssh_host_ed25519_key" /mnt/etc/ssh/ssh_host_ed25519_key
TMPKEY="$(mktemp)"; trap 'rm -f "$TMPKEY"' EXIT
cp "$BUNDLE/ssh_host_ed25519_key" "$TMPKEY" && chmod 600 "$TMPKEY"
ssh-keygen -y -f "$TMPKEY" > /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub
cp /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub /mnt/etc/ssh/ssh_host_ed25519_key.pub
chmod 644 /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub /mnt/etc/ssh/ssh_host_ed25519_key.pub

TARGET_USER="$(basename "$LIVE_HOME")"
echo "== DisplayLink zip (live home for the build, target home for later rebuilds) =="
install -d "$LIVE_HOME/code/proj/dotfiles-files" "/mnt/home/$TARGET_USER/code/proj/dotfiles-files"
cp "$BUNDLE/displaylink-630.zip" "$LIVE_HOME/code/proj/dotfiles-files/"
cp "$BUNDLE/displaylink-630.zip" "/mnt/home/$TARGET_USER/code/proj/dotfiles-files/"

echo "== repo into target home =="
install -d "/mnt/home/$TARGET_USER/code/proj"
rsync -a --exclude '.nixos-vm/' --exclude 'result*' "$REPO/" "/mnt/home/$TARGET_USER/code/proj/dotfiles/"

echo "== nixos-install =="
nixos-install --root /mnt --flake "/mnt/home/$TARGET_USER/code/proj/dotfiles#nixosConfigurations.$HOST"

ls /mnt/boot/loader/entries
test -f /mnt/persist/etc/ssh/ssh_host_ed25519_key
sync
echo "Done. Remove USB media and reboot."
