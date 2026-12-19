-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                     Defaults Configuration                  ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

local defaults = {
    filemanager = "nautilus",
    terminal    = "kitty",
    applauncher = "qs ipc call apps toggle",
    idlehandler = "hypridle",
    capturing   = "hyprscreenshot",
    browser     = os.getenv("HOME") .. "/stuff/helium-build/helium-0.22.7.1-x86_64_linux/helium-wrapper --user-data-dir=" .. os.getenv("HOME") .. "/.config/net.imput.helium",
    editor      = "code",
}

return {
    defaults = defaults,
}
