local ADDON_NAME = "CaniMaster"

CaniMaster = CaniMaster or {}
local ns = CaniMaster

ns.ADDON_NAME = ADDON_NAME
ns.version = GetAddOnMetadata(ADDON_NAME, "Version")

ns.currentId = nil

local defaults = {
    minimapAngle = 210,
    uiScale = 1,
    standCommand = ".mod standstate %d",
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
        if CaniDB.settings.standCommand == ".mod standstate [%d]" then
            CaniDB.settings.standCommand = defaults.standCommand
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
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 0, right = 0, top = 0, bottom = 0 },
    })
    f:SetBackdropColor(0.05, 0.045, 0.05, bgAlpha or 0.97)
    f:SetBackdropBorderColor(0.68, 0.38, 0.34, 1)
end

local STYLE_BG = { 0.10, 0.085, 0.09 }
local STYLE_BG_HOVER = { 0.18, 0.13, 0.13 }
local STYLE_INPUT_BG = { 0.07, 0.06, 0.065 }
local STYLE_BORDER = { 0.30, 0.22, 0.21 }
local STYLE_BORDER_HI = { 0.72, 0.42, 0.38 }
local STYLE_TEXT = { 0.93, 0.90, 0.89 }
local STYLE_TEXT_HI = { 0.95, 0.72, 0.68 }

function ns.CreateStyledButton(parent, width, height, text)
    local btn = CreateFrame("Button", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    btn:SetSize(width, height)
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 0, right = 0, top = 0, bottom = 0 },
    })
    btn:SetBackdropColor(unpack(STYLE_BG))
    btn:SetBackdropBorderColor(unpack(STYLE_BORDER))
    local label = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("CENTER", 0, 1)
    label:SetText(text or "")
    label:SetTextColor(unpack(STYLE_TEXT))
    btn.label = label
    btn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(unpack(STYLE_BG_HOVER))
        self:SetBackdropBorderColor(unpack(STYLE_BORDER_HI))
        self.label:SetTextColor(unpack(STYLE_TEXT_HI))
    end)
    btn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(unpack(STYLE_BG))
        self:SetBackdropBorderColor(unpack(STYLE_BORDER))
        self.label:SetTextColor(unpack(STYLE_TEXT))
    end)
    return btn
end

function ns.CreateStyledEditBox(parent, width, height)
    local box = CreateFrame("EditBox", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    box:SetSize(width, height)
    box:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 0, right = 0, top = 0, bottom = 0 },
    })
    box:SetBackdropColor(unpack(STYLE_INPUT_BG))
    box:SetBackdropBorderColor(unpack(STYLE_BORDER))
    box:SetFontObject("GameFontNormal")
    box:SetTextInsets(10, 10, 0, 0)
    box:SetAutoFocus(false)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEditFocusGained", function(self)
        self:SetBackdropBorderColor(unpack(STYLE_BORDER_HI))
    end)
    box:SetScript("OnEditFocusLost", function(self)
        self:SetBackdropBorderColor(unpack(STYLE_BORDER))
    end)
    return box
end

function ns.CreateStyledCloseButton(parent, onClick)
    local close = CreateFrame("Button", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    close:SetSize(22, 22)
    close:SetPoint("TOPRIGHT", -10, -10)
    close:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })
    close:SetBackdropColor(0.14, 0.10, 0.11, 0.8)
    close:SetBackdropBorderColor(unpack(STYLE_BORDER))
    local x = close:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    x:SetPoint("CENTER", 0, 1)
    x:SetText("x")
    x:SetTextColor(unpack(STYLE_TEXT_HI))
    close:SetScript("OnEnter", function(self)
        self:SetBackdropColor(0.45, 0.16, 0.15, 0.7)
        self:SetBackdropBorderColor(0.72, 0.34, 0.32, 1)
        x:SetTextColor(1, 0.72, 0.70)
    end)
    close:SetScript("OnLeave", function(self)
        self:SetBackdropColor(0.14, 0.10, 0.11, 0.8)
        self:SetBackdropBorderColor(unpack(STYLE_BORDER))
        x:SetTextColor(unpack(STYLE_TEXT_HI))
    end)
    close:SetScript("OnClick", onClick or function() parent:Hide() end)
    return close
end

function ns.GetUIScale()
    return ns.settings and ns.settings.uiScale or 1
end

function ns.SetUIScale(scale)
    scale = math.max(0.6, math.min(1.5, tonumber(scale) or 1))
    if ns.settings then
        ns.settings.uiScale = scale
    end
    for _, f in ipairs(ns.ScaledFrames or {}) do
        f:SetScale(scale)
    end
    return scale
end

