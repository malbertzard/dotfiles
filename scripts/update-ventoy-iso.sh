#!/usr/bin/env bash
# Build the framework-daedalus-live ISO and export it into a folder (e.g. a mounted Ventoy drive).
# Usage: scripts/update-ventoy-iso.sh --dir <ventoy-mount> [--host framework-daedalus-live]
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
HOST="${VENTOY_HOST:-framework-daedalus-live}"
DIR=""

die() { echo "ERROR: $*" >&2; exit 1; }

while (($#)); do
  case "$1" in
    --dir)  DIR="${2:-}"; shift 2 ;;
    --host) HOST="${2:-}"; shift 2 ;;
    *) die "usage: $0 --dir FOLDER [--host NAME]" ;;
  esac
done

[[ -n "$DIR" ]] || die "usage: $0 --dir FOLDER [--host NAME]"
[[ -d "$DIR" ]] || die "folder does not exist: $DIR"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

if ! nix eval --raw "$ROOT#nixosConfigurations.$HOST.config.system.build.isoImage.drvPath" >/dev/null 2>&1; then
  die "$HOST does not build an ISO (only framework-daedalus-live does)"
fi

echo "Building $HOST ISO..."
nix build "$ROOT#nixosConfigurations.$HOST.config.system.build.isoImage" \
  --out-link "$work/result"

iso=$(find "$work/result/iso" -maxdepth 1 -type f -name '*.iso' -print -quit)
[[ -n "$iso" ]] || die "no ISO produced by $HOST"

# Replace only this host's ISO; leave every other profile on the drive alone.
echo "Exporting to $DIR/${HOST}.iso"
dest="$DIR/${HOST}.iso"
tmp_dest="$DIR/.${HOST}.iso.tmp"
trap 'rm -rf "$work"; rm -f "$tmp_dest"' EXIT
cp "$iso" "$tmp_dest"
cmp -s "$iso" "$tmp_dest" || die "copy verification failed: $tmp_dest"
mv -f "$tmp_dest" "$dest"
sync

echo "ISOs now in $DIR:"
find "$DIR" -maxdepth 1 -type f -iname '*.iso' -printf '%f  %s bytes\n' | sort
