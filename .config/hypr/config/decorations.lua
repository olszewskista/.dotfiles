-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                    Decorations Configuration                ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

-- https://wiki.hyprland.org/Configuring/Basics/Variables/#decoration

hl.config({
    decoration = {
        active_opacity = 1,
        rounding = 0,

        -- https://wiki.hyprland.org/Configuring/Basics/Variables/#blur
        blur = {
            size = 6,
            passes = 3,
            xray = true,
        },

        -- https://wiki.hyprland.org/Configuring/Basics/Variables/#shadow
        shadow = {
            enabled = true,
            range = 16,
            render_power = 3,
            offset = { 0, 3 },
            color = "rgba(00000055)",
            color_inactive = "rgba(00000033)",
        },
    },
})
