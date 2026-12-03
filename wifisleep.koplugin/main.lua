--[[--
Wi-Fi Sleep: turns Wi-Fi off shortly after the device goes to sleep and turns it back on after wake-up.

Written for Kindle, where KOReader leaves Wi-Fi on during sleep (the generic Device:onPowerEvent Wi-Fi teardown
is not used there, and NetworkListener:onSuspend only acts on hasWifiManager devices).

@module koplugin.wifisleep
--]]

local Device = require("device")

if not Device:hasWifiToggle() then
    return { disabled = true }
end

local NetworkMgr = require("ui/network/manager")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local logger = require("logger")
local T = require("ffi/util").template
local _ = require("wifisleep_l10n")

-- Seconds between going to sleep and turning Wi-Fi off. Gives plugins that sync on suspend time to finish.
-- Kindle enters deep sleep roughly a minute after the screensaver is shown, so this fits comfortably.
local OFF_DELAY_S = 15
-- Seconds between wake-up and restoring Wi-Fi. Lets KOReader's own restore (NetworkListener:onResume) go first.
local RESUME_DELAY_S = 1

local SETTING_ENABLED = "wifisleep_enabled"
local SETTING_RESUME_MODE = "wifisleep_resume_mode"
local RESUME_IF_WAS_ON = "if_was_on"
local RESUME_ALWAYS = "always"

-- Module-level state: the plugin is instantiated separately for the file manager and the reader,
-- and UIManager:unschedule needs the very same function references.
local state = {
    suspended = false,
    was_on_at_suspend = false,
}

local function isEnabled()
    return G_reader_settings:nilOrTrue(SETTING_ENABLED)
end

local function getResumeMode()
    local mode = G_reader_settings:readSetting(SETTING_RESUME_MODE)
    if mode == RESUME_ALWAYS then
        return RESUME_ALWAYS
    end
    return RESUME_IF_WAS_ON
end

local function turnOffLater()
    if not state.suspended then
        return
    end
    if not NetworkMgr:isWifiOn() then
        logger.dbg("WifiSleep: Wi-Fi already off during sleep")
        return
    end
    logger.info("WifiSleep: turning Wi-Fi off during sleep")
    -- Non-interactive on purpose: keeps NetworkMgr.wifi_was_on, so KOReader's own
    -- "Restore Wi-Fi connection on resume" keeps working alongside this plugin.
    NetworkMgr:disableWifi()
end

local function restoreLater()
    if state.suspended then
        -- Went back to sleep before this ran.
        return
    end
    if NetworkMgr:isWifiOn() then
        logger.dbg("WifiSleep: Wi-Fi is already on after wake-up")
        return
    end
    if NetworkMgr.pending_connectivity_check or NetworkMgr.pending_connection then
        logger.dbg("WifiSleep: Wi-Fi is already being restored by KOReader")
        return
    end
    if getResumeMode() == RESUME_IF_WAS_ON and not state.was_on_at_suspend then
        logger.dbg("WifiSleep: Wi-Fi was off when going to sleep, leaving it off")
        return
    end

    logger.info("WifiSleep: restoring Wi-Fi after wake-up")
    if Device:hasWifiRestore() then
        -- Same silent path as NetworkListener:onResume. The connectivity check broadcasts NetworkConnected
        -- once connected (sync plugins react to it), and gives up and turns Wi-Fi off after ~45 s.
        NetworkMgr:restoreWifiAsync()
        NetworkMgr:scheduleConnectivityCheck()
    else
        NetworkMgr:enableWifi(nil, false)
    end
end

local WifiSleep = WidgetContainer:extend{
    name = "wifisleep",
    is_doc_only = false,
}

function WifiSleep:init()
    self.ui.menu:registerToMainMenu(self)
end

function WifiSleep:onSuspend()
    -- A second Suspend while already asleep (e.g. delivered to both the file manager and the reader)
    -- must not overwrite what was recorded at the first one, when Wi-Fi may already have been turned off.
    local already_suspended = state.suspended
    -- Track sleep even when disabled, so that a pending turn-off from a previous sleep never fires while awake.
    state.suspended = true
    UIManager:unschedule(turnOffLater)
    UIManager:unschedule(restoreLater)
    if not isEnabled() then
        state.was_on_at_suspend = false
        return
    end
    if not already_suspended then
        state.was_on_at_suspend = NetworkMgr:isWifiOn() and true or false
    end
    logger.dbg("WifiSleep: going to sleep, Wi-Fi was on:", state.was_on_at_suspend)
    UIManager:scheduleIn(OFF_DELAY_S, turnOffLater)
end

function WifiSleep:onResume()
    state.suspended = false
    UIManager:unschedule(turnOffLater)
    UIManager:unschedule(restoreLater)
    if not isEnabled() then
        return
    end
    UIManager:scheduleIn(RESUME_DELAY_S, restoreLater)
end

function WifiSleep:addToMainMenu(menu_items)
    menu_items.wifisleep = {
        text = _("Wi-Fi Sleep"),
        sorting_hint = "network",
        sub_item_table = {
            {
                text = _("Turn off Wi-Fi during sleep"),
                help_text = T(_("%1 seconds after the device goes to sleep, Wi-Fi is turned off, so it does not drain the battery while the device is asleep. The delay lets plugins that sync on sleep (e.g. Progress sync) finish first.\n\nIf you wake the device sooner, Wi-Fi stays on."), OFF_DELAY_S),
                checked_func = isEnabled,
                callback = function()
                    G_reader_settings:flipNilOrTrue(SETTING_ENABLED)
                end,
                keep_menu_open = true,
                separator = true,
            },
            {
                text = _("Turn it back on only if it was on"),
                help_text = _("After wake-up, Wi-Fi is turned back on only if it was on when the device went to sleep."),
                radio = true,
                enabled_func = isEnabled,
                checked_func = function()
                    return getResumeMode() == RESUME_IF_WAS_ON
                end,
                callback = function()
                    G_reader_settings:saveSetting(SETTING_RESUME_MODE, RESUME_IF_WAS_ON)
                end,
                keep_menu_open = true,
            },
            {
                text = _("Always turn it on after wake-up"),
                help_text = _("After every wake-up, Wi-Fi is turned on, even if it was off when the device went to sleep."),
                radio = true,
                enabled_func = isEnabled,
                checked_func = function()
                    return getResumeMode() == RESUME_ALWAYS
                end,
                callback = function()
                    G_reader_settings:saveSetting(SETTING_RESUME_MODE, RESUME_ALWAYS)
                end,
                keep_menu_open = true,
            },
        },
    }
end

return WifiSleep
