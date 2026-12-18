local ns = RPMaestro

local mainFrame
local selectedCategory = "all"
local selectedTrack = nil
local searchPattern = ""
local categoryButtons = {}
local rowButtons = {}

local CHECK_USE_TRP3, CHECK_MUTE, VOLUME_SLIDER

local function TrackAllowed(cat, track)
    if selectedCategory ~= "all" and cat.id ~= selectedCategory then
        return false
    end
    if searchPattern ~= "" then
        local title = track.title:lower()
        if not title:find(searchPattern, 1, true) then
            return false
        end
    end
    return true
end

local function BuildTrackList()
    if not mainFrame then return end
    table.wipe(rowButtons)
    local content = mainFrame.trackContent
    local yOffset = -4
    for _, cat in ipairs(ns.Categories) do
        for _, track in ipairs(cat.tracks) do
            if TrackAllowed(cat, track) then
                local btn = CreateFrame("Button", nil, content)
                btn:SetSize(530, 26)
                btn:SetPoint("TOPLEFT", 0, yOffset)
                btn:SetNormalFontObject("GameFontNormal")
                btn:SetHighlightFontObject("GameFontHighlight")
                btn:SetText(track.title)
                btn:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
                btn:GetHighlightTexture():SetAlpha(0.4)
                btn:SetScript("OnClick", function()
                    selectedTrack = track
                    for _, b in ipairs(rowButtons) do
                        b:GetFontString():SetTextColor(1, 1, 1)
                    end
                    btn:GetFontString():SetTextColor(1, 0.82, 0)
                    if ns.UpdateStatus then ns.UpdateStatus() end
                end)
                btn.track = track
                tinsert(rowButtons, btn)
                yOffset = yOffset - 28
            end
        end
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

    local defs = { { id = "all", name = "Все треки", icon = "Interface\\Icons\\INV_Misc_Drum_01" } }
    for _, cat in ipairs(ns.Categories) do
        tinsert(defs, cat)
    end

    local yOffset = 0
    for i, def in ipairs(defs) do
        local btn = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
        btn:SetSize(176, 26)
        btn:SetPoint("TOPLEFT", 24, -95 - yOffset)
        btn:SetText(def.name)
        btn:SetScript("OnClick", function()
            selectedCategory = def.id
            for _, b in ipairs(categoryButtons) do
                b:SetEnabled(true)
            end
            btn:Disable()
            BuildTrackList()
        end)
        if def.id == selectedCategory then
            btn:Disable()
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

function ns.UpdateStatus()
    if not mainFrame then return end
    local line
    if ns.current then
        line = "Сейчас играет: |cffffd100" .. ns.current.title .. "|r"
    else
        line = "Ничего не играет"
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
        line = line .. "  |  Услышали: " .. okCount .. "  Нет трека: " .. missCount
        if missNames then
            line = line .. " (" .. missNames .. ")"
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
    f:SetSize(800, 540)
    f:SetPoint("CENTER")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetFrameStrata("HIGH")
    f:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 11, right = 12, top = 12, bottom = 11 },
    })
    tinsert(UISpecialFrames, "RPMaestroMainFrame")

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -18)
    title:SetText("RP Maestro — пульт игрового мастера")

    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -8, -8)

    local search = CreateFrame("EditBox", nil, f, "SearchBoxTemplate")
    search:SetSize(280, 24)
    search:SetPoint("TOPLEFT", 220, -38)
    search:SetAutoFocus(false)
    search:SetScript("OnTextChanged", function(self)
        SearchBoxTemplate_OnTextChanged(self)
        searchPattern = self:GetText():lower()
        BuildTrackList()
    end)

    local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 220, -70)
    scroll:SetSize(552, 330)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(530, 1)
    scroll:SetScrollChild(content)
    f.trackScroll = scroll
    f.trackContent = content

    local playRaid = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    playRaid:SetSize(150, 30)
    playRaid:SetPoint("TOPLEFT", 220, -415)
    playRaid:SetText("Играть в рейде")
    playRaid:SetScript("OnClick", function()
        if not selectedTrack then
            ns.Print("Сначала выберите трек в списке.")
            return
        end
        ns.PlayTrack(selectedTrack)
        ns.BroadcastPlay(selectedTrack)
    end)

    local playLocal = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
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

    local stop = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    stop:SetSize(90, 30)
    stop:SetPoint("LEFT", playLocal, "RIGHT", 10, 0)
    stop:SetText("Стоп")
    stop:SetScript("OnClick", function()
        ns.StopPlayback()
        ns.BroadcastStop()
    end)

    VOLUME_SLIDER = CreateFrame("Slider", "RPMaestroVolumeSlider", f, "OptionsSliderTemplate")
    VOLUME_SLIDER:SetSize(140, 16)
    VOLUME_SLIDER:SetPoint("TOPLEFT", 636, -418)
    VOLUME_SLIDER:SetMinMaxValues(0, 1)
    VOLUME_SLIDER:SetValueStep(0.05)
    VOLUME_SLIDER:SetObeyStepOnDrag(true)
    _G["RPMaestroVolumeSliderLow"]:SetText("тихо")
    _G["RPMaestroVolumeSliderHigh"]:SetText("громко")
    _G["RPMaestroVolumeSliderText"]:SetText("Громкость")
    VOLUME_SLIDER:SetScript("OnValueChanged", function(_, value)
        ns.Settings().volume = value
    end)

    CHECK_USE_TRP3 = CreateFrame("CheckButton", "RPMaestroCheckTRP3", f, "UICheckButtonTemplate")
    CHECK_USE_TRP3:SetPoint("TOPLEFT", 220, -452)
    _G["RPMaestroCheckTRP3Text"]:SetText("Использовать Total RP 3")
    _G["RPMaestroCheckTRP3Text"]:SetFontObject("GameFontNormalSmall")
    CHECK_USE_TRP3:SetScript("OnClick", function(self)
        ns.Settings().useTRP3 = self:GetChecked() and true or false
    end)

    CHECK_MUTE = CreateFrame("CheckButton", "RPMaestroCheckMute", f, "UICheckButtonTemplate")
    CHECK_MUTE:SetPoint("LEFT", CHECK_USE_TRP3, "RIGHT", 20, 0)
    _G["RPMaestroCheckMuteText"]:SetText("Заглушить входящую музыку")
    _G["RPMaestroCheckMuteText"]:SetFontObject("GameFontNormalSmall")
    CHECK_MUTE:SetScript("OnClick", function(self)
        ns.Settings().muteIncoming = self:GetChecked() and true or false
    end)

    local status = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    status:SetPoint("BOTTOMLEFT", 220, 16)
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
