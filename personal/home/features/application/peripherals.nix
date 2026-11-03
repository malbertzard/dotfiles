{ pkgs, ... }:
{
  home.packages = with pkgs; [
    qemu
    solaar
    openconnect
    kdePackages.filelight
  ];
}
