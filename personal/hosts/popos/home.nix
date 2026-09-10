{ config, pkgs, host, ... }:
{
  imports = [
    ../../home/flavors/desktop/minimal
    ../../home/flavors/application/development
    ../../home/flavors/application/workstation
    # gaming.nix was referenced but never existed; add a flavor here when needed.
  ];

  home = {
    username = host.user;
    homeDirectory = "/home/${host.user}";
    stateVersion = "24.11";
    packages = with pkgs; [ ];
  };
}
