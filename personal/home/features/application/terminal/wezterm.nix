# WezTerm is configured in Nix; keys stay as Lua because they use wezterm actions.
_: {
  programs.wezterm = {
    enable = true;

    settings = {
      line_height = 1.0;
      tab_bar_at_bottom = false;
      hide_tab_bar_if_only_one_tab = false;
      scrollback_lines = 10000;
      enable_scroll_bar = false;
      use_ime = true;
      enable_kitty_keyboard = true;
      window_padding = {
        left = 0;
        right = 0;
        top = 0;
        bottom = 0;
      };
    };

    extraConfig = ''
        config.leader = { key = 'b', mods = 'CTRL', timeout_milliseconds = 1000 }
        config.keys = {
          { key = "a",  mods = "LEADER|CTRL",  action = wezterm.action { SendString = "\x01" } },
          { key = "-",  mods = "LEADER",       action = wezterm.action { SplitVertical = { domain = "CurrentPaneDomain" } } },
          { key = "\\", mods = "LEADER",       action = wezterm.action { SplitHorizontal = { domain = "CurrentPaneDomain" } } },
          { key = "s",  mods = "LEADER",       action = wezterm.action { SplitVertical = { domain = "CurrentPaneDomain" } } },
          { key = "v",  mods = "LEADER",       action = wezterm.action { SplitHorizontal = { domain = "CurrentPaneDomain" } } },
          { key = "z",  mods = "LEADER",       action = "TogglePaneZoomState" },
          { key = "c",  mods = "LEADER",       action = wezterm.action { SpawnTab = "CurrentPaneDomain" } },
          { key = "h",  mods = "LEADER",       action = wezterm.action { ActivatePaneDirection = "Left" } },
          { key = "j",  mods = "LEADER",       action = wezterm.action { ActivatePaneDirection = "Down" } },
          { key = "k",  mods = "LEADER",       action = wezterm.action { ActivatePaneDirection = "Up" } },
          { key = "l",  mods = "LEADER",       action = wezterm.action { ActivatePaneDirection = "Right" } },
          { key = "H",  mods = "LEADER|SHIFT", action = wezterm.action { AdjustPaneSize = { "Left", 5 } } },
          { key = "J",  mods = "LEADER|SHIFT", action = wezterm.action { AdjustPaneSize = { "Down", 5 } } },
          { key = "K",  mods = "LEADER|SHIFT", action = wezterm.action { AdjustPaneSize = { "Up", 5 } } },
          { key = "L",  mods = "LEADER|SHIFT", action = wezterm.action { AdjustPaneSize = { "Right", 5 } } },
          { key = "1",  mods = "LEADER",       action = wezterm.action { ActivateTab = 0 } },
          { key = "2",  mods = "LEADER",       action = wezterm.action { ActivateTab = 1 } },
          { key = "3",  mods = "LEADER",       action = wezterm.action { ActivateTab = 2 } },
          { key = "4",  mods = "LEADER",       action = wezterm.action { ActivateTab = 3 } },
          { key = "5",  mods = "LEADER",       action = wezterm.action { ActivateTab = 4 } },
          { key = "6",  mods = "LEADER",       action = wezterm.action { ActivateTab = 5 } },
          { key = "7",  mods = "LEADER",       action = wezterm.action { ActivateTab = 6 } },
          { key = "8",  mods = "LEADER",       action = wezterm.action { ActivateTab = 7 } },
          { key = "9",  mods = "LEADER",       action = wezterm.action { ActivateTab = 8 } },
          { key = "&",  mods = "LEADER|SHIFT", action = wezterm.action { CloseCurrentTab = { confirm = true } } },
          { key = "d",  mods = "LEADER",       action = wezterm.action { CloseCurrentPane = { confirm = true } } },
          { key = "x",  mods = "LEADER",       action = wezterm.action { CloseCurrentPane = { confirm = true } } },
          { key = "t",  mods = "CTRL|ALT",     action = wezterm.action.SpawnWindow },
          { key = "t",  mods = "SUPER|ALT",    action = wezterm.action.SpawnWindow },
        }
      config.colors = config.colors or {}
      config.colors.background = "#000000"
      config.colors.foreground = "#c1c1c1"
      config.colors.cursor_bg = "#c1c1c1"
      config.colors.cursor_fg = "#000000"
      config.colors.selection_bg = "#c1c1c1"
      config.colors.selection_fg = "#000000"
      config.colors.ansi = { "#000000", "#5f8787", "#fbcb97", "#e78a53", "#888888", "#999999", "#aaaaaa", "#c1c1c1" }
      config.colors.brights = { "#333333", "#5f8787", "#fbcb97", "#e78a53", "#888888", "#999999", "#aaaaaa", "#c1c1c1" }
    '';
  };
}
