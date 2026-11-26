# Documents, notes, browsers and file manager.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    libreoffice
    obsidian
    firefox-bin
    chromium
    kdePackages.dolphin
  ];
}
