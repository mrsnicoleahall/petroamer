-- =====================================================================
-- Pet Roamer - UI
-- =====================================================================
-- Main panel: shows the full ordered route, the next stop, progress,
-- and per-stop buttons to set a waypoint, mark done, or skip.
-- =====================================================================

local ADDON_NAME, ns = ...
ns.UI = ns.UI or {}
local UI = ns.UI

local panel, scroll, content

local ROW_H = 28

local function makeButton(parent, text, w)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(w or 80, 22)
    b:SetText(text)
    return b
end

function UI:Init()
    if panel then return end
    panel = CreateFrame("Frame", "PetRoamerPanel", UIParent, "BackdropTemplate")
    panel:SetSize(420, 520)
    panel:SetPoint("CENTER")
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", panel.StartMoving)
    panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
    panel:SetClampedToScreen(true)
    panel:Hide()

    panel:SetBackdrop({
        bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 16,
        insets   = { left = 5, right = 5, top = 5, bottom = 5 },
    })

    panel.title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    panel.title:SetPoint("TOP", panel, "TOP", 0, -10)
    panel.title:SetText("Pet Roamer - Weekly Route")
    panel.title:SetTextColor(1, 0.84, 0, 1)

    panel.subtitle = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    panel.subtitle:SetPoint("TOP", panel.title, "BOTTOM", 0, -2)
    panel.subtitle:SetText("")

    -- Close
    local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -4, -4)

    -- Action buttons row
    local bRebuild = makeButton(panel, "Rebuild", 80)
    bRebuild:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 12, 14)
    bRebuild:SetScript("OnClick", function() ns.Router:BuildRoute("manual") end)

    local bUnskip = makeButton(panel, "Clear Skips", 100)
    bUnskip:SetPoint("LEFT", bRebuild, "RIGHT", 8, 0)
    bUnskip:SetScript("OnClick", function()
        ns.Collection:ClearSkips()
        ns.Router:BuildRoute("skips cleared")
    end)

    local bNext = makeButton(panel, "Got It", 80)
    bNext:SetPoint("LEFT", bUnskip, "RIGHT", 8, 0)
    bNext:SetScript("OnClick", function() ns.Router:Advance("manual") end)

    local bSkip = makeButton(panel, "Skip", 80)
    bSkip:SetPoint("LEFT", bNext, "RIGHT", 8, 0)
    bSkip:SetScript("OnClick", function() ns.Router:Skip() end)

    -- Scroll
    scroll = CreateFrame("ScrollFrame", "PetRoamerScroll", panel, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -50)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -32, 46)
    content = CreateFrame("Frame", nil, scroll)
    content:SetSize(380, 1)
    scroll:SetScrollChild(content)

    self.rows = {}
end

