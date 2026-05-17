-- =====================================================================
-- Pet Roamer - Slash commands
-- =====================================================================
-- /petroamer  (alias /pr)
--    (no args)    toggle the route panel
--    rebuild      force a fresh route build
--    next         advance to the next stop (same as "Got It")
--    skip         skip the current stop
--    here         set a waypoint to the current stop
--    hud          toggle the HUD
--    pins         toggle map pins
--    tomtom       toggle TomTom integration
--    reset        wipe weekly completion + skips
--    status       print missing-pet count and current target
-- =====================================================================

local ADDON_NAME, ns = ...

SLASH_PETROAMER1 = "/petroamer"
SLASH_PETROAMER2 = "/pr"

local function help()
    ns:Print("Commands: |cff00ff00rebuild|r, |cff00ff00bootstrap|r, |cff00ff00next|r, |cff00ff00skip [name]|r, |cff00ff00unskip <name>|r, |cff00ff00skiplist|r, |cff00ff00here|r, |cff00ff00hud|r, |cff00ff00pins|r, |cff00ff00tomtom|r, |cff00ff00events|r, |cff00ff00afford|r, |cff00ff00reset|r, |cff00ff00status|r")
end

SlashCmdList["PETROAMER"] = function(msg)
    msg = (msg or ""):lower():match("^%s*(.-)%s*$")
    if msg == "" then
        ns.UI:Toggle()
    elseif msg == "rebuild" then
        ns.Router:BuildRoute("slash")
    elseif msg == "bootstrap" then
        local added = ns.DB:BootstrapFromBPC()
        ns:Print("Bootstrap added %d wild-pet stops (DB total: %d).", added or 0, ns.DB:Count())
        ns.Router:BuildRoute("post-bootstrap")
    elseif msg == "next" then
        ns.Router:Advance("slash")
    elseif msg == "skip" then
        ns.Router:Skip()
    elseif msg:sub(1, 5) == "skip " then
        local query = msg:sub(6)
        local idx = ns.Router:FindByName(query)
        if idx then
            ns.Router:SkipAt(idx)
        else
            ns:Print("No route stop matched '%s'.", query)
        end
    elseif msg:sub(1, 7) == "unskip " then
        local query = msg:sub(8)
        -- Walk the saved skip list and unskip any matching speciesID
        local hits = 0
        if PetRoamerDB and PetRoamerDB.skipped and ns.DB and ns.DB.pets then
            local q = query:lower()
            for _, p in ipairs(ns.DB.pets) do
                if PetRoamerDB.skipped[p.speciesID] and p.name:lower():find(q, 1, true) then
                    PetRoamerDB.skipped[p.speciesID] = nil
                    hits = hits + 1
                    ns:Print("Unskipped: %s", p.name)
                end
            end
        end
        if hits == 0 then
            ns:Print("No skipped pets matched '%s'.", query)
        else
            ns.Router:BuildRoute("unskip")
        end
    elseif msg == "skiplist" then
        local n = 0
        if PetRoamerDB and PetRoamerDB.skipped and ns.DB and ns.DB.pets then
            for _, p in ipairs(ns.DB.pets) do
                if PetRoamerDB.skipped[p.speciesID] then
                    n = n + 1
                    ns:Print("  %d. %s", n, p.name)
                end
            end
        end
        if n == 0 then ns:Print("No skipped pets.") else ns:Print("(%d skipped - /pr unskip <name> to restore)", n) end
    elseif msg == "here" then
        ns.Waypoints:SetCurrentStop()
        ns:Print("Waypoint refreshed.")
    elseif msg == "hud" then
        PetRoamerDB.settings.showHUD = not PetRoamerDB.settings.showHUD
        ns.HUD:Refresh()
        ns:Print("HUD: " .. (PetRoamerDB.settings.showHUD and "ON" or "OFF"))
    elseif msg == "pins" then
        PetRoamerDB.settings.showMapPins = not PetRoamerDB.settings.showMapPins
        ns.MapOverlay:Refresh()
        ns:Print("Map pins: " .. (PetRoamerDB.settings.showMapPins and "ON" or "OFF"))
    elseif msg == "tomtom" then
        PetRoamerDB.settings.useTomTom = not PetRoamerDB.settings.useTomTom
        ns:Print("TomTom integration: " .. (PetRoamerDB.settings.useTomTom and "ON" or "OFF"))
        ns.Waypoints:SetCurrentStop()
    elseif msg == "events" then
        PetRoamerDB.settings.suppressWorldEvents = not PetRoamerDB.settings.suppressWorldEvents
        ns:Print("Suppress world-event pets: " .. (PetRoamerDB.settings.suppressWorldEvents and "ON (hidden)" or "OFF (included)"))
        ns.Collection:ClearWorldEventCache()
        ns.Router:BuildRoute("events toggle")
    elseif msg == "afford" then
        PetRoamerDB.settings.autoSkipUnaffordable = not PetRoamerDB.settings.autoSkipUnaffordable
        ns:Print("Auto-skip unaffordable pets: " .. (PetRoamerDB.settings.autoSkipUnaffordable and "ON (hidden)" or "OFF (included)"))
        ns.Router:BuildRoute("afford toggle")
    elseif msg == "reset" then
        wipe(PetRoamerDB.completedWeekly)
        wipe(PetRoamerDB.skipped)
        ns.Router:BuildRoute("reset")
        ns:Print("Weekly tracking + skips cleared.")
    elseif msg == "status" then
        local stop = ns.Router:CurrentStop()
        local sum  = ns.DB:GetSummary()
        ns:Print("DB total: %d  |  You own: %d  |  Missing: %d",
            sum.total, sum.owned, sum.missingTotal)
        ns:Print("  by source - wild:%d  drop:%d  vendor:%d  weekly:%d  quest:%d  rep:%d",
            sum.missing.wild, sum.missing.drop, sum.missing.vendor,
            sum.missing.weekly, sum.missing.quest, sum.missing.rep)
        ns:Print("Route: %d stops, %d remaining",
            #ns.state.route, math.max(0, #ns.state.route - ns.state.currentIndex + 1))
        if stop then
            local z = C_Map.GetMapInfo(stop.mapID)
            ns:Print("Next: %s (%s) in %s", stop.name, stop.source, z and z.name or stop.mapID)
        else
            ns:Print("No active target. /pr rebuild")
        end
    else
        help()
    end
end
