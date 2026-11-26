# Minimal account: CLI tools and git only.
{ lib, host, ... }:
let
  rice = host.rice or null;
in
{
  imports = [
    ../base.nix
    ../flavors/minimal
  ] ++ (if rice == null then [ ] else [ ../ricings/${rice}.nix ]);
}
