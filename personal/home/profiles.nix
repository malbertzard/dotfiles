# Importable Home Manager profiles, named <who>-<greek-name>.
# Another flake can use:
#   imports = [ dotfiles.legacyPackages.x86_64-linux.homeManagerModules.work-athena ];
{
  private-prometheus = ./profiles/private-prometheus.nix;
  private-orpheus = ./profiles/private-orpheus.nix;
  private-chaos = ./profiles/private-chaos.nix;
  private-hyperion = ./profiles/private-hyperion.nix;
  work-athena = ./profiles/work-athena.nix;
  work-metis = ./profiles/work-metis.nix;
  test-sisyphus = ./profiles/test-sisyphus.nix;
  test-tantalus = ./profiles/test-tantalus.nix;
  test-ixion = ./profiles/test-ixion.nix;
}
