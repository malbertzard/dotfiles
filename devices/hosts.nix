{ personalHosts, personalUsers }:
let
  inherit (personalUsers) accounts;
  # Throwaway VM hash (passphrase: disko). Unchanged; shared by all VM guests.
  vmHash = "$6$62Gl1clhGKlloGnF$1Viy6e6rZnezRDfLaR8de8CtNzLmsQVF3azQEMMRCWl0eCw.LRpUN6mBxBNoPjyjtAU7h.NQ9WbXfSnjpBgAQ0";
in
{
  private-prometheus-host = personalHosts.private-prometheus-host // {
    rootHashedPassword = personalUsers.rootHashedPassword;
    hardware = "framework-13-7040-amd";

    users = [
      {
        name = personalHosts.private-prometheus-host.user;
        hashedPassword = accounts.${personalHosts.private-prometheus-host.user}.hashedPassword;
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
  framework-hermes-live = personalHosts.private-prometheus-host // {
    hostname = "framework-hermes-live";
    dir = "private-prometheus-host";
    configuration = ./hosts/framework-hermes-live/configuration.nix;
    displaylink = false;
    rootHashedPassword = vmHash;
    hardware = "framework-13-7040-amd";

    users = [
      {
        name = personalHosts.private-prometheus-host.user;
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
  test-tantalus-disko = personalHosts.test-tantalus-disko // {
    rootHashedPassword = vmHash;
    hardware = null;

    users = [
      {
        name = personalHosts.test-tantalus-disko.user;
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
  test-ixion-disko = personalHosts.test-ixion-disko // {
    rootHashedPassword = vmHash;
    hardware = null;

    users = [
      {
        name = personalHosts.test-ixion-disko.user;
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
  test-sisyphus-vm = personalHosts.test-sisyphus-vm // {
    rootHashedPassword = vmHash;
    hardware = null;

    users = [
      {
        name = personalHosts.test-sisyphus-vm.user;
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
