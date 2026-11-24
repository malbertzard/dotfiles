#!/usr/bin/env bash
# Turn the SanDisk USB into a real Ventoy drive, keeping the ISOs already on it.
# NixOS only: parted comes from the invoking user's profile when sudo drops PATH.
# Usage: VENTOY_SERIAL=<serial> sudo ./scripts/ventoy-usb.sh install | add FILE.iso... | list
set -Eeuo pipefail

DISK="${VENTOY_DISK:-/dev/sda}"
VERSION="1.1.18"
RELEASE="https://github.com/ventoy/Ventoy/releases/download/v${VERSION}"
DATA_LABEL="Ventoy"
SERIAL="${VENTOY_SERIAL:-}"
USER_NAME="${SUDO_USER:-$(id -un)}"
STAGE="${VENTOY_STAGE:-/home/${USER_NAME}/ventoy-iso-backup}"
MNT="/mnt/ventoy-iso"
DATA_UUID=""

die() { echo "ERROR: $*" >&2; exit 1; }

need_root() { [[ $EUID -eq 0 ]] || die "run with sudo"; }

# The user profile carries tools (e.g. parted) that sudo's PATH drops.
command -v parted >/dev/null 2>&1 || export PATH="/etc/profiles/per-user/${USER_NAME}/bin:$PATH"

disk_mounts() { findmnt -rn -S "$DISK" -o TARGET; }

# Identify the data partition by UUID on the target disk only, never by label:
# two Ventoy sticks both carry the same label and mount -L would be ambiguous.
resolve_data_uuid() {
  [[ -n "$DATA_UUID" ]] && return 0
  DATA_UUID=$(lsblk -ln -o UUID,LABEL "$DISK" | awk -v label="$DATA_LABEL" '$2 == label { print $1; exit }')
  [[ -n "$DATA_UUID" ]] || die "no $DATA_LABEL data partition on $DISK"
}

mount_data() {
  resolve_data_uuid
  mkdir -p "$MNT"
  udevadm settle
  mountpoint -q "$MNT" || mount -U "$DATA_UUID" "$MNT"
}

unmount_disk() {
  local m
  while IFS= read -r m; do
    [[ -n "$m" && "$m" != "$STAGE" ]] && umount "$m"
  done < <(disk_mounts)
  mountpoint -q "$MNT" && umount "$MNT" || true
}

verify_changed() {
  # Root cause of silent data loss is a half-written copy: byte-compare it.
  local src=$1 dst=$2
  [[ -f "$dst" && "$(stat -c %s "$src")" = "$(stat -c %s "$dst")" ]] &&
    cmp -s "$src" "$dst"
}

