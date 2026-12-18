local ns = RPMaestro

local engineAvailable = false
local engineStop = nil

function ns.TRP3Active()
    return engineAvailable and ns.Settings().useTRP3
end

local function findEngine()
    if type(TRP3_API) ~= "table" then
        return nil
    end
    local utils = TRP3_API.utils
    if utils and utils.music and type(utils.music.playMusic) == "function" then
        return utils.music.playMusic, utils.music.stopMusic
    end
    if TRP3_API.ui and TRP3_API.ui.music and type(TRP3_API.ui.music.playMusic) == "function" then
        return TRP3_API.ui.music.playMusic, TRP3_API.ui.music.stopMusic
    end
    return nil
end

function ns.TRP3PlayMusic(path)
    if not ns.Settings().useTRP3 then
        return false
    end
    local play, stop = findEngine()
    if not play then
        return false
    end
    local ok = pcall(play, path)
    if ok then
        engineAvailable = true
        engineStop = stop
        return true
    end
    engineAvailable = false
    return false
end

function ns.TRP3StopMusic()
    if engineStop then
        pcall(engineStop)
    end
end
