#!/usr/bin/env bash
# Check the subvolume-path parsing used by impermanence-btrfs.nix rollback.
# If the btrfs output format changes, this test fails before a cold boot deletes
# the wrong subvolumes.
set -euo pipefail

# shortcut: whitespace-tolerant string guards; update them when the module's
# commands change, or the sample checks can drift away from production.
repo=$(cd "$(dirname "$0")/../.." && pwd)
prod="$repo/devices/nixos/features/system/impermanence-btrfs.nix"
grep -Eq "cut -f9-[[:space:]]+-d' '" "$prod" || { echo "rollback parser changed in $prod" >&2; exit 1; }
grep -Eq -- "-mindepth[[:space:]]+1[[:space:]]+-maxdepth[[:space:]]+1[[:space:]]+-mtime[[:space:]]+\+30" "$prod" || {
  echo "rollback age filter changed in $prod" >&2
  exit 1
}

sample='ID 256 gen 42 top level 5 path old_roots/2026-01-01_00:00:00
ID 257 gen 43 top level 5 path old_roots/2026-01-01_00:00:00/child'

got=$(printf '%s\n' "$sample" | cut -f9- -d' ' | paste -sd, -)
expected='old_roots/2026-01-01_00:00:00,old_roots/2026-01-01_00:00:00/child'

if [ "$got" != "$expected" ]; then
  echo "rollback parser broken: got '$got', expected '$expected'" >&2
  exit 1
fi

# The parent directory must never be selected, even when it is old: passing it
# to delete_subvolume_recursively would wipe recent snapshots and fail the unit.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/old_roots/old" "$tmp/old_roots/recent"
touch -d '40 days ago' "$tmp/old_roots" "$tmp/old_roots/old"
touch "$tmp/old_roots/recent"

got=$(find "$tmp/old_roots" -mindepth 1 -maxdepth 1 -mtime +30 -printf '%f\n' | sort | paste -sd, -)
if [ "$got" != "old" ]; then
  echo "rollback selection broken: got '$got', expected 'old'" >&2
  exit 1
fi

echo "rollback parser OK"
