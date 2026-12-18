local ns = RPMaestro

local volumeBackup = nil
local fadeTicker = nil

local function SetMusicVolume(v)
    SetCVar("Sound_MusicVolume", tostring(math.max(0, math.min(1, v))))
end

local function RestoreVolume()
    if volumeBackup then
        SetMusicVolume(volumeBackup)
        volumeBackup = nil
    end
end

function ns.PlayFile(path)
    if ns.Settings().useTRP3 and ns.TRP3PlayMusic and ns.TRP3PlayMusic(path) then
        return true
    end
    if fadeTicker then
        fadeTicker:Cancel()
        fadeTicker = nil
    end
    if not volumeBackup then
        volumeBackup = tonumber(GetCVar("Sound_MusicVolume")) or 0.6
    end
    StopMusic()
    SetMusicVolume(ns.Settings().volume or 0.8)
    local ok, err = pcall(PlayMusic, path)
    if not ok then
        ns.Print("Не удалось воспроизвести: |cffff6060" .. tostring(path) .. "|r")
        RestoreVolume()
    end
    return ok
end

function ns.PlayTrack(track, silent)
    if not track then return end
    ns.current = track
    ns.PlayFile(track.path)
    if not silent then
        ns.Print("♪ Сейчас играет: " .. track.title)
    end
    if ns.UpdateStatus then ns.UpdateStatus() end
end

function ns.StopPlayback(instant)
    if fadeTicker then
        fadeTicker:Cancel()
        fadeTicker = nil
    end
    local cur = tonumber(GetCVar("Sound_MusicVolume")) or 0
    if ns.TRP3Active() then
        if ns.TRP3StopMusic then ns.TRP3StopMusic() end
    elseif not instant and ns.current and cur > 0 then
        local steps = 20
        local i = 0
        fadeTicker = C_Timer.NewTicker(0.05, function()
            i = i + 1
            SetMusicVolume(cur * (1 - i / steps))
            if i >= steps then
                StopMusic()
                RestoreVolume()
            end
        end, steps)
    else
        StopMusic()
        RestoreVolume()
    end
    ns.current = nil
    if ns.UpdateStatus then ns.UpdateStatus() end
end

function ns.TRP3Active()
    return false
end
