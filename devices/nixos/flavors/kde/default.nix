# Current live session: KDE Plasma desktop on Wayland.
{ lib, pkgs, displaylink ? true, ... }:
{
  services.desktopManager.plasma6.enable = true;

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
    base16Scheme = builtins.toFile "gruvbox-dark-medium.yaml" ''
      scheme: "Gruvbox dark, medium"
      author: "Dawid Kurek (dawikur@gmail.com), morhetz (https://github.com/morhetz/gruvbox)"
      base00: "282828"
      base01: "3c3836"
      base02: "504945"
      base03: "665c54"
      base04: "bdae93"
      base05: "d5c4a1"
      base06: "ebdbb2"
      base07: "fbf1c7"
      base08: "fb4934"
      base09: "fe8019"
      base0A: "fabd2f"
      base0B: "b8bb26"
      base0C: "8ec07c"
      base0D: "83a598"
      base0E: "d3869b"
      base0F: "d65d0e"
    '';
  };

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.displayManager.defaultSession = "plasma";

  environment.variables.KWIN_DRM_PREFER_COLOR_DEPTH = "24";
}
