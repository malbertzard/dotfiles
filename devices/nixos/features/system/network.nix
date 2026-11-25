{ pkgs, ... }:
{
  networking.networkmanager.enable = true;

  networking.networkmanager.plugins = with pkgs; [
    networkmanager-openconnect
  ];

  # The plugin drops privileges to this user; nixpkgs does not create it, so
  # without it the D-Bus policy is rejected and the VPN service cannot start.
  users.groups.nm-openconnect = { };
  users.users.nm-openconnect = {
    isSystemUser = true;
    group = "nm-openconnect";
  };
}
