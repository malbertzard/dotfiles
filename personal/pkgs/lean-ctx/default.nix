{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:

stdenv.mkDerivation rec {
  pname = "lean-ctx";
  version = "3.10.1";

  src = fetchurl {
    url = "https://github.com/yvgude/lean-ctx/releases/download/v${version}/lean-ctx-x86_64-unknown-linux-gnu.tar.gz";
    sha256 = "0n2w3dc7vnpk15jkx8nxf8q8vknypdhz4rzrk1mrgdsqikhvvrfs";
  };

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    install -Dm755 lean-ctx $out/bin/lean-ctx
    runHook postInstall
  '';

  meta = {
    description = "Local context layer that compresses agent file reads and shell output";
    homepage = "https://github.com/yvgude/lean-ctx";
    license = lib.licenses.mit;
    mainProgram = "lean-ctx";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
