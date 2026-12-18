local ns = CaniMaster

local mainFrame
local selectedRace = "all"
local selectedSubcat = "all"
local favoritesOnly = false
local searchPattern = ""

local raceTabs = {}
local subcatButtons = {}

local CHECK_FAV, ADD_FRAME, EDIT_FRAME, PROFILE_FRAME, INFO_FRAME, SCALE_FRAME

local MAX_ROWS = 14
local ROW_HEIGHT = 28

local scrollOffset = 0
local listFrame, scrollTrack, scrollThumb

local TAB_ROW_H = 24
local TAB_GAP_X = 6
local TAB_GAP_Y = 5
local TAB_PAD_X = 26

local COLOR_TEXT = { 0.93, 0.90, 0.89 }
local COLOR_DIM = { 0.58, 0.52, 0.52 }
local COLOR_GOLD = { 1, 0.84, 0.3 }
local COLOR_ACCENT = { 0.62, 0.34, 0.30 }
local COLOR_ACCENT_HI = { 0.95, 0.72, 0.68 }
local COLOR_ACCENT_SOFT = { 0.78, 0.50, 0.46 }
local COLOR_ROW = { 0.105, 0.085, 0.09 }
local COLOR_ROW_ALT = { 0.145, 0.115, 0.12 }
local COLOR_ROW_SEL = { 0.34, 0.20, 0.18 }
local COLOR_TAB = { 0.10, 0.085, 0.09 }
local COLOR_TAB_BORDER = { 0.30, 0.22, 0.21 }

local function RGBA(c, a)
    return c[1], c[2], c[3], a
end

local allData = {}
local filteredData = {}

local function GetSubcatColor(catId)
    local c = ns.SubcategoryById(catId)
    if c then return unpack(c.color) end
    return 0.7, 0.7, 0.7
end

local function ResolveDisplayName(id, entry, raceKey)
    raceKey = raceKey or "all"
    local override = CaniDB and CaniDB.AnimOverrides and CaniDB.AnimOverrides[id]
    if override then
        if raceKey ~= "all" and override[raceKey] then
            return override[raceKey]
        end
        if override["default"] then
            return override["default"]
        end
    end
    local user = CaniUserButtonsDB and CaniUserButtonsDB[id]
    if type(user) == "table" then
        if raceKey ~= "all" and type(user[raceKey]) == "string" then
            return user[raceKey]
        end
        if type(user["default"]) == "string" then
            return user["default"]
        end
    end
    if entry then
        if raceKey ~= "all" and entry.raceNames[raceKey] then
            return entry.raceNames[raceKey]
        end
        return entry.name
    end
    return "Канимация " .. id
end

ns.ResolveDisplayName = ResolveDisplayName

local dataVersion = 0
local builtRace, builtVersion

ns.InvalidateDataCache = function()
    dataVersion = dataVersion + 1
end

