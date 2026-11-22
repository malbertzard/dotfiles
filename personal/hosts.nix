# Shared host inventory (devices extends via personal.lib.hosts).
#
# Names follow <who>-<what>-<where>:
#   who   – private, work, test (whose setup / profile)
#   what  – nixos, linux, mac, hypr, minimal (system or desktop flavor)
#   where – host, vm, disko (real, throwaway, persistent encrypted)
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
  private-linux-host = {
    hostname = "private-linux-host";
    dir = "generic";
    arch = "x86_64-linux";
    user = users.default;
    accounts = [
      { name = users.default; profile = "private"; }
      { name = "work"; profile = "work"; }
    ];
  };
  private-minimal-host = {
    hostname = "private-minimal-host";
    dir = "generic";
    arch = "aarch64-linux";
    user = users.default;
    accounts = [
      { name = users.default; profile = "private-portable"; }
      { name = "work"; profile = "private-portable"; }
    ];
  };
  private-mac-host = {
    hostname = "private-mac-host";
    dir = "generic";
    arch = "aarch64-darwin";
    user = users.default;
    accounts = [
      { name = users.default; profile = "private-portable"; }
      { name = "work"; profile = "private-portable"; }
    ];
  };

  work-linux-host = {
    hostname = "work-linux-host";
    dir = "work-linux-host";
    arch = "x86_64-linux";
    user = users.default;
    gitSigning = true;
  };

  private-nixos-host = {
    hostname = "private-nixos-host";
    dir = "private-nixos-host";
    arch = "x86_64-linux";
    user = users.default;
    gitSigning = true;
  };

  # Throwaway GUI guest for testing Hyprland without switching the laptop.
  test-hypr-vm = {
    hostname = "test-hypr-vm";
    dir = "test-hypr-vm";
    arch = "x86_64-linux";
    user = users.default;
  };

  # QEMU test guest: disko + LUKS + impermanence (not a real machine).
  test-minimal-disko = {
    hostname = "test-minimal-disko";
    dir = "test-minimal-disko";
    arch = "x86_64-linux";
    user = users.default;
  };

  work-minimal-host = {
    hostname = "work-minimal-host";
    dir = "work-minimal-host";
    arch = "x86_64-linux";
    user = users.default;
    gitSigning = true;
  };

  # Throwaway GUI guest with disko + LUKS + impermanence and the Hyprland session.
  test-hypr-disko = {
    hostname = "test-hypr-disko";
    dir = "test-hypr-disko";
    arch = "x86_64-linux";
    user = users.default;
  };
}
