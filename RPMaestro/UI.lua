local ns = RPMaestro

local mainFrame
local selectedCategory = "all"
local selectedTrack = nil
local searchPattern = ""
local categoryButtons = {}
local rowButtons = {}
local rowPool = {}

local CHECK_USE_TRP3, CHECK_MUTE, VOLUME_SLIDER

local COLOR_BG = { 0.13, 0.13, 0.17 }
local COLOR_BG_ALT = { 0.09, 0.09, 0.12 }
local COLOR_SELECTED = { 0.45, 0.34, 0.10 }
local COLOR_GOLD = { 1, 0.82, 0.25 }
local COLOR_TEXT = { 0.92, 0.92, 0.95 }

local CATEGORY_COLORS = {
    all = { 1, 0.82, 0.25 },
    battle = { 0.90, 0.30, 0.25 },
    dark = { 0.60, 0.40, 0.85 },
    scary = { 0.30, 0.75, 0.30 },
    epic = { 1.00, 0.60, 0.20 },
    tavern = { 0.90, 0.70, 0.35 },
    sad = { 0.40, 0.55, 0.90 },
    nature = { 0.40, 0.80, 0.40 },
    mystery = { 0.70, 0.45, 0.90 },
    romance = { 0.95, 0.50, 0.65 },
    city = { 0.55, 0.65, 0.80 },
    party = { 1.00, 0.90, 0.40 },
}

local function CategoryColor(id)
    return CATEGORY_COLORS[id] or COLOR_GOLD
end

local function MakeFlatButton(parent, width, height)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(width, height)
    btn:EnableMouse(true)
    btn:SetNormalFontObject("GameFontNormal")
    btn:SetHighlightFontObject("GameFontHighlight")
    btn:SetNormalTexture("Interface\\Buttons\\WHITE8X8")
    btn:GetNormalTexture():SetVertexColor(unpack(COLOR_BG))
    btn:SetHighlightTexture("Interface\\Buttons\\WHITE8X8", "ADD")
    local hl = btn:GetHighlightTexture()
    hl:SetVertexColor(1, 0.85, 0.4)
    hl:SetAlpha(0.18)
    btn.chip = btn:CreateTexture(nil, "ARTWORK")
    btn.chip:SetSize(12, 12)
    btn.chip:SetPoint("LEFT", 9, 0)
    btn.chip:SetTexture("Interface\\Buttons\\WHITE8X8")
    btn.label = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    btn.label:SetPoint("LEFT", 28, 0)
    btn.label:SetJustifyH("LEFT")
    return btn
end

local function SetFlatState(btn, bg, textColor)
    btn:GetNormalTexture():SetVertexColor(unpack(bg))
    if btn.label then
        btn.label:SetTextColor(unpack(textColor))
    end
end

local function TrackAllowed(cat, track)
    if selectedCategory ~= "all" and cat.id ~= selectedCategory then
        return false
    end
    if searchPattern ~= "" then
        if not track.title:lower():find(searchPattern, 1, true) then
            return false
        end
    end
    return true
end

local function MarkSelectedRow(btn)
    SetFlatState(btn, COLOR_SELECTED, COLOR_GOLD)
end

local function MarkNormalRow(btn, zebra)
    SetFlatState(btn, zebra and COLOR_BG or COLOR_BG_ALT, COLOR_TEXT)
end

local function AcquireRow(index)
    local btn = rowPool[index]
    if not btn then
        btn = MakeFlatButton(mainFrame.trackContent, 540, 28)
        btn:SetScript("OnClick", function(self)
            selectedTrack = self.track
            for _, b in ipairs(rowButtons) do
                MarkNormalRow(b, b.zebra)
            end
            MarkSelectedRow(self)
            if ns.UpdateStatus then ns.UpdateStatus() end
        end)
        rowPool[index] = btn
    end
    btn:Show()
    btn:ClearAllPoints()
    return btn
end

local function BuildTrackList()
    if not mainFrame then return end
    table.wipe(rowButtons)
    local content = mainFrame.trackContent
    local yOffset = -4
    local index = 0
    for _, cat in ipairs(ns.Categories) do
        for _, track in ipairs(cat.tracks) do
            if TrackAllowed(cat, track) then
                index = index + 1
                local btn = AcquireRow(index)
                btn:SetPoint("TOPLEFT", 0, yOffset)
                btn.track = track
                btn.zebra = index % 2 == 1
                btn.chip:SetVertexColor(unpack(CategoryColor(cat.id)))
                btn.label:SetText(track.title)
                if selectedTrack == track then
                    MarkSelectedRow(btn)
                else
                    MarkNormalRow(btn, btn.zebra)
                end
                tinsert(rowButtons, btn)
                yOffset = yOffset - 30
            end
        end
    end
    for i = index + 1, #rowPool do
        rowPool[i]:Hide()
    end
    content:SetHeight(math.max(1, -yOffset))
    if mainFrame.trackScroll then
        mainFrame.trackScroll:SetVerticalScroll(0)
    end
