# Hardware and network utilities that do not fit a single application.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    qemu
    solaar
    openconnect
  ];
}
