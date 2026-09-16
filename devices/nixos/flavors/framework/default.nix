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

  # Official DisplayLink module: evdi, udev rules (SYSTEMD_WANTS=dlm.service),
  # suspend/resume hooks, and the dlm unit. Hand-rolled displaylink-server left
  # dlm missing, so docks never activated the manager via udev.
  services.xserver.videoDrivers = [
    "displaylink"
    "modesetting"
  ];

  # Start at boot (KDE/Wayland); udev also pulls this in when a 17e9 device appears.
  systemd.services.dlm.wantedBy = [ "multi-user.target" ];

  boot = {
    # Keep hubs/docks from racing USB runtime suspend during enumeration.
    # Framework AMD left-side xHCI (c3:00.3) was looping Cypress 04b4:6504/6506
    # with hub_ext_port_status / error -71 until the device gave up.
    kernelParams = [ "usbcore.autosuspend=-1" ];
    extraModulePackages = [ config.boot.kernelPackages.evdi ];
    kernelModules = [ "evdi" ];
    initrd.kernelModules = [ "evdi" ];
  };

  services.udev.extraRules = ''
    # Keep AMD Rembrandt/Phoenix xHCI hosts awake (Framework 13 7040).
    ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x1022", ATTR{class}=="0x0c0330", ATTR{power/control}="on"

    # Cypress hubs found in many DisplayLink docks.
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="04b4", ATTR{idProduct}=="6504", ATTR{power/control}="on", ATTR{power/autosuspend}="-1"
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="04b4", ATTR{idProduct}=="6506", ATTR{power/control}="on", ATTR{power/autosuspend}="-1"

    # DisplayLink endpoints themselves.
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="17e9", ATTR{power/control}="on", ATTR{power/autosuspend}="-1"
  '';
}
