# Importable Home Manager profiles.
# Another flake can use:
#   imports = [ dotfiles.legacyPackages.x86_64-linux.homeManagerModules.private-daedalus ];
{
  private-daedalus = ./profiles/private-daedalus.nix;
  minimal = ./profiles/minimal.nix;
}
