{ ... }:
{
  imports = [
    ../../features/cli/programs.nix
    ../../features/cli/tools.nix
    ../../features/cli/git.nix
  ];

  manual.html.enable = true;
}
