# Shared host inventory (devices extends via personal.lib.hosts).
#
# Names follow <who>-<name>-<where>:
#   who      – private, test (whose setup / profile)
#   name     – a Greek figure chosen to fit the machine's role
#   where    – host, vm, live (hardware, QEMU guest, ISO)
# hostname  – NixOS networking / flake attr; HM key is "${user}@${hostname}"
# profile   – personal/home/profiles/<profile>.nix; no "where" in personal config
# arch      – e.g. "x86_64-linux"
# user      – primary account (users.nix)
# gitSigning – set only on hosts that have ~/.ssh/id_ed25519
# greeter    – use Noctalia Greeter/greetd instead of SDDM (real host only)
#
# Devices may add: users (name + groups + imported hash), rootHashedPassword, hardware
secretsPath:
let
  users = import ./users.nix secretsPath;
in
{
  # Current live session (KDE) on the real Framework laptop.
  private-prometheus-host = {
    hostname = "private-prometheus-host";
    profile = "private-prometheus";
    arch = "x86_64-linux";
    user = users.default;
    gitSigning = true;
  };

  # New live session (Hyprland) on the same hardware.
  private-daedalus-host = {
    hostname = "private-daedalus-host";
    profile = "private-daedalus";
    arch = "x86_64-linux";
    user = users.default;
    gitSigning = true;
    greeter = true; # greetd + Noctalia Greeter on the real machine
  };

  # New live session as a GUI QEMU guest.
  private-daedalus-vm = {
    hostname = "private-daedalus-vm";
    profile = "private-daedalus";
    arch = "x86_64-linux";
    user = users.default;
  };

  # Minimal headless QEMU guest for smoke tests.
  test-momus-vm = {
    hostname = "test-momus-vm";
    profile = "minimal";
    arch = "x86_64-linux";
    user = users.default;
  };
}
