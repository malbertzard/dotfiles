# User config for the Hyprland session. System wiring lives in
# devices/nixos/flavors/hyprland.
{ pkgs, ... }:
let
  # polkit-gnome installs its agent outside bin/; give it a stable command name.
  polkitAgent = pkgs.writeShellScriptBin "polkit-agent" ''
    exec ${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1
  '';
in
{
  # Noctalia supplies the bar, dock, launcher, notifications, wallpaper and
  # clipboard. Only compositor helpers live here.
  home.packages = with pkgs; [
    hyprshot # screenshots (Print)
    pavucontrol # audio device and per-app mixer
    networkmanagerapplet # nm-applet
    playerctl # media keys
    brightnessctl # brightness keys
    wl-clipboard
    nwg-displays # GUI to re-arrange monitors and save Lua rules
    power-profiles-daemon # powerprofilesctl for the shell's control center
    polkitAgent
  ];

  xdg.configFile."hypr/hyprland.lua".source = ../../../../config/hypr/hyprland.lua;
  xdg.configFile."hypr/hyprlock.conf".source = ../../../../config/hypr/hyprlock.conf;
  xdg.configFile."hypr/hypridle.conf".source = ../../../../config/hypr/hypridle.conf;
  xdg.configFile."hypr/wallpaper.png".source = ../../../../config/hypr/wallpaper.png;
}
