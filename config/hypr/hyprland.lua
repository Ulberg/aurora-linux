-- Four layers, each with one job:
--   Cmd+Option  go somewhere: focus an app, window or workspace. Never changes anything.
--   Cmd+Ctrl    change the desktop: move, resize, fullscreen, lock.
--   Cmd         whatever the app does on macOS.
--   Ctrl        untouched: belongs to the terminal, tmux and vim.
local mod = "SUPER"               -- Cmd
local go = "SUPER + MOD5"         -- Cmd+Option (Option is MOD5 here because it types symbols)
local change = "SUPER + CTRL"     -- Cmd+Ctrl

------------------------------------------------------------------ basics
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
hl.config({
  misc = { disable_hyprland_logo = true, force_default_wallpaper = 0, allow_session_lock_restore = true },
  input = {
    kb_layout = "nomac", -- Norwegian Apple keyboard
    kb_options = "lv3:alt_switch,caps:escape",
    sensitivity = 0, -- mouse speed, -1 to 1
  },
})
-- What is different on this Mac (hosts/<name>/config/hypr.lua). It is loaded after
-- the settings above, so it only sets what it changes. A Mac can do without the file.
local host_file = os.getenv("HOME") .. "/.config/host/hypr.lua"
local host_exists = io.open(host_file)
local host = {}
if host_exists then
  host_exists:close()
  host = dofile(host_file) or {}
end

hl.on("hyprland.start", function()
  hl.exec_cmd("hypridle") -- locks after 5 minutes and before sleep
  hl.exec_cmd("vicinae server")
  hl.exec_cmd("waybar")
  hl.exec_cmd("mako")
  hl.exec_cmd("swayosd-server") -- volume and brightness pop-ups
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
  hl.exec_cmd("1password --silent")
  hl.exec_cmd('swaybg -m fill -i "$HOME/aurora-linux/config/wallpaper.jpg"') -- same picture as the login and lock screens
end)

local function run(keys, cmd) hl.bind(keys, hl.dsp.exec_cmd(cmd)) end

------------------------------------------------------------------ Cmd+Option: go somewhere
-- Focus a window, bringing it back first if Cmd+H or Cmd+M put it away
local HIDDEN = "special:hidden"
local function show(w)
  local ws = w.workspace
  if ws and ws.special and (ws.addressable_name or ""):find("hidden", 1, true) then
    local here = hl.get_active_workspace()
    if here then hl.dispatch(hl.dsp.window.move({ window = w, workspace = here.addressable_name })) end
  end
  hl.dispatch(hl.dsp.focus({ window = w }))
end

