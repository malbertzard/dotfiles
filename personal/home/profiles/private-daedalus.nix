# New live session: Hyprland desktop on the Daedalus machine.
{ ... }:
{
  imports = [
    ../base.nix
    ../flavors/desktop-minimal
    ../flavors/development
    ../flavors/workstation
    ../flavors/pentesting
    ../features/application/desktop/hyprland.nix
  ];
}
