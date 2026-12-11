# Shared parser for btrfs subvolume paths used by impermanence-btrfs.nix.
list_rollback_subvolumes() {
  # shortcut: Btrfs list output is line-based; use escaped paths if newline names must be supported.
  awk '{ separator = index($0, " path "); if (separator) print substr($0, separator + 6) }'
}

delete_subvolume_tree() {
  local root="$1" subvolume="$2" path

  # btrfs subvolume list -o returns every descendant, so delete deepest paths first.
  while IFS= read -r path; do
    btrfs subvolume delete "$root/$path"
  done < <(btrfs subvolume list -o "$subvolume" | list_rollback_subvolumes | LC_ALL=C sort -r)

  btrfs subvolume delete "$subvolume"
}

delete_old_rollback_subvolumes() {
  local root="$1" path

  while IFS= read -r path; do
    delete_subvolume_tree "$root" "$path"
  done < <(find "$root/old_roots" -mindepth 1 -maxdepth 1 -mtime +30)
}
