{ pkgs, ... }:
{
  programs.home-manager.enable = true;
  manual.manpages.enable = true;
  news.display = "show";

  programs.fzf.enable = true;
  programs.jq.enable = true;
  programs.ripgrep.enable = true;
  programs.gh.enable = true;

  home.packages = with pkgs; [
    htop
    coreutils
    file
    restic
    wget
    inetutils
    tcpdump
    nmap
    iftop
    pstree
    tree
    ncdu
    pwgen
    git
    neovim
    screen
    parted
    bottom
  ];
}
