-- VPN Border Indicator for GlobalProtect
-- Draws a colored border around your screen when GlobalProtect is connected

-- Configuration
local CONFIG = {
    borderColor = { red = 1, green = 0.3, blue = 0, alpha = 0.8 },  -- Orange-red
    borderWidth = 60,
    checkInterval = 5,  -- seconds between VPN status checks
}

-- GlobalProtect sets this key in the system network store when it connects
-- and removes it when it disconnects. Other VPNs (Tailscale) also use utun
-- interfaces, so the interfaces cannot tell them apart.
local GP_KEY = "State:/Network/Service/gpd.pan/IPv4"

-- Hammerspoon garbage-collects timers and watchers that only locals hold,
-- and then they stop without an error. This global keeps them alive.
vpnIndicator = {}

local netStore = hs.network.configuration.open()
vpnIndicator.netStore = netStore

-- Store border canvas objects (one per screen)
local borders = {}

-- Check if GlobalProtect VPN is connected
local function isVPNConnected()
    local contents = netStore:contents(GP_KEY)
    return contents ~= nil and contents[GP_KEY] ~= nil
end

-- Create border for a specific screen
local function createBorderForScreen(screen)
    local frame = screen:fullFrame()
    local canvas = hs.canvas.new(frame)

    canvas:appendElements({
        type = "rectangle",
        action = "stroke",
        strokeColor = CONFIG.borderColor,
        strokeWidth = CONFIG.borderWidth,
        frame = { x = 0, y = 0, w = frame.w, h = frame.h },
    })

    canvas:level(hs.canvas.windowLevels.overlay)
    canvas:behavior(hs.canvas.windowBehaviors.canJoinAllSpaces)
    canvas:clickActivating(false)
    canvas:canvasMouseEvents(false)

    return canvas
end

-- Hide all borders
local function hideBorders()
    for _, border in ipairs(borders) do
        border:delete()
    end
    borders = {}
end

-- Show borders on all screens
local function showBorders()
    hideBorders()  -- Clear existing first
    for _, screen in ipairs(hs.screen.allScreens()) do
        local border = createBorderForScreen(screen)
        border:show()
        table.insert(borders, border)
    end
end

-- Track current VPN state to avoid unnecessary redraws
local vpnWasConnected = false

-- Check VPN and update border
local function updateVPNStatus()
    local connected = isVPNConnected()

    if connected and not vpnWasConnected then
        showBorders()
        hs.notify.new({ title = "VPN Connected", informativeText = "GlobalProtect VPN is active" }):send()
        vpnWasConnected = true
    elseif not connected and vpnWasConnected then
        hideBorders()
        hs.notify.new({ title = "VPN Disconnected", informativeText = "GlobalProtect VPN is inactive" }):send()
        vpnWasConnected = false
    end
end

-- Handle screen changes (new monitor, resolution change, etc.)
local function handleScreenChange()
    if #borders > 0 then
        showBorders()
    end
end

-- The store calls back as soon as GlobalProtect sets or removes its key
netStore:setCallback(function() updateVPNStatus() end)
netStore:monitorKeys(GP_KEY)
netStore:start()

-- The timer is a fallback if the store misses a change
vpnIndicator.timer = hs.timer.doEvery(CONFIG.checkInterval, updateVPNStatus)

vpnIndicator.screenWatcher = hs.screen.watcher.new(handleScreenChange)
vpnIndicator.screenWatcher:start()

-- Initial check
updateVPNStatus()

-- Hotkey to manually toggle border visibility (for testing). It does not
-- change the tracked VPN state, so the border stays as set until
-- GlobalProtect next connects or disconnects.
hs.hotkey.bind({"cmd", "alt", "ctrl"}, "V", function()
    if #borders > 0 then
        hideBorders()
    else
        showBorders()
    end
end)

print("VPN Border Indicator loaded. Press Cmd+Alt+Ctrl+V to manually toggle border.")
