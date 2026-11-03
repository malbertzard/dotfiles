# QEMU guest: disko disk + btrfs impermanence + persistent vmWithDisko.
{
  imports = [
    ../../features/system/disko-vm-disk.nix
    ../../features/system/impermanence-btrfs.nix
    ../../features/system/vm-disko-boot.nix
  ];
}
