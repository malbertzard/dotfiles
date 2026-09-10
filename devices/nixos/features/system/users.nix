{ config, pkgs, host, ... }:

let
  ifGroupsExist = groups: builtins.filter (group: builtins.hasAttr group config.users.groups) groups;
in
{
  security.sudo.wheelNeedsPassword = false;

  users.users.${host.user} = {
    isNormalUser = true;
    extraGroups = [ "wheel" ] ++ ifGroupsExist [
      "docker"
      "networkmanager"
      "libvirtd"
    ];
    # Persisted hashed password (impermanence + mutableUsers = false).
    hashedPasswordFile = "/persist/passwords/${host.user}";
  };

  users.users.root.hashedPasswordFile = "/persist/passwords/root";
}
