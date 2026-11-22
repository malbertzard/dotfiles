# Audio and video authoring.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    audacity
    dvdstyler
    dvdauthor
  ];
}
