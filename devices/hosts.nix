{ personalHosts, personalUsers }:
let
  inherit (personalUsers) accounts;
  # Throwaway VM hash. Unchanged; shared by all guests and live ISOs.
  vmHash = "$6$62Gl1clhGKlloGnF$1Viy6e6rZnezRDfLaR8de8CtNzLmsQVF3azQEMMRCWl0eCw.LRpUN6mBxBNoPjyjtAU7h.NQ9WbXfSnjpBgAQ0";

  realUser =
    hostName:
    extraGroups:
    {
      name = personalHosts.${hostName}.user;
      hashedPassword = accounts.${personalHosts.${hostName}.user}.hashedPassword;
      uid = 1000;
      inherit extraGroups;
    };

  vmUser = {
    name = personalHosts.private-prometheus-host.user;
    hashedPassword = vmHash;
    uid = 1000;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
  };
in
{
  # Current live session (KDE) on the real Framework laptop.
  private-prometheus-host = personalHosts.private-prometheus-host // {
    rootHashedPassword = personalUsers.rootHashedPassword;
    hardware = "framework-13-7040-amd";
    users = [
      (realUser "private-prometheus-host" [
        "wheel"
        "networkmanager"
        "docker"
      ])
    ];
  };

  # Live ISO of the current KDE session.
  framework-hermes-live = personalHosts.private-prometheus-host // {
    hostname = "framework-hermes-live";
    configuration = ./hosts/framework-hermes-live/configuration.nix;
    displaylink = false;
    rootHashedPassword = vmHash;
    hardware = "framework-13-7040-amd";
    users = [ vmUser ];
  };

  # New live session (Hyprland) on the real Framework laptop.
  private-daedalus-host = personalHosts.private-daedalus-host // {
    rootHashedPassword = personalUsers.rootHashedPassword;
    hardware = "framework-13-7040-amd";
    users = [
      (realUser "private-daedalus-host" [
        "wheel"
        "networkmanager"
        "docker"
      ])
    ];
  };

  # Live ISO of the new Hyprland session.
  framework-daedalus-live = personalHosts.private-daedalus-host // {
    hostname = "framework-daedalus-live";
    configuration = ./hosts/framework-daedalus-live/configuration.nix;
    displaylink = false;
    rootHashedPassword = vmHash;
    hardware = "framework-13-7040-amd";
    users = [ vmUser ];
  };

  # New live session as a GUI QEMU guest.
  private-daedalus-vm = personalHosts.private-daedalus-vm // {
    rootHashedPassword = vmHash;
    hardware = null;
    users = [ vmUser ];
  };

  # Minimal headless QEMU guest.
  test-momus-vm = personalHosts.test-momus-vm // {
    rootHashedPassword = vmHash;
    hardware = null;
    users = [ vmUser ];
  };
}
