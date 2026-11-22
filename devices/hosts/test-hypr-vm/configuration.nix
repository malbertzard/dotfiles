# Throwaway desktop guest: `nix run -L '.#nixosConfigurations.test-hypr-vm.config.system.build.vm'`
{ host, ... }:
{
  imports = [
    ../../nixos/flavors/minimal
    ../../nixos/flavors/hyprland
    ../../nixos/features/system/vm-gui.nix
  ];

  networking.hostName = host.hostname;
  system.stateVersion = "24.11";
}
