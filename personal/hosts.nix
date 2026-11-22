# Shared host inventory (devices extends via personal.lib.hosts).
#
# hostname – NixOS networking / flake attr; HM key is "${user}@${hostname}"
# dir      – hosts/<dir>/
# arch     – e.g. "x86_64-linux"
# user     – primary account (users.nix)
# gitSigning – set only on hosts that have ~/.ssh/id_ed25519
#
# Devices may add: users (name + groups + imported hash), rootHashedPassword, hardware
secretsPath:
let
  users = import ./users.nix secretsPath;
in
{
  # Portable Home Manager setups for machines with user-space Nix.
  generic-linux = {
    hostname = "generic-linux";
    dir = "generic";
    arch = "x86_64-linux";
    user = users.default;
    accounts = [
      { name = users.default; profile = "private"; }
      { name = "work"; profile = "work"; }
    ];
  };
  generic-linux-aarch64 = {
    hostname = "generic-linux-aarch64";
    dir = "generic";
    arch = "aarch64-linux";
    user = users.default;
    accounts = [
      { name = users.default; profile = "private-portable"; }
      { name = "work"; profile = "private-portable"; }
    ];
  };
  generic-macos = {
    hostname = "generic-macos";
    dir = "generic";
    arch = "aarch64-darwin";
    user = users.default;
    accounts = [
      { name = users.default; profile = "private-portable"; }
      { name = "work"; profile = "private-portable"; }
    ];
  };

  popos = {
    hostname = "pop-os";
    dir = "popos";
    arch = "x86_64-linux";
    user = users.default;
    gitSigning = true;
  };

  nixos = {
    hostname = "nixos";
    dir = "nixos";
    arch = "x86_64-linux";
    user = users.default;
    gitSigning = true;
  };

  # Throwaway GUI guest for testing Hyprland without switching the laptop.
  hyprland-vm = {
    hostname = "hyprland-vm";
    dir = "hyprland-vm";
    arch = "x86_64-linux";
    user = users.default;
  };

  # QEMU test guest: disko + LUKS + impermanence (not a real machine).
  nixos-vm = {
    hostname = "nixos-vm";
    dir = "nixos-vm";
    arch = "x86_64-linux";
    user = users.default;
  };

  debian = {
    hostname = "debian";
    dir = "debian";
    arch = "x86_64-linux";
    user = users.default;
    gitSigning = true;
  };

  # Throwaway GUI guest with disko + LUKS + impermanence and the Hyprland session.
  hyprland-impermanence-vm = {
    hostname = "hyprland-impermanence-vm";
    dir = "hyprland-impermanence-vm";
    arch = "x86_64-linux";
    user = users.default;
  };
}