install_ventoy() {
  need_root
  local name model total work
  name=$(basename "$DISK")
  model=$(lsblk -dno VENDOR,MODEL "$DISK" 2>/dev/null || true)
  grep -qi 'SanDisk.*Ultra' <<<"$model" || die "$DISK is not the expected SanDisk Ultra ($model)"
  [[ "$(cat "/sys/block/$name/removable" 2>/dev/null)" = 1 ]] || die "$DISK is not removable"
  [[ -n "$SERIAL" ]] || die "set VENTOY_SERIAL to this USB's serial (lsblk -dno SERIAL $DISK)"
  actual_serial=$(lsblk -dno SERIAL "$DISK" 2>/dev/null | tr -d ' ')
  [[ "$actual_serial" == "$SERIAL" ]] || die "serial mismatch: expected '$SERIAL', got '$actual_serial'"
  findmnt -rn -S "$DISK" -o TARGET | grep -Eq '^/(boot|home|usr|var|)$' && die "$DISK holds a system mount"

  findmnt -no SOURCE -T "$STAGE" 2>/dev/null | grep -q "^${DISK}" && die "STAGE is on $DISK"
  mkdir -p "$STAGE"

  local -a isos=()
  while IFS= read -r m; do
    [[ -n "$m" ]] || continue
    while IFS= read -r -d '' f; do isos+=("$f"); done < <(find "$m" -type f -iname '*.iso' -print0)
  done < <(disk_mounts)
  ((${#isos[@]})) || die "no ISOs found on $DISK – refusing to format an unknown disk"

  total=$(du -sb "${isos[@]}" | awk '{s+=$1} END {print s}')
  local avail
  avail=$(df -Pk "$STAGE" | awk 'NR==2 {print $4*1024}')
  ((avail > total * 2 + 1073741824)) || die "need at least $((total / 1048576 + 1024)) MiB free at $STAGE"

  echo "Backing up ${#isos[@]} ISOs ($((total / 1048576)) MiB) to $STAGE"
  local f dest
  for f in "${isos[@]}"; do
    dest="$STAGE/$(basename "$f")"
    cp -a "$f" "$dest" || die "copy failed: $f"
    verify_changed "$f" "$dest" || die "backup verification failed: $f"
  done

  work=$(mktemp -d)
  trap "rm -rf '$work'" EXIT
  echo "Downloading Ventoy $VERSION"
  curl -fsSL --retry 3 -o "$work/ventoy.tar.gz" "$RELEASE/ventoy-${VERSION}-linux.tar.gz" ||
    die "Ventoy download failed"
  curl -fsSL --retry 3 -o "$work/sha256.txt" "$RELEASE/sha256.txt" ||
    die "checksum download failed"
  (cd "$work" && grep "  ventoy-${VERSION}-linux.tar.gz$" sha256.txt | sha256sum -c -) ||
    die "Ventoy checksum mismatch"
  tar -xzf "$work/ventoy.tar.gz" -C "$work"

  echo "Unmounting $DISK and installing Ventoy (this erases the disk)"
  unmount_disk
  # -I force install (the drive may carry a fake/older Ventoy label); -g UEFI-friendly GPT.
  # The two 'y' answers are Ventoy's "data will be lost" confirmation prompts.
  (cd "$work/ventoy-${VERSION}" && printf 'y\ny\n' | ./Ventoy2Disk.sh -I -g "$DISK") ||
    die "Ventoy install failed – original ISOs are still at $STAGE"

  echo "Restoring ISOs to the Ventoy data partition"
  mount_data >/dev/null
  for f in "$STAGE"/*; do
    [[ -f "$f" ]] || continue
    cp -a "$f" "$MNT/$(basename "$f")" || die "restore failed: $f"
    verify_changed "$f" "$MNT/$(basename "$f")" || die "restore verification failed: $f"
  done
  sync
  umount "$MNT"
  echo "Done. Ventoy $VERSION is installed on $DISK; originals kept at $STAGE."
  echo "Next: copy new ISOs into the Ventoy partition, or use 'sudo $0 add FILE.iso'."
}

add_isos() {
  need_root
  (($#)) || die "add needs at least one ISO path"
  local f
  for f in "$@"; do
    [[ -f "$f" && "$f" == *.iso ]] || die "not an ISO file: $f"
  done
  mount_data
  for f in "$@"; do
    install -m 0644 "$f" "$MNT/$(basename "$f")"
    verify_changed "$f" "$MNT/$(basename "$f")" || die "copy verification failed: $f"
    echo "added $(basename "$f")"
  done
  sync
  umount "$MNT"
}

list_isos() {
  need_root
  mount_data >/dev/null
  find "$MNT" -maxdepth 2 -type f -iname '*.iso' -printf '%f  %s bytes\n' | sort
  mountpoint -q "$MNT" && umount "$MNT" || true
}

case "${1:-}" in
  install) shift; install_ventoy "$@" ;;
  add) shift; add_isos "$@" ;;
  list) shift; list_isos "$@" ;;
  *) sed -n '2,3p' "$0" | sed 's/^# //'; exit 1 ;;
esac
