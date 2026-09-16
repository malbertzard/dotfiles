{
  lib,
  melpaBuild,
  fetchFromGitHub,
  posframe,
  nerd-icons,
}:

# xenodium fork includes open PR #4 (multi-format :icon-file) needed by
# agent-shell-knockknock. Switch back to konrad1977 once that lands upstream.
melpaBuild {
  pname = "knockknock";
  version = "0.3.0-unstable-2026-03-16";

  src = fetchFromGitHub {
    owner = "xenodium";
    repo = "knockknock";
    rev = "7a6ab46503554317b639a7333ec8046d7d181520";
    hash = "sha256-hkvEuad3Gh++PMeaMJHd2j//ho+FA59QGxCex3NVi98=";
  };

  packageRequires = [
    posframe
    nerd-icons
  ];

  meta = {
    homepage = "https://github.com/konrad1977/knockknock";
    description = "Unobtrusive Emacs notifications with icons and SVG support";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
