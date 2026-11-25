# Shared host inventory (devices extends via personal.lib.hosts).
#
# Names follow <who>-<name>-<where>:
#   who   – private, work, test (whose setup / profile)
#   name  – a Greek figure chosen to fit the machine's role
#   where – host, vm, disko, live (real, throwaway, persistent encrypted, ISO)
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
  private-orpheus-host = {
    hostname = "private-orpheus-host";
    dir = "generic";
    arch = "x86_64-linux";
    user = users.default;
    accounts = [
      { name = users.default; profile = "private"; }
      { name = "work"; profile = "work"; }
    ];
  };
  private-chaos-host = {
    hostname = "private-chaos-host";
    dir = "generic";
    arch = "aarch64-linux";
    user = users.default;
    accounts = [
      { name = users.default; profile = "private-portable"; }
      { name = "work"; profile = "private-portable"; }
    ];
  };
  private-hyperion-host = {
    hostname = "private-hyperion-host";
    dir = "generic";
    arch = "aarch64-darwin";
    user = users.default;
    accounts = [
      { name = users.default; profile = "private-portable"; }
      { name = "work"; profile = "private-portable"; }
    ];
  };

  work-athena-host = {
    hostname = "work-athena-host";
    dir = "work-athena-host";
    arch = "x86_64-linux";
    user = users.default;
    gitSigning = true;
  };

  private-prometheus-host = {
    hostname = "private-prometheus-host";
    dir = "private-prometheus-host";
    arch = "x86_64-linux";
    user = users.default;
    gitSigning = true;
  };

  # Throwaway GUI guest for testing Hyprland without switching the laptop.
  test-sisyphus-vm = {
    hostname = "test-sisyphus-vm";
    dir = "test-sisyphus-vm";
    arch = "x86_64-linux";
    user = users.default;
  };

  # QEMU test guest: disko + LUKS + impermanence (not a real machine).
  test-tantalus-disko = {
    hostname = "test-tantalus-disko";
    dir = "test-tantalus-disko";
    arch = "x86_64-linux";
    user = users.default;
  };

  work-metis-host = {
    hostname = "work-metis-host";
    dir = "work-metis-host";
    arch = "x86_64-linux";
    user = users.default;
    gitSigning = true;
  };

  # Throwaway GUI guest with disko + LUKS + impermanence and the Hyprland session.
  test-ixion-disko = {
    hostname = "test-ixion-disko";
    dir = "test-ixion-disko";
    arch = "x86_64-linux";
    user = users.default;
  };
}
