# Importable Home Manager profiles.
# Another flake can use: imports = [ dotfiles.legacyPackages.x86_64-linux.homeManagerModules.private ];
{
  private = ./profiles/private.nix;
  work = ./profiles/work.nix;
  minimal = ./profiles/minimal.nix;
  private-portable = ./profiles/private-portable.nix;
}
