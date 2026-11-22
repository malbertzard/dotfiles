# User config for the Hyprland session. System wiring lives in
# devices/nixos/flavors/hyprland.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    wofi # app launcher
    hyprshot # screenshots
    mako # notifications
    playerctl # media keys
    brightnessctl # brightness keys
    cliphist
    wl-clipboard
    ghostty # SUPER + Return; not part of desktop-minimal on the test VM
    nwg-displays # GUI to re-arrange monitors and save Lua rules
    ironbar # Rust status bar, started with its built-in desktop config
    awww # Rust wallpaper daemon; set a solid colour, no image file needed
    satty # Rust screenshot annotation fallback
  ];

  xdg.configFile."hypr/hyprland.lua".source = ../../../config/hypr/hyprland.lua;
  xdg.configFile."hypr/hyprlock.conf".source = ../../../config/hypr/hyprlock.conf;
  xdg.configFile."hypr/hypridle.conf".source = ../../../config/hypr/hypridle.conf;
}
