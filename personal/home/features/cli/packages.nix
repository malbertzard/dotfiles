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
    # Rust replacements for core Unix tools.
    fd
    bat
    eza
    zoxide
    duf
    tealdeer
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
