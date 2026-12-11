{ personalHosts }:
let
  # Throwaway VM hash. Unchanged; shared by all guests and live ISOs.
  vmHash = "$6$62Gl1clhGKlloGnF$1Viy6e6rZnezRDfLaR8de8CtNzLmsQVF3azQEMMRCWl0eCw.LRpUN6mBxBNoPjyjtAU7h.NQ9WbXfSnjpBgAQ0";

  realUser =
    hostName:
    extraGroups:
    let
      name = personalHosts.${hostName}.user;
    in
    {
      inherit name;
      hashedPasswordFile = "/home/malbertzard/code/proj/dotfiles-secrets/${name}.hash";
      uid = 1000;
      inherit extraGroups;
    };

  vmUser = {
    name = personalHosts.private-daedalus-vm.user;
    hashedPassword = vmHash;
    uid = 1000;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
  };
in
{
  # KDE session on the real Framework laptop.
  private-daedalus-host = personalHosts.private-daedalus-host // {
    rootHashedPasswordFile = "/home/malbertzard/code/proj/dotfiles-secrets/root.hash";
    hardware = "framework-13-7040-amd";
    users = [
      (realUser "private-daedalus-host" [
        "wheel"
        "networkmanager"
      ])
    ];
  };

  # Live ISO of the new KDE session.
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
