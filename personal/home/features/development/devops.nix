{ pkgs, ... }:
{
  home.packages = with pkgs; [
    ansible
    ansible-language-server
    distrobox
  ];
}
