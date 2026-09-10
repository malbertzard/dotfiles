{ pkgs, lib, config, ... }:
let
  # Not on MELPA yet — ship from GitHub for the Nix Emacs closure.
  agent-shell-org-transcript = epkgs: epkgs.trivialBuild {
    pname = "agent-shell-org-transcript";
    version = "0.2.0-unstable-2026-08-19";
    src = pkgs.fetchFromGitHub {
      owner = "lllShamanlll";
      repo = "agent-shell-org-transcript";
      rev = "a9347383d843efc106007b9e69f289d8978ff968";
      hash = "sha256-mS/3zsVx/oeeQihJ8G4pwlTzPWFBt+YAz/pDmVFE8DU=";
    };
    packageRequires = [ epkgs.agent-shell ];
  };

  my_emacs = pkgs.emacsWithPackagesFromUsePackage {
      config = ../../../config/emacs/.config/emacs/init.org;
      defaultInitFile = true;
      alwaysTangle = true;
      alwaysEnsure = true;
      package = pkgs.emacs;
      extraEmacsPackages = epkgs: [
        epkgs.treesit-grammars.with-all-grammars
        epkgs.f
        epkgs.s
        epkgs.lv
        epkgs.tablist
        epkgs.pcre2el
        epkgs.with-editor
        epkgs.hl-todo
        epkgs.hydra
        epkgs.mathjax
        epkgs.llama
        epkgs.elisp-refs
        epkgs.magit-section
        epkgs.transient
        epkgs.compat
        epkgs.seq
        epkgs.popup
        epkgs.shrink-path
        epkgs.emacsql
        epkgs.ht
        epkgs.elgrep
        epkgs.yaml
        epkgs.cond-let
        epkgs.jinx
        # AI workflow (explicit so leaf :ensure nil packages still land in the closure)
        epkgs.agent-shell
        epkgs.agent-recall
        epkgs.ob-agent-shell
        (agent-shell-org-transcript epkgs)
        epkgs.eglot-booster
        epkgs.no-littering
      ];
  };
in
{
  home.packages =
    with pkgs;
    []
    ++ mkLinuxOnly [
	  emacs-lsp-booster
    ];

    programs.emacs = {
        enable = true;
        package = my_emacs;
    };
	services.emacs.enable = true;
}
