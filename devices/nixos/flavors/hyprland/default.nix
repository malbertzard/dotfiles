# Hyprland desktop. The NixOS module wires the portal, session and rtkit.
{ ... }:
{
  programs.hyprland.enable = true;
  programs.hyprlock.enable = true; # Creates the hyprlock PAM service and starts hypridle.

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true; # No Plasma/X11 session; SDDM needs this for Wayland.
  };
  services.displayManager.defaultSession = "hyprland";
}