local function getRow(i)
    local rows = UI.rows
    local r = rows[i]
    if r then return r end
    r = CreateFrame("Button", nil, content, "BackdropTemplate")
    r:SetSize(380, ROW_H)
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    })
    r:SetBackdropColor(0, 0, 0, 0.3)
    r.idxLabel = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    r.idxLabel:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.idxLabel:SetWidth(24)
    r.idxLabel:SetJustifyH("RIGHT")

    -- Skip button (× on the right edge). Built before name/source so we can
    -- anchor source to its left.
    r.skipBtn = CreateFrame("Button", nil, r)
    r.skipBtn:SetSize(18, 18)
    r.skipBtn:SetPoint("RIGHT", r, "RIGHT", -4, 0)
    r.skipBtn.bg = r.skipBtn:CreateTexture(nil, "BACKGROUND")
    r.skipBtn.bg:SetAllPoints()
    r.skipBtn.bg:SetColorTexture(0.5, 0.1, 0.1, 0.5)
    r.skipBtn.label = r.skipBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    r.skipBtn.label:SetPoint("CENTER")
    r.skipBtn.label:SetText("x")
    r.skipBtn.label:SetTextColor(1, 0.6, 0.6, 1)
    r.skipBtn:SetScript("OnEnter", function(self)
        self.bg:SetColorTexture(0.8, 0.15, 0.15, 0.9)
        if r.stop then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText("Skip this pet")
            GameTooltip:AddLine("Removes " .. r.stop.name .. " from the route", 1, 1, 1, true)
            GameTooltip:AddLine("'Clear Skips' to bring it back", 0.7, 0.7, 0.7)
            GameTooltip:Show()
        end
    end)
    r.skipBtn:SetScript("OnLeave", function(self)
        self.bg:SetColorTexture(0.5, 0.1, 0.1, 0.5)
        GameTooltip:Hide()
    end)
    r.skipBtn:SetScript("OnClick", function()
        if r.stop and r.index and ns.Router then
            ns.Router:SkipAt(r.index)
        end
    end)

    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.name:SetPoint("LEFT", r.idxLabel, "RIGHT", 6, 0)
    r.name:SetWidth(200)
    r.name:SetJustifyH("LEFT")

    r.source = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    r.source:SetPoint("RIGHT", r.skipBtn, "LEFT", -6, 0)
    r.source:SetTextColor(0.7, 0.7, 0.9)

    r:SetScript("OnClick", function(self, button)
        if button == "RightButton" then
            if self.stop and self.index and ns.Router then
                ns.Router:SkipAt(self.index)
            end
            return
        end
        if self.stop and ns.Waypoints then
            ns.Waypoints:SetWaypoint(self.stop.mapID, self.stop.x, self.stop.y, self.stop.name)
            ns:Print("Waypoint set: " .. self.stop.name)
        end
    end)
    r:SetScript("OnEnter", function(self)
        if not self.stop then return end
        local p = self.stop
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(p.name, 1, 0.84, 0)
        local zone = C_Map.GetMapInfo(p.mapID)
        GameTooltip:AddLine(zone and zone.name or ("MapID " .. p.mapID), 1, 1, 1)
        if p.notes and p.notes ~= "" then
            GameTooltip:AddLine(p.notes, 0.8, 0.8, 0.8, true)
        end

        -- How-to-get section
        GameTooltip:AddLine(" ")
        if p.action or p.source == "wild" then
            local actLine = p.action and (p.action .. (p.target and (": " .. p.target) or "")) or "Capture wild pet in zone"
            GameTooltip:AddLine(actLine, 1, 0.9, 0.5, true)
        end
        if p.cost then
            GameTooltip:AddLine("Cost: " .. p.cost, 1, 0.82, 0.2, true)
        end
        if p.repFactionID and p.repStanding then
            local standingLabel = ns.DB:StandingLabel(p.repStanding)
            local have = ns.Collection:GetFactionStanding(p.repFactionID)
            local haveLabel = ns.DB:StandingLabel(have)
            local color = (have >= p.repStanding) and "|cff44ff44" or "|cffff6666"
            GameTooltip:AddLine(("Reputation: %s required %s(have %s)|r"):format(standingLabel, color, haveLabel), 0.9, 0.7, 1, true)
        end
        if p.costCurrencyID and p.costAmount then
            local have = ns.Collection:GetCurrencyAmount(p.costCurrencyID)
            local color = (have >= p.costAmount) and "|cff44ff44" or "|cffff6666"
            GameTooltip:AddLine(("Currency check: %s%d / %d|r"):format(color, have, p.costAmount), 0.9, 0.7, 1, true)
        end
        if p.prereq then
            GameTooltip:AddLine("Prereq: " .. p.prereq, 0.8, 0.8, 1, true)
        end
        GameTooltip:AddLine(("Source: %s%s"):format(p.source, p.weekly and " (weekly)" or ""), 0.6, 0.8, 1)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Left-click: set waypoint", 0.6, 1, 0.6)
        GameTooltip:AddLine("Right-click or x: skip this pet", 1, 0.6, 0.6)
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    rows[i] = r
    return r
end

function UI:Refresh()
    if not panel then return end

    local route = ns.state.route
    local idx = ns.state.currentIndex
    local total = #route
    local remaining = math.max(0, total - idx + 1)
    local done = total - remaining

    local sum = ns.DB:GetSummary()
    panel.subtitle:SetText(("%d stops  |  %d done  |  %d to go    |  Pets: %d missing of %d tracked"):format(
        total, done, remaining, sum.missingTotal, sum.total))

    -- Place rows
    for i, stop in ipairs(route) do
        local r = getRow(i)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -((i - 1) * (ROW_H + 2)))
        r:Show()
        r.stop = stop
        r.index = i
        r.idxLabel:SetText(tostring(i))
        local zone = C_Map.GetMapInfo(stop.mapID)
        local nameStr = stop.name
        if zone then nameStr = nameStr .. "  |cff888888- " .. zone.name .. "|r" end
        if stop.cost then nameStr = nameStr .. "  |cffffcc44(" .. stop.cost .. ")|r" end
        r.name:SetText(nameStr)
        local srcStr = stop.source .. (stop.weekly and " (W)" or "")
        if stop.repFactionID and stop.repStanding then
            srcStr = "|cffcc99ff" .. ns.DB:StandingLabel(stop.repStanding):sub(1, 3) .. "|r " .. srcStr
        end
        r.source:SetText(srcStr)

        if i < idx then
            r:SetBackdropColor(0, 0.4, 0, 0.3)   -- done
            r.name:SetAlpha(0.5)
        elseif i == idx then
            r:SetBackdropColor(0.4, 0.4, 0, 0.5) -- current
            r.name:SetAlpha(1)
        else
            r:SetBackdropColor(0, 0, 0, 0.3)
            r.name:SetAlpha(1)
        end
    end
    -- Hide extras
    for i = #route + 1, #self.rows do self.rows[i]:Hide() end

    content:SetHeight(math.max(1, #route * (ROW_H + 2)))
end

function UI:Show()    if panel then panel:Show(); self:Refresh() end end
function UI:Hide()    if panel then panel:Hide() end end
function UI:Toggle()
    if not panel then return end
    if panel:IsShown() then panel:Hide() else panel:Show(); self:Refresh() end
end
