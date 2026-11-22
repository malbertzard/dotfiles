{ ... }:
{
  imports = [
    ../../features/cli/programs.nix
    ../../features/cli/packages.nix
    ../../features/cli/git.nix
  ];

  manual.html.enable = true;
}
