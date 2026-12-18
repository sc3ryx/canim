local ADDON_NAME = "CaniMaster"

CaniMaster = CaniMaster or {}
local ns = CaniMaster

ns.ADDON_NAME = ADDON_NAME
ns.version = GetAddOnMetadata(ADDON_NAME, "Version")

ns.currentId = nil

local defaults = {
    minimapAngle = 210,
}

local loadedFrame = CreateFrame("Frame")
loadedFrame:RegisterEvent("ADDON_LOADED")
loadedFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        CaniDB = CaniDB or {}
        CaniUserButtonsDB = CaniUserButtonsDB or {}
        CaniCharDB = CaniCharDB or {}
        CaniDB.settings = CaniDB.settings or {}
        for k, v in pairs(defaults) do
            if CaniDB.settings[k] == nil then
                CaniDB.settings[k] = v
            end
        end
        CaniDB.Favorites = CaniDB.Favorites or {}
        for id, v in pairs(CaniCharDB) do
            if v == true then
                CaniDB.Favorites[tonumber(id) or id] = true
                CaniCharDB[id] = nil
            end
        end
        ns.settings = CaniDB.settings
        if ns.InitMinimap then ns.InitMinimap() end
        ns.Print(("CaniMaster %s загружен. Команда: /cani"):format(ns.version or ""))
    end
end)

function ns.Settings()
    return ns.settings or defaults
end

function ns.Print(msg)
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cffb48cffCaniMaster:|r " .. msg)
    end
end

function ns.ApplyRoundedBackdrop(f, bgAlpha)
    f:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        tile = false,
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 16,
        insets = { left = 0, right = 0, top = 0, bottom = 0 },
    })
    f:SetBackdropColor(0.05, 0.045, 0.05, bgAlpha or 0.97)
    f:SetBackdropBorderColor(0.68, 0.38, 0.34, 1)
end

local function LowerRu(s)
    if not s then return "" end
    s = s:lower()
    local map = ns._ruLowerMap
    if not map then
        local upper = "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"
        local lower = "абвгдеёжзийклмнопрстуфхцчшщъыьэюя"
        local upperChars, lowerChars = {}, {}
        for ch in upper:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
            upperChars[#upperChars + 1] = ch
        end
        for ch in lower:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
            lowerChars[#lowerChars + 1] = ch
        end
        map = {}
        for i = 1, #upperChars do
            map[upperChars[i]] = lowerChars[i]
        end
        ns._ruLowerMap = map
    end
    s = s:gsub("([\194-\244][\128-\191]*)", map)
    return s
end

local lowerCache = {}
local lowerCacheSize = 0

local function LowerRuCached(s)
    if not s then return "" end
    local cached = lowerCache[s]
    if cached == nil then
        cached = LowerRu(s)
        if lowerCacheSize > 40000 then
            lowerCache = {}
            lowerCacheSize = 0
        end
        lowerCache[s] = cached
        lowerCacheSize = lowerCacheSize + 1
    end
    return cached
end

ns.LowerRu = LowerRu
ns.LowerRuCached = LowerRuCached

function ns.GetPlayerRaceKey()
    local _, raceFile = UnitRace("player")
    return raceFile
end

function ns.GetPlayerRaceName()
    local raceName = UnitRace("player")
    return raceName
end

local function TruncateUtf8(str, maxLen)
    if not str then return "" end
    local count = 0
    local result = {}
    for char in str:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        count = count + 1
        if count > maxLen then
            return table.concat(result) .. "…"
        end
        result[#result + 1] = char
    end
    return str
end

ns.TruncateUtf8 = TruncateUtf8

function ns.PlayAnim(id)
    id = tonumber(id)
    if not id then return end
    SendChatMessage(".cani t " .. id, "WHISPER", nil, UnitName("player"))
    ns.currentId = id
    if ns.UpdateStatus then ns.UpdateStatus() end
end

function ns.StopAnim()
    SendChatMessage(".cani t 0", "WHISPER", nil, UnitName("player"))
    ns.currentId = nil
    if ns.UpdateStatus then ns.UpdateStatus() end
end

function ns.CopyAnimCommand(id)
    ChatFrame_OpenChat(".cani t " .. id, DEFAULT_CHAT_FRAME)
end

SLASH_CANIMASTER1 = "/cani"
SLASH_CANIMASTER2 = "/кани"
SLASH_CANIMASTER3 = "/canimaster"
SlashCmdList.CANIMASTER = function(msg)
    msg = (msg or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if msg == "" then
        if ns.ToggleUI then ns.ToggleUI() end
        return
    end
    local cmd, rest = msg:match("^(%S*)%s*(.-)$")
    cmd = LowerRu(cmd)
    if cmd == "help" or cmd == "помощь" then
        ns.Print("Команды: /cani — открыть библиотеку, /cani <id> — проиграть анимацию. Чтобы снять анимацию, нажмите её же ещё раз.")
    elseif tonumber(cmd) then
        ns.PlayAnim(cmd)
    elseif ns.ToggleUI then
        ns.ToggleUI()
        if rest ~= "" and tonumber(rest) then
            ns.PlayAnim(rest)
        end
    end
end

local function EscapeProfileText(s)
    return (s:gsub("[%%;/\n\r]", function(c)
        return ("%%%02X"):format(string.byte(c))
    end))
end

local function UnescapeProfileText(s)
    return (s:gsub("%%(%x%x)", function(hex)
        return string.char(tonumber(hex, 16))
    end))
end

local function CollectProfileRecords()
    local records = {}
    local sources = {
        { table = CaniDB and CaniDB.AnimOverrides, kind = "o" },
        { table = CaniUserButtonsDB, kind = "u" },
    }
    for _, src in ipairs(sources) do
        if type(src.table) == "table" then
            for id, races in pairs(src.table) do
                if type(races) == "table" then
                    for race, text in pairs(races) do
                        if type(text) == "string" and text ~= "" then
                            records[#records + 1] = src.kind .. ";" .. id .. ";" .. race .. ";" .. EscapeProfileText(text)
                        end
                    end
                end
            end
        end
    end
    return records
end

function ns.ExportProfile()
    local records = CollectProfileRecords()
    if #records == 0 then
        return nil, "Профиль пуст: нет переименований и пользовательских канимаций."
    end
    return "CM1/" .. table.concat(records, "/")
end

function ns.ImportProfile(code)
    if type(code) ~= "string" or code == "" then
        return false, "Пустая строка импорта."
    end
    if code:sub(1, 4) ~= "CM1/" then
        return false, "Неверный формат: это не код CaniMaster."
    end
    local body = code:sub(5)
    local overrides, userButtons = {}, {}
    local count = 0
    for record in body:gmatch("[^/]+") do
        local kind, idStr, race, text = record:match("^(o);(%d+);([^;]+);(.+)$")
        if not kind then
            kind, idStr, race, text = record:match("^(u);(%d+);([^;]+);(.+)$")
        end
        if kind and race and text then
            local textOk, decoded = pcall(UnescapeProfileText, text)
            if textOk and decoded ~= "" then
                local target = (kind == "o") and overrides or userButtons
                target[tonumber(idStr)] = target[tonumber(idStr)] or {}
                target[tonumber(idStr)][race] = decoded
                count = count + 1
            end
        end
    end
    if count == 0 then
        return false, "В коде не найдено ни одной корректной записи."
    end
    CaniDB = CaniDB or {}
    CaniDB.AnimOverrides = overrides
    CaniUserButtonsDB = userButtons
    return true, count
end
