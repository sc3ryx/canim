local ns = CaniMaster

local button

local function GetRadius()
    return (Minimap:GetWidth() / 2) + 5
end

local function UpdatePosition()
    local angle = ns.Settings().minimapAngle or 210
    local r = GetRadius()
    local x, y = math.cos(math.rad(angle)) * r, math.sin(math.rad(angle)) * r
    button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function DragUpdate()
    local mx, my = Minimap:GetCenter()
    local cx, cy = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    cx, cy = cx / scale, cy / scale
    local angle = math.deg(math.atan2(cy - my, cx - mx))
    local r = GetRadius()
    local x, y = math.cos(math.rad(angle)) * r, math.sin(math.rad(angle)) * r
    button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function OnDragStart()
    button:SetScript("OnUpdate", DragUpdate)
end

local function OnDragStop()
    button:SetScript("OnUpdate", nil)
    local mx, my = Minimap:GetCenter()
    local cx, cy = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    cx, cy = cx / scale, cy / scale
    ns.Settings().minimapAngle = math.deg(math.atan2(cy - my, cx - mx))
    UpdatePosition()
end

function ns.InitMinimap()
    if button then return end
    button = CreateFrame("Button", "CaniMasterMinimapButton", Minimap)
    button:SetFrameStrata("MEDIUM")
    button:SetSize(32, 32)
    button:SetFrameLevel(8)
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local bg = button:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(30, 30)
    bg:SetPoint("CENTER")
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetSize(18, 18)
    icon:SetPoint("CENTER")
    icon:SetTexture("Interface\\Icons\\Spell_Shadow_SummonSuccubus")
    icon:SetTexCoord(0.12, 0.88, 0.12, 0.88)

    local ring = button:CreateTexture(nil, "OVERLAY")
    ring:SetSize(54, 54)
    ring:SetPoint("TOPLEFT")
    ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetScript("OnDragStart", OnDragStart)
    button:SetScript("OnDragStop", OnDragStop)
    button:SetScript("OnClick", function()
        if ns.ToggleUI then ns.ToggleUI() end
    end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("CaniMaster")
        GameTooltip:AddLine("Библиотека канимаций", 1, 1, 1)
        GameTooltip:AddLine("ЛКМ — открыть", 0.8, 0.8, 0.8)
        GameTooltip:AddLine("Перетаскивание — переместить", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    UpdatePosition()
end
