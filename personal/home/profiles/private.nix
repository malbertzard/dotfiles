# Full personal desktop (x86_64). Use private-portable on other systems.
{ ... }:
{
  imports = [
    ../base.nix
    ../flavors/desktop-minimal
    ../flavors/development
    ../flavors/workstation
    ../flavors/pentesting
  ];
}
