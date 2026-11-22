# User config for the Hyprland session. System wiring lives in
# devices/nixos/flavors/hyprland.
{ pkgs, ... }:
let
  # Stable, generated gradient so hyprpaper needs no image file in the repo.
  wallpaper = pkgs.runCommand "hyprland-wallpaper.png" {
    nativeBuildInputs = [ pkgs.imagemagick ];
  } ''
    magick -size 1920x1080 gradient:'#1a1b26-#2a2e45' $out
  '';

  # polkit-gnome installs its agent outside bin/; give it a stable command name.
  polkitAgent = pkgs.writeShellScriptBin "polkit-agent" ''
    exec ${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1
  '';
in
{
  home.packages = with pkgs; [
    wofi # app launcher
    rofi # alternative launcher
    hyprshot # screenshots
    grim # scripted screenshots
    slurp # region selection for grim
    mako # notifications
    pavucontrol # audio device and per-app mixer
    networkmanagerapplet # nm-applet
    playerctl # media keys
    brightnessctl # brightness keys
    cliphist
    wl-clipboard
    ghostty # SUPER + Return; not part of desktop-minimal on the test VM
    nwg-displays # GUI to re-arrange monitors and save Lua rules
    waybar
    hyprpaper
    polkitAgent
  ];

  xdg.configFile."hypr/hyprland.lua".source = ../../../config/hypr/hyprland.lua;
  xdg.configFile."hypr/hyprlock.conf".source = ../../../config/hypr/hyprlock.conf;
  xdg.configFile."hypr/hypridle.conf".source = ../../../config/hypr/hypridle.conf;
  xdg.configFile."hypr/waybar".source = ../../../config/hypr/waybar;
  xdg.configFile."hypr/hyprpaper.conf".text = ''
    preload = ${wallpaper}
    wallpaper = ,${wallpaper}
    splash = false
  '';
}
