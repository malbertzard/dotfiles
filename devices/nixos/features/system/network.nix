{ pkgs, ... }:
{
  networking.networkmanager.enable = true;

  networking.networkmanager.plugins = with pkgs; [
    networkmanager-openconnect
  ];

  # The GUI plugin runs its helper as the nm-openconnect user, so it can only
  # use system-wide connections. Private (per-user) profiles need the
  # openconnect CLI, which is installed in cli-tools.nix.

  # The plugin drops privileges to this user; nixpkgs does not create it, so
  # without it the D-Bus policy is rejected and the VPN service cannot start.
  users.groups.nm-openconnect = { };
  users.users.nm-openconnect = {
    isSystemUser = true;
    group = "nm-openconnect";
  };
}
