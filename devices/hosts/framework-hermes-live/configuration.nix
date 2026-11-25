# Live ISO of the current KDE session, without touching the real disk.
{ ... }:
{
  imports = [
    ../../nixos/flavors/live-iso
    ../../nixos/flavors/kde
  ];
}
