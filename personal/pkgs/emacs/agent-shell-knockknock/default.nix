{
  lib,
  melpaBuild,
  fetchFromGitHub,
  agent-shell,
  knockknock,
}:

melpaBuild {
  pname = "agent-shell-knockknock";
  version = "0.0.1-unstable-2026-03-16";

  src = fetchFromGitHub {
    owner = "xenodium";
    repo = "agent-shell-knockknock";
    rev = "56732434067fe1874dcda62c491f7800bdc0a2f3";
    hash = "sha256-R7bvk2v9togbPiGKOXDAKCMStrL1bbRJoTdBtj0PdlU=";
  };

  packageRequires = [
    agent-shell
    knockknock
  ];

  meta = {
    homepage = "https://github.com/xenodium/agent-shell-knockknock";
    description = "Knockknock notifications for agent-shell events";
    license = lib.licenses.gpl3Plus;
    maintainers = [ ];
  };
}
