{
  lib,
  melpaBuild,
  fetchFromGitHub,
  agent-shell,
}:

melpaBuild {
  pname = "agent-shell-org-transcript";
  version = "0.2.0-unstable-2026-08-19";

  src = fetchFromGitHub {
    owner = "lllShamanlll";
    repo = "agent-shell-org-transcript";
    rev = "a9347383d843efc106007b9e69f289d8978ff968";
    hash = "sha256-mS/3zsVx/oeeQihJ8G4pwlTzPWFBt+YAz/pDmVFE8DU=";
  };

  packageRequires = [ agent-shell ];

  meta = {
    homepage = "https://github.com/lllShamanlll/agent-shell-org-transcript";
    description = "Org-mode transcripts for agent-shell sessions";
    license = lib.licenses.gpl3Plus;
    maintainers = [ ];
  };
}
