-- stp: ThinkPad X280 (Intel graphics).
-- The built-in screen (eDP-1) uses the shared default rule in hyprland.lua.

-- External monitor on HDMI: to the right of the laptop, rotated to portrait
hl.monitor({ output = "HDMI-A-2", mode = "preferred", position = "auto-right", scale = 1, transform = 3 })
