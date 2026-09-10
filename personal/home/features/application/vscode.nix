{ pkgs, ... }:
{
  programs.vscode = {
    enable = pkgs.stdenv.hostPlatform.isLinux;
  };
}
