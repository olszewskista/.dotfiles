-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                         Keybinds                            ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

local config = require("config.defaults")
local defaults = config.defaults
local player = require("scripts.player").player
local switchApp = require("scripts.switch_app")
local HOME = os.getenv("HOME")

local mainMod = "SUPER"
local hyprMod = "SUPER + CTRL"

-- https://wiki.hyprland.org/Configuring/Basics/Binds/

-- ======= Apps =======
-- Quickshell groups the live bindings by the category before the colon.
local appKeybinds = {
	{ key = "T", name = "Kitty", exec = defaults.terminal },
	{ key = "E", name = "Nautilus", exec = defaults.filemanager, class = "org.gnome.Nautilus" },
	{ key = "F", name = "Helium", exec = defaults.browser, class = "helium" },
	{ key = "C", name = "VS Code", exec = "code", class = "com.microsoft.VSCode" },
	{ key = "N", name = "Obsidian", exec = "obsidian", class = "md.obsidian.Obsidian" },
	{ key = "S", name = "Spotify", exec = "spotify-launcher", class = "Spotify", singleInstance = true },
	{ key = "B", name = "Brave", exec = "brave", class = "brave-browser" },
	{ key = "A", name = "T3 Code", exec = "t3code", class = "com.t3tools.T3Code", singleInstance = true },
}

for _, app in ipairs(appKeybinds) do
	hl.bind(mainMod .. " + " .. app.key, function()
		switchApp(app.exec, app.class)
	end, { desc = "Apps: Launch or cycle " .. app.name })
	if not app.singleInstance then
		hl.bind(mainMod .. " + SHIFT + " .. app.key, hl.dsp.exec_cmd(app.exec), {
			desc = "Apps: Open new " .. app.name .. " window",
		})
	end
	hl.bind(
		hyprMod .. " + " .. app.key,
		hl.dsp.exec_cmd(app.exec, {
			float = true,
			center = true,
			size = "(monitor_w*0.75) (monitor_h*0.75)",
		}),
		{ desc = "Apps: Open " .. app.name .. " as floating" }
	)
end
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("deepin-calculator"), { desc = "Apps: Open calculator" })

-- Create Kitty only when the workspace is first opened or its shell has exited.
hl.workspace_rule({
	workspace = "special:dropdown",
	on_created_empty = defaults.terminal .. " --class kitty-dropdown --directory ~ -o background_opacity=0.92",
})
hl.bind(mainMod .. " + D", hl.dsp.workspace.toggle_special("dropdown"), { desc = "Apps: Toggle dropdown terminal" })

-- ======= Screenshots and session =======
hl.bind(
	mainMod .. " + SHIFT + S",
	hl.dsp.exec_cmd('region=$(slurp) && ' .. defaults.capturing .. ' --region "$region" --action copy'),
	{ desc = "System: Copy screenshot region to clipboard" }
)
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd(defaults.capturing), { desc = "System: Capture and annotate screenshot" })
hl.bind(mainMod .. " + Backspace", function()
	-- wlogout takes screen margins in logical pixels, not a popup size.
	local monitor = hl.get_active_monitor()
	local width, height = monitor.width, monitor.height
	if monitor.transform % 2 == 1 then
		width, height = height, width
	end
	local x = math.max(0, math.floor((width / monitor.scale - 480) / 2 + 0.5))
	local y = math.max(0, math.floor((height / monitor.scale - 244) / 2 + 0.5))
	hl.exec_cmd(string.format("qs ipc call logout open %d %d || wlogout -L %d -R %d -T %d -B %d", x, y, x, x, y, y))
end, { desc = "System: Open logout menu" })
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("qs ipc call bar toggle || qs -d"), { desc = "System: Toggle Quickshell bar" })

-- ======= Quickshell pickers =======
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd(defaults.applauncher), { desc = "Pickers: Search apps and windows" })
hl.bind(mainMod .. " + SLASH", hl.dsp.exec_cmd("qs ipc call shortcuts toggle"), { desc = "Pickers: Search shortcuts and gestures" })
hl.bind(mainMod .. " + PERIOD", hl.dsp.exec_cmd("qs ipc call emoji toggle || rofi -modi emoji -show emoji -emoji-mode copy"), { desc = "Pickers: Search emoji" })
hl.bind(
	mainMod .. " + V",
	hl.dsp.exec_cmd([[qs ipc call clipboard toggle || (
		choice=$(cliphist list | rofi -dmenu -no-custom) && printf '%s' "$choice" | cliphist decode | wl-copy
	)]]),
	{ desc = "Pickers: Search clipboard history" }
)
hl.bind(
	mainMod .. " + SHIFT + W",
	hl.dsp.exec_cmd("qs ipc call wallpaper toggle || " .. HOME .. "/.config/hypr/scripts/wallpaper_select.sh"),
	{ desc = "Pickers: Choose wallpaper" }
)

