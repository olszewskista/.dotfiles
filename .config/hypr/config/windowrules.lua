-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                    Windowrules Configuration                ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

local colors = require("config.colors")

-- Windows Rules https://wiki.hyprland.org/Configuring/Basics/Window-Rules/

-- Float Necessary Windows
hl.window_rule({ match = { class = "^(org.pulseaudio.pavucontrol)" }, float = true })
hl.window_rule({ match = { class = "^()$", title = "^(Picture in picture)$" }, float = true })
hl.window_rule({ match = { class = "^()$", title = "^(Save File)$" }, float = true })
hl.window_rule({ match = { class = "^()$", title = "^(Open File)$" }, float = true })
hl.window_rule({ match = { class = "^(LibreWolf)$", title = "^(Picture-in-Picture)$" }, float = true })
hl.window_rule({ match = { class = "^(blueman-manager)$" }, float = true })
hl.window_rule({
	match = { class = "^(xdg-desktop-portal-gtk|xdg-desktop-portal-kde|xdg-desktop-portal-hyprland)(.*)$" },
	float = true,
})
hl.window_rule({
	match = {
		class = "^(polkit-gnome-authentication-agent-1|hyprpolkitagent|org.org.kde.polkit-kde-authentication-agent-1)(.*)$",
	},
	float = true,
})
hl.window_rule({ match = { class = "^(CachyOSHello)$" }, float = true })
hl.window_rule({ match = { class = "^(zenity)$" }, float = true })
hl.window_rule({ match = { class = "^()$", title = "^(Steam - Self Updater)$" }, float = true })
hl.window_rule({
	match = { class = "kitty", title = "termfilechooser" },
	float = true,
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
	match = { class = "^spotify$" },
	float = true,
	center = true,
	size = "(monitor_w*0.8) (monitor_h*0.8)",
	min_size = "(monitor_w*0.8) (monitor_h*0.8)",
	border_color = colors.cachydgreen,
})

-- Increase the opacity
hl.window_rule({ match = { class = "^(thunar|nemo)$" }, opacity = 0.92 })
hl.window_rule({ match = { class = "^(discord|armcord|webcord)$" }, opacity = 0.96 })
hl.window_rule({ match = { title = "^(QQ|Telegram)$" }, opacity = 0.95 })
hl.window_rule({ match = { title = "^(NetEase Cloud Music Gtk4)$" }, opacity = 0.95 })

-- General window rules
hl.window_rule({ match = { title = "^(Picture-in-Picture)$" }, float = true })
hl.window_rule({ match = { title = "^(Picture-in-Picture)$" }, size = "960 540" })
hl.window_rule({ match = { title = "^(imv|mpv|danmufloat|termfloat|nemo|ncmpcpp)$" }, float = true })
hl.window_rule({ match = { title = "^(imv|mpv|danmufloat|termfloat|nemo|ncmpcpp)$" }, size = "960 540" })
hl.window_rule({ match = { title = "^(danmufloat)$" }, pin = true })
hl.window_rule({ match = { title = "^(danmufloat|termfloat)$" }, rounding = 5 })
hl.window_rule({ match = { class = "^(org.mozilla.firefox)$" }, no_blur = true })

-- Decorations related to floating windows on workspaces 1 to 10
hl.window_rule({ match = { float = true, workspace = "w[fv1-10]" }, border_size = 2 })
-- Apps with their own border_color must be excluded here, or this rule overrides theirs
hl.window_rule({
	match = { float = true, workspace = "w[fv1-10]", class = "negative:^spotify$" },
	border_color = colors.cachylblue,
})
hl.window_rule({ match = { float = true, workspace = "w[fv1-10]" }, rounding = 8 })

-- Decorations related to tiling windows on workspaces 1 to 10
hl.window_rule({ match = { float = false, workspace = "w[tv1]" }, border_size = 0 })
hl.window_rule({ match = { float = false, workspace = "f[1]" }, border_size = 0 })
--
-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                     Layer Rules                              ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

-- Keep the closing overlay out of Hyprlock's desktop screenshot.
hl.layer_rule({ match = { namespace = "logout_dialog" }, no_anim = true, blur = true, ignore_alpha = 0.01 })
hl.layer_rule({ match = { namespace = "quickshell:logout-backdrop" }, no_anim = true, blur = true })
hl.layer_rule({ match = { namespace = "waybar" }, animation = "slide down" })
-- hl.layer_rule({ match = { namespace = "waybar" }, blur = true })
hl.layer_rule({ match = { namespace = "quickshell:bar" }, animation = "slide down" })
hl.layer_rule({ match = { namespace = "quickshell:bar" }, blur = true, blur_popups = true, ignore_alpha = 0.2 })
hl.layer_rule({ match = { namespace = "quickshell:picker" }, blur = true, ignore_alpha = 0.2 })
hl.layer_rule({ match = { namespace = "wallpaper" }, animation = "fade 50%" })
