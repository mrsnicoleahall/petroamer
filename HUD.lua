-- =====================================================================
-- Pet Roamer - HUD
-- =====================================================================
-- Small on-screen banner that always shows the next pet stop, its
-- zone, and the distance (within zone) to the target.
-- =====================================================================

local ADDON_NAME, ns = ...
ns.HUD = ns.HUD or {}
local HUD = ns.HUD

local hud

function HUD:Init()
    if hud then return end
    hud = CreateFrame("Frame", "PetRoamerHUD", UIParent, "BackdropTemplate")
    hud:SetSize(280, 56)
    hud:SetPoint("TOP", UIParent, "TOP", 0, -10)
    hud:SetMovable(true)
    hud:EnableMouse(true)
    hud:RegisterForDrag("LeftButton")
    hud:SetScript("OnDragStart", hud.StartMoving)
    hud:SetScript("OnDragStop", hud.StopMovingOrSizing)

    hud:SetBackdrop({
        bgFile   = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets   = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    hud:SetBackdropColor(0, 0, 0, 0.7)
    hud:SetBackdropBorderColor(1, 0.84, 0, 1)

    hud.title = hud:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    hud.title:SetPoint("TOPLEFT", hud, "TOPLEFT", 10, -6)
    hud.title:SetTextColor(1, 0.84, 0, 1)
    hud.title:SetText("Pet Roamer - Next Up")

    hud.petName = hud:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    hud.petName:SetPoint("LEFT", hud, "LEFT", 10, -2)
    hud.petName:SetText("—")

    hud.detail = hud:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    hud.detail:SetPoint("BOTTOMLEFT", hud, "BOTTOMLEFT", 10, 6)
    hud.detail:SetTextColor(0.8, 0.8, 0.8)
    hud.detail:SetText("")

    hud:SetScript("OnMouseUp", function(self, button)
        if button == "RightButton" then
            if ns.UI and ns.UI.Toggle then ns.UI:Toggle() end
        elseif button == "LeftButton" and ns.Router then
            ns.Waypoints:SetCurrentStop()
        end
    end)

    self:Refresh()
end

function HUD:Refresh()
    if not hud then return end
    if PetRoamerDB and PetRoamerDB.settings and not PetRoamerDB.settings.showHUD then
        hud:Hide(); return
    end
    hud:Show()

    local stop = ns.Router and ns.Router:CurrentStop()
    if not stop then
        hud.petName:SetText("|cff00ff00All caught up!|r")
        hud.detail:SetText(("%d missing remaining"):format(ns.state.missingCount or 0))
        return
    end

    local zone = C_Map.GetMapInfo(stop.mapID)
    local zoneName = (zone and zone.name) or ("MapID " .. stop.mapID)

    hud.petName:SetText(stop.name)

    -- distance (only meaningful if we're in the same zone as the stop)
    local pmap = C_Map.GetBestMapForUnit("player")
    local distStr = ""
    if pmap == stop.mapID then
        local pos = C_Map.GetPlayerMapPosition(pmap, "player")
        if pos then
            local px, py = pos:GetXY()
            local d = ns:Distance(pmap, px, py, stop.x, stop.y)
            distStr = (" - %d yds"):format(math.floor(d))
        end
    end

    local remaining = math.max(0, #ns.state.route - ns.state.currentIndex + 1)

    -- Append cost/rep details for the current target if known
    local extra = ""
    if stop.cost then extra = extra .. "  |cffffcc44" .. stop.cost .. "|r" end
    if stop.repFactionID and stop.repStanding then
        extra = extra .. "  |cffcc99ff(" .. ns.DB:StandingLabel(stop.repStanding) .. ")|r"
    end

    hud.detail:SetText(("%s%s%s   |cff888888[%d left]|r"):format(zoneName, distStr, extra, remaining))
end
