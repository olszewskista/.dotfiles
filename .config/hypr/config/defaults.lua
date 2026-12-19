-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                     Defaults Configuration                  ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

local defaults = {
    filemanager = "nautilus",
    terminal    = "kitty",
    applauncher = "qs ipc call apps toggle",
    idlehandler = "hypridle",
    capturing   = "hyprscreenshot",
    browser     = "helium-browser",
    editor      = "code",
}

return {
    defaults = defaults,
}