end

local function BuildCategoryList()
    for _, btn in ipairs(categoryButtons) do
        btn:Hide()
    end
    table.wipe(categoryButtons)

    local defs = { { id = "all", name = "Все треки" } }
    for _, cat in ipairs(ns.Categories) do
        tinsert(defs, cat)
    end

    local yOffset = 0
    for _, def in ipairs(defs) do
        local btn = MakeFlatButton(mainFrame, 190, 26)
        btn:SetPoint("TOPLEFT", 20, -76 - yOffset)
        btn.chip:SetVertexColor(unpack(CategoryColor(def.id)))
        btn.label:SetText(def.name)
        btn:SetScript("OnClick", function()
            selectedCategory = def.id
            for _, b in ipairs(categoryButtons) do
                SetFlatState(b, COLOR_BG, COLOR_TEXT)
            end
            SetFlatState(btn, COLOR_SELECTED, COLOR_GOLD)
            BuildTrackList()
        end)
        if def.id == selectedCategory then
            SetFlatState(btn, COLOR_SELECTED, COLOR_GOLD)
        else
            SetFlatState(btn, COLOR_BG, COLOR_TEXT)
        end
        tinsert(categoryButtons, btn)
        yOffset = yOffset + 30
    end
end

local function UpdateCheckboxes()
    CHECK_USE_TRP3:SetChecked(ns.Settings().useTRP3)
    CHECK_MUTE:SetChecked(ns.Settings().muteIncoming)
    VOLUME_SLIDER:SetValue(ns.Settings().volume or 0.8)
end

local function AddSectionLabel(text, parent, x, y)
    local label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    label:SetText(text)
    label:SetTextColor(0.7, 0.7, 0.75)
    return label
end

function ns.UpdateStatus()
    if not mainFrame then return end
    local line
    if ns.current then
        line = "|cffffd100Сейчас играет:|r " .. ns.current.title
    else
        line = "|cff888888Ничего не играет|r"
    end
    if ns.current and ns.report then
        local key = ns.current.key
        local okCount, missCount, missNames = 0, 0, nil
        if ns.report.ok[key] then
            for _ in pairs(ns.report.ok[key]) do okCount = okCount + 1 end
        end
        if ns.report.miss[key] then
            for name in pairs(ns.report.miss[key]) do
                missCount = missCount + 1
                missNames = missNames and (missNames .. ", " .. name) or name
            end
        end
        line = line .. "  |cff88bb88Услышали: " .. okCount .. "|r  |cffff8080Нет трека: " .. missCount .. "|r"
        if missNames then
            line = line .. " |cffff8080(" .. missNames .. ")|r"
        end
    end
    mainFrame.statusText:SetText(line)
end

function ns.RefreshUI()
    if not mainFrame then return end
    UpdateCheckboxes()
    BuildTrackList()
    ns.UpdateStatus()
end

