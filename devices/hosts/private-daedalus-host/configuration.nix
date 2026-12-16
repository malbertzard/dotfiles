# New live session: KDE on the real Framework laptop.
{ host, ... }:
{
  imports = [
    ../../nixos/hardware/framework.nix
    ../../nixos/features/system/disko-framework.nix
    ../../nixos/features/system/impermanence-btrfs.nix
    ../../nixos/features/system/borg-backup.nix
    ../../nixos/features/system/secrets.nix

    ../../nixos/flavors/minimal
    ../../nixos/flavors/framework
    ../../nixos/flavors/kde

    ../../nixos/features/application/steam.nix
    ../../nixos/features/application/virtualisation.nix
    ../../nixos/features/application/flipperzero.nix
  ];

  networking.hostName = host.hostname;

  system.stateVersion = "24.11";
}
