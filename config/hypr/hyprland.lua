-- doolb's Hyprland config (Lua, Hyprland 0.55+)
-- Shared by every machine. Anything that only applies to one machine
-- (monitors, workspaces, GPU env vars) lives in hosts/<hostname>.lua.

------------------
---- HELPERS -----
------------------

local function file_exists(path)
    local f = io.open(path, "r")
    if f then f:close() return true end
    return false
end

---------------------------
---- ENVIRONMENT VARS -----
---------------------------

hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
-- fixes the "open with" problem using dolphin + hyprland
hl.env("XDG_MENU_PREFIX", "arch-")

------------------
---- MONITORS ----
------------------

-- Machine-specific monitors are in hosts/<hostname>.lua.
-- This rule catches everything else (laptop screens, random external monitors):
hl.monitor({ output = "",         mode = "preferred",     position = "auto",   scale = 1 })

----------------------------
---- PER-MACHINE CONFIG ----
----------------------------

-- Loads hosts/<hostname>.lua (e.g. hosts/sxps.lua on the XPS).
-- A machine with no file of its own gets hosts/tower.lua, the original desktop setup.
local function read_hostname()
    local f = io.open("/etc/hostname", "r")
    if not f then return "" end
    local h = f:read("*l") or ""
    f:close()
    return (h:gsub("%s+", ""))
end

local config_dir = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/hypr"
local host = read_hostname()

if host ~= "" and file_exists(config_dir .. "/hosts/" .. host .. ".lua") then
    require("hosts/" .. host)
else
    require("hosts/tower")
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
hl.bind(mod .. " + Escape",        hl.dsp.exec_cmd("loginctl lock-session"))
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
