# Works both in this repo and when imported by another flake.
# Host details are options with defaults, so no specialArgs are required.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.dotfiles = {
    user = lib.mkOption {
      type = lib.types.str;
      default = "malbertzard";
      description = "Account name used for the home directory.";
    };
    arch = lib.mkOption {
      type = lib.types.str;
      default = pkgs.stdenv.hostPlatform.system;
      description = "System triple, used to pick the home directory layout.";
    };
    hostname = lib.mkOption {
      type = lib.types.str;
      default = "generic";
      description = "Host name, used for host-specific tool settings.";
    };
    gitSigning = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether this account has an SSH key for git signing.";
    };
  };

  config = {
    # mkDefault keeps these importable by flakes that set their own home paths.
    home = {
      username = lib.mkDefault config.dotfiles.user;
      homeDirectory = lib.mkDefault (
        if lib.hasSuffix "darwin" config.dotfiles.arch then
          "/Users/${config.home.username}"
        else
          "/home/${config.home.username}"
      );
      stateVersion = lib.mkDefault "24.11";
    };
  };
}
