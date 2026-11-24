# User config for the Hyprland session. System wiring lives in
# devices/nixos/flavors/hyprland.
{ config, pkgs, ... }:
let
  # polkit-gnome installs its agent outside bin/; give it a stable command name.
  polkitAgent = pkgs.writeShellScriptBin "polkit-agent" ''
    exec ${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1
  '';
in
{
  home.packages = with pkgs; [
    wofi # launcher (SUPER + D, also the cliphist picker)
    hyprshot # screenshots (Print)
    mako # notifications
    pavucontrol # audio device and per-app mixer
    networkmanagerapplet # nm-applet
    playerctl # media keys
    brightnessctl # brightness keys
    cliphist
    wl-clipboard
    nwg-displays # GUI to re-arrange monitors and save Lua rules
    power-profiles-daemon # powerprofilesctl for the profile menu
    waybar
    hyprpaper
    polkitAgent
  ];

  xdg.configFile."hypr/hyprland.lua".source = ../../../../config/hypr/hyprland.lua;
  xdg.configFile."hypr/hyprlock.conf".source = ../../../../config/hypr/hyprlock.conf;
  xdg.configFile."hypr/hypridle.conf".source = ../../../../config/hypr/hypridle.conf;
  xdg.configFile."hypr/waybar".source = ../../../../config/hypr/waybar;
  xdg.configFile."hypr/wallpaper.png".source = ../../../../config/hypr/wallpaper.png;
  xdg.configFile."hypr/hyprpaper.conf".text = ''
    wallpaper {
      monitor =
      path = ${config.xdg.configHome}/hypr/wallpaper.png
      fit_mode = cover
    }
    splash = false
  '';
}
