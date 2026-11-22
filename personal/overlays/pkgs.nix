final: prev:
let
  lib = final.lib;
  # nixpkgs' C wrapper passes its ${NIXOS_OZONE_WL:+...} expression as a literal
  # argument to Electron, which opens a blank window. Keep the app files and
  # replace only the launcher with a correct one.
  opencode-desktop = prev.opencode-desktop.overrideAttrs (old: {
    postInstall =
      (old.postInstall or "")
      + ''
        rm -f $out/bin/opencode-desktop
        cp ${final.writeShellScriptBin "opencode-desktop" ''
          export ELECTRON_FORCE_IS_PACKAGED=1
          exec ${lib.getExe final.electron_44} \
            --ozone-platform-hint=auto \
            --enable-features=WaylandWindowDecorations \
            --enable-wayland-ime=true \
            --wayland-text-input-version=3 \
            ${prev.opencode-desktop}/opt/opencode-desktop/resources/app.asar "$@"
        ''}/bin/opencode-desktop $out/bin/opencode-desktop
        chmod +x $out/bin/opencode-desktop
      '';
  });
in
{
  agent-circus = final.callPackage ../pkgs/agent-circus { };
  emacs-skills = final.callPackage ../pkgs/emacs-skills { };
  lean-ctx = final.callPackage ../pkgs/lean-ctx { };
  inherit opencode-desktop;
}
