# Hyprland desktop. The NixOS module wires the portal, session and rtkit.
{ pkgs, ... }:
{
  programs.hyprland.enable = true;
  programs.hyprlock.enable = true; # Creates the hyprlock PAM service and starts hypridle.

  # Noctalia provides the shell: bar, dock, launcher, notifications and OSD.
  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true; # No Plasma/X11 session; SDDM needs this for Wayland.
  };
  services.displayManager.defaultSession = "hyprland";

  # SDDM reads themes from /run/current-system/sw/share/sddm/themes.
  environment.systemPackages = [ pkgs.sddm-astronaut ];
  services.displayManager.sddm.theme = "sddm-astronaut-theme";
}
