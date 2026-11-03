{ pkgs, ... }:
{
  home.packages = with pkgs; [
    gimp
    inkscape
    krita
    blender
    audacity
    dvdstyler
    dvdauthor
  ];
}
