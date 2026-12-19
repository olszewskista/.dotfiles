-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                    Windowrules Configuration                ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

local colors = require("config.colors")

-- Windows Rules https://wiki.hyprland.org/Configuring/Basics/Window-Rules/

-- Utilities and dialogs
hl.window_rule({ match = { modal = true }, tag = "+skip-cycle" })
hl.window_rule({ match = { initial_title = "^(termfilechooser|Open File|Save File)$" }, tag = "+skip-cycle" })
hl.window_rule({ match = { class = "^(org[.]pulseaudio[.]pavucontrol|blueman-manager|zenity)$" }, float = true })
hl.window_rule({ match = { class = "^$", title = "^(Save|Open) File$" }, float = true })
hl.window_rule({
	match = { class = "^xdg-desktop-portal-(gtk|hyprland).*$" },
	float = true,
})
hl.window_rule({
	match = { class = "^(org[.])?org[.]kde[.]polkit-kde-authentication-agent-1.*$" },
	float = true,
})
hl.window_rule({
	match = { class = "kitty", title = "termfilechooser" },
	float = true,
	tag = "+skip-cycle",
	size = "(monitor_w*0.6) (monitor_h*0.6)",
})
-- Blender's file browser maps as "File Browser", then retitles to "Blender File View",
-- and otherwise opens at its 320x240 minimum.
hl.window_rule({
	match = { class = "^blender$", initial_title = "^File Browser$" },
	float = true,
	center = true,
	size = "(monitor_w*0.8) (monitor_h*0.8)",
	min_size = "(monitor_w*0.8) (monitor_h*0.8)",
})
hl.window_rule({
	match = { title = "^(Picture-in-Picture|Picture in picture)$" },
	float = true,
	tag = "+skip-cycle",
	size = "960 540",
})

-- Floating windows
hl.window_rule({ match = { float = true, workspace = "w[fv1-10]" }, border_size = 2, rounding = 8 })
local spotify = "^[Ss]potify$"
hl.window_rule({
	match = { float = true, workspace = "w[fv1-10]", class = "negative:" .. spotify },
	border_color = colors.cachylblue,
})
hl.window_rule({
	match = { class = spotify },
	float = true,
	center = true,
	size = "(monitor_w*0.8) (monitor_h*0.8)",
	min_size = "(monitor_w*0.8) (monitor_h*0.8)",
	border_color = colors.cachydgreen,
})

-- Hide borders for a single tiled window or fullscreen workspace.
hl.window_rule({ match = { float = false, workspace = "w[tv1]" }, border_size = 0 })
hl.window_rule({ match = { float = false, workspace = "f[1]" }, border_size = 0 })
--
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                     Layer Rules                              ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

-- Keep the closing overlay out of Hyprlock's desktop screenshot.
hl.layer_rule({ match = { namespace = "logout_dialog" }, no_anim = true, blur = true, ignore_alpha = 0.01 })
hl.layer_rule({ match = { namespace = "quickshell:logout-backdrop" }, no_anim = true, blur = true })
hl.layer_rule({ match = { namespace = "quickshell:bar" }, animation = "slide down", blur = true, blur_popups = true, ignore_alpha = 0.2 })
hl.layer_rule({ match = { namespace = "quickshell:picker" }, blur = true, ignore_alpha = 0.2 })
hl.layer_rule({ match = { namespace = "quickshell:osd" }, no_anim = true, blur = true, ignore_alpha = 0.2 })
