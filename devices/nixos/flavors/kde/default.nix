# Current live session: KDE Plasma desktop on Wayland.
{ lib, pkgs, ... }:
{
  services = {
    desktopManager.plasma6.enable = true;
    displayManager = {
      sddm = {
        enable = true;
        wayland.enable = true;
      };
      defaultSession = "plasma";
    };
  };

  # Keep the Plasma install minimal: no PIM (contacts/mail/calendar) and no
  # extras we do not use. Konsole is replaced by WezTerm.
  programs.kde-pim.enable = false;
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    konsole
    kate
    khelpcenter
    okular
    elisa
    ark
    krdp
    spectacle
    ffmpegthumbs
    plasma-browser-integration
    kdeplasma-addons
    kwallet
    kwalletmanager
  ];

  # No KDE Wallet: do not store secrets in the Plasma wallet.
  security.pam.services.login.kwallet.enable = lib.mkForce false;
  security.pam.services.kde.kwallet.enable = lib.mkForce false;

  stylix = {
    enable = true;
    polarity = "dark";
    targets.qt.enable = false;
    base16Scheme = ../../../../personal/themes/black-metal-bathory.yaml;
  };


  environment.variables.KWIN_DRM_PREFER_COLOR_DEPTH = "24";
}
