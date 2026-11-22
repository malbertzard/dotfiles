# Hardware probe + disk mounts for this Framework (WD Black SN770).
{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "thunderbolt"
    "usb_storage"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  # Actual GPT on this Framework (WD Black SN770):
  #   p1 EFI (vfat) · p2 root (ext4) · p3 swap (~8.8G)
  fileSystems."/" = {
    device = "/dev/disk/by-uuid/5a2db6b2-70b1-47ba-84b9-6a171f795152";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/5151-38AC";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [
    { device = "/dev/disk/by-uuid/8614c8d5-4f8c-47f9-ae97-e5f4a6fd5b8c"; }
  ];

  # Hibernate resume against the existing swap partition.
  boot.resumeDevice = "/dev/disk/by-uuid/8614c8d5-4f8c-47f9-ae97-e5f4a6fd5b8c";

  networking.useDHCP = lib.mkDefault true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
