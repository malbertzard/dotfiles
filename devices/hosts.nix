{ personalHosts, personalUsers }:
let
  inherit (personalUsers) accounts;
  # Throwaway VM hash (passphrase: disko). Unchanged; shared by both VM guests.
  vmHash = "$6$62Gl1clhGKlloGnF$1Viy6e6rZnezRDfLaR8de8CtNzLmsQVF3azQEMMRCWl0eCw.LRpUN6mBxBNoPjyjtAU7h.NQ9WbXfSnjpBgAQ0";
in
{
  nixos = personalHosts.nixos // {
    rootHashedPassword = personalUsers.rootHashedPassword;
    hardware = "framework-13-7040-amd";

    users = [
      {
        name = personalHosts.nixos.user;
        hashedPassword = accounts.${personalHosts.nixos.user}.hashedPassword;
        uid = 1000;
        extraGroups = [
          "wheel"
          "networkmanager"
          "docker"
        ];
      }
    ];
  };

  # VM-only passwords (plaintext: disko) — keep real-host hashes in personal/users.nix.
  nixos-vm = personalHosts.nixos-vm // {
    rootHashedPassword = vmHash;
    hardware = null;

    users = [
      {
        name = personalHosts.nixos-vm.user;
        hashedPassword = vmHash;
        uid = 1000;
        extraGroups = [
          "wheel"
          "networkmanager"
        ];
      }
    ];
  };

  # GUI guest with disko + LUKS + impermanence. Throwaway passwords (disko).
  hyprland-impermanence-vm = personalHosts.hyprland-impermanence-vm // {
    rootHashedPassword = vmHash;
    hardware = null;

    users = [
      {
        name = personalHosts.hyprland-impermanence-vm.user;
        hashedPassword = vmHash;
        uid = 1000;
        extraGroups = [
          "wheel"
          "networkmanager"
        ];
      }
    ];
  };

  # Throwaway desktop VM for testing Hyprland changes without switching the laptop.
  hyprland-vm = personalHosts.hyprland-vm // {
    rootHashedPassword = vmHash;
    hardware = null;

    users = [
      {
        name = personalHosts.hyprland-vm.user;
        hashedPassword = vmHash;
        uid = 1000;
        extraGroups = [
          "wheel"
          "networkmanager"
        ];
      }
    ];
  };
}
