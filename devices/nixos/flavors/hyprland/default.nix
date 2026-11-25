# Hyprland desktop. The NixOS module wires the portal, session and rtkit.
{ pkgs, ... }:
{
  programs.hyprland.enable = true;
  programs.hyprlock.enable = true; # Creates the hyprlock PAM service and starts hypridle.

  # Noctalia provides the shell: bar, dock, launcher, notifications and OSD.
  programs.noctalia = {
    enable = true;
    package = pkgs.noctalia;
    recommendedServices.enable = true;
  };

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true; # No Plasma/X11 session; SDDM needs this for Wayland.
  };
  services.displayManager.defaultSession = "hyprland";
}
