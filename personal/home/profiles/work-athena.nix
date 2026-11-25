# Work desktop on the Athena machine.
{ ... }:
{
  imports = [
    ./work.nix
    ../flavors/workstation
  ];
}
