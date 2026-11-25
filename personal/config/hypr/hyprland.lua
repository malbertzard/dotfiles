-- Minimal Hyprland config. User config lives in personal/config/hypr/.
-- Reload with `hyprctl reload` (or SUPER + R).
hl.config({
  general = {
    border_size = 2,
    gaps_in = 5,
    gaps_out = 20,
  },
  decoration = {
    rounding = 12,
    shadow = { enabled = true, range = 4, render_power = 3 },
    blur = { enabled = true, xray = true, size = 3, passes = 2, vibrancy = 0.1696 },
  },
  input = {
    kb_layout = "de",
  },
})

-- Noctalia animates its own surfaces; disable Hyprland's layer animations and
-- blur its bar, panels, dock and OSD.
hl.layer_rule({
  name = "noctalia-no-anim",
  match = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$" },
  no_anim = true,
})
hl.layer_rule({
  name = "noctalia-blur",
  match = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$" },
  ignore_alpha = 0.5,
  blur = true,
  blur_popups = true,
})
hl.window_rule({
  match = { class = "dev.noctalia.Noctalia" },
  float = true,
  size = "monitor_w*0.5625 monitor_h*0.85",
})

-- Laptop panel at 1x, any external display at 2x (the usual HiDPI case here).
-- The empty-output rule is the fallback for monitors with no explicit rule.
-- If you plug in a non-HiDPI external, change its scale in the matching rule.
hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 2 })

-- nwg-displays writes these files when you apply a layout in its GUI. Load
-- them after our fallback rules so the saved layout wins. Keep the pcall so a
-- fresh install boots before the files exist.
for _, mod in ipairs({ "monitors", "workspaces" }) do
  local ok, err = pcall(require, mod)
  if not ok and not tostring(err):find("not found") then
    hl.notification.create({
      text = mod .. ".lua: " .. tostring(err),
      timeout = 8000,
    })
  end
end

-- Windows.
hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind("SUPER + Left", hl.dsp.focus({ direction = "l" }))
hl.bind("SUPER + Right", hl.dsp.focus({ direction = "r" }))
hl.bind("SUPER + SHIFT + Left", hl.dsp.window.move({ direction = "l" }))
hl.bind("SUPER + SHIFT + Right", hl.dsp.window.move({ direction = "r" }))

-- Workspaces.
for i = 1, 9 do
  hl.bind("SUPER + " .. i, function() hl.dispatch(hl.dsp.focus({ workspace = tostring(i) })) end)
  hl.bind("SUPER + SHIFT + " .. i, function() hl.dispatch(hl.dsp.window.move({ workspace = tostring(i) })) end)
end

-- Apps and Noctalia shell overlays.
local noctalia = "noctalia msg "
hl.bind("SUPER + Return", hl.dsp.exec_cmd("wezterm"))
hl.bind("SUPER + D", hl.dsp.exec_cmd(noctalia .. "panel-toggle launcher"))
hl.bind("SUPER + Space", hl.dsp.exec_cmd(noctalia .. "panel-toggle launcher"))
hl.bind("SUPER + S", hl.dsp.exec_cmd(noctalia .. "panel-toggle control-center"))
hl.bind("SUPER + comma", hl.dsp.exec_cmd(noctalia .. "settings-toggle"))
hl.bind("SUPER + SHIFT + V", hl.dsp.exec_cmd(noctalia .. "panel-toggle clipboard"))
hl.bind("SUPER + W", hl.dsp.exec_cmd(noctalia .. "panel-toggle wallpaper"))
hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd(noctalia .. "panel-toggle session"))
hl.bind("ALT + TAB", hl.dsp.exec_cmd(noctalia .. "window-switcher hold"))
hl.bind("ALT + SHIFT + TAB", hl.dsp.exec_cmd(noctalia .. "window-switcher hold reverse"))
hl.bind("SUPER + R", hl.dsp.reload_config())
hl.bind("SUPER + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind("Print", hl.dsp.exec_cmd("hyprshot -m region"))
hl.bind("SUPER + B", hl.dsp.exec_cmd("blueman-manager"))

-- Show one window (e.g. Firefox) on every workspace/monitor. Pinning only
-- applies to floating windows, so float it on the way in and tile it on exit.
local function sticky_toggle()
  local w = hl.get_active_window()
  if not w then return end
  if w.pinned then
    hl.dispatch(hl.dsp.window.pin({ window = w }))
    hl.dispatch(hl.dsp.window.float({ window = w, action = "disable" }))
  else
    if not w.floating then
      hl.dispatch(hl.dsp.window.float({ window = w, action = "enable" }))
    end
    hl.dispatch(hl.dsp.window.pin({ window = w }))
  end
end
hl.bind("SUPER + P", sticky_toggle)

-- Multimedia and brightness keys: route volume/brightness through the shell OSD.
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(noctalia .. "volume-up"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(noctalia .. "volume-down"))
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(noctalia .. "volume-mute"))
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(noctalia .. "brightness-up"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(noctalia .. "brightness-down"))

-- Mouse: move and resize windows.
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Session services. Start the shell in the foreground so it stays tied to the session.
hl.on("hyprland.start", function()
  hl.exec_cmd("noctalia")
  hl.exec_cmd("nm-applet --indicator")
  hl.exec_cmd("polkit-agent")
end)
