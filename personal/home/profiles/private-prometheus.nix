# Current live session: KDE desktop on the Prometheus machine.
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
