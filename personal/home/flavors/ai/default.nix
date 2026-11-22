# Local and hosted AI desktop tools.
{ pkgs, ... }:
{
  imports = [
    ../../features/application/ai/opencode.nix
  ];

  home.packages = with pkgs; [
    code-cursor
    cursor-cli
    ollama
    opencode
    opencode-desktop
  ];
}
