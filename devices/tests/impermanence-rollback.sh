#!/usr/bin/env bash
# Check the subvolume-path parsing used by impermanence-btrfs.nix rollback.
# If the btrfs output format changes, this test fails before a cold boot deletes
# the wrong subvolumes.
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
# Use the same parser implementation as production.
# shellcheck source=/dev/null
. "$repo/devices/nixos/features/system/rollback-parser.sh"

sample='ID 256 gen 42 top level 5 path old_roots/2026-01-01_00:00:00
ID 257 gen 43 top level 5 path old_roots/2026-01-01_00:00:00/foo path bar'

got=$(printf '%s\n' "$sample" | list_rollback_subvolumes | paste -sd, -)
expected='old_roots/2026-01-01_00:00:00,old_roots/2026-01-01_00:00:00/foo path bar'

if [ "$got" != "$expected" ]; then
  echo "rollback parser broken: got '$got', expected '$expected'" >&2
  exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/root/old_roots/old/child/nested" \
  "$tmp/root/old_roots/old/foo path bar" "$tmp/root/old_roots/recent"
touch -d '40 days ago' "$tmp/root/old_roots/old"
touch "$tmp/root/old_roots/recent"
export TEST_ROOT="$tmp/root" DELETED_PATHS="$tmp/deleted"

cat > "$tmp/bin/btrfs" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
if [[ "$1 $2" == 'subvolume list' ]]; then
  [[ "$3" == '-o' && "$4" == "$TEST_ROOT/old_roots/old" ]] || {
    echo "unexpected list target: $*" >&2
    exit 1
  }
  case "${4#"$TEST_ROOT/"}" in
    old_roots/old)
      printf '%s\n' \
        'ID 300 gen 44 top level 5 path old_roots/old/child' \
        'ID 301 gen 45 top level 5 path old_roots/old/child/nested' \
        'ID 302 gen 46 top level 5 path old_roots/old/foo path bar'
      ;;
  esac
elif [[ "$1 $2" == 'subvolume delete' ]]; then
  printf '%s\n' "$3" >> "$DELETED_PATHS"
  rm -rf -- "$3"
else
  echo "unexpected btrfs command: $*" >&2
  exit 1
fi
EOF
# The Nix sandbox has no /usr/bin/env for the stub shebang; point it at
# the bash running this script instead.
sed -i "1s|.*|#!$(readlink -f /proc/$$/exe)|" "$tmp/bin/btrfs"
chmod +x "$tmp/bin/btrfs"
PATH="$tmp/bin:$PATH"
delete_old_rollback_subvolumes "$tmp/root"

got=$(cat "$DELETED_PATHS")
expected=$(printf '%s\n' \
  "$tmp/root/old_roots/old/foo path bar" \
  "$tmp/root/old_roots/old/child/nested" \
  "$tmp/root/old_roots/old/child" \
  "$tmp/root/old_roots/old")
if [ "$got" != "$expected" ]; then
  echo "rollback cleanup broken: got '$got', expected '$expected'" >&2
  exit 1
fi

if [ ! -d "$tmp/root/old_roots/recent" ] || [ -e "$tmp/root/old_roots/old" ]; then
  echo "rollback cleanup removed a recent root or kept the old root" >&2
  exit 1
fi

echo "rollback cleanup OK"
