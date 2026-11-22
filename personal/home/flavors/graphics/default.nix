# 2D image and vector editing.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    gimp
    inkscape
    krita
  ];
}
