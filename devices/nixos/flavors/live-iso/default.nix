# Shared boot overrides for both Framework live ISOs. Hosts add their desktop flavor.
{
  host,
  lib,
  modulesPath,
  pkgs,
  ...
}:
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
  boot = {
    loader = {
      systemd-boot.enable = lib.mkForce false;
      efi.canTouchEfiVariables = lib.mkForce false;
    };
    # The framework flavor enables zswap for the real swap partition; live media has none.
    zswap.enable = lib.mkForce false;
    zfs.forceImportRoot = lib.mkForce false;
  };

  services.displayManager.autoLogin.enable = false;

  # The graphical-base module enables OpenSSH with password auth; here the
  # only passwords are the published throwaway `disko` (devices/hosts.nix),
  # so anyone on the LAN would get root while the ISO runs. The installer
  # works from the local console and needs no SSH.
  services.openssh.enable = lib.mkForce false;

  isoImage.edition = "framework";

  # One-command fresh install (same script as in the repo's scripts/).
  # age lets the script trial-decrypt a secret before wiping anything.
  environment.systemPackages = [
    pkgs.age
    pkgs.rsync
    (pkgs.writeShellScriptBin "install-fresh" (builtins.readFile ../../../../scripts/install-fresh.sh))
  ];
}
