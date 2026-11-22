# Portable language toolchain, shared by the full and portable profiles.
{ ... }:
{
  imports = [
    ./build.nix
    ./go.nix
    ./lua.nix
    ./nix.nix
    ./python.nix
    ./rust.nix
  ];
}
