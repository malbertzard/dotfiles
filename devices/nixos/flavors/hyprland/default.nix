# Hyprland desktop. The NixOS module wires the portal, session and rtkit.
{ host, lib, pkgs, ... }:
let
  useGreeter = host.greeter or false;
in
{
  programs.hyprland.enable = true;
  programs.hyprlock.enable = true; # Creates the hyprlock PAM service and starts hypridle.

  # Noctalia provides the shell: bar, dock, launcher, notifications and OSD.
  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  # The real machine uses Noctalia Greeter; VMs and ISOs keep SDDM.
  services.displayManager.sddm = {
    enable = !useGreeter;
    wayland.enable = true;
  };
  services.displayManager.defaultSession = "hyprland";

  # SDDM reads themes from /run/current-system/sw/share/sddm/themes.
  environment.systemPackages = lib.optional (!useGreeter) pkgs.sddm-astronaut;
  services.displayManager.sddm.theme = lib.mkIf (!useGreeter) "sddm-astronaut-theme";

  services.displayManager.noctalia-greeter = lib.mkIf useGreeter {
    enable = true;
    passwordlessSyncUsers = [ host.user ];
    settings = {
      session.default = "Hyprland";
      user.default = host.user;
      appearance = {
        scheme = "Catppuccin";
        theme_mode = "dark";
        password_style = "random";
      };
      cursor.size = 24;
      keyboard.layout = "de";
    };
  };
}
