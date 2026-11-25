# New live session: Hyprland desktop on the Daedalus machine.
{ config, pkgs, noctalia, noctalia-plugins, ... }:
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
      # Pinned by flake.lock; a path source is read-only and never auto-updates.
      # These plugins target API 43, which the pinned shell supports.
      plugins = {
        enabled = [
          "noctalia/timer"
          "noctalia/world_clock"
        ];
        source = [
          {
            name = "official";
            kind = "path";
            location = "${noctalia-plugins}";
            enabled = true;
          }
        ];
      };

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
          "noctalia/timer:bar"
          "noctalia/world_clock:bar"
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
