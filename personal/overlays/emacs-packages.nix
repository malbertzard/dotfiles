# Local Emacs package recipes (candidates to upstream to nixpkgs / emacs-overlay).
#
# Usage from an emacsPackages scope:
#   epkgs.knockknock
_final: prev: {
  emacsPackagesFor =
    emacs:
    (prev.emacsPackagesFor emacs).overrideScope (
      efinal: _eprev: {
        knockknock = efinal.callPackage ../pkgs/emacs/knockknock { };
        agent-shell-knockknock = efinal.callPackage ../pkgs/emacs/agent-shell-knockknock { };
        markdown-modern = efinal.callPackage ../pkgs/emacs/markdown-modern { };
      }
    );
}
