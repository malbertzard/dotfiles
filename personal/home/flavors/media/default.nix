# Media consumption and downloads.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    spotify
    vlc
    qbittorrent
  ];
}
