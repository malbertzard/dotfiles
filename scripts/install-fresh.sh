#!/usr/bin/env bash
# Fresh-install a host from a live ISO in one run:
#   verify disk -> decrypt host key -> disko -> place key -> nixos-install
# Usage: sudo scripts/install-fresh.sh [HOST]
#   HOST        flake host (default: private-daedalus-host)
# The private host key comes from devices/ssh/ssh-host-key.age in the repo
# (age passphrase blob; age prompts on the console). The DisplayLink zip
# is optional: without it the install disables the dock driver (flip back
# in devices/hosts.nix + rebuild once a zip is available).
# Env overrides: REPO, DISK_ID, EXPECTED_SERIAL, LIVE_HOME, HOST_KEY_AGE,
#   DISPLAYLINK_ZIP (path to zip; set empty to force "no zip")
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

# --- locate encrypted host key (in the repo) and optional DisplayLink zip ---
HOST_KEY_AGE="${HOST_KEY_AGE:-$REPO/devices/ssh/ssh-host-key.age}"
[[ -f "$HOST_KEY_AGE" ]] || {
  echo "error: encrypted host key not found at $HOST_KEY_AGE; create it once with: age -p -o devices/ssh/ssh-host-key.age /etc/ssh/ssh_host_ed25519_key" >&2
  exit 1
}
# Optional zip. DISPLAYLINK_ZIP set (even empty) wins; unset = search.
ZIP_FILE=""
if [[ -n "${DISPLAYLINK_ZIP:-}" ]]; then
  ZIP_FILE="$DISPLAYLINK_ZIP"
  [[ -f "$ZIP_FILE" ]] || {
    echo "error: DISPLAYLINK_ZIP=$ZIP_FILE does not exist" >&2
    exit 1
  }
elif [[ -z "${DISPLAYLINK_ZIP+x}" ]]; then
  for cand in \
    "$LIVE_HOME/code/proj/dotfiles-files/displaylink-630.zip" \
    "$(dirname "$REPO")/dotfiles-files/displaylink-630.zip" \
    "$REPO/dotfiles-files/displaylink-630.zip" \
    /run/media/*/*/dotfiles-files/displaylink-630.zip \
    /run/media/*/*/displaylink-630.zip; do
    [[ -f "$cand" ]] && ZIP_FILE="$cand" && break
  done
fi
if [[ -z "$ZIP_FILE" ]]; then
  echo "warning: displaylink-630.zip not found; installing without the DisplayLink dock driver (stage the zip in ~/code/proj/dotfiles-files/ and rebuild later)" >&2
fi

# Fail fast before any eval/decrypt work when not running as root.
[[ $EUID -eq 0 ]] || { echo "error: run with sudo" >&2; exit 1; }

# --- the disk we check must be the disk disko will wipe (from the config) ---
# Fail closed: an unreadable config (empty eval) aborts here, never skips.
CONFIG_DEVICE="$(nix eval --raw "$REPO#nixosConfigurations.$HOST.config.disko.devices.disk.main.device" 2>/dev/null || true)"
if [[ -z "$CONFIG_DEVICE" ]]; then
  echo "error: could not read config device for $HOST from $REPO; aborting" >&2
  exit 1
fi
if [[ "$CONFIG_DEVICE" != "$DISK_ID" ]]; then
  echo "error: DISK_ID=$DISK_ID does not match the config device $CONFIG_DEVICE; aborting" >&2
  exit 1
fi

# --- verify target disk (nothing destructive has happened yet) ---
[[ -e "$DISK_ID" ]] || { echo "error: $DISK_ID does not exist" >&2; exit 1; }
SERIAL="$(lsblk -dn -o SERIAL "$DISK_ID" | tr -d '[:space:]')"
[[ "$SERIAL" == "$EXPECTED_SERIAL" ]] || {
  echo "error: disk serial $SERIAL != expected $EXPECTED_SERIAL; aborting" >&2
  exit 1
}

# --- decrypt the host key and verify it against the committed pubkey ---
# Runs before the wipe: a wrong passphrase/key or undecryptable secret must
# abort here, not at first boot where no password works. age prompts for
# the blob passphrase on the console (one prompt).
if command -v age >/dev/null 2>&1; then
  AGE=(age)
else
  # Pinned by the flake lock, not the floating registry.
  AGE=(nix shell "$REPO#age" -c age)
