{ config, pkgs, ... }:
{
  programs.steam = {
    enable = true;
    # No firewall ports opened. Add one here only if a feature is actually used.
  };
}
