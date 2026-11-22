{ ... }:
{
  imports = [
    ../minimal
    ../../features/fonts
    ../../features/cli/editors.nix
    ../../features/application/wezterm.nix
  ];

  # Lua-configured terminal file manager and PDF viewer, configured in Nix.
  programs.yazi.enable = true;
  programs.zathura.enable = true;
}
