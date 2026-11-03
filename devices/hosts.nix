{ personalHosts, personalUsers }:
let
  inherit (personalUsers) accounts;
in
{
  nixos = personalHosts.nixos // {
    rootHashedPassword = "$6$qA9iZh7fWxYfyrPm$PcI5OZ.zTdAw.Gtsyyk0k.zgBMDfH/BTrXx9x/YGRhFV3nP6dMJj1LN5ROTQczF1CtUhH6S67mf3fnEyMf7HN.";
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
          "libvirtd"
        ];
      }
    ];
  };

  # VM-only passwords (plaintext: disko) — keep real-host hashes in personal/users.nix.
  nixos-vm = personalHosts.nixos-vm // {
    rootHashedPassword = "$6$62Gl1clhGKlloGnF$1Viy6e6rZnezRDfLaR8de8CtNzLmsQVF3azQEMMRCWl0eCw.LRpUN6mBxBNoPjyjtAU7h.NQ9WbXfSnjpBgAQ0";
    hardware = null;

    users = [
      {
        name = personalHosts.nixos-vm.user;
        hashedPassword = "$6$62Gl1clhGKlloGnF$1Viy6e6rZnezRDfLaR8de8CtNzLmsQVF3azQEMMRCWl0eCw.LRpUN6mBxBNoPjyjtAU7h.NQ9WbXfSnjpBgAQ0";
        uid = 1000;
        extraGroups = [
          "wheel"
          "networkmanager"
        ];
      }
    ];
  };
}
