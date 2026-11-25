# Live ISO of the new Hyprland session, without touching the real disk.
{ ... }:
{
  imports = [
    ../../nixos/flavors/live-iso
    ../../nixos/flavors/hyprland
  ];
}
