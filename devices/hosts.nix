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
}
