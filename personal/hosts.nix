# Shared host inventory (devices extends via personal.lib.hosts).
#
# Names follow <who>-<name>-<where>:
#   who      – private, work, test (whose setup / profile)
#   name     – a Greek figure chosen to fit the machine's role
#   where    – host, vm, disko, live (real, throwaway, persistent encrypted, ISO)
# hostname  – NixOS networking / flake attr; HM key is "${user}@${hostname}"
# profile   – personal/home/profiles/<profile>.nix; no "where" in personal config
# arch      – e.g. "x86_64-linux"
# user      – primary account (users.nix)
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
    profile = "private-orpheus";
    arch = "x86_64-linux";
    user = users.default;
    accounts = [
      { name = users.default; }
      { name = "work"; }
    ];
  };
  private-chaos-host = {
    hostname = "private-chaos-host";
    profile = "private-chaos";
    arch = "aarch64-linux";
    user = users.default;
    accounts = [
      { name = users.default; }
      { name = "work"; }
    ];
  };
  private-hyperion-host = {
    hostname = "private-hyperion-host";
    profile = "private-hyperion";
    arch = "aarch64-darwin";
    user = users.default;
    accounts = [
      { name = users.default; }
      { name = "work"; }
    ];
  };

  work-athena-host = {
    hostname = "work-athena-host";
    profile = "work-athena";
    arch = "x86_64-linux";
    user = users.default;
    gitSigning = true;
  };

  private-prometheus-host = {
    hostname = "private-prometheus-host";
    profile = "private-prometheus";
    arch = "x86_64-linux";
    user = users.default;
    gitSigning = true;
  };

  # Throwaway GUI guest for testing Hyprland without switching the laptop.
  test-sisyphus-vm = {
    hostname = "test-sisyphus-vm";
    profile = "test-sisyphus";
    arch = "x86_64-linux";
    user = users.default;
  };

  # QEMU test guest: disko + LUKS + impermanence (not a real machine).
  test-tantalus-disko = {
    hostname = "test-tantalus-disko";
    profile = "test-tantalus";
    arch = "x86_64-linux";
    user = users.default;
  };

  work-metis-host = {
    hostname = "work-metis-host";
    profile = "work-metis";
    arch = "x86_64-linux";
    user = users.default;
    gitSigning = true;
  };

  # Throwaway GUI guest with disko + LUKS + impermanence and the Hyprland session.
  test-ixion-disko = {
    hostname = "test-ixion-disko";
    profile = "test-ixion";
    arch = "x86_64-linux";
    user = users.default;
  };
}
