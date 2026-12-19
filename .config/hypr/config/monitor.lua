-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                     Monitor Configuration                   ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

-- Monitor wiki https://wiki.hyprland.org/Configuring/Basics/Monitors/

local panel = { output = "eDP-1", mode = "preferred", position = "0x0", scale = 1.6, disabled = false }
hl.monitor(panel)
-- hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@120", position = "auto", scale = 1 })
-- hl.monitor({ output = "DP-2",     mode = "1920x1080@120", position = "auto", scale = 1 })
-- hl.monitor({ output = "DP-8",     mode = "1920x1200@60",  position = "auto", scale = 1 })
-- hl.monitor({ output = "DP-9",     mode = "2560x1440@120", position = "auto", scale = 1 })
hl.monitor({ output = "desc:GIGA-BYTE TECHNOLOGY CO. LTD. MO27Q28G 25372F000333", mode = "2560x1440@120", position = "auto", scale = 1 })
-- hl.monitor({ output = "desc:GIGA-BYTE TECHNOLOGY CO. LTD. MO27Q28G 25372F000333", disabled = true })
hl.monitor({ output = "",           mode = "preferred", position = "auto", scale = 1 })
-- hl.monitor({ output = "",         mode = "1920x1080", position = "auto", scale = 1, mirror = "eDP-1" })
-- hl.monitor({ output = "HDMI-A-1", mode = "3840x2160@60",  position = "auto", scale = 1 })
-- hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@120", position = "auto", scale = 1 })
-- hl.monitor({ output = "",         disabled = true })

-- If you need to scale things like steam etc, please uncomment these lines.
-- Adjust GDK_SCALE accordingly to your liking.
hl.config({
    xwayland = {
        force_zero_scaling = true, -- Unscale XWayland
    },
})

-- hl.env("GDK_SCALE", "1.25") -- GDK Scaling Factor

local function panelEnabled()
    local monitor = hl.get_monitor(panel.output)
    return monitor and monitor.enabled
end

local function hasExternal(requireAwake)
    for _, monitor in ipairs(hl.get_monitors()) do
        -- Only physical outputs count, not Hyprland's headless FALLBACK.
        if monitor.name ~= panel.output and monitor.enabled and not monitor.is_mirror
            and monitor.hardware_details.backend == "drm" and (not requireAwake or monitor.dpms_status) then
            return true
        end
    end
    return false
end

local function toggleLaptopScreen()
    if not panelEnabled() then
        hl.monitor(panel)
    elseif hasExternal(true) then
        hl.monitor({ output = panel.output, disabled = true })
    else
        hl.notification.create({ text = "No other active display. Keeping the laptop screen on.", timeout = 2000 })
    end
end

-- Docks can remove several outputs at once. Recheck the current layout after
-- the burst, treating DPMS sleep as connected rather than as an unplug.
local recovery
hl.on("monitor.removed", function()
    if recovery then
        recovery:set_enabled(false)
    end
    recovery = hl.timer(function()
        recovery = nil
        if not panelEnabled() and not hasExternal(false) then
            hl.monitor(panel)
        end
    end, { timeout = 500, type = "oneshot" })
end)

return { toggleLaptopScreen = toggleLaptopScreen }
