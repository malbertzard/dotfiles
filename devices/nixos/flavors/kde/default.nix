{ config, pkgs, ... }:
{
  services.xserver.enable = false;

  environment.variables = {
    KWIN_DRM_PREFER_COLOR_DEPTH = "24";
  };

  services = {
    desktopManager.plasma6 = {
      enable = true;
    };
    displayManager = {
      sddm = {
        enable = true;
        wayland.enable = true;
      };
      defaultSession = "plasma";
    };
  };

  # Plasma6 already wires kwallet-pam for `login` and `kde` (screen locker).
  # Graphical login goes through the `sddm` PAM stack, which does not — without
  # this, the wallet stays locked and apps prompt forever.
  security.pam.services.sddm.kwallet = {
    enable = true;
    package = pkgs.kdePackages.kwallet-pam;
  };
}
