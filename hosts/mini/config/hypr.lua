-- Mac mini: Norwegian Apple keyboard and MX Master 3S over Bluetooth, TV over HDMI
hl.config({
  input = {
    kb_layout = "nomac", -- Norwegian Apple keyboard
    kb_options = "lv3:alt_switch,caps:escape",
    sensitivity = 0, -- mouse speed, -1 to 1
  },
})

-- No lock or dark screen while a film fills the screen
hl.window_rule({ name = "films", match = { class = "(?i).*(stremio|mpv).*" }, idle_inhibit = "fullscreen" })

return {
  -- Cmd+Option+key: { key, part of the window's name, command }
  apps = { { "M", "stremio", "stremio" } },
}