-- app(key, part of the window's name, command): go to its last used window, or start it
local function app(key, name, cmd)
  hl.bind(go .. " + " .. key, function()
    local best
    for _, w in ipairs(hl.get_windows() or {}) do
      if (w.class or ""):lower():find(name, 1, true) and (not best or w.focus_history_id < best.focus_history_id) then
        best = w
      end
    end
    if best then show(best) else hl.dispatch(hl.dsp.exec_cmd(cmd)) end
  end)
end

app("G", "ghostty", "ghostty")
app("F", "firefox", "firefox")
app("O", "obsidian", "obsidian")
app("S", "slacky", "slacky")
app("T", "tidal", "tidal-hifi")
app("X", "1password", "1password")
app("E", "nautilus", "nautilus")
for _, a in ipairs(host.apps or {}) do app(a[1], a[2], a[3]) end

local directions = { H = { "left", -60, 0 }, J = { "down", 0, 60 }, K = { "up", 0, -60 }, L = { "right", 60, 0 } }
for key, d in pairs(directions) do
  hl.bind(go .. " + " .. key, hl.dsp.focus({ direction = d[1] }))
end
for i = 1, 9 do
  hl.bind(go .. " + " .. i, hl.dsp.focus({ workspace = i }))
end
hl.bind(go .. " + D", hl.dsp.workspace.toggle_special("magic")) -- pop-up workspace

------------------------------------------------------------------ Cmd+Ctrl: change the desktop
for key, d in pairs(directions) do
  hl.bind(change .. " + " .. key, hl.dsp.window.move({ direction = d[1] }))
  hl.bind(change .. " + SHIFT + " .. key, hl.dsp.window.resize({ x = d[2], y = d[3], relative = true }), { repeating = true })
end
for i = 1, 9 do
  hl.bind(change .. " + " .. i, hl.dsp.window.move({ workspace = i }))
end
hl.bind(change .. " + D", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(change .. " + F", hl.dsp.window.fullscreen())                        -- as on macOS
hl.bind(change .. " + M", hl.dsp.window.fullscreen({ mode = "maximized" }))  -- fill, keep the bar
run(change .. " + Q", "pidof hyprlock || hyprlock")                          -- as on macOS
run(change .. " + Space", "vicinae vicinae://extensions/vicinae/core/search-emojis") -- as on macOS
run(change .. " + V", "vicinae vicinae://extensions/vicinae/clipboard/history")

------------------------------------------------------------------ Cmd: shortcuts macOS itself handles
run(mod .. " + Space", "vicinae toggle")
run(mod .. " + SHIFT + Space", "wl-kbptr -o modes=floating,click -o mode_floating.source=detect") -- as Shortcat
run(change .. " + SHIFT + Space", "wl-kbptr -o modes=tile,bisect") -- by grid, when that misses something
run(mod .. " + SHIFT + plus", "ghostty --class=aurora.panel -e $HOME/aurora-linux/bin/keys") -- Cmd+? is Help: search the shortcuts (bin/keys)

-- Screenshots: to a file, or with Ctrl to the clipboard
local shot = 'mkdir -p ~/Pictures/Screenshots && grim %s ~/Pictures/Screenshots/"$(date +%%Y-%%m-%%d_%%H.%%M.%%S)".png'
run(mod .. " + SHIFT + 3", shot:format(""))
run(mod .. " + SHIFT + 4", shot:format('-g "$(slurp)"'))
run(change .. " + SHIFT + 3", "grim - | wl-copy")
run(change .. " + SHIFT + 4", 'grim -g "$(slurp)" - | wl-copy')

local function same_app()
  local active, found = hl.get_active_window(), {}
  if not active then return found end
  for _, w in ipairs(hl.get_windows() or {}) do
    if w.class == active.class then found[#found + 1] = w end
  end
  table.sort(found, function(a, b) return a.address < b.address end)
  return found, active
end

hl.bind(mod .. " + Tab", function()
  local w = hl.get_last_window()
  if w then show(w) end
end)
hl.bind(mod .. " + less", function() -- next window of the same app
  local found, active = same_app()
  for i, w in ipairs(found) do
    if w.address == active.address then
      if #found > 1 then show(found[i % #found + 1]) end
      return
    end
  end
end)
hl.bind(mod .. " + Q", function() -- quit: close every window of the app
  for _, w in ipairs((same_app())) do hl.dispatch(hl.dsp.window.close({ window = w })) end
end)
hl.bind(mod .. " + H", function() -- hide the app
  for _, w in ipairs((same_app())) do
    hl.dispatch(hl.dsp.window.move({ window = w, workspace = HIDDEN, follow = false }))
  end
end)
hl.bind(mod .. " + M", hl.dsp.window.move({ workspace = HIDDEN, follow = false })) -- minimize

local logout_armed = false
hl.bind(mod .. " + SHIFT + Q", function() -- log out, asks first like macOS
  if logout_armed then return hl.dispatch(hl.dsp.exit()) end
  logout_armed = true
  hl.notification.create({ text = "Press Cmd+Shift+Q again to log out", duration = 3000 })
  hl.timer(function() logout_armed = false end, { timeout = 3000, type = "oneshot" })
end)

------------------------------------------------------------------ Cmd: shortcuts the app handles
-- Linux apps expect Ctrl where Mac apps expect Cmd, so Cmd+key is passed on as Ctrl+key.
local function class()
  local w = hl.get_active_window()
  return w and (w.class or ""):lower() or ""
end
local function in_app(name) return class():find(name, 1, true) ~= nil end
local function in_terminal() return in_app("ghostty") or class() == "kitty" end

-- Keys sent from here always go to a window, never to the launcher. Without this
-- check, Cmd+V in the launcher would paste into the app behind it.
local function launcher_open()
  for _, l in ipairs(hl.get_layers({ namespace = "vicinae" }) or {}) do
    if l.mapped then return true end
  end
  return false
end

local held
local function release()
  if not held then return end
  local h = held
  held = nil
  hl.dispatch(hl.dsp.send_key_state({ mods = h.mods, key = h.key, state = "up" }))
end
local function send(mods, key)
  release()
  local h = { mods = mods, key = key }
  hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
  held = h
  hl.timer(function() if held == h then release() end end, { timeout = 50, type = "oneshot" })
end

-- Where a Linux app uses a different key than its Mac version
local differs = {
  firefox = {
    [mod .. " + Y"] = { "CTRL", "H" },        -- history
    [mod .. " + J"] = { "CTRL SHIFT", "Y" },  -- downloads
  },
  nautilus = { -- as Finder
    [mod .. " + Up"] = { "ALT", "Up" },               -- parent folder
    [mod .. " + Down"] = { "ALT", "Down" },           -- open
    [mod .. " + I"] = { "ALT", "Return" },            -- info
    [mod .. " + BackSpace"] = { "", "Delete" },       -- move to the bin
    [mod .. " + SHIFT + G"] = { "CTRL", "L" },        -- go to folder
    [mod .. " + SHIFT + period"] = { "CTRL", "H" },   -- hidden files
  },
}

-- mac(keys, in apps, in the terminal): each is { mods, key }, a function, or nil for nothing
local function mac(keys, app_action, term_action, opts)
  hl.bind(keys, function()
    if launcher_open() then return end
    local action = app_action
    for name, keymap in pairs(differs) do
      if keymap[keys] and in_app(name) then action = keymap[keys] end
    end
    if in_terminal() then action = term_action end
    if type(action) == "function" then action() elseif action then send(action[1], action[2]) end
  end, opts)
end
local again = { repeating = true } -- repeats while held

-- Letters. The terminal gets those that Ghostty has on a Mac.
local term = { A = true, C = true, F = true, K = true, N = true, T = true, V = true, W = true }
for k in ("ABCDEFGIJKLNOPRSTUVWXYZ"):gmatch(".") do
  mac(mod .. " + " .. k, { "CTRL", k }, term[k] and { "CTRL SHIFT", k } or nil, k == "Z" and again or nil)
end
for k in ("ABCDEFGHIJKLMNOPRSTUVWXYZ"):gmatch(".") do
  mac(mod .. " + SHIFT + " .. k, { "CTRL SHIFT", k }, k == "V" and { "CTRL SHIFT", k } or nil, k == "Z" and again or nil)
end
mac(mod .. " + Return", { "CTRL", "Return" }, { "CTRL", "Return" })
mac(mod .. " + comma", { "CTRL", "comma" }, { "CTRL", "comma" })
mac(mod .. " + SHIFT + period", { "CTRL SHIFT", "period" }, nil)

-- Zoom
for _, k in ipairs({ "plus", "minus", "0" }) do
  mac(mod .. " + " .. k, { "CTRL", k }, { "CTRL", k })
end

-- Tabs. Cmd+Option+arrow is what Mac browsers use
for i = 1, 9 do
  local k = tostring(i)
  mac(mod .. " + " .. k, function() send(in_app("firefox") and "ALT" or "CTRL", k) end, { "ALT", k })
end
mac(go .. " + Left", { "CTRL", "Prior" }, { "CTRL", "Prior" })
mac(go .. " + Right", { "CTRL", "Next" }, { "CTRL", "Next" })

-- Moving in text: Cmd+arrow = line or page, Option+arrow = word, Shift selects
mac(mod .. " + Left", { "", "Home" }, { "", "Home" })
mac(mod .. " + Right", { "", "End" }, { "", "End" })
mac(mod .. " + Up", { "CTRL", "Home" }, { "CTRL SHIFT", "Up" })     -- terminal: previous command
mac(mod .. " + Down", { "CTRL", "End" }, { "CTRL SHIFT", "Down" })  -- terminal: next command
mac(mod .. " + SHIFT + Left", { "SHIFT", "Home" }, nil)
mac(mod .. " + SHIFT + Right", { "SHIFT", "End" }, nil)
mac(mod .. " + SHIFT + Up", { "CTRL SHIFT", "Home" }, nil)
mac(mod .. " + SHIFT + Down", { "CTRL SHIFT", "End" }, nil)
for _, k in ipairs({ "Left", "Right" }) do
  mac("MOD5 + " .. k, { "CTRL", k }, { "CTRL", k }, again)
  mac("MOD5 + SHIFT + " .. k, { "CTRL SHIFT", k }, nil, again)
end

-- Deleting: Option = word, Cmd = to the start of the line
mac("MOD5 + BackSpace", { "CTRL", "BackSpace" }, { "CTRL", "W" }, again)
mac(mod .. " + BackSpace", function()
  send("SHIFT", "Home")
  send("", "BackSpace")
end, { "CTRL", "U" })

------------------------------------------------------------------ volume and brightness
-- SwayOSD changes the value and shows a small pop-up (style: config/swayosd/style.css)
local rep = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("swayosd-client --output-volume raise --max-volume 100"), rep)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("swayosd-client --output-volume lower"), rep)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"), rep)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("swayosd-client --brightness raise"), rep)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness lower"), rep)

------------------------------------------------------------------ settings panels and the shortcut search
-- Small terminal programs in a floating, centred window
hl.window_rule({ name = "floating-panels", match = { class = "^aurora\\.panel$" }, float = true, size = "900 560", center = true })
local function panel(cmd) return "ghostty --class=aurora.panel -e " .. cmd end
run(change .. " + W", panel("nmtui"))       -- Wi-Fi
run(change .. " + B", panel("bluetuith"))   -- Bluetooth
run(change .. " + A", panel("pulsemixer"))  -- sound: volume per app, outputs, inputs
