-- sxps: Dell XPS 15 (Intel UHD + RTX 3050 Ti, 3456x2160 OLED).
-- Hyprland runs on the Intel GPU. The NVIDIA card is unused for now;
-- if you install its driver later, any NVIDIA env vars for this machine go here.

-- Built-in screen at 2x: sharp, with everything sized like a 1728x1080 screen
hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 2 })
