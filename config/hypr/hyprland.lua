-- Keyboard first.  Cmd+Option = apps,  Cmd = windows and Mac-style editing,  Ctrl = panes in tmux/vim.
local mod = "SUPER"               -- Cmd
local launch = "SUPER + MOD5"     -- Cmd+Option (Option is MOD5 here because it types symbols)

------------------------------------------------------------------ basics
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
hl.config({
  input = {
    kb_layout = "nomac",
    kb_options = "lv3:alt_switch,caps:escape",
    sensitivity = 0.4, -- trackpad speed, -1 to 1
    touchpad = { natural_scroll = true },
  },
  misc = { disable_hyprland_logo = true, force_default_wallpaper = 0, allow_session_lock_restore = true },
})
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

hl.on("hyprland.start", function()
  hl.exec_cmd("hypridle") -- locks on lid close and after 5 minutes
  hl.exec_cmd("vicinae server")
  hl.exec_cmd("waybar")
  hl.exec_cmd("mako")
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
  hl.exec_cmd("1password --silent")
  hl.exec_cmd('[ -f "$HOME/Pictures/wallpaper.jpg" ] && swaybg -m fill -i "$HOME/Pictures/wallpaper.jpg"')
end)

local function run(keys, cmd) hl.bind(mod .. " + " .. keys, hl.dsp.exec_cmd(cmd)) end

------------------------------------------------------------------ apps
-- app(key, part of the window's name, command): jump to it, or start it
local function app(key, name, cmd)
  hl.bind(launch .. " + " .. key, function()
    for _, w in ipairs(hl.get_windows() or {}) do
      if (w.class or ""):lower():find(name, 1, true) then
        hl.dispatch(hl.dsp.focus({ window = w }))
        return
      end
    end
    hl.dispatch(hl.dsp.exec_cmd(cmd))
  end)
end

app("G", "ghostty", "ghostty")
app("F", "firefox", "firefox")
app("O", "obsidian", "obsidian")
app("S", "slacky", "slacky")
app("T", "tidal", "tidal-hifi")
app("X", "1password", "1password")
app("E", "nautilus", "nautilus")

------------------------------------------------------------------ launcher, clipboard, clicking
run("Space", "vicinae toggle")
run("SHIFT + V", "vicinae vicinae://extensions/vicinae/clipboard/history")
run("P", "wl-kbptr -o modes=floating,click -o mode_floating.source=detect")
run("SHIFT + P", "wl-kbptr -o modes=tile,bisect")
run("SHIFT + S", 'grim -g "$(slurp)" - | wl-copy')
run("Return", "ghostty")
run("R", "ghostty -e bat --paging=always --style=plain ~/aurora-linux/KEYS.md") -- all shortcuts, q closes

------------------------------------------------------------------ windows
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen())
hl.bind(mod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mod .. " + Tab", hl.dsp.focus({ last = true }))
run("CTRL + Q", "pidof hyprlock || hyprlock") -- lock, same as macOS
hl.bind(mod .. " + SHIFT + E", hl.dsp.exit())

for key, d in pairs({ H = { "left", -60, 0 }, J = { "down", 0, 60 }, K = { "up", 0, -60 }, L = { "right", 60, 0 } }) do
  hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = d[1] }))
  hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = d[1] }))
  hl.bind(mod .. " + CTRL + " .. key, hl.dsp.window.resize({ x = d[2], y = d[3], relative = true }), { repeating = true })
end

for i = 1, 9 do
  hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
  hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mod .. " + D", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + D", hl.dsp.window.move({ workspace = "special:magic" }))

------------------------------------------------------------------ Mac-style editing keys
local function class()
  local w = hl.get_active_window()
  return w and (w.class or ""):lower() or ""
end
local function is_terminal()
  local c = class()
  return c:find("ghostty", 1, true) ~= nil or c == "kitty"
end

local function send(mods, key)
  hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
  hl.timer(function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
  end, { timeout = 50, type = "oneshot" })
end

for _, k in ipairs({ "C", "V" }) do
  hl.bind(mod .. " + " .. k, function() send(is_terminal() and "CTRL SHIFT" or "CTRL", k) end)
end
for _, k in ipairs({ "X", "A", "Z", "S", "W", "F", "T" }) do
  hl.bind(mod .. " + " .. k, function()
    if is_terminal() then return end
    send("CTRL", k)
  end)
end
hl.bind(mod .. " + BackSpace", function() if is_terminal() then send("CTRL", "U") end end)

------------------------------------------------------------------ volume and brightness
local rep = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), rep)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), rep)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), rep)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), rep)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), rep)
