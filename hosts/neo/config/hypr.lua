-- MacBook Neo: built-in keyboard and trackpad
hl.config({
  input = {
    kb_layout = "nomac", -- Norwegian Apple keyboard
    kb_options = "lv3:alt_switch,caps:escape",
    sensitivity = 0.4, -- trackpad speed, -1 to 1
    touchpad = { natural_scroll = true },
  },
})
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

return {}
