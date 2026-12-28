-- Mac mini: films on the TV. Loaded by config/hypr/hyprland.lua, after its own settings.

-- No lock or dark screen while a film fills the screen
hl.window_rule({ name = "films", match = { class = "(?i).*(stremio|mpv).*" }, idle_inhibit = "fullscreen" })

return {
  -- Cmd+Option+key: { key, part of the window's name, command }
  apps = { { "M", "stremio", "stremio" } },
}
