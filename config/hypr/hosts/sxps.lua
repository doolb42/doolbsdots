-- sxps: Dell XPS 15 (Intel UHD + RTX 3050 Ti, 3456x2160 OLED).
-- Hyprland runs on the Intel GPU. The NVIDIA card is unused for now;
-- if you install its driver later, any NVIDIA env vars for this machine go here.

-- Built-in screen at 2x: sharp, with everything sized like a 1728x1080 screen
hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 2 })

-- Touchpad: click with 1/2/3 fingers anywhere = left/right/middle (instead of bottom-right corner)
hl.config({
    input = {
        accel_profile = "flat",
        sensitivity = 0,
        touchpad = {
            clickfinger_behavior = true,
            disable_while_typing = true,
        },
    },
})

-- Hyprland draws on the Intel chip only, so the NVIDIA chip can power fully down when idle.
-- /dev/dri/intel-igpu comes from /etc/udev/rules.d/61-intel-igpu.rules (the real path has
-- colons in it, which this variable can't take). If it's missing, Hyprland uses both chips.
local igpu = io.open("/dev/dri/intel-igpu", "r")
if igpu then igpu:close(); hl.env("AQ_DRM_DEVICES", "/dev/dri/intel-igpu") end
