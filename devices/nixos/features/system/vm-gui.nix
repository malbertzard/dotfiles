# GUI VM for trying desktop changes before a host switch. No disko, no persistence.
# QEMU options only exist inside virtualisation.vmVariant in this nixpkgs.
{ host, lib, ... }:
{
  # Main config needs a root entry to pass NixOS checks; qemu-vm replaces it below.
  fileSystems."/" = {
    device = "/dev/vda1";
    fsType = "ext4";
  };

  virtualisation.vmVariant = {
    virtualisation.memorySize = 4096;
    virtualisation.graphics = true;
    virtualisation.resolution = {
      x = 1600;
      y = 900;
    };
    # qemu-vm provides /; do not inherit host file systems.
    fileSystems = lib.mkForce { };
    swapDevices = lib.mkForce [ ];
  };

  services.qemuGuest.enable = true;
  services.getty.autologinUser = host.user;
  services.displayManager.autoLogin = {
    enable = true;
    user = host.user;
  };
}
