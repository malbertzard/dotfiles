{ lib, pkgs }:
{
  mkLinuxOnly = packages: map (package: lib.mkIf pkgs.stdenv.hostPlatform.isLinux package) packages;
}
