-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                     Defaults Configuration                  ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

local defaults = {
    filemanager = "nautilus",
    terminal    = "kitty",
    applauncher = "qs ipc call apps toggle",
    idlehandler = "hypridle",
    capturing   = 'grim -g "$(slurp)" - | swappy -f -',
    browser     = "helium-browser",
    editor      = "code",
}

return {
    defaults = defaults,
}
