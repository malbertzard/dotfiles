{ pkgs, ... }:
{
  networking.networkmanager.enable = true;

  networking.networkmanager.plugins = with pkgs; [
    networkmanager-openconnect
  ];
}
