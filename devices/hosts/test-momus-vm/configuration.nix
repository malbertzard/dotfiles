# Minimal headless QEMU guest. Disko + dual LUKS + btrfs impermanence live in
# the impermanence-vm flavor, which this host imports as part of its setup.
{ host, ... }:
{
  imports = [
    ../../nixos/flavors/minimal
    ../../nixos/flavors/impermanence-vm
  ];

  networking.hostName = host.hostname;
  services.qemuGuest.enable = true;
  services.getty.autologinUser = host.user;
  system.stateVersion = "24.11";
}
