# Shared host inventory (devices extends via personal.lib.hosts).
#
# hostname – NixOS networking / flake attr; HM key is "${user}@${hostname}"
# dir      – hosts/<dir>/
# arch     – e.g. "x86_64-linux"
# user     – primary account (users.nix)
#
# Devices may add: users (name + groups + imported hash), rootHashedPassword, hardware
let
  users = import ./users.nix;
in
{
  popos = {
    hostname = "pop-os";
    dir = "popos";
    arch = "x86_64-linux";
    user = users.default;
  };

  nixos = {
    hostname = "nixos";
    dir = "nixos";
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
  };
}
