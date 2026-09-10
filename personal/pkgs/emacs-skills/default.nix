{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "emacs-skills";
  version = "unstable-2026-03-20";

  src = fetchFromGitHub {
    owner = "xenodium";
    repo = "emacs-skills";
    rev = "a158238bd630ebe68f57fb9caf99e984e757ca4f";
    hash = "sha256-ZWikhVPlgTw5TqgXU8pCZSRPvnSAxHCqnqgiZvAuV+8=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/emacs-skills
    cp -R skills $out/share/emacs-skills/
    runHook postInstall
  '';

  meta = {
    description = "Claude Agent Skills for tighter Emacs integration via emacsclient";
    homepage = "https://github.com/xenodium/emacs-skills";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.all;
  };
}
