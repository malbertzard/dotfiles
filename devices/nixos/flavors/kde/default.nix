# Current live session: KDE Plasma desktop on Wayland.
{ ... }:
{
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.displayManager.defaultSession = "plasma";

  environment.variables.KWIN_DRM_PREFER_COLOR_DEPTH = "24";
}
