# Importable Home Manager profiles.
# Another flake can use: imports = [ dotfiles.homeManagerModules.private ];
{
  private = ./profiles/private.nix;
  work = ./profiles/work.nix;
  minimal = ./profiles/minimal.nix;
  private-portable = ./profiles/private-portable.nix;
}
