# Hyprland desktop. The NixOS module wires the portal, session and rtkit.
{ pkgs, ... }:
{
  programs.hyprland.enable = true;
  programs.hyprlock.enable = true; # Creates the hyprlock PAM service and starts hypridle.

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.displayManager.defaultSession = "hyprland";

  # Simple dark login screen; the shell is configured in the Home Manager profile.
  environment.systemPackages = [ pkgs.sddm-sugar-dark ];
  services.displayManager.sddm.theme = "sugar-dark";
}
