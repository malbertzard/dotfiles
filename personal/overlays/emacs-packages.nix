# Local Emacs package recipes (candidates to upstream to nixpkgs / emacs-overlay).
#
# Usage from an emacsPackages scope:
#   epkgs.agent-shell-org-transcript
final: prev: {
  emacsPackagesFor =
    emacs:
    (prev.emacsPackagesFor emacs).overrideScope (
      efinal: _eprev: {
        agent-shell-org-transcript = efinal.callPackage ../pkgs/emacs/agent-shell-org-transcript { };
      }
    );
}
