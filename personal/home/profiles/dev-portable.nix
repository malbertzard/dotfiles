# Language toolchain without the x86_64-only desktop development apps.
{ ... }:
{
  imports = [
    ../features/development/languages.nix
  ];
}
