# New live session as a GUI QEMU guest: `nix run -L '.#nixosConfigurations.private-daedalus-vm.config.system.build.vm'`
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
