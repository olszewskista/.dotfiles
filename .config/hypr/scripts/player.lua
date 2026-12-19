-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                     Media Player Control                    ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

-- Spotify keeps its MPRIS player after the window is closed. A window
-- check misses that case, and a bare `playerctl` then controls whichever
-- player is listed first (browsers register ahead of Spotify).
local SPOTIFY_PLAYER = "spotify"

local function player(command)
	local cmd = string.format(
		"if playerctl -l 2>/dev/null | grep -Eiq '^%s(\\..*)?$'; then playerctl -p %s %s; else playerctl %s; fi",
		SPOTIFY_PLAYER,
		SPOTIFY_PLAYER,
		command,
		command
	)
	hl.exec_cmd(cmd)
end

return {
	player = player,
}
