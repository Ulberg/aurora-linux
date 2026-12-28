-- Mac mini: a large picture and films on the TV. Loaded by config/hypr/hyprland.lua, after its own settings.

-- How much larger everything is on the TV. In 4K, 3 leaves room for 1280x720 and 4 for 960x540.
-- The lock screen has its own number, in hyprlock.conf here: change both.
hl.monitor({ output = "", scale = 3 })

-- No lock or dark screen while a film fills the screen
hl.window_rule({ name = "films", match = { class = "(?i).*(stremio|mpv).*" }, idle_inhibit = "fullscreen" })

return {
  -- Cmd+Option+key: { key, part of the window's name, command }
  apps = { { "M", "stremio", "stremio" } },
}
