# Hyprland on disko + dual LUKS + btrfs impermanence.
# Boot: nix run -L '.#nixosConfigurations.test-ixion-disko.config.system.build.vmWithDisko'
# Passphrase for both LUKS volumes: disko. Disk state is ./.nixos-vm/<hostname>/.
{
  host,
  ...
}:
{
  imports = [
    ../../nixos/flavors/minimal
    ../../nixos/flavors/impermanence-vm
    ../../nixos/flavors/hyprland
    ../../nixos/features/system/vm-gui-disko.nix
  ];

  networking.hostName = host.hostname;
  system.stateVersion = "24.11";
}
