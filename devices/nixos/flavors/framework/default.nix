# Framework 13 hardware + docking (DisplayLink).
{ ... }:
{
  imports = [
    ../../features/hardware/kernel.nix
    ../../features/hardware/bluetooth.nix
    ../../features/hardware/fprintd.nix
    ../../features/hardware/cups.nix
    ../../features/hardware/audio.nix
    ../../features/hardware/power.nix
    ../../features/hardware/displaylink.nix
  ];
}
