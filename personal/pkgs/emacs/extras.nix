# Extra Emacs packages forced into the withPackagesFromUsePackage closure.
# Keep recipe definitions in sibling directories; this file is only the set list.
epkgs: with epkgs; [
  # Only the grammars in init.org's treesit-auto-langs (keep in sync).
  (treesit-grammars.with-grammars (
    p: with p; [
      tree-sitter-bash
      tree-sitter-c
      tree-sitter-cpp
      tree-sitter-css
      tree-sitter-javascript
      tree-sitter-json
      tree-sitter-python
      tree-sitter-rust
      tree-sitter-toml
      tree-sitter-go
      tree-sitter-gomod
      tree-sitter-yaml
      tree-sitter-typescript
      tree-sitter-tsx
    ]
  ))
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
  agent-shell
  agent-recall
  knockknock
  agent-shell-knockknock
  markdown-modern
  eglot-booster
  no-littering
  base16-theme
]
