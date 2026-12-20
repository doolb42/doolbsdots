-- Main PC tower: NVIDIA GPU, two monitors.
-- Also the fallback for any machine without its own hosts/<hostname>.lua.
-- Once you know the tower's hostname, rename this file to match it
-- (and keep a copy as tower.lua if you still want the fallback).

local function file_exists(path)
    local f = io.open(path, "r")
    if f then f:close() return true end
    return false
end

if file_exists("/proc/driver/nvidia/version") then
    hl.env("LIBVA_DRIVER_NAME", "nvidia")
    hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
    hl.env("GBM_BACKEND", "nvidia")
    hl.env("WLR_NO_HARDWARE_CURSORS", "1")
    -- these two were in the old config; they force X11/XCB for Qt apps.
    -- Try removing them if Qt apps look blurry.
    hl.env("XDG_SESSION_TYPE", "x11")
    hl.env("QT_QPA_PLATFORM", "xcb")
end

-- RIGHT monitor (main)
hl.monitor({ output = "DP-2",     mode = "1920x1080@144", position = "1920x0", scale = 1 })
-- LEFT monitor (secondary)
hl.monitor({ output = "HDMI-A-2", mode = "1920x1080@60",  position = "0x0",    scale = 1 })

-- Workspaces 1-4 on the main monitor, 5-6 on the secondary
for i = 1, 4 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "DP-2" })
end
for i = 5, 6 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "HDMI-A-2" })
end
