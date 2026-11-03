{ pkgs, ... }:
{
  home.packages = with pkgs; [
    freecad
    openscad
    openscad-lsp
    orca-slicer
  ];
}