-- ======= Grouping Windows =======
hl.bind(mainMod .. " + G", hl.dsp.group.toggle(), { desc = "Groups: Toggle window group" })
hl.bind(mainMod .. " + Grave", hl.dsp.group.next(), { desc = "Groups: Focus next window in group" })
hl.bind(mainMod .. " + SHIFT + Grave", hl.dsp.group.prev(), { desc = "Groups: Focus previous window in group" })

-- ======= Gestures =======
-- Gestures are absent from hyprctl binds. Export their labels from the same registrations.
local gestures = {}
local function swipe(fingers, direction, label, action)
	gestures[#gestures + 1] = string.format("%d fingers %s\t%s", fingers, direction, label)
	-- Keep the native workspace swipe continuous and skip cancelled one-shot gestures.
	hl.gesture({
		fingers = fingers,
		direction = direction,
		action = type(action) == "string" and action or {
			finish = function(event)
				if not event.cancelled then
					action()
				end
			end,
		},
	})
end

swipe(3, "up", "Play or pause", function() player("play-pause") end)
swipe(3, "left", "Skip to next track", function() player("next") end)
swipe(3, "right", "Skip to previous track", function() player("previous") end)
swipe(3, "down", "Toggle Spotify window", function() hl.exec_cmd("qs ipc call spotify toggle") end)

swipe(4, "horizontal", "Switch workspaces", "workspace")
swipe(4, "up", "Search apps and windows", function() hl.exec_cmd(defaults.applauncher) end)
swipe(4, "down", "Toggle dropdown terminal", function() hl.dispatch(hl.dsp.workspace.toggle_special("dropdown")) end)

-- ======= Volume and brightness =======
-- Keep hardware keys functional when Quickshell is not running.
local function osdKey(key, action, fallback, desc, repeating)
	hl.bind(key, hl.dsp.exec_cmd("qs ipc call osd " .. action .. " || " .. fallback), {
		locked = true,
		repeating = repeating,
		desc = "Hardware: " .. desc,
	})
end

osdKey("XF86AudioRaiseVolume", "volume 1", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", "Raise volume", true)
osdKey("XF86AudioLowerVolume", "volume -1", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%-", "Lower volume", true)
osdKey("XF86AudioMute", "mute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", "Toggle speaker mute", false)
osdKey("XF86MonBrightnessUp", "brightness 1", "brightnessctl -c backlight set +5%", "Raise brightness", true)
osdKey("XF86MonBrightnessDown", "brightness -1", "brightnessctl -c backlight set 5%-", "Lower brightness", true)
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), {
	locked = true,
	desc = "Hardware: Toggle microphone mute",
})

-- ======= Playback Control =======
hl.bind("XF86AudioPlay", function()
	player("play-pause")
end, { locked = true, desc = "Media: Play or pause" })
hl.bind("XF86AudioNext", function()
	player("next")
end, { locked = true, desc = "Media: Skip to next track" })
hl.bind("XF86AudioPrev", function()
	player("previous")
end, { locked = true, desc = "Media: Skip to previous track" })

-- ======= Laptop Screen Toggle =======

local function toggleLaptopScreen()
	local laptopOutput = "eDP-1"
	local mon = hl.get_monitor(laptopOutput)

	if not mon or not mon.enabled then
		hl.monitor({
			output = laptopOutput,
			mode = "preferred",
			position = "0x0",
			scale = 1.6,
			disabled = false,
		})
		return
	end

	for _, other in ipairs(hl.get_monitors()) do
		if other.name ~= laptopOutput and other.enabled and other.dpms_status and not other.is_mirror then
			hl.monitor({ output = laptopOutput, disabled = true })
			return
		end
	end

	hl.notification.create({ text = "No other active display. Keeping the laptop screen on.", timeout = 2000 })
end

hl.bind(mainMod .. " + SHIFT + Backspace", toggleLaptopScreen, { desc = "Hardware: Toggle laptop screen" })

-- ======= Window Actions =======

hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { desc = "Windows: Close focused window" })
hl.bind(mainMod .. " + RETURN", hl.dsp.window.float({ action = "toggle" }), { desc = "Windows: Toggle floating" })
hl.bind("ALT + RETURN", hl.dsp.window.fullscreen({ action = "toggle" }), { desc = "Windows: Toggle fullscreen" })
hl.bind(mainMod .. " + Backslash", hl.dsp.layout("togglesplit"), { desc = "Windows: Toggle split direction" })
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, desc = "Windows: Drag window" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, desc = "Windows: Resize window by dragging" })
hl.bind("ALT + Tab", hl.dsp.exec_cmd("snappy-switcher next --mod alt"), { desc = "Navigation: Cycle windows with Snappy Switcher" })

