{ ... }:
{
  imports = [
    ../../features/application/editors/emacs.nix
    ../../features/application/agents/agent-tools.nix
    ../../features/application/agents/agent-kit.nix
    ../../features/application/agents/agent-circus.nix
    ../../features/application/editors/vscodium.nix
    ../../features/application/development/dev-apps.nix

    ../../features/development/languages.nix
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
