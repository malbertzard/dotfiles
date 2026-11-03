{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    git
    vim
    curl
    dig
    fastfetch
    htop
    iftop
    tcpdump
    inetutils
    bottom
    pstree
    tree
    pwgen
    screen
    ncdu
    parted
    file
    unzip
    lshw
    usbutils
    openconnect
  ];
}
