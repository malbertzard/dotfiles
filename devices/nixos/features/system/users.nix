{ config, pkgs, host, ... }:

let
  # Only attach groups that this system actually defines.
  ifGroupsExist = groups: builtins.filter (group: builtins.hasAttr group config.users.groups) groups;
in
{
  security.sudo.wheelNeedsPassword = false;

  users.users.${host.user} = {
    isNormalUser = true;
    extraGroups = [ "wheel" ] ++ ifGroupsExist [
      "docker"
      "networkmanager"
    ];
  };
}
