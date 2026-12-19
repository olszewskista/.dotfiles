-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                    Variables Configuration                  ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

local colors = require("config.colors")
local font = "JetBrainsMono Nerd Font Propo"

-- Variables wiki https://wiki.hyprland.org/Configuring/Basics/Variables/

-- https://wiki.hyprland.org/Configuring/Basics/Variables/#general
hl.config({
    general = {
        gaps_in = 0,
        gaps_out = 0,
        border_size = 1,
        ["col.active_border"] = colors.blue,
        ["col.inactive_border"] = colors.surface1,
        layout = "dwindle", -- master|dwindle

        -- https://wiki.hyprland.org/Configuring/Basics/Variables/#snap
        snap = {
            enabled = true,
        },
    },

    -- https://wiki.hyprland.org/Configuring/Basics/Variables/#gestures
    gestures = {
        workspace_swipe_distance = 250,
        workspace_swipe_min_speed_to_force = 15,
        workspace_swipe_create_new = true,
    },

    -- https://wiki.hyprland.org/Configuring/Basics/Variables/#group
    group = {
        ["col.border_active"] = colors.blue,
        ["col.border_inactive"] = colors.surface1,
        ["col.border_locked_active"] = colors.orange,
        ["col.border_locked_inactive"] = colors.surface1,
        drag_into_group = 2,

        -- https://wiki.hyprland.org/Configuring/Basics/Variables/#groupbar
        groupbar = {
            font_family = font,
            font_size = 12,
            font_weight_active = "bold",
            height = 20,
            gaps_in = 2,
            gaps_out = 1,
            text_padding = 8,
            indicator_height = 0,
            gradients = true,
            gradient_rounding = 6,
            gradient_round_only_edges = false,
            text_color = colors.crust,
            text_color_inactive = colors.subtext1,
            text_color_locked_active = colors.crust,
            text_color_locked_inactive = colors.orange,
            ["col.active"] = colors.blue,
            ["col.inactive"] = colors.surface0,
            ["col.locked_active"] = colors.orange,
            ["col.locked_inactive"] = colors.base,
        },
    },

    -- https://wiki.hyprland.org/Configuring/Basics/Variables/#misc
    misc = {
        font_family = font,
        splash_font_family = font,
        disable_hyprland_logo = true,
        ["col.splash"] = colors.text,
        background_color = colors.crust,
        enable_swallow = true,
        swallow_regex = "^(cachy-browser|firefox|nautilus|nemo|thunar|btrfs-assistant.)$",
        focus_on_activate = true,
        vrr = 2,
        key_press_enables_dpms = true,
        animate_manual_resizes = false,
    },

    -- https://wiki.hyprland.org/Configuring/Basics/Variables/#render
    render = {
        direct_scanout = true,
        cm_auto_hdr = 0,
    },

    -- See https://wiki.hyprland.org/Configuring/Layouts/Dwindle-Layout/ for more
    dwindle = {
        preserve_split = true,
    },

    -- See https://wiki.hyprland.org/Configuring/Layouts/Master-Layout/ for more
    master = {
        new_status = "master",
    },
})
