# Framework 13 hardware + docking (DisplayLink).
# `displaylink` comes from devices/flake.nix specialArgs; the live ISO sets it
# to false because the DisplayLink source archive is EULA-gated and cannot be
# built unattended.
{
  lib,
  displaylink ? true,
  ...
}:
{
  imports = [
    ../../features/hardware/kernel.nix
    ../../features/hardware/bluetooth.nix
    ../../features/hardware/fprintd.nix
    ../../features/hardware/cups.nix
    ../../features/hardware/audio.nix
    ../../features/hardware/power.nix
  ]
  ++ lib.optional displaylink ../../features/hardware/displaylink.nix;
}
