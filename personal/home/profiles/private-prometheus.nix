# Full private desktop on the Prometheus machine.
{ ... }:
{
  imports = [
    ./private.nix
    ../features/application/desktop/hyprland.nix
  ];
}
