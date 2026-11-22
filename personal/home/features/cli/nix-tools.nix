# Nix helpers for searching, inspecting and maintaining the setup.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    nix-search # search package names
    nix-index # nix-locate: find which package provides a file
    nix-diff # compare two derivations
    nix-tree # inspect a closure
    nix-output-monitor # `nom build` with readable progress
    nix-fast-build # build many derivations in parallel
    deadnix # find unused Nix code
    statix # lint Nix expressions
    nix-update # bump package versions when needed
  ];
}