fi
TMPKEY="$(mktemp)"; trap 'rm -f "$TMPKEY"' EXIT
"${AGE[@]}" -d "$HOST_KEY_AGE" >"$TMPKEY" || {
  echo "error: could not decrypt $HOST_KEY_AGE (wrong passphrase?); aborting" >&2
  exit 1
}
chmod 600 "$TMPKEY"
EXPECTED_PUB="$(cut -d' ' -f1,2 "$REPO/devices/ssh/ssh_host_ed25519_key.pub")"
ACTUAL_PUB="$(ssh-keygen -y -f "$TMPKEY" | cut -d' ' -f1,2)"
[[ "$ACTUAL_PUB" == "$EXPECTED_PUB" ]] || {
  echo "error: decrypted host key does not match $REPO/devices/ssh/ssh_host_ed25519_key.pub; aborting" >&2
  exit 1
}
for secret in "$REPO"/devices/secrets/*.age; do
  "${AGE[@]}" -d -i "$TMPKEY" "$secret" >/dev/null || {
    echo "error: $secret does not decrypt with the host key; aborting" >&2
    exit 1
  }
done

# Target user + owner come from the NixOS config in one eval (no python3
# needed on the ISO), not from the live home name (a generic ISO's live
# user is "nixos", which would misplace the repo). Resolved and checked
# BEFORE the wipe: a failed eval must abort while the old disk is intact.
USER_INFO="$(
  # shellcheck disable=SC2016 # nix expression, single quotes intentional
  nix eval --raw "$REPO#nixosConfigurations.$HOST.config" --apply '
    cfg:
    let
      u = builtins.head (builtins.attrNames cfg.home-manager.users);
      usr = cfg.users.users.${u};
    in
    "${u}:${toString usr.uid}:${toString (usr.gid or usr.uid)}"
  ' 2>/dev/null || true
)"
TARGET_USER="${USER_INFO%%:*}"
OWNER="${USER_INFO#*:}"
[[ -n "$TARGET_USER" ]] || {
  echo "error: could not read target user for $HOST from $REPO; aborting before wipe" >&2
  exit 1
}
[[ "$OWNER" =~ ^[0-9]+:[0-9]+$ ]] || {
  echo "error: could not read target owner for $HOST from $REPO (got '$OWNER'); aborting before wipe" >&2
  exit 1
}

# --- one-command install ---
echo "About to WIPE $DISK_ID (serial $SERIAL) and install $HOST."
read -r -p "Type WIPE to continue: " CONFIRM
[[ "$CONFIRM" == "WIPE" ]] || { echo "aborted"; exit 1; }

echo "== disko: partition and mount at /mnt (pinned script from the flake) =="
DISKO_SCRIPT="$(nix build "$REPO#nixosConfigurations.$HOST.config.system.build.diskoScript" \
  --no-link --print-out-paths)"
"$DISKO_SCRIPT"

echo "== host key into target (persist + etc/ssh underlay for first activation) =="
install -d -m 700 /mnt/persist/etc/ssh /mnt/etc/ssh
install -m 600 "$TMPKEY" /mnt/persist/etc/ssh/ssh_host_ed25519_key
install -m 600 "$TMPKEY" /mnt/etc/ssh/ssh_host_ed25519_key
# TMPKEY/ACTUAL_PUB from the verification step above.
printf '%s\n' "$ACTUAL_PUB" > /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub
cp /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub /mnt/etc/ssh/ssh_host_ed25519_key.pub
chmod 644 /mnt/persist/etc/ssh/ssh_host_ed25519_key.pub /mnt/etc/ssh/ssh_host_ed25519_key.pub

echo "== repo into target home =="
install -d "/mnt/home/$TARGET_USER/code/proj"
rsync -a --exclude '.nixos-vm/' --exclude 'result*' "$REPO/" "/mnt/home/$TARGET_USER/code/proj/dotfiles/"

if [[ -n "$ZIP_FILE" ]]; then
  echo "== DisplayLink zip (live home for the build, target home for later rebuilds) =="
  install -d "$LIVE_HOME/code/proj/dotfiles-files" "/mnt/home/$TARGET_USER/code/proj/dotfiles-files"
  cp "$ZIP_FILE" "$LIVE_HOME/code/proj/dotfiles-files/"
  cp "$ZIP_FILE" "/mnt/home/$TARGET_USER/code/proj/dotfiles-files/"
else
  # No zip: disable the dock driver in the target copy so the build does
  # not need the EULA archive. Flip back (delete the line) + rebuild later.
  TARGET_HOSTS="/mnt/home/$TARGET_USER/code/proj/dotfiles/devices/hosts.nix"
  echo "== no DisplayLink zip: disabling displaylink in target copy ($TARGET_HOSTS) =="
  if [[ -f "$TARGET_HOSTS" ]] && ! grep -q "displaylink = false" "$TARGET_HOSTS"; then
    sed -i '/rootUseAgeSecrets = true;/a displaylink = false;' "$TARGET_HOSTS"
  fi
fi

# Dirs/files created above are root-owned; hand the tree to the target
# user (OWNER from the config eval above) so later updates need no sudo.
CHOWN_TARGETS=("/mnt/home/$TARGET_USER/code/proj")
[[ -d "$LIVE_HOME/code/proj/dotfiles-files" ]] && CHOWN_TARGETS+=("$LIVE_HOME/code/proj/dotfiles-files")
chown -R "$OWNER" "${CHOWN_TARGETS[@]}"

echo "== nixos-install =="
nixos-install --root /mnt --flake "/mnt/home/$TARGET_USER/code/proj/dotfiles#nixosConfigurations.$HOST"

ls /mnt/boot/loader/entries
test -f /mnt/persist/etc/ssh/ssh_host_ed25519_key
sync
echo "Done. Remove USB media and reboot."
