# Personal setup without the x86_64-only desktop apps.
{ ... }:
{
  imports = [
    ../base.nix
    ../flavors/desktop-minimal
    ./dev-portable.nix
  ];
}
