final: prev:
let
  inherit (final) lib;
  displaylinkArchive = ../../../dotfiles-files/displaylink-630.zip;
  # nixpkgs' C wrapper passes its ${NIXOS_OZONE_WL:+...} expression as a literal
  # argument to Electron on Linux, which opens a blank window. Keep the app
  # files and replace only the launcher. macOS uses a .app bundle and is fine.
  opencode-desktop =
    if final.stdenv.hostPlatform.isLinux then
      prev.opencode-desktop.overrideAttrs (old: {
        postInstall =
          (old.postInstall or "")
          + ''
            rm -f $out/bin/opencode-desktop
            cat > $out/bin/opencode-desktop <<EOF
            #!${final.runtimeShell}
            export ELECTRON_FORCE_IS_PACKAGED=1
            exec ${lib.getExe final.electron_44} \
              --ozone-platform-hint=auto \
              --enable-features=WaylandWindowDecorations \
              --enable-wayland-ime=true \
              --wayland-text-input-version=3 \
              $out/opt/opencode-desktop/resources/app.asar "\$@"
            EOF
            chmod +x $out/bin/opencode-desktop
          '';
      })
    else
      prev.opencode-desktop;
in
{
  # The DisplayLink driver archive is EULA-gated; read it from the local vendor
  # path instead of requiring an interactive prefetch before every rebuild.
  # A file:// fetch is a fixed-output derivation, so flake evaluation does not
  # need the archive and CI can check the flake without it.

  # Keep the archive outside the repo. A relative path keeps this portable; a
  # missing archive leaves the upstream package untouched instead of failing eval.
  displaylink =
    if builtins.pathExists displaylinkArchive then
      prev.displaylink.overrideAttrs (_old: {
        src = builtins.fetchurl {
          url = "file://${toString displaylinkArchive}";
          sha256 = "cmmFbHUnBgxRMhXOG1o2/vB02Oicq4m8qxPfNCrM4Jg=";
        };
      })
    else
      builtins.trace
        "displaylink-630.zip not found at ${toString displaylinkArchive}; "
        + "using the upstream package, whose fetch needs license acceptance. "
        + "Place the zip there to use the local copy."
        prev.displaylink;

  agent-circus = final.callPackage ../pkgs/agent-circus { };
  emacs-skills = final.callPackage ../pkgs/emacs-skills { };
  lean-ctx = final.callPackage ../pkgs/lean-ctx { };
  inherit opencode-desktop;
}
