# Editor and shell configs that are not covered by a Home Manager program module.
{ pkgs, ... }:
{
  # LSP servers/formatters nvim uses (see mason.lua's nix_lsp/nix_tools
  # filters): provided by Nix instead of downloaded by Mason at runtime.
  home.packages = with pkgs; [
    lua-language-server
    marksman
    texlab
    yaml-language-server
    vscode-langservers-extracted
    glow
    stylua
    black
    isort
    prettierd
  ];

  home.file = {
    ".config/nvim".source = ../../../config/nvim/.config/nvim;
    ".bashrc".source = ../../../config/bash/.bashrc;
    ".tmux.conf".source = ../../../config/tmux/.tmux.conf;
  };
}
