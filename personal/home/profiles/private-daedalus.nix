# New live session: Hyprland desktop on the Daedalus machine.
{ config, pkgs, noctalia, ... }:
{
  imports = [
    ../base.nix
    ../flavors/desktop-minimal
    ../flavors/development
    ../flavors/workstation
    ../flavors/pentesting
    ../features/application/desktop/hyprland.nix
    noctalia.homeModules.default
  ];

  programs.noctalia = {
    enable = true;
    package = pkgs.noctalia;
    # The compositor starts the shell; no second systemd service here.
    settings = {
      shell = {
        font_family = "FiraCode Nerd Font";
        time_format = "{:%H:%M}";
      };

      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Catppuccin";
      };

      wallpaper = {
        enabled = true;
        default.path = "${config.xdg.configHome}/hypr/wallpaper.png";
      };

      bar.main = {
        position = "top";
        thickness = 34;
        radius = 12;
        start = [ "launcher" "wallpaper" "workspaces" ];
        center = [ "clock" ];
        end = [
          "media"
          "tray"
          "notifications"
          "clipboard"
          "network"
          "bluetooth"
          "volume"
          "brightness"
          "battery"
          "control-center"
          "session"
        ];
      };

      dock = {
        enabled = true;
        position = "bottom";
      };

      notification.enable_daemon = true;
      lockscreen.enabled = false; # hyprlock keeps fingerprint unlock
    };
  };
}
