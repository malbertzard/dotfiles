{ pkgs, ... }:
{
  home.packages = with pkgs; [
    libreoffice
    obsidian
    firefox-bin
    chromium
  ];
}
