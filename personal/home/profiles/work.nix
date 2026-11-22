# Work account (x86_64). Use private-portable on other systems.
{ ... }:
{
  imports = [
    ../base.nix
    ../flavors/desktop-minimal
    ../flavors/development
  ];
}
