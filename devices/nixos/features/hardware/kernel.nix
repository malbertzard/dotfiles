# Kernel choice for the Framework laptop. Reusable by other host flavors.
{ pkgs, ... }:
{
  # Zen is fine for day-to-day; switch to linuxPackages_latest if resume regresses.
  boot.kernelPackages = pkgs.linuxPackages_zen;
}
