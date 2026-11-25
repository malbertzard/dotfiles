# KDE desktop on the Daedalus machine, configured with plasma-manager.
{ plasma-manager, ... }:
{
  imports = [
    ../base.nix
    ../flavors/desktop-minimal
    ../flavors/development
    ../flavors/workstation
    ../flavors/pentesting
    plasma-manager.homeModules.plasma-manager
  ];

  # The old manual installs left real files behind; let Home Manager replace
  # them instead of aborting activation.
  xdg.configFile."opencode/opencode.jsonc".force = true;
  xdg.configFile."mimeapps.list".force = true;

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "image/jpeg" = [ "org.kde.gwenview.desktop" ];
      "image/png" = [ "org.kde.gwenview.desktop" ];
      "image/gif" = [ "org.kde.gwenview.desktop" ];
      "image/webp" = [ "org.kde.gwenview.desktop" ];
      "x-scheme-handler/http" = [ "firefox.desktop" ];
      "x-scheme-handler/https" = [ "firefox.desktop" ];
    };
  };

  programs.plasma = {
    enable = true;
    workspace.lookAndFeel = "org.kde.breezedark.desktop";

    kwin.virtualDesktops = {
      names = [ "main" "web" "chat" "scratch" ];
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
        wezterm &
        firefox &
        obsidian &
        spotify &
      '';
    };
  };
}