local function BuildData()
    if builtRace == selectedRace and builtVersion == dataVersion then
        return
    end
    builtRace = selectedRace
    builtVersion = dataVersion
    table.wipe(allData)
    local idSet = {}
    for id in pairs(ns.AnimDB) do
        idSet[id] = true
    end
    if type(CaniUserButtonsDB) == "table" then
        for id, data in pairs(CaniUserButtonsDB) do
            if type(data) == "table" then
                idSet[tonumber(id) or -1] = true
            end
        end
    end
    local ids = {}
    for id in pairs(idSet) do
        if id > 0 then
            ids[#ids + 1] = id
        end
    end
    table.sort(ids)
    for _, id in ipairs(ids) do
        local entry = ns.AnimDB[id]
        local name = ResolveDisplayName(id, entry, selectedRace)
        local custom = ns.IsCustom(id)
        local raceBound = entry ~= nil and next(entry.raceNames) ~= nil
        local fit = true
        if selectedRace ~= "all" and raceBound and not entry.raceNames[selectedRace] then
            fit = false
        end
        allData[#allData + 1] = {
            id = id,
            entry = entry,
            name = name,
            custom = custom,
            fit = fit,
            sortKey = name:lower(),
            searchKey = ns.LowerRuCached(name) .. " " .. id .. " " .. (entry and entry.note and ns.LowerRuCached(entry.note) or ""),
        }
    end
    table.sort(allData, function(a, b)
        if a.fit ~= b.fit then
            return a.fit
        end
        return a.sortKey < b.sortKey
    end)
end

local function MatchSubcat(item)
    if selectedSubcat == "all" then
        return true
    end
    if selectedSubcat == "favorites" then
        return ns.IsFavorite(item.id)
    end
    if selectedSubcat == "mine" then
        return item.custom
    end
    local entry = item.entry
    if not entry then
        return false
    end
    local userCat = item.custom and CaniUserButtonsDB[item.id] and CaniUserButtonsDB[item.id]["__cat"]
    if userCat == selectedSubcat then
        return true
    end
    for _, c in ipairs(entry.cats) do
        if c == selectedSubcat then
            return true
        end
    end
    return false
end

local function FilterData()
    table.wipe(filteredData)
    for _, item in ipairs(allData) do
        local ok = MatchSubcat(item)
        if ok and favoritesOnly and not ns.IsFavorite(item.id) then
            ok = false
        end
        if ok and searchPattern ~= "" then
            if not item.searchKey:find(searchPattern, 1, true) then
                ok = false
            end
        end
        if ok and selectedRace ~= "all" then
            if not item.fit or ns.IsRaceHidden(selectedRace, item.id) then
                ok = false
            end
        end
        if ok then
            filteredData[#filteredData + 1] = item
        end
    end
end

local function UpdateStatus()
    if not mainFrame then return end
    if ns.currentId then
        local entry = ns.AnimDB[ns.currentId]
        local name = ResolveDisplayName(ns.currentId, entry, "all")
        mainFrame.statusText:SetText(("Сейчас: .cani t %d — %s"):format(ns.currentId, name))
    else
        mainFrame.statusText:SetText(("Показано: %d из %d"):format(#filteredData, #allData))
    end
end

ns.UpdateStatus = UpdateStatus

local function UpdateFavVisual()
    if not CHECK_FAV then return end
    if favoritesOnly then
        CHECK_FAV:SetBackdropColor(unpack(COLOR_ROW_SEL))
        CHECK_FAV:SetBackdropBorderColor(0.72, 0.42, 0.38, 1)
        CHECK_FAV.dot:Show()
        CHECK_FAV.label:SetTextColor(unpack(COLOR_ACCENT_HI))
    else
        CHECK_FAV:SetBackdropColor(RGBA(COLOR_TAB, 0.95))
        CHECK_FAV:SetBackdropBorderColor(RGBA(COLOR_TAB_BORDER, 0.9))
        CHECK_FAV.dot:Hide()
        CHECK_FAV.label:SetTextColor(unpack(COLOR_TEXT))
    end
end

local function RefreshList()
    BuildData()
    FilterData()
    if mainFrame.UpdateList then
        mainFrame.UpdateList()
    end
    UpdateStatus()
end

ns.RefreshUI = function()
    if not mainFrame then return end
    UpdateFavVisual()
    RefreshList()
end

local function MarkSelectedRow(btn)
    btn:GetNormalTexture():SetVertexColor(unpack(COLOR_ROW_SEL))
    btn.label:SetTextColor(unpack(COLOR_ACCENT_HI))
end

local function MarkNormalRow(btn)
    local item = btn.item
    if not item then return end
    local playing = (ns.currentId == item.id)
    if playing then
        btn:GetNormalTexture():SetVertexColor(unpack(COLOR_ROW_SEL))
        btn.label:SetTextColor(unpack(COLOR_ACCENT_HI))
        return
    end
    btn:GetNormalTexture():SetVertexColor(unpack(btn.zebra and COLOR_ROW or COLOR_ROW_ALT))
    if item.fit then
        btn.label:SetTextColor(unpack(COLOR_TEXT))
    else
        btn.label:SetTextColor(unpack(COLOR_DIM))
    end
end

local function ShowRowTooltip(btn)
    local item = btn.item
    if not item then return end
    GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    GameTooltip:AddLine(("%s"):format(item.name), 1, 0.84, 0.3)
    GameTooltip:AddLine(("ID: %d"):format(item.id), 1, 1, 1)
    if item.entry and next(item.entry.raceNames) then
        local names = {}
        for key in pairs(item.entry.raceNames) do
            local r = ns.RaceByKey(key)
            names[#names + 1] = r and r.name or key
        end
        table.sort(names)
        GameTooltip:AddLine("Расы: " .. table.concat(names, ", "), 0.7, 0.8, 1)
    end
    if item.entry and item.entry.note then
        GameTooltip:AddLine(item.entry.note, 0.8, 0.8, 0.8)
    end
    if not item.fit then
        GameTooltip:AddLine("Задокументирована для другой расы — на вашей может выглядеть иначе или не сработать.", 1, 0.6, 0.4)
    end
    if selectedRace == "all" then
        local hiddenFor = {}
        for _, r in ipairs(ns.RACES) do
            if ns.IsRaceHidden(r.key, item.id) then
                hiddenFor[#hiddenFor + 1] = r.name
            end
        end
        if #hiddenFor > 0 then
            GameTooltip:AddLine("Скрыта во вкладках: " .. table.concat(hiddenFor, ", "), 1, 0.5, 0.5)
        end
    end
    if item.custom then
        GameTooltip:AddLine("Пользовательская канимация", 0.4, 0.9, 0.8)
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(".cani t " .. item.id, 0.6, 0.8, 1)
    GameTooltip:AddLine("ЛКМ — включить/выключить", 0.55, 0.55, 0.55)
    GameTooltip:AddLine("ПКМ — меню", 0.55, 0.55, 0.55)
    GameTooltip:Show()
end

local function ShowRowMenu(btn)
    local item = btn.item
    if not item then return end
    local isFav = ns.IsFavorite(item.id)
    local menu = {
        { text = ".cani t " .. item.id, isTitle = true, notCheckable = true },
        { text = isFav and "|cffff6060Убрать из избранного|r" or "|cffffd100В избранное|r", notCheckable = true,
          func = function()
              ns.ToggleFavorite(item.id)
              RefreshList()
          end },
        { text = "Редактировать название", notCheckable = true,
          func = function() EDIT_FRAME:Open(item.id, ResolveDisplayName(item.id, item.entry, "all")) end },
        { text = "Скопировать команду", notCheckable = true,
          func = function() ns.CopyAnimCommand(item.id) end },
    }
    if selectedRace ~= "all" then
        local race = ns.RaceByKey(selectedRace)
        local raceName = race and race.name or selectedRace
        if ns.IsRaceHidden(selectedRace, item.id) then
            menu[#menu + 1] = { text = "|cff7ddf7eВернуть: работает на «" .. raceName .. "»|r", notCheckable = true,
                func = function()
                    ns.ToggleRaceHidden(selectedRace, item.id)
                    RefreshList()
                end }
        else
            menu[#menu + 1] = { text = "|cffff8080Скрыть: не работает на «" .. raceName .. "»|r", notCheckable = true,
                func = function()
                    ns.ToggleRaceHidden(selectedRace, item.id)
                    RefreshList()
                end }
        end
    end
    menu[#menu + 1] = { text = "|cffff4040Удалить из моих|r", notCheckable = true,
          func = function()
              if item.custom then
                  CaniUserButtonsDB[item.id] = nil
                  ns.Print("Удалено: " .. item.id)
                  ns.InvalidateDataCache()
                  RefreshList()
              end
          end },
        { text = "|cff888888Отмена|r", notCheckable = true, func = function() end },
    EasyMenu(menu, mainFrame.contextMenu, "cursor", 0, 0, "MENU")
end

local function CreateRowButtons(f, scroll)
    f.buttons = {}
    for i = 1, MAX_ROWS do
        local btn = CreateFrame("Button", nil, f)
        btn:SetHeight(ROW_HEIGHT)
        btn:EnableMouse(true)
        btn:SetPoint("LEFT", scroll, "LEFT", 4, 0)
        btn:SetPoint("RIGHT", scroll, "RIGHT", -6, 0)
        if i == 1 then
            btn:SetPoint("TOP", scroll, "TOP", 0, -2)
        else
            btn:SetPoint("TOP", f.buttons[i - 1], "BOTTOM", 0, -1)
        end
        btn:SetNormalTexture("Interface\\Buttons\\WHITE8X8")
        btn:SetHighlightTexture("Interface\\Buttons\\WHITE8X8", "ADD")
        btn:GetHighlightTexture():SetVertexColor(unpack(COLOR_ACCENT_SOFT))
        btn:GetHighlightTexture():SetAlpha(0.14)

        btn.chip = btn:CreateTexture(nil, "ARTWORK")
        btn.chip:SetSize(12, 12)
        btn.chip:SetPoint("LEFT", 8, 0)
        btn.chip:SetTexture("Interface\\Buttons\\WHITE8X8")

        btn.favMark = btn:CreateTexture(nil, "OVERLAY")
        btn.favMark:SetSize(10, 10)
        btn.favMark:SetPoint("RIGHT", -64, 0)
        btn.favMark:SetTexture("Interface\\Buttons\\WHITE8X8")
        btn.favMark:SetVertexColor(1, 0.84, 0.3)
        btn.favMark:Hide()

        btn.label = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        btn.label:SetPoint("LEFT", 26, 0)
        btn.label:SetJustifyH("LEFT")

        btn.idLabel = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        btn.idLabel:SetPoint("RIGHT", -8, 0)
        btn.idLabel:SetTextColor(0.62, 0.55, 0.55)

        btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        btn:EnableMouseWheel(true)
        btn:SetScript("OnMouseWheel", function(_, delta)
            if mainFrame and mainFrame.ScrollByRows then
                mainFrame.ScrollByRows(-delta * 3)
            end
        end)
        btn:SetScript("OnClick", function(self, mouseButton)
            if not self.item then return end
            if mouseButton == "LeftButton" then
                ns.PlayAnim(self.item.id)
            else
                ShowRowMenu(self)
            end
        end)
        btn:SetScript("OnEnter", ShowRowTooltip)
        btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

        f.buttons[i] = btn
    end
end

local function VisibleRows()
    if not listFrame then return MAX_ROWS end
    return math.max(6, math.min(MAX_ROWS, math.floor(listFrame:GetHeight() / (ROW_HEIGHT + 1))))
end

local function MaxOffset()
    return math.max(0, #filteredData - VisibleRows())
end

local function UpdateThumb()
    if not scrollTrack or not scrollThumb then return end
    local total = #filteredData
    local visible = VisibleRows()
    if total <= visible then
        scrollTrack:Hide()
        return
    end
    scrollTrack:Show()
    scrollTrack:SetHeight(visible * (ROW_HEIGHT + 1) + 2)
    local trackH = scrollTrack:GetHeight()
    if trackH <= 0 then return end
    local thumbH = math.max(24, math.floor(trackH * visible / total + 0.5))
    scrollThumb:SetHeight(thumbH)
    local maxTravel = math.max(1, trackH - thumbH)
    local maxOffset = total - visible
    local ratio = maxOffset > 0 and math.min(1, scrollOffset / maxOffset) or 0
    scrollThumb:SetPoint("TOP", scrollTrack, "TOP", 0, -math.floor(ratio * maxTravel + 0.5))
end

local function FitLabel(label, text, maxWidth)
    label:SetText(text)
    if label:GetStringWidth() <= maxWidth then return end
    local count = 0
    for _ in text:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        count = count + 1
    end
    local lo, hi = 0, count
    while lo < hi do
        local mid = math.floor((lo + hi + 1) / 2)
        label:SetText(ns.TruncateUtf8(text, mid))
        if label:GetStringWidth() <= maxWidth then
            lo = mid
        else
            hi = mid - 1
        end
    end
    label:SetText(ns.TruncateUtf8(text, lo))
end

local function UpdateList()
    if not mainFrame then return end
    scrollOffset = math.max(0, math.min(MaxOffset(), scrollOffset))
    local total = #filteredData
    local visible = VisibleRows()
    for i = 1, MAX_ROWS do
        local btn = mainFrame.buttons[i]
        local index = scrollOffset + i
        if i <= visible and index <= total then
            local item = filteredData[index]
            btn.item = item
            btn.zebra = (index % 2 == 1)
            local catId = "mine"
            if item.entry and item.entry.cats[1] then
                catId = item.entry.cats[1]
            else
                local userCat = item.custom and CaniUserButtonsDB[item.id] and CaniUserButtonsDB[item.id]["__cat"]
                if userCat and ns.SubcategoryById(userCat) then
                    catId = userCat
                end
            end
            btn.chip:SetVertexColor(GetSubcatColor(catId))
            btn.favMark:SetShown(ns.IsFavorite(item.id))
            FitLabel(btn.label, item.name, btn:GetWidth() - 26 - 84)
            btn.idLabel:SetText(item.id)
            MarkNormalRow(btn)
            btn:Show()
        else
            btn.item = nil
            btn:Hide()
        end
    end
    UpdateThumb()
end

local function ScrollByRows(rows)
    scrollOffset = math.max(0, math.min(MaxOffset(), scrollOffset + rows))
    UpdateList()
end

local function ScrollToTop()
    scrollOffset = 0
    UpdateList()
end

local function ApplyTabVisual(tab, selected)
    tab.selected = selected
    if selected then
        tab.bg:SetVertexColor(0.32, 0.18, 0.16, 0.95)
        tab.border:SetVertexColor(0.72, 0.42, 0.38, 0.95)
        tab.label:SetTextColor(unpack(COLOR_ACCENT_HI))
    else
        tab.bg:SetVertexColor(RGBA(COLOR_TAB, 0.9))
        tab.border:SetVertexColor(RGBA(COLOR_TAB_BORDER, 0.8))
        tab.label:SetTextColor(0.80, 0.74, 0.73)
    end
    if tab.dot then
        tab.dot:SetShown(tab.isPlayerRace)
    end
end

local function BuildRaceTabs()
    local defs = { { key = "all", name = "Все расы" } }
    for _, r in ipairs(ns.RACES) do
        defs[#defs + 1] = r
    end
    for _, tab in ipairs(raceTabs) do
        tab:Hide()
    end
    table.wipe(raceTabs)
    local playerKey = ns.GetPlayerRaceKey()
    local left, right = 18, 862
    local availW = right - left

    local tabs = {}
    for _, def in ipairs(defs) do
        local tab = CreateFrame("Button", nil, mainFrame)
        tab.border = tab:CreateTexture(nil, "BACKGROUND")
        tab.border:SetTexture("Interface\\Buttons\\WHITE8X8")
        tab.border:SetAllPoints()
        tab.bg = tab:CreateTexture(nil, "BACKGROUND")
        tab.bg:SetTexture("Interface\\Buttons\\WHITE8X8")
        tab.bg:SetPoint("TOPLEFT", 1, -1)
        tab.bg:SetPoint("BOTTOMRIGHT", -1, 1)
        tab.label = tab:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        tab.label:SetPoint("CENTER")
        tab.label:SetText(def.name)
        local width = math.max(56, tab.label:GetStringWidth() + TAB_PAD_X)
        tab:SetSize(width, TAB_ROW_H)
        tab:SetHighlightTexture("Interface\\Buttons\\WHITE8X8", "ADD")
        tab:GetHighlightTexture():SetVertexColor(unpack(COLOR_ACCENT_SOFT))
        tab:GetHighlightTexture():SetAlpha(0.14)
        tab.isPlayerRace = (def.key == playerKey)
        if tab.isPlayerRace then
            tab.dot = tab:CreateTexture(nil, "OVERLAY")
            tab.dot:SetSize(5, 5)
            tab.dot:SetPoint("RIGHT", -8, 0)
            tab.dot:SetTexture("Interface\\Buttons\\WHITE8X8")
            tab.dot:SetVertexColor(unpack(COLOR_ACCENT_SOFT))
        end
        tab:SetScript("OnClick", function()
            selectedRace = def.key
            for _, t in ipairs(raceTabs) do
                ApplyTabVisual(t, t == tab)
            end
            mainFrame.ScrollToTop()
            RefreshList()
        end)
        tab:SetScript("OnEnter", function(self)
            if not self.selected then
                self.bg:SetVertexColor(0.16, 0.115, 0.115, 0.95)
            end
        end)
        tab:SetScript("OnLeave", function(self)
            if not self.selected then
                self.bg:SetVertexColor(RGBA(COLOR_TAB, 0.9))
            end
        end)
        ApplyTabVisual(tab, def.key == selectedRace)
        raceTabs[#raceTabs + 1] = tab
        tabs[#tabs + 1] = tab
    end

    local rows = {}
    local row, rowW = {}, 0
    for i, tab in ipairs(tabs) do
        local w = tab:GetWidth()
        local add = row[1] and (TAB_GAP_X + w) or w
        if row[1] and rowW + add > availW then
            rows[#rows + 1] = row
            row, rowW = {}, 0
            add = w
        end
        row[#row + 1] = i
        rowW = rowW + add
    end
    if row[1] then
        rows[#rows + 1] = row
    end

    local y = -56
    for _, rowIdx in ipairs(rows) do
        local total = 0
        for n, i in ipairs(rowIdx) do
            total = total + tabs[i]:GetWidth() + (n > 1 and TAB_GAP_X or 0)
        end
        local px = left + math.floor((availW - total) / 2 + 0.5)
        for _, i in ipairs(rowIdx) do
            tabs[i]:SetPoint("TOPLEFT", px, y)
            px = px + tabs[i]:GetWidth() + TAB_GAP_X
        end
        y = y - TAB_ROW_H - TAB_GAP_Y
    end
    return y + TAB_GAP_Y
end

local function BuildSubcatButtons(startY)
    startY = startY or -138
    for _, btn in ipairs(subcatButtons) do
        btn:Hide()
    end
    table.wipe(subcatButtons)
    local yOffset = 0
    for _, cat in ipairs(ns.SUBCATEGORIES) do
        local btn = CreateFrame("Button", nil, mainFrame)
        btn:SetSize(200, 28)
        btn:SetPoint("TOPLEFT", 24, startY - yOffset)
        btn:EnableMouse(true)
        btn:SetNormalTexture("Interface\\Buttons\\WHITE8X8")
        btn:SetHighlightTexture("Interface\\Buttons\\WHITE8X8", "ADD")
        btn:GetHighlightTexture():SetVertexColor(unpack(COLOR_ACCENT_SOFT))
        btn:GetHighlightTexture():SetAlpha(0.14)
        btn.bar = btn:CreateTexture(nil, "ARTWORK")
        btn.bar:SetSize(4, 20)
        btn.bar:SetPoint("LEFT", 6, 0)
        btn.bar:SetTexture("Interface\\Buttons\\WHITE8X8")
        btn.bar:SetVertexColor(unpack(cat.color))
        btn.label = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        btn.label:SetPoint("LEFT", 18, 0)
        btn.label:SetText(cat.name)
        btn:SetScript("OnClick", function()
            selectedSubcat = cat.id
            for _, b in ipairs(subcatButtons) do
                b.active = false
                b:GetNormalTexture():SetVertexColor(unpack(COLOR_TAB))
                b.label:SetTextColor(unpack(COLOR_TEXT))
            end
            btn.active = true
            btn:GetNormalTexture():SetVertexColor(unpack(COLOR_ROW_SEL))
            btn.label:SetTextColor(unpack(COLOR_ACCENT_HI))
            mainFrame.ScrollToTop()
            RefreshList()
        end)
        btn:SetScript("OnEnter", function(self)
            if not self.active then
                self:GetNormalTexture():SetVertexColor(0.16, 0.12, 0.12)
            end
        end)
        btn:SetScript("OnLeave", function(self)
            if not self.active then
                self:GetNormalTexture():SetVertexColor(unpack(COLOR_TAB))
            end
        end)
        btn.active = (cat.id == selectedSubcat)
        if cat.id == selectedSubcat then
            btn:GetNormalTexture():SetVertexColor(unpack(COLOR_ROW_SEL))
            btn.label:SetTextColor(unpack(COLOR_ACCENT_HI))
        else
            btn:GetNormalTexture():SetVertexColor(unpack(COLOR_TAB))
            btn.label:SetTextColor(unpack(COLOR_TEXT))
        end
        subcatButtons[#subcatButtons + 1] = btn
        yOffset = yOffset + 31
    end
end

local function MakeOrnateFrame(name, width, height, title)
    local f = CreateFrame("Frame", name, UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    f:SetSize(width, height)
    f:SetPoint("CENTER")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetClampedToScreen(true)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetToplevel(true)
    f:Hide()
    ns.ApplyRoundedBackdrop(f, 0.97)

    local t = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    t:SetPoint("TOP", 0, -14)
    t:SetText(title)
    t:SetTextColor(0.95, 0.72, 0.68)
    f.titleText = t

    local accent = f:CreateTexture(nil, "ARTWORK")
    accent:SetHeight(2)
    accent:SetPoint("TOPLEFT", 12, -32)
    accent:SetPoint("TOPRIGHT", -12, -32)
    accent:SetTexture("Interface\\Buttons\\WHITE8X8")
    accent:SetGradientAlpha("HORIZONTAL", 0.62, 0.34, 0.30, 0.05, 0.62, 0.34, 0.30, 0.95)

    ns.CreateStyledCloseButton(f)

    ns.RegisterScaledFrame(f)

    return f
end

local function CreateEditFrame()
    local ef = MakeOrnateFrame("CaniMasterEditFrame", 380, 220, "Редактировать название")

    local idLabel = ef:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    idLabel:SetPoint("TOPLEFT", 16, -32)
    ef.idLabel = idLabel

    local raceLabel = ef:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    raceLabel:SetPoint("TOPLEFT", 16, -56)
    raceLabel:SetText("Для расы:")
    ef.raceLabel = raceLabel

    local raceDropdown = CreateFrame("Frame", "CaniMasterEditRaceDropdown", ef, "UIDropDownMenuTemplate")
    raceDropdown:SetPoint("TOPLEFT", 90, -48)
    UIDropDownMenu_SetWidth(raceDropdown, 160)
    ef.raceDropdown = raceDropdown

    local raceList = { "default" }
    for _, r in ipairs(ns.RACES) do
        raceList[#raceList + 1] = r.key
    end

    UIDropDownMenu_Initialize(raceDropdown, function(self, level)
        for _, race in ipairs(raceList) do
            local info = UIDropDownMenu_CreateInfo()
            local r = ns.RaceByKey(race)
            info.text = race == "default" and "Общее название" or (r and r.name or race)
            info.value = race
            info.func = function(button)
                UIDropDownMenu_SetSelectedValue(raceDropdown, button.value)
                UIDropDownMenu_SetText(raceDropdown, info.text)
                local o = CaniDB.AnimOverrides and CaniDB.AnimOverrides[ef.animID]
                local text = (o and o[button.value]) or ""
                ef.editBox:SetText(text)
            end
            UIDropDownMenu_AddButton(info, level)
        end
    end)

    local edit = ns.CreateStyledEditBox(ef, 340, 26)
    edit:SetPoint("TOPLEFT", 16, -106)
    edit:SetMaxLetters(80)
    ef.editBox = edit

    local btnReset = ns.CreateStyledButton(ef, 90, 24, "Сброс")
    btnReset:SetPoint("BOTTOMLEFT", 16, 16)
    btnReset:SetScript("OnClick", function()
        if ef.originalDesc then
            ef.editBox:SetText(ef.originalDesc)
        end
    end)

    local btnCancel = ns.CreateStyledButton(ef, 90, 24, "Отмена")
    btnCancel:SetPoint("BOTTOM", 0, 16)
    btnCancel:SetScript("OnClick", function() ef:Hide() end)

    local btnSave = ns.CreateStyledButton(ef, 90, 24, "Сохранить")
    btnSave:SetPoint("BOTTOMRIGHT", -16, 16)
    btnSave:SetScript("OnClick", function()
        if not ef.animID then return end
        local text = ef.editBox:GetText():gsub("^%s+", ""):gsub("%s+$", "")
        local race = UIDropDownMenu_GetSelectedValue(raceDropdown) or "default"
        CaniDB.AnimOverrides = CaniDB.AnimOverrides or {}
        CaniDB.AnimOverrides[ef.animID] = CaniDB.AnimOverrides[ef.animID] or {}
        if text == "" or text == ef.originalDesc then
            CaniDB.AnimOverrides[ef.animID][race] = nil
            if not next(CaniDB.AnimOverrides[ef.animID]) then
                CaniDB.AnimOverrides[ef.animID] = nil
            end
        else
            CaniDB.AnimOverrides[ef.animID][race] = text
        end
        ns.InvalidateDataCache()
        ef:Hide()
        RefreshList()
    end)

    function ef:Open(animID, originalDesc)
        self.animID = animID
        self.originalDesc = originalDesc or ""
        self.idLabel:SetText(("ID: %d"):format(animID))
        UIDropDownMenu_SetSelectedValue(raceDropdown, "default")
        UIDropDownMenu_SetText(raceDropdown, "Общее название")
        self.editBox:SetText(originalDesc or "")
        self:Show()
        self.editBox:SetFocus()
    end

    return ef
end

local function CreateAddFrame()
    local af = MakeOrnateFrame("CaniMasterAddFrame", 400, 260, "Добавить канимацию")

    local idLabel = af:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    idLabel:SetPoint("TOPLEFT", 16, -46)
    idLabel:SetText("ID анимации:")

    local idBox = ns.CreateStyledEditBox(af, 150, 26)
    idBox:SetPoint("TOPLEFT", 16, -64)
    idBox:SetNumeric(true)
    idBox:SetMaxLetters(10)

    local raceLabel = af:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    raceLabel:SetPoint("TOPLEFT", 200, -46)
    raceLabel:SetText("Раса:")

    local raceDropdown = CreateFrame("Frame", "CaniMasterAddRaceDropdown", af, "UIDropDownMenuTemplate")
    raceDropdown:SetPoint("TOPLEFT", 196, -56)
    UIDropDownMenu_SetWidth(raceDropdown, 150)
    UIDropDownMenu_SetText(raceDropdown, "default")

    local raceList = { "default" }
    for _, r in ipairs(ns.RACES) do
        raceList[#raceList + 1] = r.key
    end
    UIDropDownMenu_Initialize(raceDropdown, function(self, level)
        for _, race in ipairs(raceList) do
            local info = UIDropDownMenu_CreateInfo()
            local r = ns.RaceByKey(race)
            info.text = race == "default" and "Общая" or (r and r.name or race)
            info.value = race
            info.func = function(button)
                UIDropDownMenu_SetSelectedValue(raceDropdown, button.value)
                UIDropDownMenu_SetText(raceDropdown, info.text)
            end
            UIDropDownMenu_AddButton(info, level)
        end
    end)

    local catLabel = af:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    catLabel:SetPoint("TOPLEFT", 16, -102)
    catLabel:SetText("Категория:")

    local catDropdown = CreateFrame("Frame", "CaniMasterAddCatDropdown", af, "UIDropDownMenuTemplate")
    catDropdown:SetPoint("TOPLEFT", 96, -108)
    UIDropDownMenu_SetWidth(catDropdown, 220)
    local defaultCat = ns.SUBCATEGORIES[1]
    UIDropDownMenu_SetText(catDropdown, defaultCat.name)

    UIDropDownMenu_Initialize(catDropdown, function(self, level)
        for _, cat in ipairs(ns.SUBCATEGORIES) do
            if cat.id ~= "mine" then
                local info = UIDropDownMenu_CreateInfo()
                info.text = cat.name
                info.value = cat.id
                info.func = function(button)
                    UIDropDownMenu_SetSelectedValue(catDropdown, button.value)
                    UIDropDownMenu_SetText(catDropdown, cat.name)
                end
                UIDropDownMenu_AddButton(info, level)
            end
        end
    end)

    local nameLabel = af:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    nameLabel:SetPoint("TOPLEFT", 16, -148)
    nameLabel:SetText("Название:")

    local nameBox = ns.CreateStyledEditBox(af, 340, 26)
    nameBox:SetPoint("TOPLEFT", 16, -166)
    nameBox:SetMaxLetters(80)

    local btnCancel = ns.CreateStyledButton(af, 90, 24, "Отмена")
    btnCancel:SetPoint("BOTTOMLEFT", 16, 16)
    btnCancel:SetScript("OnClick", function() af:Hide() end)

    local btnTest = ns.CreateStyledButton(af, 90, 24, "Проверить")
    btnTest:SetPoint("BOTTOM", 0, 16)
    btnTest:SetScript("OnClick", function()
        local id = tonumber(idBox:GetText())
        if id then
            ns.PlayAnim(id)
        end
    end)

    local btnSave = ns.CreateStyledButton(af, 90, 24, "Сохранить")
    btnSave:SetPoint("BOTTOMRIGHT", -16, 16)
    btnSave:SetScript("OnClick", function()
        local id = tonumber(idBox:GetText())
        local name = nameBox:GetText():gsub("^%s+", ""):gsub("%s+$", "")
        if not id or id <= 0 then
            ns.Print("|cffff6060Введите корректный числовой ID.|r")
            return
        end
        if name == "" then
            ns.Print("|cffff6060Введите название.|r")
            return
        end
        local race = UIDropDownMenu_GetSelectedValue(raceDropdown) or "default"
        local cat = UIDropDownMenu_GetSelectedValue(catDropdown) or defaultCat.id
        CaniUserButtonsDB[id] = CaniUserButtonsDB[id] or {}
        CaniUserButtonsDB[id][race] = name
        CaniUserButtonsDB[id]["__cat"] = cat
        ns.Print(("Сохранено: %d → %s"):format(id, name))
        ns.InvalidateDataCache()
        af:Hide()
        RefreshList()
    end)

    function af:Open()
        idBox:SetText("")
        nameBox:SetText("")
        UIDropDownMenu_SetSelectedValue(raceDropdown, "default")
        UIDropDownMenu_SetText(raceDropdown, "Общая")
        UIDropDownMenu_SetSelectedValue(catDropdown, defaultCat.id)
        UIDropDownMenu_SetText(catDropdown, defaultCat.name)
        self:Show()
        idBox:SetFocus()
    end

    return af
end

local function CreateProfileFrame()
    local pf = MakeOrnateFrame("CaniMasterProfileFrame", 480, 380, "Профиль, импорт и экспорт")

    local exportLabel = pf:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    exportLabel:SetPoint("TOPLEFT", 16, -32)
    exportLabel:SetText("Ваш код (переименования + мои канимации):")

    local exportBox = ns.CreateStyledEditBox(pf, 420, 26)
    exportBox:SetPoint("TOPLEFT", 16, -52)
    exportBox:SetMaxLetters(0)
    exportBox:SetFontObject(ChatFontNormal)

    local btnCopy = ns.CreateStyledButton(pf, 110, 24, "Экспорт")
    btnCopy:SetPoint("TOPLEFT", 16, -86)
    btnCopy:SetScript("OnClick", function()
        local code, err = ns.ExportProfile()
        if code then
            exportBox:SetText(code)
            exportBox:HighlightText()
            exportBox:SetFocus()
        else
            ns.Print("|cffff6060" .. (err or "Экспорт не удался.") .. "|r")
        end
    end)

    local sep = pf:CreateTexture(nil, "ARTWORK")
    sep:SetColorTexture(0.62, 0.34, 0.30, 0.35)
    sep:SetSize(420, 1)
    sep:SetPoint("TOPLEFT", 16, -118)

    local importLabel = pf:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    importLabel:SetPoint("TOPLEFT", 16, -128)
    importLabel:SetText("Код друга (заменит ваш профиль):")

    local importBox = ns.CreateStyledEditBox(pf, 420, 26)
    importBox:SetPoint("TOPLEFT", 16, -146)
    importBox:SetMaxLetters(0)
    importBox:SetFontObject(ChatFontNormal)

    local btnImport = ns.CreateStyledButton(pf, 110, 24, "Импорт")
    btnImport:SetPoint("TOPLEFT", 16, -180)
    btnImport:SetScript("OnClick", function()
        local code = importBox:GetText():gsub("^%s+", ""):gsub("%s+$", "")
        local ok, result = ns.ImportProfile(code)
        if ok then
            importBox:SetText("")
            ns.Print("Профиль импортирован, записей: " .. result)
            RefreshList()
            pf:Hide()
        else
            ns.Print("|cffff6060" .. (result or "Импорт не удался.") .. "|r")
        end
    end)

    local sep2 = pf:CreateTexture(nil, "ARTWORK")
    sep2:SetColorTexture(0.62, 0.34, 0.30, 0.35)
    sep2:SetSize(420, 1)
    sep2:SetPoint("TOPLEFT", 16, -212)

    local legacyLabel = pf:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    legacyLabel:SetPoint("TOPLEFT", 16, -222)
    legacyLabel:SetJustifyH("LEFT")
    legacyLabel:SetWidth(430)
    legacyLabel:SetText("Импорт из CaniMaker 2000: откройте файл WTF\\Account\\<аккаунт>\\SavedVariables\\CaniMaker2000.lua (или старого аддона), скопируйте его содержимое и вставьте ниже. Перенесутся избранное, сохранённые канимации и переименования.")
    legacyLabel:SetTextColor(0.8, 0.72, 0.70)

    local legacyBox = ns.CreateStyledEditBox(pf, 420, 26)
    legacyBox:SetPoint("TOPLEFT", 16, -286)
    legacyBox:SetMaxLetters(0)
    legacyBox:SetFontObject(ChatFontNormal)

    local btnLegacy = ns.CreateStyledButton(pf, 180, 24, "Импорт из CaniMaker 2000")
    btnLegacy:SetPoint("TOPLEFT", 16, -320)
    btnLegacy:SetScript("OnClick", function()
        local code = legacyBox:GetText()
        local ok, result = ns.ImportLegacySavedVars(code)
        if ok then
            legacyBox:SetText("")
            ns.Print("Импорт из CaniMaker 2000 выполнен (" .. result .. ").")
            RefreshList()
        else
            ns.Print("|cffff6060" .. (result or "Импорт не удался.") .. "|r")
        end
    end)

    local btnClose = ns.CreateStyledButton(pf, 90, 24, "Закрыть")
    btnClose:SetPoint("BOTTOMRIGHT", -16, 16)
    btnClose:SetScript("OnClick", function() pf:Hide() end)

    return pf
end

local function ApplyListFontSize(size)
    if not mainFrame or not mainFrame.buttons then return end
    for _, btn in ipairs(mainFrame.buttons) do
        btn.label:SetFont(STANDARD_TEXT_FONT, size, "")
        btn.idLabel:SetFont(STANDARD_TEXT_FONT, math.max(9, size - 2), "")
    end
end

local function CreateScaleFrame()
    local sf = MakeOrnateFrame("CaniMasterScaleFrame", 300, 210, "Масштаб окна")

    local percent = sf:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    percent:SetPoint("TOP", 0, -40)
    percent:SetText(math.floor(ns.GetUIScale() * 100 + 0.5) .. "%")

    local slider = CreateFrame("Slider", "CaniMasterScaleSlider", sf, "OptionsSliderTemplate")
    slider:SetSize(240, 20)
    slider:SetPoint("TOPLEFT", 30, -62)
    slider:SetMinMaxValues(0.6, 1.5)
    slider:SetValueStep(0.05)
    slider:SetObeyStepOnDrag(true)
    slider.Text:SetText("")
    slider.Low:SetText("60%")
    slider.High:SetText("150%")
    slider:SetScript("OnValueChanged", function(_, value)
        local scale = ns.SetUIScale(value)
        percent:SetText(math.floor(scale * 100 + 0.5) .. "%")
    end)

    local alphaSlider = CreateFrame("Slider", "CaniMasterAlphaSlider", sf, "OptionsSliderTemplate")
    alphaSlider:SetSize(240, 20)
    alphaSlider:SetPoint("TOPLEFT", 30, -100)
    alphaSlider:SetMinMaxValues(0.5, 1)
    alphaSlider:SetValueStep(0.05)
    alphaSlider:SetObeyStepOnDrag(true)
    alphaSlider.Low:SetText("50%")
    alphaSlider.High:SetText("100%")
    alphaSlider:SetScript("OnValueChanged", function(_, value)
        value = math.floor(value * 20 + 0.5) / 20
        ns.Settings().frameAlpha = value
        alphaSlider.Text:SetText("Прозрачность окна: " .. math.floor(value * 100 + 0.5) .. "%")
        if mainFrame then
            mainFrame:SetBackdropColor(0.05, 0.045, 0.05, value)
        end
    end)

    local fontSlider = CreateFrame("Slider", "CaniMasterFontSlider", sf, "OptionsSliderTemplate")
    fontSlider:SetSize(240, 20)
    fontSlider:SetPoint("TOPLEFT", 30, -140)
    fontSlider:SetMinMaxValues(10, 16)
    fontSlider:SetValueStep(1)
    fontSlider:SetObeyStepOnDrag(true)
    fontSlider.Low:SetText("10")
    fontSlider.High:SetText("16")
    fontSlider:SetScript("OnValueChanged", function(_, value)
        local size = math.floor(value + 0.5)
        ns.Settings().listFontSize = size
        fontSlider.Text:SetText("Шрифт списка: " .. size)
        ApplyListFontSize(size)
    end)

    local btnReset = ns.CreateStyledButton(sf, 80, 22, "100%")
    btnReset:SetPoint("BOTTOMLEFT", 20, 14)
    btnReset:SetScript("OnClick", function()
        slider:SetValue(1)
    end)

    local btnDone = ns.CreateStyledButton(sf, 80, 22, "Готово")
    btnDone:SetPoint("BOTTOMRIGHT", -20, 14)
    btnDone:SetScript("OnClick", function() sf:Hide() end)

    sf:HookScript("OnShow", function()
        slider:SetValue(ns.GetUIScale())
        percent:SetText(math.floor(ns.GetUIScale() * 100 + 0.5) .. "%")
        local st = ns.Settings()
        alphaSlider:SetValue(st.frameAlpha or 0.97)
        fontSlider:SetValue(st.listFontSize or 12)
    end)

    return sf
end

local function MakeIconButton(parent, size, texture, tooltipTitle, tooltipText, onClick)
    local btn = CreateFrame("Button", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    btn:SetSize(size, size)
    btn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })
    btn:SetBackdropColor(0.10, 0.085, 0.09, 0.95)
    btn:SetBackdropBorderColor(0.30, 0.22, 0.21, 0.9)
    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", 3, -3)
    icon:SetPoint("BOTTOMRIGHT", -3, 3)
    icon:SetTexture(texture)
    btn.icon = icon
    btn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(0.18, 0.13, 0.13, 0.95)
        self:SetBackdropBorderColor(0.72, 0.42, 0.38, 1)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(tooltipTitle, 1, 0.84, 0.3)
        GameTooltip:AddLine(tooltipText, 1, 1, 1)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(0.10, 0.085, 0.09, 0.95)
        self:SetBackdropBorderColor(0.30, 0.22, 0.21, 0.9)
        GameTooltip:Hide()
    end)
    btn:SetScript("OnClick", onClick)
    return btn
end

local ALPHA = "абвгдеёжзийклмнопрстуфхцчшщъыьэюя"
local ALPHA_ORD = {}
do
    local i = 1
    for ch in ALPHA:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        ALPHA_ORD[ch] = i
        i = i + 1
    end
end

local INDEX_LETTERS = { "А", "Б", "В", "Г", "Д", "Е", "Ж", "З", "И", "Й", "К", "Л", "М",
    "Н", "О", "П", "Р", "С", "Т", "У", "Ф", "Х", "Ц", "Ч", "Ш", "Щ", "Э", "Ю", "Я", "#" }

local function NameOrdinal(name)
    for ch in name:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        local low = ns.LowerRu(ch)
        local ord = ALPHA_ORD[low]
        if ord then
            return ord
        end
        if low:match("^[%a0-9]") then
            return 0
        end
    end
    return 0
end

local function CreateUI()
    if mainFrame then return end
    local f = CreateFrame("Frame", "CaniMasterFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    f:SetSize(880, 640)
    f:SetPoint("CENTER")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetClampedToScreen(true)
    f:SetFrameStrata("HIGH")
    f:SetToplevel(true)
    ns.ApplyRoundedBackdrop(f, 0.97)
    do
        local st = ns.Settings()
        f:SetBackdropColor(0.05, 0.045, 0.05, st.frameAlpha or 0.97)
        if st.windowWidth and st.windowHeight then
            f:SetSize(st.windowWidth, st.windowHeight)
        end
    end
    f:SetResizable(true)
    f:SetMinResize(720, 460)
    tinsert(UISpecialFrames, "CaniMasterFrame")

    local header = f:CreateTexture(nil, "BACKGROUND", nil, 1)
    header:SetHeight(50)
    header:SetPoint("TOPLEFT", 8, -8)
    header:SetPoint("TOPRIGHT", -8, -8)
    header:SetTexture("Interface\\Buttons\\WHITE8X8")
    header:SetGradientAlpha("VERTICAL", 0.14, 0.08, 0.08, 0.9, 0.055, 0.045, 0.05, 0)

    local fadeIn = f:CreateAnimationGroup()
    local alphaAnim = fadeIn:CreateAnimation("Alpha")
    alphaAnim:SetFromAlpha(0)
    alphaAnim:SetToAlpha(1)
    alphaAnim:SetDuration(0.15)
    fadeIn:SetToFinalAlpha(true)
    f:HookScript("OnShow", function()
        fadeIn:Stop()
        fadeIn:Play()
    end)

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -14)
    title:SetText("CaniMaster v2.0")
    title:SetTextColor(unpack(COLOR_ACCENT_HI))

    local subtitle = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    subtitle:SetPoint("TOP", 0, -34)
    subtitle:SetText("библиотека канимаций — .cani t <id>")
    subtitle:SetTextColor(0.62, 0.52, 0.52)

    local accent = f:CreateTexture(nil, "ARTWORK")
    accent:SetHeight(2)
    accent:SetPoint("TOPLEFT", 16, -48)
    accent:SetPoint("TOPRIGHT", -16, -48)
    accent:SetTexture("Interface\\Buttons\\WHITE8X8")
    accent:SetGradientAlpha("HORIZONTAL", 0.62, 0.34, 0.30, 0.95, 0.62, 0.34, 0.30, 0.05)

    ns.CreateStyledCloseButton(f, function() f:Hide() end)

    local subLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    subLabel:SetPoint("TOPLEFT", 24, -122)
    subLabel:SetText("Подкатегории")
    subLabel:SetTextColor(0.75, 0.62, 0.60)

    local search = ns.CreateStyledEditBox(f, 300, 24)
    search:SetPoint("TOPRIGHT", -30, -120)
    search:SetMaxLetters(60)
    local searchHint = search:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    searchHint:SetPoint("LEFT", 10, 0)
    searchHint:SetText("Поиск по названию...")
    searchHint:SetTextColor(0.52, 0.45, 0.45)
    search:HookScript("OnEditFocusGained", function()
        searchHint:Hide()
    end)
    search:HookScript("OnEditFocusLost", function()
        searchHint:SetShown(search:GetText() == "")
    end)
    local searchTimer
    search:SetScript("OnTextChanged", function(self)
        local text = self:GetText()
        searchHint:SetShown(text == "" and not self:HasFocus())
        if searchTimer then
            searchTimer:Cancel()
        end
        searchTimer = C_Timer.NewTimer(0.2, function()
            searchPattern = ns.LowerRu(text)
            FilterData()
            ScrollToTop()
            UpdateStatus()
            searchTimer = nil
        end)
    end)

    listFrame = CreateFrame("Frame", "CaniMasterListFrame", f)
    listFrame:SetPoint("TOPLEFT", 252, -170)
    listFrame:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -34, -64)
    listFrame:EnableMouseWheel(true)
    listFrame:SetScript("OnMouseWheel", function(_, delta)
        ScrollByRows(-delta * 3)
    end)

    f.contextMenu = CreateFrame("Frame", "CaniMasterContextMenu", UIParent, "UIDropDownMenuTemplate")
    CreateRowButtons(f, listFrame)

    scrollTrack = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate" or nil)
    scrollTrack:SetPoint("TOPRIGHT", listFrame, "TOPRIGHT", 6, 0)
    scrollTrack:SetWidth(10)
    scrollTrack:SetHeight(VisibleRows() * (ROW_HEIGHT + 1) + 2)
    scrollTrack:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })
    scrollTrack:SetBackdropColor(0.10, 0.08, 0.085, 0.9)
    scrollTrack:SetBackdropBorderColor(RGBA(COLOR_TAB_BORDER, 0.8))
    scrollTrack:EnableMouse(true)
    scrollTrack:SetScript("OnMouseDown", function(self, button)
        local _, cy = GetCursorPosition()
        cy = cy / self:GetEffectiveScale()
        local thumbCenter = scrollThumb:GetTop() - scrollThumb:GetHeight() / 2
        if cy > thumbCenter then
            ScrollByRows(VisibleRows())
        else
            ScrollByRows(-VisibleRows())
        end
    end)

    scrollThumb = CreateFrame("Button", nil, scrollTrack)
    scrollThumb:SetPoint("TOP", scrollTrack, "TOP", 0, 0)
    scrollThumb:SetWidth(8)
    scrollThumb:EnableMouse(true)
    scrollThumb:SetNormalTexture("Interface\\Buttons\\WHITE8X8")
    scrollThumb:GetNormalTexture():SetVertexColor(RGBA(COLOR_ACCENT, 0.95))
    scrollThumb:SetHighlightTexture("Interface\\Buttons\\WHITE8X8", "ADD")
    scrollThumb:GetHighlightTexture():SetVertexColor(1, 0.75, 0.72, 0.35)
    local thumbDrag
    scrollThumb:SetScript("OnMouseDown", function(self)
        thumbDrag = self
        self:GetNormalTexture():SetVertexColor(RGBA(COLOR_ACCENT_SOFT, 1))
    end)
    scrollThumb:SetScript("OnMouseUp", function(self)
        thumbDrag = nil
        self:GetNormalTexture():SetVertexColor(RGBA(COLOR_ACCENT, 0.95))
    end)
    scrollThumb:SetScript("OnHide", function()
        thumbDrag = nil
    end)
    scrollThumb:SetScript("OnUpdate", function(self)
        if not thumbDrag then return end
        local _, cy = GetCursorPosition()
        cy = cy / scrollTrack:GetEffectiveScale()
        local top = scrollTrack:GetTop()
        local trackH = scrollTrack:GetHeight()
        local thumbH = self:GetHeight()
        local maxTravel = math.max(1, trackH - thumbH)
        local ratio = math.max(0, math.min(1, (top - cy - thumbH / 2) / maxTravel))
        scrollOffset = math.floor(ratio * MaxOffset() + 0.5)
        UpdateList()
    end)

    f.UpdateList = UpdateList
    f.ScrollByRows = ScrollByRows
    f.ScrollToTop = ScrollToTop

    local indexFrame = CreateFrame("Frame", "CaniMasterAlphaIndex", f)
    indexFrame:SetPoint("TOPLEFT", listFrame, "TOPLEFT", -18, 0)
    indexFrame:SetPoint("BOTTOMLEFT", listFrame, "BOTTOMLEFT", -18, 0)
    indexFrame:SetWidth(16)
    local indexButtons = {}
    for i, letter in ipairs(INDEX_LETTERS) do
        local ib = CreateFrame("Button", nil, indexFrame)
        ib.ord = ALPHA_ORD[ns.LowerRu(letter)] or 0
        ib:SetText(letter)
        ib:SetNormalFontObject("GameFontNormalSmall")
        local lbl = ib:GetFontString()
        lbl:SetTextColor(0.55, 0.46, 0.46)
        ib:SetScript("OnEnter", function(self)
            self:GetFontString():SetTextColor(unpack(COLOR_ACCENT_HI))
        end)
        ib:SetScript("OnLeave", function(self)
            self:GetFontString():SetTextColor(0.55, 0.46, 0.46)
        end)
        ib:SetScript("OnClick", function(self)
            local target
            for idx, item in ipairs(filteredData) do
                if NameOrdinal(item.name) >= self.ord then
                    target = idx - 1
                    break
                end
            end
            if target then
                scrollOffset = math.max(0, math.min(MaxOffset(), target))
                UpdateList()
            end
        end)
        indexButtons[i] = ib
    end
    local function LayoutIndex()
        local h = indexFrame:GetHeight()
        local n = #INDEX_LETTERS
        local step = math.max(9, math.min(14, h / n))
        for i, ib in ipairs(indexButtons) do
            ib:SetSize(16, step)
            ib:ClearAllPoints()
            ib:SetPoint("TOP", indexFrame, "TOP", 0, -(i - 1) * step)
        end
    end
    indexFrame:SetScript("OnSizeChanged", LayoutIndex)
    LayoutIndex()

    CHECK_FAV = ns.CreateStyledButton(f, 150, 24, "Только избранное")
    CHECK_FAV:SetPoint("BOTTOMLEFT", 24, 20)
    CHECK_FAV:SetBackdropColor(RGBA(COLOR_TAB, 0.95))
    CHECK_FAV:SetBackdropBorderColor(RGBA(COLOR_TAB_BORDER, 0.9))
    CHECK_FAV.dot = CHECK_FAV:CreateTexture(nil, "OVERLAY")
    CHECK_FAV.dot:SetSize(8, 8)
    CHECK_FAV.dot:SetPoint("LEFT", 10, 1)
    CHECK_FAV.dot:SetTexture("Interface\\Buttons\\WHITE8X8")
    CHECK_FAV.dot:SetVertexColor(unpack(COLOR_GOLD))
    CHECK_FAV.dot:Hide()
    CHECK_FAV.label:ClearAllPoints()
    CHECK_FAV.label:SetPoint("LEFT", 24, 1)
    CHECK_FAV.label:SetJustifyH("LEFT")
    CHECK_FAV:SetScript("OnEnter", function(self)
        self:SetBackdropColor(0.18, 0.13, 0.13, 0.95)
        self:SetBackdropBorderColor(0.72, 0.42, 0.38, 1)
    end)
    CHECK_FAV:SetScript("OnLeave", function()
        UpdateFavVisual()
    end)
    CHECK_FAV:SetScript("OnClick", function()
        favoritesOnly = not favoritesOnly
        FilterData()
        mainFrame.UpdateList()
        UpdateStatus()
        UpdateFavVisual()
    end)

    local btnAdd = MakeIconButton(f, 28, "Interface\\Icons\\INV_Misc_FoxKit",
        "Добавить канимацию", "Нашли новую? Добавьте её в библиотеку.", function() ADD_FRAME:Open() end)
    btnAdd:SetPoint("BOTTOMRIGHT", -110, 20)

    local btnProfile = MakeIconButton(f, 28, "Interface\\Icons\\INV_Misc_Book_07",
        "Профиль", "Экспорт и импорт ваших названий и канимаций.", function() PROFILE_FRAME:Show() end)
    btnProfile:SetPoint("RIGHT", btnAdd, "LEFT", -8, 0)

    local btnInfo = MakeIconButton(f, 28, "Interface\\Icons\\INV_Misc_Note_01",
        "Что такое канимации?", "Гайд: как искать новые канимации.", function() INFO_FRAME:Show() end)
    btnInfo:SetPoint("RIGHT", btnProfile, "LEFT", -8, 0)

    local btnScale = MakeIconButton(f, 28, "Interface\\Icons\\INV_Misc_Gear_01",
        "Масштаб окна", "Уменьшить или увеличить окна аддона (60–150%).", function()
            if SCALE_FRAME:IsShown() then SCALE_FRAME:Hide() else SCALE_FRAME:Show() end
        end)
    btnScale:SetPoint("RIGHT", btnInfo, "LEFT", -8, 0)

    local btnStop = MakeIconButton(f, 28, "Interface\\Icons\\Spell_ChargeNegative",
        "Остановить канимацию", "Отправить .cani t 0 — снять текущую анимацию.", function() ns.StopAnim() end)
    btnStop:SetPoint("RIGHT", btnScale, "LEFT", -8, 0)

    local status = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    status:SetPoint("BOTTOMLEFT", 180, 26)
    status:SetPoint("BOTTOMRIGHT", btnStop, "BOTTOMLEFT", -10, 26)
    status:SetJustifyH("LEFT")
    f.statusText = status

    mainFrame = f
    ns.RegisterScaledFrame(f)

    local grip = CreateFrame("Button", "CaniMasterResizeGrip", f)
    grip:SetSize(18, 18)
    grip:SetPoint("BOTTOMRIGHT", -3, 3)
    grip:SetFrameLevel(f:GetFrameLevel() + 10)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine("Изменить размер окна", 1, 0.84, 0.3)
        GameTooltip:AddLine("Потяните за угол. Размер запоминается.", 1, 1, 1)
        GameTooltip:Show()
    end)
    grip:SetScript("OnLeave", function() GameTooltip:Hide() end)
    grip:SetScript("OnMouseDown", function()
        f:StartSizing("BOTTOMRIGHT")
    end)
    grip:SetScript("OnMouseUp", function()
        f:StopMovingOrSizing()
        local st = ns.Settings()
        st.windowWidth = math.floor(f:GetWidth() + 0.5)
        st.windowHeight = math.floor(f:GetHeight() + 0.5)
        if f.UpdateList then
            f.UpdateList()
        end
    end)

    ApplyListFontSize(ns.Settings().listFontSize or 12)

    ns.OnAnimPlayed = function()
        if mainFrame and mainFrame.UpdateList then
            mainFrame.UpdateList()
        end
    end

    EDIT_FRAME = CreateEditFrame()
    ADD_FRAME = CreateAddFrame()
    PROFILE_FRAME = CreateProfileFrame()
    SCALE_FRAME = CreateScaleFrame()
    INFO_FRAME = ns.CreateInfoFrame()

    if not ns._raceChosen then
        local raceKey = ns.GetPlayerRaceKey()
        if raceKey and ns.RaceByKey(raceKey) then
            selectedRace = raceKey
        end
        ns._raceChosen = true
    end

    local tabsBottom = BuildRaceTabs()
    subLabel:SetPoint("TOPLEFT", 24, tabsBottom - 12)
    search:SetPoint("TOPRIGHT", -30, tabsBottom - 12)
    BuildSubcatButtons(tabsBottom - 28)
    listFrame:SetPoint("TOPLEFT", 252, tabsBottom - 60)

    local side = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate" or nil)
    side:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
        insets = { left = 0, right = 0, top = 0, bottom = 0 },
    })
    side:SetBackdropColor(0.085, 0.07, 0.075, 0.85)
    side:SetBackdropBorderColor(RGBA(COLOR_TAB_BORDER, 0.8))
    side:SetPoint("TOPLEFT", 14, tabsBottom - 4)
    side:SetPoint("BOTTOMLEFT", 14, 58)
    side:SetWidth(220)
    side:SetFrameLevel(1)

    RefreshList()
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
