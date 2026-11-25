# Shared parser for btrfs subvolume paths used by impermanence-btrfs.nix.
list_rollback_subvolumes() {
  cut -f9- -d' '
}
