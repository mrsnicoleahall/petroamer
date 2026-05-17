-- =====================================================================
-- Pet Roamer - Router
-- =====================================================================
-- Builds the weekly "round-the-game" path.
--
-- Strategy (skyriding mode = straight-line distance):
--   1. Get missing pets from Collection
--   2. Group by continent
--   3. Order continents by current proximity (player continent first)
--   4. Within each continent, group by mapID (zone)
--   5. Run nearest-neighbor TSP across zone-centroids -> zone order
--   6. Within each zone, nearest-neighbor across the zone's pet pins
--   7. Cap to settings.maxStopsPerWeek (default 60)
--
-- Resequence() is a cheap variant that just re-runs steps 5-6 over
-- the *remaining* pets (the ones we haven't completed yet) starting
-- from the player's current location.
-- =====================================================================

local ADDON_NAME, ns = ...
ns.Router = ns.Router or {}
local Router = ns.Router

-- ---------------------------------------------------------------------
-- Returns approximate continent-centroid mapID coords (just for ordering)
-- Since we can't easily compute cross-continent distance, we use a
-- continent priority order and ALWAYS keep the player's current
-- continent first.
-- ---------------------------------------------------------------------
local CONTINENT_DEFAULT_ORDER = {
    -- This is a "near-to-far" ordering that roughly minimizes total flight
    -- time when running the whole world; adjusted at runtime so the player's
    -- current continent leads.
    11, -- TWW (current expansion gets prio)
    10, -- Dragonflight
    9,  -- Shadowlands
    8,  -- BfA
    7,  -- Legion
    5,  -- Pandaria
    6,  -- Draenor
    4,  -- Northrend
    3,  -- Outland
    1,  -- Eastern Kingdoms
    2,  -- Kalimdor
}

-- ---------------------------------------------------------------------
-- Compute zone centroid in fractional map coords (just the mean of pet pins)
-- ---------------------------------------------------------------------
local function zoneCentroid(pets)
    local sx, sy, n = 0, 0, 0
    for _, p in ipairs(pets) do
        sx, sy, n = sx + p.x, sy + p.y, n + 1
    end
    if n == 0 then return 0.5, 0.5 end
    return sx / n, sy / n
end

-- ---------------------------------------------------------------------
-- Nearest-neighbor TSP over a list of (mapID, x, y) points.
-- Starts at startIdx if given, else 1.
-- Returns ordered list of indices into `points`.
-- ---------------------------------------------------------------------
local function nearestNeighbor(points, startIdx)
    local n = #points
    if n == 0 then return {} end

    local visited = {}
    local order   = {}
    local curIdx  = startIdx or 1

    visited[curIdx] = true
    table.insert(order, curIdx)

    for _ = 2, n do
        local cur = points[curIdx]
        local bestIdx, bestD = nil, math.huge
        for i = 1, n do
            if not visited[i] then
                local p = points[i]
                local d
                if p.mapID == cur.mapID then
                    d = ns:Distance(cur.mapID, cur.x, cur.y, p.x, p.y)
                else
                    -- Different zones - use a large constant plus map-space distance
                    -- so we always finish a zone before flying away.
                    d = 30000 + ns:Distance(cur.mapID, cur.x, cur.y, p.x, p.y)
                end
                if d < bestD then
                    bestD, bestIdx = d, i
                end
            end
        end
        if not bestIdx then break end
        visited[bestIdx] = true
        table.insert(order, bestIdx)
        curIdx = bestIdx
    end

    return order
end

-- ---------------------------------------------------------------------
-- Public: build a fresh route from scratch
-- ---------------------------------------------------------------------
function Router:BuildRoute(reason)
    local missing = ns.Collection:GetMissingPets()
    ns.state.missingCount = #missing

    if #missing == 0 then
        ns.state.route        = {}
        ns.state.currentIndex = 1
        if ns.UI and ns.UI.Refresh then ns.UI:Refresh() end
        if ns.HUD and ns.HUD.Refresh then ns.HUD:Refresh() end
        if ns.MapOverlay and ns.MapOverlay.Refresh then ns.MapOverlay:Refresh() end
        return
    end

    -- Player location
    local playerMap = C_Map.GetBestMapForUnit("player")
    local playerCont = playerMap and ns.DB:ContinentOf(playerMap) or 11
    local playerX, playerY = 0.5, 0.5
    if playerMap then
        local pos = C_Map.GetPlayerMapPosition(playerMap, "player")
        if pos then playerX, playerY = pos:GetXY() end
    end

    -- ---- 1. Group missing pets by continent and zone
    local byCont = {}
    for _, p in ipairs(missing) do
        local c = ns.DB:ContinentOf(p.mapID)
        byCont[c] = byCont[c] or {}
        byCont[c][p.mapID] = byCont[c][p.mapID] or {}
        table.insert(byCont[c][p.mapID], p)
    end

    -- ---- 2. Continent visit order (player's first)
    local contOrder = { playerCont }
    local seen = { [playerCont] = true }
    for _, c in ipairs(CONTINENT_DEFAULT_ORDER) do
        if not seen[c] and byCont[c] then
            table.insert(contOrder, c)
            seen[c] = true
        end
    end
    -- Any pets in continents not in the default list - tack them on
    for c in pairs(byCont) do
        if not seen[c] then table.insert(contOrder, c); seen[c] = true end
    end

    -- ---- 3. Within each continent, order zones via nearest-neighbor
    --        over the zone centroids (treating cross-zone hops as same-continent)
    local route = {}
    local currentMapID, currentX, currentY = playerMap, playerX, playerY

    for _, c in ipairs(contOrder) do
        local zones = byCont[c]
        if zones then
            local zonePoints = {}
            for mapID, pets in pairs(zones) do
                local cx, cy = zoneCentroid(pets)
                table.insert(zonePoints, { mapID = mapID, x = cx, y = cy, pets = pets })
            end

            -- Inject a fake "current location" point at index 1 so nearest-neighbor
            -- starts from where we are
            table.insert(zonePoints, 1, { mapID = currentMapID or zonePoints[1].mapID,
                                           x = currentX, y = currentY,
                                           pets = nil, _start = true })

            local zoneOrderIdx = nearestNeighbor(zonePoints, 1)

            for _, zi in ipairs(zoneOrderIdx) do
                local z = zonePoints[zi]
                if not z._start then
                    -- ---- 4. Nearest-neighbor within the zone, starting from our
                    --        last in-route stop (or zone-entry point)
                    local entryPoints = {}
                    table.insert(entryPoints, { mapID = z.mapID, x = currentX or 0.5, y = currentY or 0.5, _entry = true })
                    for _, p in ipairs(z.pets) do
                        table.insert(entryPoints, p)
                    end
                    local order = nearestNeighbor(entryPoints, 1)
                    for _, oi in ipairs(order) do
                        local pt = entryPoints[oi]
                        if not pt._entry then
                            table.insert(route, pt)
                            currentMapID, currentX, currentY = pt.mapID, pt.x, pt.y
                        end
                    end
                end
            end
        end
    end

    -- ---- 5. Cap to settings.maxStopsPerWeek
    local cap = (PetRoamerDB and PetRoamerDB.settings and PetRoamerDB.settings.maxStopsPerWeek) or 60
    while #route > cap do table.remove(route) end

    ns.state.route        = route
    ns.state.currentIndex = 1
    ns.state.lastRouteBuild = GetTime()

    if ns.UI and ns.UI.Refresh then ns.UI:Refresh() end
    if ns.HUD and ns.HUD.Refresh then ns.HUD:Refresh() end
    if ns.MapOverlay and ns.MapOverlay.Refresh then ns.MapOverlay:Refresh() end

    -- Push the first waypoint
    if PetRoamerDB and PetRoamerDB.settings and PetRoamerDB.settings.autoSetWaypoint then
        if ns.Waypoints and ns.Waypoints.SetCurrentStop then
            ns.Waypoints:SetCurrentStop()
        end
    end

    if reason then
        ns:Print("Route built (%d stops) - %s", #route, reason)
    else
        ns:Print("Route built (%d stops).", #route)
    end
end

-- ---------------------------------------------------------------------
-- Resequence: cheap, dynamic re-ordering of the REMAINING route as we
-- move around. Doesn't fetch missing pets again.
-- ---------------------------------------------------------------------
function Router:Resequence()
    if not ns.state.route or #ns.state.route == 0 then return end
    local idx = ns.state.currentIndex
    if idx >= #ns.state.route then return end

    -- Slice remaining stops
    local remaining = {}
    for i = idx, #ns.state.route do
        table.insert(remaining, ns.state.route[i])
    end

    -- Prepend player position as starting point
    local pmap = C_Map.GetBestMapForUnit("player")
    local px, py = 0.5, 0.5
    if pmap then
        local pos = C_Map.GetPlayerMapPosition(pmap, "player")
        if pos then px, py = pos:GetXY() end
    end
    table.insert(remaining, 1, { mapID = pmap or remaining[1].mapID, x = px, y = py, _start = true })

    local order = nearestNeighbor(remaining, 1)

    -- Rebuild the route from idx onward in new order (skip the _start sentinel)
    local newTail = {}
    for _, oi in ipairs(order) do
        local p = remaining[oi]
        if not p._start then table.insert(newTail, p) end
    end

    -- Splice
    for i = 1, #newTail do
        ns.state.route[idx + i - 1] = newTail[i]
    end

    if PetRoamerDB and PetRoamerDB.settings and PetRoamerDB.settings.autoSetWaypoint then
        if ns.Waypoints and ns.Waypoints.SetCurrentStop then
            ns.Waypoints:SetCurrentStop()
        end
    end
end

-- ---------------------------------------------------------------------
-- Advance: mark current stop done and move to the next
-- ---------------------------------------------------------------------
function Router:Advance(reason)
    local cur = ns.state.route[ns.state.currentIndex]
    if cur then
        if cur.weekly then ns.Collection:MarkCompleted(cur.speciesID) end
        ns:Print("Completed: %s (%s)", cur.name, reason or "manual")
    end
    ns.state.currentIndex = ns.state.currentIndex + 1
    if PetRoamerDB and PetRoamerDB.settings and PetRoamerDB.settings.autoSetWaypoint then
        if ns.Waypoints and ns.Waypoints.SetCurrentStop then
            ns.Waypoints:SetCurrentStop()
        end
    end
    if ns.UI and ns.UI.Refresh then ns.UI:Refresh() end
    if ns.HUD and ns.HUD.Refresh then ns.HUD:Refresh() end
    if ns.MapOverlay and ns.MapOverlay.Refresh then ns.MapOverlay:Refresh() end
end

function Router:Skip()
    local cur = ns.state.route[ns.state.currentIndex]
    if cur then ns.Collection:Skip(cur.speciesID) end
    self:Advance("skipped")
end

-- Skip a specific route index (any row, not just the current one).
-- Adds the pet to the saved skip list, then removes it from the route
-- in place so we don't need a full rebuild.
function Router:SkipAt(idx)
    local stop = ns.state.route[idx]
    if not stop then return end
    ns.Collection:Skip(stop.speciesID)
    table.remove(ns.state.route, idx)

    -- If we skipped something at or before the cursor, pull the cursor back
    if idx < ns.state.currentIndex then
        ns.state.currentIndex = ns.state.currentIndex - 1
    end
    -- If the cursor now points past the end (we skipped the last one), clamp it
    if ns.state.currentIndex > #ns.state.route then
        ns.state.currentIndex = math.max(1, #ns.state.route)
    end

    ns:Print("Skipped: %s", stop.name)

    -- Re-aim the waypoint if the current stop changed
    if PetRoamerDB and PetRoamerDB.settings and PetRoamerDB.settings.autoSetWaypoint then
        if ns.Waypoints and ns.Waypoints.SetCurrentStop then
            ns.Waypoints:SetCurrentStop()
        end
    end
    if ns.UI and ns.UI.Refresh then ns.UI:Refresh() end
    if ns.HUD and ns.HUD.Refresh then ns.HUD:Refresh() end
    if ns.MapOverlay and ns.MapOverlay.Refresh then ns.MapOverlay:Refresh() end
end

-- Skip by species ID (used by slash command "skip <name>")
function Router:SkipSpecies(speciesID)
    if not speciesID then return false end
    for i = #ns.state.route, 1, -1 do
        if ns.state.route[i].speciesID == speciesID then
            self:SkipAt(i)
            return true
        end
    end
    -- Pet isn't in the current route - still save it as skipped so future
    -- rebuilds exclude it
    ns.Collection:Skip(speciesID)
    return false
end

-- Find a stop by partial (case-insensitive) name match in the current route.
-- Returns the route index, or nil. Used by slash commands.
function Router:FindByName(query)
    if not query or query == "" then return nil end
    local q = query:lower()
    for i, stop in ipairs(ns.state.route) do
        if stop.name:lower():find(q, 1, true) then
            return i
        end
    end
    return nil
end

function Router:CurrentStop()
    return ns.state.route[ns.state.currentIndex]
end
