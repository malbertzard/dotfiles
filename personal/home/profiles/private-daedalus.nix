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
    ../flavors/pentesting
    plasma-manager.homeModules.plasma-manager
  ];

  # The old manual installs left real files behind; let Home Manager replace
  # them instead of aborting activation. Keep a backup of overwritten files.
  home.backupFileExtension = "hm-backup";
  xdg.configFile."opencode/opencode.jsonc".force = true;
  xdg.configFile."mimeapps.list".force = true;

  stylix = {
    enable = true;
    polarity = "dark";
    targets.qt.enable = false;
    targets.emacs.enable = false;
    base16Scheme = builtins.toFile "gruvbox-dark-medium.yaml" ''
      scheme: "Gruvbox dark, medium"
      author: "Dawid Kurek (dawikur@gmail.com), morhetz (https://github.com/morhetz/gruvbox)"
      base00: "282828"
      base01: "3c3836"
      base02: "504945"
      base03: "665c54"
      base04: "bdae93"
      base05: "d5c4a1"
      base06: "ebdbb2"
      base07: "fbf1c7"
      base08: "fb4934"
      base09: "fe8019"
      base0A: "fabd2f"
      base0B: "b8bb26"
      base0C: "8ec07c"
      base0D: "83a598"
      base0E: "d3869b"
      base0F: "d65d0e"
    '';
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
      "x-scheme-handler/http" = [ "firefox.desktop" ];
      "x-scheme-handler/https" = [ "firefox.desktop" ];
    };
  };

  programs.zathura.enable = true;

  programs.plasma = {
    enable = true;
    workspace.lookAndFeel = "stylix";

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
        pgrep -x wezterm >/dev/null || wezterm &
        pgrep -x firefox >/dev/null || firefox &
        pgrep -x obsidian >/dev/null || obsidian &
        pgrep -x spotify >/dev/null || spotify &
      '';
    };
  };
}
