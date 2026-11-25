{ pkgs, ... }:
{
  networking.networkmanager.enable = true;

  # openconnect is used from the CLI (see `openconnect --help`), not through
  # NetworkManager: the NetworkManager plugin runs its helper as a dedicated
  # user and cannot read private per-user connection profiles.
}
