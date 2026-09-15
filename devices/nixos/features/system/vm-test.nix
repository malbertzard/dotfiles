{ lib, pkgs, ... }:
{
  virtualisation.vmVariant = {
    virtualisation.useDefaultFilesystems = true;
    virtualisation.memorySize = 2048;
    virtualisation.diskSize = 4096;

    # Drop host mounts; qemu-vm provides /.
    fileSystems = lib.mkForce { };
    swapDevices = lib.mkForce [ ];

    boot.kernelPackages = lib.mkForce pkgs.linuxPackages;
    boot.extraModulePackages = lib.mkForce [ ];
    boot.initrd.kernelModules = lib.mkForce [ ];
    boot.initrd.systemd.enable = lib.mkForce false;

    # Skip graphical DisplayLink / SDDM for a headless multi-user smoke test.
    services.displayManager.sddm.enable = lib.mkForce false;
    services.desktopManager.plasma6.enable = lib.mkForce false;
    systemd.services.dlm.enable = lib.mkForce false;
  };
}
