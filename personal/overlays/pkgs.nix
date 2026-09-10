(final: prev: {
  # Inject helper functions into pkgs for convenience
  # (usable as pkgs.mkLinuxOnly in other nix files).
  mkLinuxOnly =
    (import ../lib/package.nix {
      lib = final.lib;
      pkgs = final.pkgs;
    }).mkLinuxOnly;

  agent-circus = final.callPackage ../pkgs/agent-circus { };
  emacs-skills = final.callPackage ../pkgs/emacs-skills { };
  lean-ctx = final.callPackage ../pkgs/lean-ctx { };
})
