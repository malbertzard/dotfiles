{ ... }:
{
  imports = [
    ../../features/application/emacs.nix
    ../../features/application/agent-tools.nix
    ../../features/application/agent-kit.nix
    ../../features/application/agent-circus.nix
    ../../features/application/vscodium.nix
    ../../features/application/wezterm.nix
    ../../features/application/ghostty.nix
    ../../features/application/dev-apps.nix

    ../../features/development/languages.nix
    ../../features/cli/nix-tools.nix
    ../../features/development/devops.nix

    ../../features/development/perl/perl.nix
    ../../features/development/nodejs.nix
    ../../features/development/zig.nix
    ../../features/development/ruby.nix
    ../../features/development/godot.nix
    ../../features/development/keyboard.nix
  ];

  programs.direnv.enable = true;
  programs.direnv.nix-direnv.enable = true;
}
