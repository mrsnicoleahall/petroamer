-- =====================================================================
-- Pet Roamer - MapOverlay
-- =====================================================================
-- Draws numbered pins for each route stop on whichever world map the
-- player is currently viewing, plus simple line segments between
-- sequential stops in the SAME zone.
-- =====================================================================

local ADDON_NAME, ns = ...
ns.MapOverlay = ns.MapOverlay or {}
local M = ns.MapOverlay

local activePins = {}
local activeLines = {}
local overlayFrame

-- ---------------------------------------------------------------------
-- Acquire/release pin frames (lightweight pool)
-- ---------------------------------------------------------------------
local pinPool = {}
local function acquirePin(parent)
    local pin = table.remove(pinPool)
    if not pin then
        pin = CreateFrame("Button", nil, parent)
        pin:SetSize(20, 20)
        pin.tex = pin:CreateTexture(nil, "OVERLAY")
        pin.tex:SetAllPoints()
        pin.tex:SetTexture("Interface\\Minimap\\ObjectIconsAtlas")
        pin.tex:SetTexCoord(0, 1, 0, 1)
        pin.tex:SetColorTexture(1, 0.85, 0, 0.85) -- gold square (replace with icon if desired)
        pin.label = pin:CreateFontString(nil, "OVERLAY", "GameFontWhiteSmall")
        pin.label:SetPoint("CENTER", pin, "CENTER", 0, 0)
        pin:SetScript("OnEnter", function(self)
            if not self.stop then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(self.stop.name, 1, 0.84, 0)
            GameTooltip:AddLine("Stop #" .. self.index, 1, 1, 1)
            GameTooltip:AddLine(self.stop.notes or "", 0.8, 0.8, 0.8, true)
            GameTooltip:AddLine(("Source: %s%s"):format(self.stop.source, self.stop.weekly and " (weekly)" or ""), 0.6, 0.8, 1)
            GameTooltip:Show()
        end)
        pin:SetScript("OnLeave", function() GameTooltip:Hide() end)
        pin:SetScript("OnClick", function(self)
            if ns.Waypoints and self.stop then
                ns.Waypoints:SetWaypoint(self.stop.mapID, self.stop.x, self.stop.y, self.stop.name)
                ns:Print("Waypoint set: " .. self.stop.name)
            end
        end)
    end
    pin:SetParent(parent)
    pin:Show()
    return pin
end

local function releasePin(pin)
    pin:Hide()
    pin:ClearAllPoints()
    table.insert(pinPool, pin)
end

-- ---------------------------------------------------------------------
-- Init: hook the WorldMapFrame
-- ---------------------------------------------------------------------
function M:Init()
    if not WorldMapFrame then return end
    overlayFrame = CreateFrame("Frame", "PetRoamerMapOverlay", WorldMapFrame.ScrollContainer)
    overlayFrame:SetAllPoints()
    overlayFrame:SetFrameStrata("HIGH")

    WorldMapFrame:HookScript("OnShow", function() M:Refresh() end)
    if WorldMapFrame.OnMapChanged then
        hooksecurefunc(WorldMapFrame, "OnMapChanged", function() M:Refresh() end)
    end
end

-- ---------------------------------------------------------------------
-- Refresh: rebuild the pin overlay for the currently displayed map
-- ---------------------------------------------------------------------
function M:Refresh()
    if not overlayFrame or not WorldMapFrame or not WorldMapFrame:IsShown() then return end
    if not PetRoamerDB or not PetRoamerDB.settings or not PetRoamerDB.settings.showMapPins then
        -- release everything
        for _, pin in ipairs(activePins) do releasePin(pin) end
        wipe(activePins)
        return
    end

    -- release previous pins
    for _, pin in ipairs(activePins) do releasePin(pin) end
    wipe(activePins)

    local mapID = WorldMapFrame:GetMapID()
    if not mapID then return end

    local container = WorldMapFrame.ScrollContainer
    local w = container:GetWidth()
    local h = container:GetHeight()

    for i = ns.state.currentIndex, #ns.state.route do
        local stop = ns.state.route[i]
        if stop and stop.mapID == mapID then
            local pin = acquirePin(overlayFrame)
            pin.stop = stop
            pin.index = i
            pin.label:SetText(tostring(i))
            local px = stop.x * w
            local py = -stop.y * h
            pin:ClearAllPoints()
            pin:SetPoint("CENTER", overlayFrame, "TOPLEFT", px, py)
            if i == ns.state.currentIndex then
                pin.tex:SetColorTexture(0.2, 1, 0.3, 0.9) -- next-up = green
            else
                pin.tex:SetColorTexture(1, 0.85, 0, 0.85) -- queued = gold
            end
            table.insert(activePins, pin)
        end
    end
end
