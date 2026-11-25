# Hyprland desktop. The NixOS module wires the portal, session and rtkit.
{ host, lib, pkgs, ... }:
let
  useGreeter = host.greeter or false;
in
{
  programs.hyprland.enable = true;
  programs.hyprlock.enable = true; # Creates the hyprlock PAM service and starts hypridle.

  # Hyprland hosts use greetd + ReGreet; KDE hosts keep SDDM.
  services.displayManager.sddm = {
    enable = !useGreeter;
    wayland.enable = true;
  };
  services.displayManager.defaultSession = "hyprland";

  # SDDM reads themes from /run/current-system/sw/share/sddm/themes.
  environment.systemPackages = lib.optional (!useGreeter) pkgs.sddm-sugar-dark;
  services.displayManager.sddm.theme = lib.mkIf (!useGreeter) "sugar-dark";

  services.displayManager.regreet = lib.mkIf useGreeter {
    enable = true;
    theme.name = "Adwaita-dark";
    settings = {
      background = {
        path = "/etc/regreet/background.png";
        fit = "Cover";
      };
      GTK.application_prefer_dark_theme = true;
      appearance.greeting_msg = "private-daedalus";
    };
    extraCss = ''
      window {
        background-color: #000000;
        color: #ffffff;
      }
      entry, button {
        background-color: #111111;
        color: #ffffff;
        border: 1px solid #333333;
      }
    '';
  };

  environment.etc."regreet/background.png".source =
    ../../../../personal/config/hypr/wallpaper.png;
}
