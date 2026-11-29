# Shared parser for btrfs subvolume paths used by impermanence-btrfs.nix.
list_rollback_subvolumes() {
  sed -n 's/.*[[:space:]]path[[:space:]]//p'
}