local function CreateUI()
    if mainFrame then return end
    local backdrop = BackdropTemplateMixin and "BackdropTemplate" or nil
    local f = CreateFrame("Frame", "RPMaestroMainFrame", UIParent, backdrop)
    f:SetSize(820, 560)
    f:SetPoint("CENTER")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetFrameStrata("HIGH")
    f:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        tile = false, edgeSize = 2,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    f:SetBackdropColor(0.05, 0.05, 0.07, 0.96)
    f:SetBackdropBorderColor(0.75, 0.6, 0.2, 0.9)
    tinsert(UISpecialFrames, "RPMaestroMainFrame")

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -16)
    title:SetText("RP Maestro")
    title:SetTextColor(unpack(COLOR_GOLD))

    local subtitle = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    subtitle:SetPoint("TOP", 0, -36)
    subtitle:SetText("пульт игрового мастера")
    subtitle:SetTextColor(0.65, 0.65, 0.7)

    local divider = f:CreateTexture(nil, "ARTWORK")
    divider:SetTexture("Interface\\Buttons\\WHITE8X8")
    divider:SetSize(780, 1)
    divider:SetPoint("TOP", 0, -52)
    divider:SetVertexColor(0.75, 0.6, 0.2, 0.55)

    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -6, -6)

    AddSectionLabel("Категории", f, 20, -62)
    AddSectionLabel("Треки", f, 230, -62)

    local search = CreateFrame("EditBox", "RPMaestroSearchBox", f, "SearchBoxTemplate")
    search:SetSize(280, 24)
    search:SetPoint("TOPRIGHT", -24, -66)
    search:SetAutoFocus(false)
    search:SetScript("OnTextChanged", function(self)
        SearchBoxTemplate_OnTextChanged(self)
        searchPattern = self:GetText():lower()
        BuildTrackList()
    end)

    local scroll = CreateFrame("ScrollFrame", "RPMaestroScrollFrame", f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 230, -96)
    scroll:SetSize(566, 326)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(540, 1)
    scroll:SetScrollChild(content)
    f.trackScroll = scroll
    f.trackContent = content

    local playRaid = CreateFrame("Button", "RPMaestroPlayRaidButton", f, "UIPanelButtonTemplate")
    playRaid:SetSize(150, 30)
    playRaid:SetPoint("TOPLEFT", 230, -436)
    playRaid:SetText("Играть в рейде")
    playRaid:SetScript("OnClick", function()
        if not selectedTrack then
            ns.Print("Сначала выберите трек в списке.")
            return
        end
        ns.PlayTrack(selectedTrack)
        ns.BroadcastPlay(selectedTrack)
    end)

    local playLocal = CreateFrame("Button", "RPMaestroPlayLocalButton", f, "UIPanelButtonTemplate")
    playLocal:SetSize(160, 30)
    playLocal:SetPoint("LEFT", playRaid, "RIGHT", 10, 0)
    playLocal:SetText("Проверить локально")
    playLocal:SetScript("OnClick", function()
        if not selectedTrack then
            ns.Print("Сначала выберите трек в списке.")
            return
        end
        ns.PlayTrack(selectedTrack)
    end)

    local stop = CreateFrame("Button", "RPMaestroStopButton", f, "UIPanelButtonTemplate")
    stop:SetSize(80, 30)
    stop:SetPoint("LEFT", playLocal, "RIGHT", 10, 0)
    stop:SetText("Стоп")
    stop:SetScript("OnClick", function()
        ns.StopPlayback()
        ns.BroadcastStop()
    end)

    VOLUME_SLIDER = CreateFrame("Slider", "RPMaestroVolumeSlider", f, "OptionsSliderTemplate")
    VOLUME_SLIDER:SetSize(140, 16)
    VOLUME_SLIDER:SetPoint("TOPRIGHT", -24, -446)
    VOLUME_SLIDER:SetMinMaxValues(0, 1)
    VOLUME_SLIDER:SetValueStep(0.05)
    VOLUME_SLIDER:SetObeyStepOnDrag(true)
    _G["RPMaestroVolumeSliderLow"]:SetText("тихо")
    _G["RPMaestroVolumeSliderHigh"]:SetText("громко")
    _G["RPMaestroVolumeSliderText"]:SetText("Громкость")

    CHECK_USE_TRP3 = CreateFrame("CheckButton", "RPMaestroCheckTRP3", f, "UICheckButtonTemplate")
    CHECK_USE_TRP3:SetPoint("TOPLEFT", 20, -446)
    _G["RPMaestroCheckTRP3Text"]:SetText("Играть через Total RP 3")
    _G["RPMaestroCheckTRP3Text"]:SetFontObject("GameFontNormalSmall")

    CHECK_MUTE = CreateFrame("CheckButton", "RPMaestroCheckMute", f, "UICheckButtonTemplate")
    CHECK_MUTE:SetPoint("TOPLEFT", 20, -476)
    _G["RPMaestroCheckMuteText"]:SetText("Заглушить входящую музыку")
    _G["RPMaestroCheckMuteText"]:SetFontObject("GameFontNormalSmall")

    CHECK_USE_TRP3:SetScript("OnClick", function(self)
        ns.Settings().useTRP3 = self:GetChecked() and true or false
    end)
    CHECK_MUTE:SetScript("OnClick", function(self)
        ns.Settings().muteIncoming = self:GetChecked() and true or false
    end)
    VOLUME_SLIDER:SetScript("OnValueChanged", function(_, value)
        ns.Settings().volume = value
    end)

    local status = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    status:SetPoint("BOTTOMLEFT", 230, 16)
    status:SetPoint("BOTTOMRIGHT", -24, 16)
    status:SetJustifyH("LEFT")
    f.statusText = status

    mainFrame = f
    BuildCategoryList()
    UpdateCheckboxes()
    ns.UpdateStatus()
end

function ns.ToggleUI()
    if mainFrame and mainFrame:IsShown() then
        mainFrame:Hide()
    else
        CreateUI()
        mainFrame:Show()
        ns.RefreshUI()
    end
end
