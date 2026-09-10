# Extra Emacs packages forced into the withPackagesFromUsePackage closure.
# Keep recipe definitions in sibling directories; this file is only the set list.
epkgs: with epkgs; [
  treesit-grammars.with-all-grammars
  f
  s
  lv
  tablist
  pcre2el
  with-editor
  hl-todo
  hydra
  mathjax
  llama
  elisp-refs
  magit-section
  transient
  compat
  seq
  popup
  shrink-path
  emacsql
  ht
  elgrep
  yaml
  cond-let
  jinx

  # AI workflow (leaf :ensure nil — must be in the Nix closure)
  agent-shell
  agent-recall
  ob-agent-shell
  agent-shell-org-transcript
  eglot-booster
  no-littering
]
