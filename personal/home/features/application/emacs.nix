{ pkgs, ... }:
let
  my_emacs = pkgs.emacsWithPackagesFromUsePackage {
    config = ../../../config/emacs/.config/emacs/init.org;
    defaultInitFile = true;
    alwaysTangle = true;
    alwaysEnsure = true;
    package = pkgs.emacs;
    extraEmacsPackages = import ../../../pkgs/emacs/extras.nix;
  };
in
{
  home.packages = [ ] ++ pkgs.mkLinuxOnly [ pkgs.emacs-lsp-booster ];

  programs.emacs = {
    enable = true;
    package = my_emacs;
  };

  services.emacs.enable = true;
}
