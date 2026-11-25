# Shared boot overrides for both Framework live ISOs. Hosts add their desktop flavor.
{ host, lib, modulesPath, ... }:
{
  imports = [
    (modulesPath + "/installer/cd-dvd/installation-cd-graphical-base.nix")
    ../minimal
    ../framework
  ];

  networking.hostName = host.hostname;
  networking.useDHCP = lib.mkDefault true;
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  system.stateVersion = "24.11";

  # systemd-boot targets an installed system, not hybrid ISO media.
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.efi.canTouchEfiVariables = lib.mkForce false;
  # The framework flavor enables zswap for the real swap partition; live media has none.
  boot.zswap.enable = lib.mkForce false;
  boot.zfs.forceImportRoot = lib.mkForce false;

  services.displayManager.autoLogin = {
    enable = true;
    user = host.user;
  };

  isoImage.edition = "framework";
}
