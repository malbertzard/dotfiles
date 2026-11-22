# Small command-line tools shared by every host.
{ pkgs, lib, ... }:
{
  home.packages = with pkgs; [
    htop
    coreutils
    file
    wget
    neovim
    tree
    ncdu
    bottom
  ] ++ lib.optionals stdenv.hostPlatform.isLinux [
    inetutils
    tcpdump
    nmap
    iftop
    pstree
    pwgen
    screen
    parted
  ];
}
