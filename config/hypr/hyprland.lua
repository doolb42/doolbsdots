-- doolb's Hyprland config (Lua, Hyprland 0.55+)
-- Converted from the old hyprland.conf. Works on both the NVIDIA desktop
-- (DP-2 + HDMI-A-2) and the ThinkPad X280 (Intel, eDP-1).

------------------
---- HELPERS -----
------------------

local function file_exists(path)
    local f = io.open(path, "r")
    if f then f:close() return true end
    return false
end

local has_nvidia = file_exists("/proc/driver/nvidia/version")

---------------------------
---- ENVIRONMENT VARS -----
---------------------------

hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
-- fixes the "open with" problem using dolphin + hyprland
hl.env("XDG_MENU_PREFIX", "arch-")

if has_nvidia then
    hl.env("LIBVA_DRIVER_NAME", "nvidia")
    hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
    hl.env("GBM_BACKEND", "nvidia")
    hl.env("WLR_NO_HARDWARE_CURSORS", "1")
    -- these two were in the old config; they force X11/XCB for Qt apps.
    -- Kept for the desktop only. Try removing them if Qt apps look blurry.
    hl.env("XDG_SESSION_TYPE", "x11")
    hl.env("QT_QPA_PLATFORM", "xcb")
end

------------------
---- MONITORS ----
------------------

-- Desktop: RIGHT monitor (main)
hl.monitor({ output = "DP-2",     mode = "1920x1080@144", position = "1920x0", scale = 1 })
-- Desktop: LEFT monitor (secondary)
hl.monitor({ output = "HDMI-A-2", mode = "1920x1080@60",  position = "0x0",    scale = 1 })
-- Anything else (laptop screen, random external monitors)
hl.monitor({ output = "",         mode = "preferred",     position = "auto",   scale = 1 })

--------------------
---- WORKSPACES ----
--------------------

for i = 1, 4 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "DP-2" })
end
for i = 5, 6 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "HDMI-A-2" })
end

------------------
---- COLOURS -----
------------------

-- Everforest (matching Kitty)
local colors = {
    bg     = "rgb(2b3339)",
    fg     = "rgb(d3c6aa)",
    accent = "rgb(a7c080)",
    border = "rgb(475258)",
}

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in          = 5,
        gaps_out         = 10,
        border_size      = 3,
        resize_on_border = true,
        layout           = "dwindle",
        col = {
            active_border   = { colors = { colors.accent, colors.border }, angle = 45 },
            inactive_border = colors.border,
        },
    },

    decoration = {
        rounding         = 6,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        dim_inactive     = false,
    },

    xwayland = {
        force_zero_scaling = true,
    },

    animations = {
        enabled = true,
    },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        mouse_move_enables_dpms  = true,
        key_press_enables_dpms   = true,
    },

    input = {
        kb_layout    = "us",
        follow_mouse = 1,
    },

    binds = {
        drag_threshold = 10, -- fire a drag event only after dragging more than 10px
    },
})

hl.curve("easeOut", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.0} } })

hl.animation({ leaf = "windows",    enabled = true, speed = 7, bezier = "easeOut", style = "popin" })
hl.animation({ leaf = "border",     enabled = true, speed = 6, bezier = "easeOut" })
hl.animation({ leaf = "fade",       enabled = true, speed = 6, bezier = "easeOut" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "easeOut" })

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("waybar")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("swaync")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("kbuildsycoca6 --noincremental")
end)

---------------------
---- KEYBINDINGS ----
---------------------

local mod = "SUPER"

hl.bind(mod .. " + RETURN",        hl.dsp.exec_cmd("kitty"))
hl.bind(mod .. " + D",             hl.dsp.exec_cmd("wofi --show drun"))
hl.bind(mod .. " + Q",             hl.dsp.window.close())
hl.bind(mod .. " + SPACE",         hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + SHIFT + SPACE", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + SHIFT + E",     hl.dsp.exit())
hl.bind(mod .. " + F",             hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mod .. " + SHIFT + F",     hl.dsp.window.fullscreen({ mode = "fullscreen" }))

-- vim-style focus / move
local dirs = { H = "left", J = "down", K = "up", L = "right" }
for key, dir in pairs(dirs) do
    hl.bind(mod .. " + " .. key,             hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. key,     hl.dsp.window.move({ direction = dir }))
end

-- workspaces 1-9
for i = 1, 9 do
    hl.bind(mod .. " + " .. i,             hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i,     hl.dsp.window.move({ workspace = i }))
end

-- media / brightness
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("pamixer -i 5"))
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("pamixer -d 5"))
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("pamixer -t"))
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set +5%"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"))

-- mouse
hl.bind("ALT + mouse:272", hl.dsp.window.drag(),                       { mouse = true }) -- drag >10px: move
hl.bind("ALT + mouse:272", hl.dsp.window.float({ action = "toggle" }), { click = true }) -- click: float

-- screenshots (hyprshot)
hl.bind("Print",         hl.dsp.exec_cmd("hyprshot -m output -o ~/Pictures/screenshots --clipboard"))
hl.bind("ALT + Print",   hl.dsp.exec_cmd("hyprshot -m window -m active -o ~/Pictures/screenshots --clipboard"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("hyprshot -m region -o ~/Pictures/screenshots --clipboard"))