local directions = {
	{ name = "left", key = "h", x = -15, y = 0 },
	{ name = "down", key = "j", x = 0, y = 15 },
	{ name = "up", key = "k", x = 0, y = -15 },
	{ name = "right", key = "l", x = 15, y = 0 },
}

for _, dir in ipairs(directions) do
	local direction = dir.name:sub(1, 1)
	for _, key in ipairs({ dir.key, dir.name }) do
		hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = direction }), {
			desc = "Navigation: Focus window " .. dir.name,
		})
		hl.bind(hyprMod .. " + " .. key, hl.dsp.window.move({ direction = direction }), {
			desc = "Windows: Move window " .. dir.name,
		})
	end
end

-- ======= Resizing Windows =======
local function resizeBinds(prefix)
	for _, dir in ipairs(directions) do
		for _, key in ipairs({ dir.key, dir.name }) do
			hl.bind(prefix .. key, hl.dsp.window.resize({ x = dir.x, y = dir.y, relative = true }), {
				repeating = true,
				desc = "Resizing: Resize window " .. dir.name,
			})
		end
	end
end

hl.bind(mainMod .. " + R", hl.dsp.submap("resize"), { desc = "Resizing: Enter resize mode" })
resizeBinds(mainMod .. " + ALT + ")
hl.define_submap("resize", function()
	resizeBinds("")
	hl.bind("escape", hl.dsp.submap("reset"), { repeating = true, desc = "Resizing: Exit resize mode" })
end)

-- ======= Workspace Navigation =======

for i = 1, 10 do
	local workspaceKey = tostring(i % 10)

	hl.bind(
		mainMod .. " + SHIFT + " .. workspaceKey,
		hl.dsp.window.move({ workspace = i, follow = true }),
		{ desc = "Workspaces: Move window and follow to workspace " .. i }
	)
	hl.bind(
		mainMod .. " + " .. workspaceKey,
		hl.dsp.focus({ workspace = i }),
		{ desc = "Workspaces: Switch to workspace " .. i }
	)
end

hl.bind(
	mainMod .. " + CTRL + SHIFT + h",
	hl.dsp.window.move({ workspace = "r-1", follow = true }),
	{ desc = "Workspaces: Move window to previous workspace" }
)
hl.bind(
	mainMod .. " + CTRL + SHIFT + l",
	hl.dsp.window.move({ workspace = "r+1", follow = true }),
	{ desc = "Workspaces: Move window to next workspace" }
)

hl.bind(mainMod .. " + SHIFT + l", hl.dsp.focus({ workspace = "r+1" }), { desc = "Workspaces: Switch to next workspace" })
hl.bind(mainMod .. " + SHIFT + h", hl.dsp.focus({ workspace = "r-1" }), { desc = "Workspaces: Switch to previous workspace" })

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(
	mainMod .. " + mouse_down",
	hl.dsp.focus({ workspace = "m+1" }),
	{ desc = "Workspaces: Scroll to next workspace" }
)
hl.bind(
	mainMod .. " + mouse_up",
	hl.dsp.focus({ workspace = "m-1" }),
	{ desc = "Workspaces: Scroll to previous workspace" }
)

-- ======= Additional Settings =======

-- https://wiki.hyprland.org/Configuring/Basics/Binds
hl.config({
	binds = {
		workspace_center_on = 1,
		window_direction_monitor_fallback = true,
	},
})

return { gestures = table.concat(gestures, "\n") }
