{ config, pkgs, host, ... }:
{
  imports = [
    ./hardware-configuration.nix

    ../../nixos/features/hardware/bluetooth.nix
    ../../nixos/features/hardware/fprintd.nix
    ../../nixos/features/hardware/cups.nix
    ../../nixos/features/hardware/audio.nix

    ../../nixos/flavors/minimal
    ../../nixos/flavors/desktop/kde
    ../../nixos/flavors/gaming
    ../../nixos/flavors/virtualisation
  ];

  networking.hostName = host.hostname;

  # boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelPackages = pkgs.linuxPackages_zen;
  boot.kernelParams = [ "mem_sleep_default=deep" ];

  system.stateVersion = "24.11";
}
