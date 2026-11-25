# New live session: KDE desktop on the Daedalus machine.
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
