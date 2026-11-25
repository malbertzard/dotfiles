{ profile ? null, ... }:
let
  base = if profile == null then [
    ../../home/base.nix
    ../../home/flavors/desktop-minimal
    ../../home/flavors/development
    ../../home/flavors/workstation
    ../../home/flavors/pentesting
  ] else [
    ../../home/profiles/${profile}.nix
  ];
in
{
  imports = base ++ [
    # Hyprland user config (system side: devices/nixos/flavors/hyprland).
    ../../home/features/application/desktop/hyprland.nix
  ];
}
