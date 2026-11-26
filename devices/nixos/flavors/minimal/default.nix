{ host, lib, ... }:
{
  imports = [
    ../../features/system/bootloader.nix
    ../../features/system/locale.nix
    ../../features/system/network.nix
    ../../features/system/cli-tools.nix
    ../../features/system/nix.nix
    ../../features/system/users.nix
  ] ++ (if (host.rice or null) == null then [ ] else [ ../../ricings/${host.rice}.nix ]);
}
