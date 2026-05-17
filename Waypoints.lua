-- =====================================================================
-- Pet Roamer - Waypoints
-- =====================================================================
-- Bridges to TomTom if it's loaded, otherwise uses Blizzard's built-in
-- user waypoint (C_Map.SetUserWaypoint + C_SuperTrack).
-- =====================================================================

local ADDON_NAME, ns = ...
ns.Waypoints = ns.Waypoints or {}
local W = ns.Waypoints

W.currentUID = nil  -- TomTom waypoint UID

-- ---------------------------------------------------------------------
-- Is TomTom installed and the user wants us to use it?
-- ---------------------------------------------------------------------
local function useTomTom()
    if not (PetRoamerDB and PetRoamerDB.settings and PetRoamerDB.settings.useTomTom) then
        return false
    end
    return TomTom and TomTom.AddWaypoint and true or false
end

-- ---------------------------------------------------------------------
-- Clear our last waypoint (if any)
-- ---------------------------------------------------------------------
function W:Clear()
    if useTomTom() and self.currentUID then
        if TomTom.RemoveWaypoint then
            pcall(TomTom.RemoveWaypoint, TomTom, self.currentUID)
        end
        self.currentUID = nil
    else
        if C_Map and C_Map.ClearUserWaypoint then
            C_Map.ClearUserWaypoint()
        end
    end
end

-- ---------------------------------------------------------------------
-- Push a waypoint for the current Router stop
-- ---------------------------------------------------------------------
function W:SetCurrentStop()
    self:Clear()
    local stop = ns.Router:CurrentStop()
    if not stop then return end
    self:SetWaypoint(stop.mapID, stop.x, stop.y, stop.name)
end

-- ---------------------------------------------------------------------
-- Generic waypoint setter (also used by /pr goto)
-- ---------------------------------------------------------------------
function W:SetWaypoint(mapID, x, y, title)
    if not (mapID and x and y) then return end

    if useTomTom() then
        local opts = {
            title         = title or "Pet Roamer",
            persistent    = false,
            minimap       = true,
            world         = true,
            crazy         = true,   -- crazy arrow on
            from          = "PetRoamer",
        }
        local ok, uid = pcall(TomTom.AddWaypoint, TomTom, mapID, x, y, opts)
        if ok then
            self.currentUID = uid
            if TomTom.SetCrazyArrow then
                pcall(TomTom.SetCrazyArrow, TomTom, uid, 15, title or "Pet Roamer")
            end
        else
            self:_setBlizzWaypoint(mapID, x, y)
        end
    else
        self:_setBlizzWaypoint(mapID, x, y)
    end
end

function W:_setBlizzWaypoint(mapID, x, y)
    if not (C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates) then
        return
    end
    local point = UiMapPoint.CreateFromCoordinates(mapID, x, y)
    C_Map.SetUserWaypoint(point)
    if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
        C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    end
end
