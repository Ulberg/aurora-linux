-- MacBook Neo: trackpad. Loaded by config/hypr/hyprland.lua, after its own settings.
hl.config({
  input = {
    sensitivity = 0.4, -- trackpad speed, -1 to 1
    touchpad = { natural_scroll = true },
  },
})
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
