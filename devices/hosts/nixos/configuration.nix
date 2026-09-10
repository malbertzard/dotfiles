{ config, pkgs, host, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix

    ../../nixos/features/hardware/bluetooth.nix
    ../../nixos/features/hardware/fprintd.nix
    ../../nixos/features/hardware/cups.nix
    ../../nixos/features/hardware/audio.nix
    ../../nixos/features/hardware/power.nix

    ../../nixos/features/system/impermanence.nix

    ../../nixos/flavors/minimal
    ../../nixos/flavors/desktop/kde
    ../../nixos/flavors/gaming
    ../../nixos/flavors/virtualisation
  ];

  networking.hostName = host.hostname;

  # Zen is fine for day-to-day; switch to linuxPackages_latest if resume regresses.
  boot.kernelPackages = pkgs.linuxPackages_zen;

  system.stateVersion = "24.11";
}
