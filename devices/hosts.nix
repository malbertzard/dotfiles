{ personalHosts, personalUsers }:
let
  inherit (personalUsers) accounts;
  # Throwaway VM hash (passphrase: disko). Unchanged; shared by all VM guests.
  vmHash = "$6$62Gl1clhGKlloGnF$1Viy6e6rZnezRDfLaR8de8CtNzLmsQVF3azQEMMRCWl0eCw.LRpUN6mBxBNoPjyjtAU7h.NQ9WbXfSnjpBgAQ0";
in
{
  private-nixos-host = personalHosts.private-nixos-host // {
    rootHashedPassword = personalUsers.rootHashedPassword;
    hardware = "framework-13-7040-amd";

    users = [
      {
        name = personalHosts.private-nixos-host.user;
        hashedPassword = accounts.${personalHosts.private-nixos-host.user}.hashedPassword;
        uid = 1000;
        extraGroups = [
          "wheel"
          "networkmanager"
          "docker"
        ];
      }
    ];
  };

  # Throwaway live ISO for testing the Framework stack without touching the real disk.
  # Reuses the real host's dir for Home Manager, but boots the ISO config below.
  framework-live = personalHosts.private-nixos-host // {
    hostname = "framework-live";
    dir = "private-nixos-host";
    configuration = ./hosts/framework-live/configuration.nix;
    displaylink = false;
    rootHashedPassword = vmHash;
    hardware = "framework-13-7040-amd";

    users = [
      {
        name = personalHosts.private-nixos-host.user;
        hashedPassword = vmHash;
        uid = 1000;
        extraGroups = [
          "wheel"
          "networkmanager"
        ];
      }
    ];
  };

  # VM-only passwords (plaintext: disko) — keep real-host hashes in personal/users.nix.
  test-minimal-disko = personalHosts.test-minimal-disko // {
    rootHashedPassword = vmHash;
    hardware = null;

    users = [
      {
        name = personalHosts.test-minimal-disko.user;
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
  test-hypr-disko = personalHosts.test-hypr-disko // {
    rootHashedPassword = vmHash;
    hardware = null;

    users = [
      {
        name = personalHosts.test-hypr-disko.user;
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
  test-hypr-vm = personalHosts.test-hypr-vm // {
    rootHashedPassword = vmHash;
    hardware = null;

    users = [
      {
        name = personalHosts.test-hypr-vm.user;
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
