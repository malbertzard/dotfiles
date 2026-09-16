{
  lib,
  melpaBuild,
  fetchFromGitHub,
}:

melpaBuild {
  pname = "markdown-modern";
  version = "1.0.1-unstable-2026-09-03";

  src = fetchFromGitHub {
    owner = "rjprins";
    repo = "markdown-modern";
    rev = "ac1b671d2671897533e09a9dbc61a7b108f679ea";
    hash = "sha256-X4ysnV3whHa5zzMZ/EVHNPel9D1h/ayB9qbuycWqDyE=";
  };

  # Upstream keeps .el sources under lisp/; default melpaBuild only
  # picks top-level *.el.
  files = ''("lisp/*.el")'';

  meta = {
    homepage = "https://github.com/rjprins/markdown-modern";
    description = "Modern visual Markdown editing for Emacs 30+";
    license = lib.licenses.gpl3Plus;
    maintainers = [ ];
  };
}
