# Native Hyprland shell: Waybar, Rofi, swaync, hyprpaper and session helpers.
# System wiring lives in devices/nixos/flavors/hyprland.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  p = config.dotfiles.theme;
  polkitAgent = pkgs.writeShellScriptBin "polkit-agent" ''
    exec ${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1
  '';
in
{
  options.dotfiles.theme = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = (import ./themes.nix).mono;
    description = "Palette used by the native Hyprland shell.";
  };

  config = {
    home.packages = with pkgs; [
      waybar
      rofi
      swaynotificationcenter
      hyprpaper
      wlogout
      cliphist
      wl-clipboard
      playerctl
      brightnessctl
      nwg-displays
      hyprshot
      polkitAgent
    ];

    xdg.configFile."waybar/config.jsonc".text = builtins.toJSON {
      layer = "top";
      position = "top";
      height = 30;
      modules-left = [ "hyprland/workspaces" ];
      modules-center = [ "hyprland/window" ];
      modules-right = [
        "tray"
        "network"
        "pulseaudio"
        "cpu"
        "memory"
        "battery"
        "clock"
      ];
      "hyprland/workspaces" = {
        "all-outputs" = true;
        format = "{id}";
      };
      "hyprland/window" = {
        "max-length" = 60;
        "separate-outputs" = true;
      };
      network = {
        "format-wifi" = "wifi {essid}";
        "format-ethernet" = "eth";
        "format-disconnected" = "offline";
      };
      pulseaudio = {
        format = "vol {volume}%";
      };
      clock = {
        format = "{:%H:%M %d.%m.}";
        "tooltip-format" = "{:%A, %d %B %Y}";
      };
      tray = {
        spacing = 8;
      };
    };

    xdg.configFile."waybar/style.css".text = ''
      * {
        font-family: "FiraCode Nerd Font";
        font-size: 12px;
        border: none;
        min-width: 0;
      }
      #waybar {
        background: ${p.background};
        color: ${p.foreground};
        border: 1px solid ${p.border};
      }
      #workspaces button { padding: 0 8px; color: ${p.dim}; }
      #workspaces button.active { color: ${p.accent}; }
      #window { color: ${p.foreground}; }
      #network, #pulseaudio, #cpu, #memory, #battery, #clock, #tray {
        padding: 0 8px;
        color: ${p.foreground};
      }
    '';

    xdg.configFile."rofi/config.rasi".text = ''
      configuration {
        modi: "drun,run,window";
        show-icons: true;
      }
      @theme "theme.rasi"
    '';
    xdg.configFile."rofi/theme.rasi".text = ''
      * {
        background: ${p.background};
        background-alt: ${p.surface};
        foreground: ${p.foreground};
        selected: ${p.accent};
        selected-foreground: ${p.background};
        border: ${p.border};
      }
      window {
        background-color: @background;
        border-color: @border;
        border-width: 1px;
      }
      entry { background-color: @background-alt; foreground: @foreground; }
      element.selected.normal {
        background-color: @selected;
        text-color: @selected-foreground;
      }
    '';

    xdg.configFile."swaync/style.css".text = ''
      @define-color background ${p.background};
      @define-color surface ${p.surface};
      @define-color foreground ${p.foreground};
      @define-color dim ${p.dim};
      @define-color border ${p.border};

      .notification {
        background-color: @surface;
        color: @foreground;
        border: 1px solid @border;
      }
      .notification .summary { color: @dim; }
      #control-center, .control-center {
        background-color: @background;
        color: @foreground;
      }
    '';

    xdg.configFile."hypr/hyprland.lua".source = ../../../../config/hypr/hyprland.lua;
    xdg.configFile."hypr/hyprlock.conf".source = ../../../../config/hypr/hyprlock.conf;
    xdg.configFile."hypr/hypridle.conf".source = ../../../../config/hypr/hypridle.conf;

    xdg.configFile."hypr/hyprpaper.conf".text = ''
      wallpaper {
        monitor =
        path = ${config.xdg.configHome}/hypr/wallpaper.png
        fit_mode = cover
      }
      splash = false
    '';
    xdg.configFile."hypr/wallpaper.png".source = ../../../../config/hypr/wallpaper.png;
  };
}
