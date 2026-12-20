{ ... }:
{
  imports = [
    ../../features/system/bootloader.nix
    ../../features/system/locale.nix
    ../../features/system/network.nix
    ../../features/system/cli-tools.nix
    ../../features/system/fstrim.nix
    ../../features/system/nix.nix
    ../../features/system/users.nix
  ];
}
