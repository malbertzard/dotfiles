# Headless QEMU guest. The impermanence-vm flavor adds the disko layout,
# dual LUKS, btrfs rollback and hibernation support.
# Boot: nix run -L '.#nixosConfigurations.test-tantalus-vm.config.system.build.vmWithDisko'
# LUKS passphrase (vmWithDisko image build): disko
{
  pkgs,
  host,
  ...
}:
{
  imports = [
    ../../nixos/flavors/minimal
    ../../nixos/flavors/impermanence-vm
  ];

  networking.hostName = host.hostname;

  boot.kernelPackages = pkgs.linuxPackages;

  services.qemuGuest.enable = true;
  services.getty.autologinUser = host.user;

  environment.systemPackages = with pkgs; [
    btrfs-progs
    cryptsetup
  ];

  system.stateVersion = "24.11";
}
