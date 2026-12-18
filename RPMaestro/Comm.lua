local ns = RPMaestro

local PREFIX = "RPMAESTRO"

ns.report = { ok = {}, miss = {} }

local function Send(msg, channel, target)
    if C_ChatInfo and C_ChatInfo.SendAddonMessage then
        C_ChatInfo.SendAddonMessage(PREFIX, msg, channel, target)
    else
        SendAddonMessage(PREFIX, msg, channel, target)
    end
end

function ns.ResetReport()
    ns.report = { ok = {}, miss = {} }
    if ns.UpdateStatus then ns.UpdateStatus() end
end

function ns.ReportResult(kind, sender, trackKey)
    if not ns.report[kind] then return end
    if trackKey and ns.report[kind][trackKey] == nil then
        ns.report[kind][trackKey] = {}
    end
    if trackKey then
        ns.report[kind][trackKey][sender] = true
    end
    if ns.UpdateStatus then ns.UpdateStatus() end
end

function ns.BroadcastPlay(track)
    if not track then return end
    if not IsInGroup() then
        ns.Print("Вы не в группе или рейде — трек включён только локально.")
        ns.ResetReport()
        return
    end
    ns.ResetReport()
    local channel = IsInRaid() and "RAID" or "PARTY"
    Send("PLAY|" .. track.key .. "|" .. track.title, channel)
end

function ns.BroadcastStop()
    if IsInGroup() then
        local channel = IsInRaid() and "RAID" or "PARTY"
        Send("STOP|", channel)
    end
end

function ns.InitComm()
    C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
end

local commFrame = CreateFrame("Frame")
commFrame:RegisterEvent("CHAT_MSG_ADDON")
commFrame:SetScript("OnEvent", function(_, event, ...)
    if event ~= "CHAT_MSG_ADDON" then return end
    local prefix, message, _, sender = ...
    if prefix ~= PREFIX then return end
    sender = Ambiguate(sender, "none")
    local cmd, arg1, arg2 = strsplit("|", message)
    if cmd == "PLAY" then
        if sender == UnitName("player") then return end
        if ns.Settings().muteIncoming then return end
        local track = ns.FindTrack(arg1)
        if track then
            ns.PlayTrack(track, true)
            Send("OK|" .. arg1, "WHISPER", sender)
        else
            Send("MISS|" .. arg1, "WHISPER", sender)
            ns.Print("♪ ГМ включает: " .. tostring(arg2 or arg1) .. " (трек отсутствует в вашей библиотеке)")
        end
    elseif cmd == "STOP" then
        if sender == UnitName("player") then return end
        ns.StopPlayback(true)
    elseif cmd == "OK" then
        ns.ReportResult("ok", sender, arg1)
    elseif cmd == "MISS" then
        ns.ReportResult("miss", sender, arg1)
    end
end)