function ns.RegisterScaledFrame(f)
    ns.ScaledFrames = ns.ScaledFrames or {}
    ns.ScaledFrames[#ns.ScaledFrames + 1] = f
    f:SetScale(ns.GetUIScale())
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
    if ns.OnAnimPlayed then ns.OnAnimPlayed() end
end

function ns.StopAnim()
    SendChatMessage(".cani t 0", "WHISPER", nil, UnitName("player"))
    ns.currentId = nil
    if ns.UpdateStatus then ns.UpdateStatus() end
    if ns.OnAnimPlayed then ns.OnAnimPlayed() end
end

function ns.StandCommand(id)
    local tpl = ns.Settings().standCommand or ".mod standstate [%d]"
    return tpl:format(tonumber(id) or 0)
end

function ns.PlayStand(id)
    id = tonumber(id)
    if not id then return end
    local cmd = ns.StandCommand(id)
    local editBox = ChatFrame1EditBox
    if editBox then
        editBox:SetText(cmd)
        ChatEdit_SendText(editBox)
    else
        SendChatMessage(cmd, "SAY", nil, nil)
    end
    ns.currentStand = id
    if ns.UpdateStatus then ns.UpdateStatus() end
    if ns.OnAnimPlayed then ns.OnAnimPlayed() end
end

function ns.CopyStandCommand(id)
    ChatFrame_OpenChat(ns.StandCommand(id), DEFAULT_CHAT_FRAME)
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
        ns.Print("Команды: /cani — открыть библиотеку, /cani <id> — проиграть анимацию, /cani st <id> — поза .mod standstate, /cani scale 0.8 — масштаб окна (0.6–1.5). Чтобы снять анимацию, нажмите её же ещё раз.")
    elseif cmd == "st" or cmd == "поза" then
        local v = tonumber(rest)
        if v then
            ns.PlayStand(v)
        else
            ns.Print("Использование: /cani st <id> — проиграть позу через .mod standstate.")
        end
    elseif cmd == "scale" or cmd == "масштаб" then
        local v = tonumber(rest)
        if v then
            v = ns.SetUIScale(v)
            ns.Print(("Масштаб окна: %d%%"):format(math.floor(v * 100 + 0.5)))
        else
            ns.Print(("Масштаб: %d%%. Изменить: /cani scale 0.8 (0.6–1.5) или слайдер в окне «Профиль»."):format(math.floor(ns.GetUIScale() * 100 + 0.5)))
        end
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
    if ns.InvalidateDataCache then ns.InvalidateDataCache() end
    return true, count
end

local function UnescapeSavedString(s)
    return (s:gsub("\\(.)", function(c)
        if c == "n" then return "\n" end
        return c
    end))
end

local function ParseSavedVars(text)
    local pos = 1
    local n = #text
    local function skipSpace()
        while pos <= n do
            local c = text:sub(pos, pos)
            if c == " " or c == "\t" or c == "\r" or c == "\n" then
                pos = pos + 1
            else
                break
            end
        end
    end

    local parseValue

    local function scanString()
        local j = pos + 1
        while j <= n do
            local c = text:sub(j, j)
            if c == "\\" then
                j = j + 2
            elseif c == '"' then
                local raw = text:sub(pos + 1, j - 1)
                pos = j + 1
                return UnescapeSavedString(raw)
            else
                j = j + 1
            end
        end
        error("незакрытая строка")
    end

    local function parseTable()
        local t = {}
        local seq = 0
        pos = pos + 1
        while true do
            skipSpace()
            if pos > n then error("незакрытая таблица") end
            local c = text:sub(pos, pos)
            if c == "}" then
                pos = pos + 1
                return t
            end
            if c == "[" then
                pos = pos + 1
                skipSpace()
                local key
                if text:sub(pos, pos) == '"' then
                    key = scanString()
                else
                    local num = text:match("^%-?%d+%.?%d*", pos)
                    if not num then error("неверный ключ") end
                    key = tonumber(num)
                    pos = pos + #num
                end
                skipSpace()
                if text:sub(pos, pos) ~= "]" then error("ожидалась ]") end
                pos = pos + 1
                skipSpace()
                if text:sub(pos, pos) ~= "=" then error("ожидался =") end
                pos = pos + 1
                skipSpace()
                t[key] = parseValue()
            elseif c == '"' then
                seq = seq + 1
                t[seq] = scanString()
            elseif c == "{" or text:sub(pos, pos + 3) == "true" or text:sub(pos, pos + 4) == "false" or text:sub(pos, pos + 2) == "nil" then
                seq = seq + 1
                t[seq] = parseValue()
            else
                local num = text:match("^%-?%d+%.?%d*", pos)
                if not num then error("неверный ключ") end
                local after = pos + #num
                local probe = after
                while text:match("^%s", probe) do probe = probe + 1 end
                if text:sub(probe, probe) == "=" then
                    local key = tonumber(num)
                    pos = probe + 1
                    skipSpace()
                    t[key] = parseValue()
                else
                    seq = seq + 1
                    pos = after
                    t[seq] = tonumber(num)
                end
            end
            skipSpace()
            local sep = text:sub(pos, pos)
            if sep == "," or sep == ";" then
                pos = pos + 1
            end
        end
    end

    parseValue = function()
        skipSpace()
        local c = text:sub(pos, pos)
        if c == "{" then
            return parseTable()
        elseif c == '"' then
            return scanString()
        elseif text:sub(pos, pos + 3) == "true" then
            pos = pos + 4
            return true
        elseif text:sub(pos, pos + 4) == "false" then
            pos = pos + 5
            return false
        elseif text:sub(pos, pos + 2) == "nil" then
            pos = pos + 3
            return nil
        else
            local num = text:match("^%-?%d+%.?%d*[eE]?%-?%d*", pos)
            if not num then error("неизвестное значение") end
            pos = pos + #num
            return tonumber(num)
        end
    end

    local top = {}
    while true do
        skipSpace()
        if pos > n then break end
        local name = text:match("^([%a_][%w_]*)%s*=", pos)
        if not name then
            local c = text:sub(pos, pos)
            if c == "," or c == ";" then
                pos = pos + 1
            else
                error("ожидалось имя переменной")
            end
        else
            pos = pos + #name
            while text:match("^%s", pos) do pos = pos + 1 end
            if text:sub(pos, pos) ~= "=" then error("ожидался =") end
            pos = pos + 1
            skipSpace()
            top[name] = parseValue()
        end
    end
    return top
end

function ns.ImportLegacySavedVars(code)
    if type(code) ~= "string" or code:match("%S") == nil then
        return false, "Вставьте содержимое файла CaniMaker2000.lua."
    end
    local ok, data = pcall(ParseSavedVars, code)
    if not ok or type(data) ~= "table" then
        return false, "Не удалось разобрать данные: это не файл сохранённых переменных."
    end

    CaniDB = CaniDB or {}
    CaniDB.Favorites = CaniDB.Favorites or {}
    CaniDB.AnimOverrides = CaniDB.AnimOverrides or {}
    CaniUserButtonsDB = CaniUserButtonsDB or {}

    local favCount, btnCount, ovCount = 0, 0, 0

    local function absorbFavorites(t)
        if type(t) ~= "table" then return end
        for k, v in pairs(t) do
            if type(k) == "number" then
                if v == true then
                    CaniDB.Favorites[k] = true
                    favCount = favCount + 1
                elseif tonumber(v) then
                    CaniDB.Favorites[tonumber(v)] = true
                    favCount = favCount + 1
                end
            elseif type(k) == "string" and tonumber(k) and v == true then
                CaniDB.Favorites[tonumber(k)] = true
                favCount = favCount + 1
            end
        end
    end

    local function absorbButtons(t)
        if type(t) ~= "table" then return end
        for id, entry in pairs(t) do
            id = tonumber(id)
            if id and type(entry) == "table" then
                local merged = CaniUserButtonsDB[id] or {}
                for race, text in pairs(entry) do
                    if type(text) == "string" or race == "__cat" then
                        if merged[race] == nil or race == "__cat" or merged[race] == "" then
                            merged[race] = text
                            btnCount = btnCount + 1
                        end
                    end
                end
                CaniUserButtonsDB[id] = merged
            elseif id and type(entry) == "string" and entry ~= "" then
                if CaniUserButtonsDB[id] == nil then
                    CaniUserButtonsDB[id] = { default = entry }
                    btnCount = btnCount + 1
                end
            end
        end
    end

    local function absorbOverrides(t)
        if type(t) ~= "table" then return end
        for id, races in pairs(t) do
            id = tonumber(id)
            if id and type(races) == "table" then
                CaniDB.AnimOverrides[id] = CaniDB.AnimOverrides[id] or {}
                for race, text in pairs(races) do
                    if type(text) == "string" and text ~= "" then
                        if (CaniDB.AnimOverrides[id][race] or "") == "" then
                            CaniDB.AnimOverrides[id][race] = text
                            ovCount = ovCount + 1
                        end
                    end
                end
            end
        end
    end

    for varName, value in pairs(data) do
        if type(value) == "table" then
            local lower = varName:lower()
            if varName == "CaniCharDB" then
                absorbFavorites(value)
            elseif varName == "CaniUserButtonsDB" then
                absorbButtons(value)
            elseif varName == "CaniDB" then
                if type(value.Favorites) == "table" then
                    absorbFavorites(value.Favorites)
                end
                if type(value.AnimOverrides) == "table" then
                    absorbOverrides(value.AnimOverrides)
                end
                absorbFavorites(value)
            elseif lower:find("fav") then
                absorbFavorites(value)
            end
        end
    end

    if favCount + btnCount + ovCount == 0 then
        return false, "В данных не найдено избранного, канимаций или переименований."
    end
    if ns.InvalidateDataCache then ns.InvalidateDataCache() end
    return true, ("избранное: %d, канимации: %d, переименования: %d"):format(favCount, btnCount, ovCount)
end
