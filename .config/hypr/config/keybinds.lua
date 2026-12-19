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
-- { exec, class?, singleInstance? }
-- singleInstance = true skips the mainMod + SHIFT bind that always opens a new instance
local appKeybinds = {
	T = { "kitty" },
	E = { "nautilus", "org.gnome.Nautilus" },
	F = { defaults.browser, "helium" },
	C = { "code", "com.microsoft.VSCode" },
	N = { "obsidian", "md.obsidian.Obsidian" },
	S = { "spotify-launcher", "Spotify", singleInstance = true },
	B = { "brave", "brave-browser" },
	A = { "t3code", "com.t3tools.T3Code", singleInstance = true },
}

for k, v in pairs(appKeybinds) do
	if not v.singleInstance then
		hl.bind(mainMod .. " + SHIFT + " .. k, hl.dsp.exec_cmd(v[1]), { desc = "Opens your preferred " .. k })
	end
	hl.bind(mainMod .. " + " .. k, function()
		switchApp(v[1], v[2])
	end, { desc = "Launch or cycle " .. (v[2] or v[1]) .. " windows" })
	hl.bind(
		hyprMod .. " + " .. k,
		hl.dsp.exec_cmd(v[1], {
			float = true,
			center = true,
			size = "(monitor_w*0.75) (monitor_h*0.75)",
			-- Apps that restore a maximized window (kitty does) ignore `size`
			-- unless the client maximize/fullscreen request is suppressed.
			-- suppress_event = "maximize fullscreen fullscreenoutput",
		}),
		{ desc = "Opens as float" .. k }
	)
end

-- Create Kitty only when the workspace is first opened or its shell has exited.
hl.workspace_rule({
	workspace = "special:dropdown",
	on_created_empty = defaults.terminal .. " --class kitty-dropdown --directory ~ -o background_opacity=0.92",
})
hl.bind(mainMod .. " + D", hl.dsp.workspace.toggle_special("dropdown"), { desc = "Toggle dropdown terminal" })

hl.bind(
	mainMod .. " + SHIFT + S",
	hl.dsp.exec_cmd('region=$(slurp) && ' .. defaults.capturing .. ' --region "$region" --action copy'),
	{ desc = "Copy screen selection to clipboard" }
)
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd(defaults.capturing), { desc = "Capture and annotate screenshot" })
hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { desc = "Closes (not kill) current window" })
hl.bind(
	mainMod .. " + RETURN",
	hl.dsp.window.float({ action = "toggle" }),
	{ desc = "Switches current window between floating and tiling mode" }
)
hl.bind(
	"ALT + RETURN",
	hl.dsp.window.fullscreen({ action = "toggle" }),
	{ desc = "Toggles current window fullscreen mode" }
)

hl.bind(mainMod .. " + Backslash", hl.dsp.layout("togglesplit"), { desc = "Toggles current window split mode" })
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
end, { desc = "Logout screen" })

-- ======= Snappy =======

hl.bind("ALT + Tab", hl.dsp.exec_cmd("snappy-switcher next --mod alt"))


-- ======= Quickshell pickers =======
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd(defaults.applauncher), { desc = "Apps and windows" })
hl.bind(mainMod .. " + PERIOD", hl.dsp.exec_cmd("qs ipc call emoji toggle || rofi -modi emoji -show emoji -emoji-mode copy"), { desc = "Show emoji" })
hl.bind(
	mainMod .. " + V",
	hl.dsp.exec_cmd([[qs ipc call clipboard toggle || (
		choice=$(cliphist list | rofi -dmenu -no-custom) && printf '%s' "$choice" | cliphist decode | wl-copy
	)]]),
	{ desc = "Clipboard" }
)
hl.bind(
	mainMod .. " + SHIFT + W",
	hl.dsp.exec_cmd("qs ipc call wallpaper toggle || " .. HOME .. "/.config/hypr/scripts/wallpaper_select.sh"),
	{ desc = "Wallpaper" }
)

-- ======= Grouping Windows =======
hl.bind(mainMod .. " + G", hl.dsp.group.toggle(), { desc = "Toggles current window group mode (ungroup all related)" })
hl.bind(mainMod .. " + Grave", hl.dsp.group.next(), { desc = "Switches to the next window in the group" })
hl.bind(mainMod .. " + SHIFT + Grave", hl.dsp.group.prev(), { desc = "Switches to the previous window in the group" })

-- ======= Gestures =======
-- `finish` skips swipes the touchpad cancels, which the one-shot callback still runs.
local function swipe(fingers, direction, callback)
	hl.gesture({
		fingers = fingers,
		direction = direction,
		action = {
			finish = function(event)
				if not event.cancelled then
					callback()
				end
			end,
		},
	})
end

swipe(3, "up", function() player("play-pause") end)
swipe(3, "left", function() player("next") end)
swipe(3, "right", function() player("previous") end)
swipe(3, "down", function() hl.exec_cmd("qs ipc call spotify toggle") end)

hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
swipe(4, "up", function() hl.exec_cmd(defaults.applauncher) end)
swipe(4, "down", function() hl.dispatch(hl.dsp.workspace.toggle_special("dropdown")) end)

-- ======= Volume and brightness =======
-- Keep hardware keys functional when Quickshell is not running.
local function osdKey(key, action, fallback, desc, repeating)
	hl.bind(key, hl.dsp.exec_cmd("qs ipc call osd " .. action .. " || " .. fallback), {
		locked = true,
		repeating = repeating,
		desc = desc,
	})
end

