# Live ISO of the new Hyprland session, without touching the real disk.
{ host, lib, modulesPath, ... }:
{
  imports = [
    (modulesPath + "/installer/cd-dvd/installation-cd-graphical-base.nix")
    ../../nixos/flavors/minimal
    ../../nixos/flavors/framework
    ../../nixos/flavors/hyprland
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

  # SDDM + defaultSession=hyprland come from the hyprland flavor.
  services.displayManager.autoLogin = {
    enable = true;
    user = host.user;
  };

  isoImage.edition = "framework";
}
