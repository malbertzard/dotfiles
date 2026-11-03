{ config, pkgs, host, ... }:
{
  imports = [
    ./hardware-configuration.nix

    ../../nixos/features/system/vm-test.nix

    ../../nixos/flavors/minimal
    ../../nixos/flavors/framework
    ../../nixos/flavors/kde

    ../../nixos/features/application/steam.nix
    ../../nixos/features/application/virtualisation.nix
    ../../nixos/features/application/flipperzero.nix
  ];

  networking.hostName = host.hostname;

  # Zen is fine for day-to-day; switch to linuxPackages_latest if resume regresses.
  boot.kernelPackages = pkgs.linuxPackages_zen;

  system.stateVersion = "24.11";
}
