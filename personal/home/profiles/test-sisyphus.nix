# Throwaway GUI test guest.
{ ... }:
{
  imports = [
    ../base.nix
    ../flavors/desktop-minimal
    ../features/application/desktop/hyprland.nix
  ];
}
