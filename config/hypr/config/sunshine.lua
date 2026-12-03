-- Sunshine / Moonlight streaming with a virtual (headless) display.
--
-- A headless output SUNSHINE-1 is created at login and kept disabled. When a
-- Moonlight client starts a stream, Sunshine's prep-cmd calls
--   hyprctl eval "sunshine(W, H, FPS)"
-- which enables SUNSHINE-1 at the client's resolution and disables the
-- physical monitor, so the virtual display is the only output (games, Steam
-- and the cursor cannot end up on the wrong screen, and Sunshine's wlr capture
-- picks it automatically). On stream end the prep-cmd undo calls
--   hyprctl eval "sunshine()"
-- which restores the physical monitor.
--
-- Emergency restore (e.g. Sunshine crashed mid-stream and the desk monitor
-- stayed dark): SUPER + CTRL + ALT + M, or run `hyprctl eval "sunshine()"`.

SUNSHINE_OUTPUT = "SUNSHINE-1"

local function restore_physical()
    hl.monitor({
        output = MONITOR1,
        disabled = false,
        mode = MONITOR_MODE,
        position = MONITOR_POSITION,
        scale = MONITOR_SCALE,
    })
end

function sunshine(width, height, fps)
    if not width then
        -- Stream ended: bring the desk monitor back first, then drop the
        -- virtual one so there is never a moment without any output.
        restore_physical()
        hl.monitor({ output = SUNSHINE_OUTPUT, disabled = true })
        return
    end

    hl.monitor({
        output = SUNSHINE_OUTPUT,
        disabled = false,
        mode = string.format("%dx%d@%d", width, height, fps or 60),
        position = "auto-right",
        -- Keep 1:1 so games and Big Picture render at native resolution.
        scale = 1,
    })
    hl.monitor({ output = MONITOR1, disabled = true })
end

-- Disabled by default; this rule is more specific than the fallback rule.
hl.monitor({ output = SUNSHINE_OUTPUT, disabled = true })

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprctl output create headless " .. SUNSHINE_OUTPUT)
end)

hl.bind("SUPER + CTRL + ALT + M",
    hl.dsp.exec_cmd('hyprctl eval "sunshine()"'), { locked = true })
