-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                    Animations Configuration                 ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

-- Match Hyprlock's ease-out without overshooting the final tile bounds.
hl.curve("easeOut", { type = "bezier", points = { { 0.22, 1 }, { 0.36, 1 } } })
hl.curve("easeIn", { type = "bezier", points = { { 0.4, 0 }, { 1, 1 } } })
hl.curve("windowSlide", { type = "bezier", points = { { 0.18, 0.8 }, { 0.25, 1 } } })
hl.curve("workspaceSlide", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.0 } } })

hl.config({ animations = { enabled = true } })

-- Tiled windows slide in from the nearest edge. Floating windows use their own rules.
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "windowSlide", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.5, bezier = "easeIn", style = "popin 95%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 1.8, bezier = "easeOut" })
hl.animation({ leaf = "border", enabled = true, speed = 1, bezier = "linear" })
hl.animation({ leaf = "fade", enabled = true, speed = 1.8, bezier = "easeOut" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.5, bezier = "linear" })
hl.animation({ leaf = "layers", enabled = true, speed = 1.4, bezier = "easeOut", style = "fade" })
hl.animation({ leaf = "fadeLayers", enabled = true, speed = 1.4, bezier = "easeOut" })
-- Quickshell animates its own hover cards. Native popup menus open immediately.
hl.animation({ leaf = "fadePopups", enabled = false })

hl.animation({ leaf = "workspaces", enabled = true, speed = 2.2, bezier = "workspaceSlide", style = "slide" })
hl.animation({ leaf = "specialWorkspaceIn", enabled = true, speed = 2.5, bezier = "workspaceSlide", style = "slidevert top" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 2, bezier = "workspaceSlide", style = "slidevert bottom" })
