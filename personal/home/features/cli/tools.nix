# Single place for CLI packages used by every setup.
{ pkgs, lib, ... }:
{
  home.packages =
    with pkgs;
    [
      htop
      coreutils
      file
      wget
      neovim
      tmux
      tree
      ncdu
      bottom
      # Rust replacements for core Unix tools.
      fd
      bat
      eza
      zoxide
      duf
      tealdeer
      # Nix helpers.
      nix-search
      nix-index # nix-locate
      nix-diff
      nix-tree
      nix-output-monitor
      nix-fast-build
      deadnix
      statix
      nix-update
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      inetutils
      tcpdump
      nmap
      iftop
      pstree
      pwgen
      screen
      parted
    ];

  # Lua-configured file manager; settings are generated from Nix.
  programs.yazi.enable = true;
}
