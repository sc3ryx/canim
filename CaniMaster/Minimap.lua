local ns = CaniMaster

local button

local minimapShapes = {
    ["ROUND"] = { true, true, true, true },
    ["SQUARE"] = { false, false, false, false },
    ["CORNER-TOPLEFT"] = { false, false, false, true },
    ["CORNER-TOPRIGHT"] = { false, false, true, false },
    ["CORNER-BOTTOMLEFT"] = { false, true, false, false },
    ["CORNER-BOTTOMRIGHT"] = { true, false, false, false },
    ["SIDE-LEFT"] = { false, true, false, true },
    ["SIDE-RIGHT"] = { true, false, true, false },
    ["SIDE-TOP"] = { false, false, true, true },
    ["SIDE-BOTTOM"] = { true, true, false, false },
    ["TRICORNER-TOPLEFT"] = { false, true, true, true },
    ["TRICORNER-TOPRIGHT"] = { true, false, true, true },
    ["TRICORNER-BOTTOMLEFT"] = { true, true, false, true },
    ["TRICORNER-BOTTOMRIGHT"] = { true, true, true, false },
}

local rad, cos, sin, sqrt, max, min = math.rad, math.cos, math.sin, math.sqrt, math.max, math.min

local function updatePosition(position)
    if not button then return end
    local angle = rad(position or (ns.Settings().minimapAngle or 225))
    local x, y, q = cos(angle), sin(angle), 1
    if x < 0 then q = q + 1 end
    if y > 0 then q = q + 2 end
    local minimapShape = GetMinimapShape and GetMinimapShape() or "ROUND"
    local quadTable = minimapShapes[minimapShape]
    local w = (Minimap:GetWidth() / 2) + 5
    local h = (Minimap:GetHeight() / 2) + 5
    if quadTable and quadTable[q] then
        x, y = x * w, y * h
    else
        local diagRadiusW = sqrt(2 * w * w) - 10
        local diagRadiusH = sqrt(2 * h * h) - 10
        x = max(-w, min(x * diagRadiusW, w))
        y = max(-h, min(y * diagRadiusH, h))
    end
    button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local iconCoords = { 0, 1, 0, 1 }

local function updateCoord()
    if not button then return end
    local deltaX, deltaY = 0, 0
    if not button.isMouseDown then
        deltaX = (iconCoords[2] - iconCoords[1]) * 0.05
        deltaY = (iconCoords[4] - iconCoords[3]) * 0.05
    end
    button.icon:SetTexCoord(iconCoords[1] + deltaX, iconCoords[2] - deltaX, iconCoords[3] + deltaY, iconCoords[4] - deltaY)
end

local function onUpdateDrag()
    local mx, my = Minimap:GetCenter()
    local px, py = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    px, py = px / scale, py / scale
    local pos = math.deg(math.atan2(py - my, px - mx)) % 360
    ns.Settings().minimapAngle = pos
    updatePosition(pos)
end

local function onDragStart(self)
    self:LockHighlight()
    self.isMouseDown = true
    updateCoord()
    self:SetScript("OnUpdate", onUpdateDrag)
end

local function onDragStop(self)
    self:SetScript("OnUpdate", nil)
    self.isMouseDown = false
    updateCoord()
    self:UnlockHighlight()
end

local function onMouseDown(self)
    self.isMouseDown = true
    updateCoord()
end

local function onMouseUp(self)
    self.isMouseDown = false
    updateCoord()
end

function ns.InitMinimap()
    if button then return end
    button = CreateFrame("Button", "CaniMasterMinimapButton", Minimap)
    button:SetFrameStrata("MEDIUM")
    button:SetSize(31, 31)
    button:SetFrameLevel(8)
    button:RegisterForClicks("AnyUp")
    button:RegisterForDrag("LeftButton")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local overlay = button:CreateTexture(nil, "OVERLAY")
    overlay:SetSize(53, 53)
    overlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    overlay:SetPoint("TOPLEFT")

    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetSize(20, 20)
    background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    background:SetPoint("TOPLEFT", 7, -5)

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetSize(17, 17)
    icon:SetTexture("Interface\\Icons\\Spell_Shadow_SummonSuccubus")
    icon:SetPoint("TOPLEFT", 7, -6)
    button.icon = icon

    button:SetScript("OnDragStart", onDragStart)
    button:SetScript("OnDragStop", onDragStop)
    button:SetScript("OnMouseDown", onMouseDown)
    button:SetScript("OnMouseUp", onMouseUp)
    button:SetScript("OnClick", function()
        if ns.ToggleUI then ns.ToggleUI() end
    end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
        GameTooltip:SetText("CaniMaster v2.0")
        GameTooltip:AddLine("Библиотека канимаций", 1, 1, 1)
        GameTooltip:AddLine("ЛКМ — открыть", 0.8, 0.8, 0.8)
        GameTooltip:AddLine("Перетаскивание — переместить", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    updateCoord()
    updatePosition()
end
