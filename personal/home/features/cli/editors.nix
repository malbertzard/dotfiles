# Editor and shell configs that are not covered by a Home Manager program module.
{ ... }:
{
  home.file.".config/nvim".source = ../../../config/nvim/.config/nvim;
  home.file.".config/wezterm".source = ../../../config/wezterm/.config/wezterm;
  home.file.".bashrc".source = ../../../config/bash/.bashrc;
  home.file.".tmux.conf".source = ../../../config/tmux/.tmux.conf;
}