osdKey("XF86AudioRaiseVolume", "volume 1", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", "Raise volume", true)
osdKey("XF86AudioLowerVolume", "volume -1", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%-", "Lower volume", true)
osdKey("XF86AudioMute", "mute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", "Toggle mute", false)
osdKey("XF86MonBrightnessUp", "brightness 1", "brightnessctl -c backlight set +5%", "Raise brightness", true)
osdKey("XF86MonBrightnessDown", "brightness -1", "brightnessctl -c backlight set 5%-", "Lower brightness", true)
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), {
	locked = true,
	desc = "Toggle microphone mute",
})

-- ======= Playback Control =======
hl.bind("XF86AudioPlay", function()
	player("play-pause")
end, { locked = true, desc = "Toggles play/pause" })
hl.bind("XF86AudioNext", function()
	player("next")
end, { locked = true, desc = "Next track" })
hl.bind("XF86AudioPrev", function()
	player("previous")
end, { locked = true, desc = "Previous track" })

hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("deepin-calculator"), { desc = "Runs the calculator application" })
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("qs ipc call bar toggle || qs -d"))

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

hl.bind(mainMod .. " + SHIFT + Backspace", toggleLaptopScreen, { desc = "Toggle laptop screen" })

-- ======= Window Actions =======

-- key -> direction
for k, v in pairs({
	h = "l",
	l = "r",
	k = "u",
	j = "d",
	left = "l",
	right = "r",
	up = "u",
	down = "d",
}) do
	hl.bind(mainMod .. " + " .. k, hl.dsp.focus({ direction = v }), { desc = "Move focus to the " .. v })
	hl.bind(
		mainMod .. " + CTRL + " .. k,
		hl.dsp.window.move({ direction = v }),
		{ desc = "Move active window to the " .. v }
	)
end

-- ======= Resizing Windows =======

-- key -> resize
local resizeBinds = {
	{ key = "right", resize = { x = 15, y = 0, relative = true }, desc = "Resize to the right (resizing mode)" },
	{ key = "left", resize = { x = -15, y = 0, relative = true }, desc = "Resize to the left (resizing mode)" },
	{ key = "up", resize = { x = 0, y = -15, relative = true }, desc = "Resize upwards (resizing mode)" },
	{ key = "down", resize = { x = 0, y = 15, relative = true }, desc = "Resize downwards (resizing mode)" },
	{ key = "l", resize = { x = 15, y = 0, relative = true }, desc = "Resize to the right (resizing mode)" },
	{ key = "h", resize = { x = -15, y = 0, relative = true }, desc = "Resize to the left (resizing mode)" },
	{ key = "k", resize = { x = 0, y = -15, relative = true }, desc = "Resize upwards (resizing mode)" },
	{ key = "j", resize = { x = 0, y = 15, relative = true }, desc = "Resize downwards (resizing mode)" },
}

-- https://wiki.hyprland.org/Configuring/Basics/Binds/#submaps
hl.bind(mainMod .. " + R", hl.dsp.submap("resize"), { desc = "Activates window resizing mode" })

-- Activate keyboard window resize mode
hl.define_submap("resize", function()
	for _, bind in pairs(resizeBinds) do
		hl.bind(bind.key, hl.dsp.window.resize(bind.resize), { repeating = true, desc = bind.desc })
	end
	hl.bind("escape", hl.dsp.submap("reset"), { repeating = true, desc = "Ends window resizing mode" })
end)

-- Quick resize window with keyboard
for _, bind in ipairs(resizeBinds) do
	hl.bind(
		mainMod .. " + ALT + " .. bind.key,
		hl.dsp.window.resize(bind.resize),
		{ repeating = true, desc = bind.desc:gsub(" %(resizing mode%)", "") }
	)
end

-- Resize window with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true }) -- Resize the window towards a direction
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true }) -- Drag window

-- ======= Workspace Navigation =======

for i = 1, 10 do
	local workspaceKey = tostring(i % 10)

	hl.bind(
		mainMod .. " + SHIFT + " .. workspaceKey,
		hl.dsp.window.move({ workspace = i, follow = true }),
		{ desc = "Move window and switch to workspace " .. i }
	)
	hl.bind(
		mainMod .. " + " .. tostring(i % 10),
		hl.dsp.focus({ workspace = i }),
		{ desc = "Switch to workspace " .. i }
	)
end

hl.bind(
	mainMod .. " + CTRL + SHIFT + h",
	hl.dsp.window.move({ workspace = "r-1", follow = true }),
	{ desc = "Move window and switch to the next workspace" }
)
hl.bind(
	mainMod .. " + CTRL + SHIFT + l",
	hl.dsp.window.move({ workspace = "r+1", follow = true }),
	{ desc = "Move window and switch to the previous workspace" }
)

hl.bind(mainMod .. " + SHIFT + l", hl.dsp.focus({ workspace = "r+1" }), { desc = "Change active workspace forwards" })
hl.bind(mainMod .. " + SHIFT + h", hl.dsp.focus({ workspace = "r-1" }), { desc = "Change active workspace backwards" })

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(
	mainMod .. " + mouse_down",
	hl.dsp.focus({ workspace = "m+1" }),
	{ desc = "Scroll through workspaces incrementally" }
)
hl.bind(
	mainMod .. " + mouse_up",
	hl.dsp.focus({ workspace = "m-1" }),
	{ desc = "Scroll through workspaces decrementally" }
)

-- ======= Additional Settings =======

-- https://wiki.hyprland.org/Configuring/Basics/Binds
hl.config({
	binds = {
		workspace_center_on = 1,
		window_direction_monitor_fallback = true,
	},
})
