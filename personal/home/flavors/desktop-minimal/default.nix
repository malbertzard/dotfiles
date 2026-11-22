{ ... }:
{
  imports = [
    ../minimal
    ../../features/fonts
    ../../features/cli/editors.nix
    ../../features/application/terminal/wezterm.nix
  ];

  # PDF viewer; yazi lives in the shared CLI tools module.
  programs.zathura.enable = true;
}
