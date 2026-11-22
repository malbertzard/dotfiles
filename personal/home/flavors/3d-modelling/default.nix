# 3D modelling, CAD and slicers.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    blender
    freecad
    openscad
    openscad-lsp
    orca-slicer
  ];
}
