# KDE desktop on the Daedalus machine, configured with plasma-manager.
{ pkgs, plasma-manager, ... }:
{
  imports = [
    ../base.nix
    ../flavors/minimal
    ../features/fonts
    ../features/cli/editors.nix
    ../features/application/terminal/wezterm.nix
    ../flavors/development
    ../flavors/workstation
    ../features/pentesting
    plasma-manager.homeModules.plasma-manager
  ];

  # The old manual installs left real files behind; let Home Manager replace
  # them instead of aborting activation. Keep a backup of overwritten files.
  home.backupFileExtension = "hm-backup";

  xdg.configFile = {
    "opencode/opencode.jsonc".force = true;
    "mimeapps.list".force = true;

    # Disable KWallet; secret storage is handled elsewhere.
    "kwalletrc".text = ''
      [Wallet]
      Enabled=false
      First Use=false
    '';
  };

  stylix = {
    enable = true;
    polarity = "dark";
    targets.qt.enable = false;
    targets.emacs.enable = false;
    targets.firefox.enable = false;
    targets.obsidian.enable = false;
    base16Scheme = ../../themes/black-metal-bathory.yaml;
    fonts.monospace = {
      package = pkgs.nerd-fonts.fira-code;
      name = "FiraCode Nerd Font";
    };
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "image/jpeg" = [ "org.kde.gwenview.desktop" ];
      "image/png" = [ "org.kde.gwenview.desktop" ];
      "image/gif" = [ "org.kde.gwenview.desktop" ];
      "image/webp" = [ "org.kde.gwenview.desktop" ];
      "inode/directory" = [ "org.kde.dolphin.desktop" ];
      "application/pdf" = [ "org.pwmt.zathura.desktop" ];
      "x-scheme-handler/http" = [ "firefox.desktop" ];
      "x-scheme-handler/https" = [ "firefox.desktop" ];
    };
  };

  programs.zathura.enable = true;

  programs.plasma = {
    enable = true;
    workspace.lookAndFeel = "stylix";

    kwin.virtualDesktops = {
      names = [
        "code"
        "web"
        "notes"
        "tools"
        "chat"
      ];
      rows = 1;
    };

    configFile."kdeglobals"."General" = {
      TerminalApplication = "wezterm";
      TerminalService = "org.wezfurlong.wezterm.desktop";
    };

    # runAlways so these start at every login, not just once after a config change.
    startup.startupScript.apps = {
      runAlways = true;
      text = ''
        exec 9>"''${XDG_RUNTIME_DIR:-/tmp}/daedalus-autostart.lock"
        ${pkgs.util-linux}/bin/flock -n 9 || exit 0

        if ! ${pkgs.procps}/bin/pgrep -f '[w]ezterm-gui' >/dev/null; then wezterm & fi
        if ! ${pkgs.procps}/bin/pgrep -f '[f]irefox' >/dev/null; then firefox & fi
        if ! ${pkgs.procps}/bin/pgrep -f '[o]bsidian/app.asar' >/dev/null; then obsidian & fi
        if ! ${pkgs.procps}/bin/pgrep -f '[s]potify' >/dev/null; then spotify & fi
      '';
    };
  };
}
