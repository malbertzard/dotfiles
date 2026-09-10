# Local package recipes and package-set helpers.
#
# Layout (easy to lift into nixpkgs / emacs-overlay later):
#   pkgs/emacs/<name>/default.nix   — individual Emacs package recipe
#   pkgs/emacs/extras.nix           — closure extras for this config
#   overlays/emacs-packages.nix     — injects recipes into emacsPackagesFor
{ }
