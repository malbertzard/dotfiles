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

  # Change this to (import ../features/application/desktop/themes.nix).nord
  # or .catppuccin to restyle Waybar, Rofi and swaync.
  dotfiles.theme = (import ../features/application/desktop/themes.nix).mono;
}
