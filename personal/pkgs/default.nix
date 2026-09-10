# Local package recipes and package-set helpers.
#
# Layout (easy to lift into nixpkgs / emacs-overlay later):
#   pkgs/emacs/<name>/default.nix   — individual Emacs package recipe
#   pkgs/emacs/extras.nix           — closure extras for this config
#   pkgs/agent-circus/              — container sandbox runner for ACP agents
#   pkgs/emacs-skills/              — Agent Skills for emacsclient integration
#   pkgs/lean-ctx/                  — local context compression binary
#   overlays/emacs-packages.nix     — injects recipes into emacsPackagesFor
#   overlays/pkgs.nix               — injects non-Emacs packages into pkgs
{ }
