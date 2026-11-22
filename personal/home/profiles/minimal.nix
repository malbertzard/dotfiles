# Minimal account: CLI tools and git only.
{ ... }:
{
  imports = [
    ../base.nix
    ../flavors/minimal
  ];
}
