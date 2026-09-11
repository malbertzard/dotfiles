# Framework 13 hardware + docking (DisplayLink).
{ config, pkgs, ... }:
{
  imports = [
    ../../features/hardware/bluetooth.nix
    ../../features/hardware/fprintd.nix
    ../../features/hardware/cups.nix
    ../../features/hardware/audio.nix
    ../../features/hardware/power.nix
  ];

  environment.systemPackages = with pkgs; [
    displaylink
  ];

  boot = {
    extraModulePackages = [ config.boot.kernelPackages.evdi ];
    initrd.kernelModules = [ "evdi" ];
  };

  systemd.services.displaylink-server = {
    enable = true;
    requires = [ "systemd-udevd.service" ];
    after = [ "systemd-udevd.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.displaylink}/bin/DisplayLinkManager";
      User = "root";
      Group = "root";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };
}
