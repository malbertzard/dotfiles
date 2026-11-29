# Editor and shell configs that are not covered by a Home Manager program module.
_:
{
  home.file = {
    ".config/nvim".source = ../../../config/nvim/.config/nvim;
    ".bashrc".source = ../../../config/bash/.bashrc;
    ".tmux.conf".source = ../../../config/tmux/.tmux.conf;
  };
}
