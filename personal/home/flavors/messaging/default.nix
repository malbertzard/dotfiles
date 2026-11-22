# Chat clients.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    signal-desktop
  ];
}
