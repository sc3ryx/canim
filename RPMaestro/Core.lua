local ADDON_NAME = "RPMaestro"

RPMaestro = RPMaestro or {}
local ns = RPMaestro

ns.ADDON_NAME = ADDON_NAME
ns.version = GetAddOnMetadata(ADDON_NAME, "Version")

local defaults = {
    useTRP3 = true,
    volume = 0.8,
    muteIncoming = false,
    minimapAngle = 210,
}

local loadedFrame = CreateFrame("Frame")
loadedFrame:RegisterEvent("ADDON_LOADED")
loadedFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        RPMaestroDB = RPMaestroDB or {}
        RPMaestroDB.settings = RPMaestroDB.settings or {}
        for k, v in pairs(defaults) do
            if RPMaestroDB.settings[k] == nil then
                RPMaestroDB.settings[k] = v
            end
        end
        ns.settings = RPMaestroDB.settings
        if ns.InitComm then ns.InitComm() end
        if ns.InitMinimap then ns.InitMinimap() end
    end
end)

function ns.Settings()
    return ns.settings or defaults
end

function ns.Print(msg)
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cff88bbffRP Maestro:|r " .. msg)
    end
end

function ns.FindTrack(key)
    if not key then return nil end
    for _, cat in ipairs(ns.Categories) do
        for _, track in ipairs(cat.tracks) do
            if track.key == key then
                return track
            end
        end
    end
    return nil
end

SLASH_RPMAESTRO1 = "/rpm"
SLASH_RPMAESTRO2 = "/rpmaestro"
SlashCmdList.RPMAESTRO = function(msg)
    msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if msg == "stop" then
        ns.StopPlayback(true)
        ns.Print("Музыка остановлена.")
    elseif msg == "mute" then
        local s = ns.Settings()
        s.muteIncoming = not s.muteIncoming
        ns.Print(s.muteIncoming and "Входящая музыка заглушена." or "Входящая музыка включена.")
        if ns.RefreshUI then ns.RefreshUI() end
    elseif msg == "help" then
        ns.Print("Команды: /rpm — открыть пульт, /rpm stop — остановить музыку, /rpm mute — заглушить входящую музыку.")
    else
        if ns.ToggleUI then ns.ToggleUI() end
    end
end
