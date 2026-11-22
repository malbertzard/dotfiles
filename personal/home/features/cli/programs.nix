# Home Manager program modules for the shell.
{ ... }:
{
  programs.home-manager.enable = true;
  manual.manpages.enable = true;
  news.display = "show";

  programs.fzf.enable = true;
  programs.jq.enable = true;
  programs.ripgrep.enable = true;
  programs.gh.enable = true;
}
