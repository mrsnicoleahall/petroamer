-- =====================================================================
-- Pet Roamer - Core
-- =====================================================================
-- Establishes the addon namespace, event frame, and shared utilities.
-- All other files attach themselves to the PetRoamer table.
-- =====================================================================

local ADDON_NAME, ns = ...

-- Public addon table (also exposed as a global for slash-handler debugging)
PetRoamer = ns
ns.NAME    = ADDON_NAME
ns.VERSION = "1.0.0"

-- Sub-modules will populate themselves into these slots
ns.DB          = {}   -- PetDatabase
ns.Collection  = {}   -- C_PetJournal reader
ns.Router      = {}   -- TSP route builder
ns.Waypoints   = {}   -- TomTom / Blizz waypoint bridge
ns.MapOverlay  = {}   -- world-map pin layer
ns.HUD         = {}   -- on-screen "next pet" indicator
ns.UI          = {}   -- main panel

-- Runtime state (rebuilt every login, no need to save)
ns.state = {
    route          = {},      -- ordered list of pet stop tables
    currentIndex   = 1,       -- pointer into route
    playerMapID    = nil,
    playerX        = nil,
    playerY        = nil,
    lastRouteBuild = 0,
    missingCount   = 0,
}

-- Default saved-vars shape. Filled by Core:InitDB on ADDON_LOADED.
ns.defaults = {
    weeklyResetAt    = 0,      -- epoch second of the *next* weekly reset we expect
    completedWeekly  = {},     -- [speciesID] = true, cleared on weekly reset
    skipped          = {},     -- [speciesID] = true, cleared manually
    settings = {
        showHUD            = true,
        showMapPins        = true,
        autoSetWaypoint    = true,
        useTomTom          = true,    -- if installed
        movementThreshold  = 80,      -- yards before route recompute
        maxStopsPerWeek    = 60,      -- cap to keep runs sane
        includeWildPets    = true,
        includeDrops       = true,
        includeVendor      = true,
        includeWeekly      = true,
        suppressWorldEvents= true,    -- holiday/seasonal pets are hidden by default
        autoSkipUnaffordable=true,    -- hide pets you can't afford the currency for OR don't have the rep for
    },
}

-- ---------------------------------------------------------------------
-- Utility: shallow merge defaults into target without clobbering user data
-- ---------------------------------------------------------------------
local function mergeDefaults(target, defaults)
    if type(target) ~= "table" then target = {} end
    for k, v in pairs(defaults) do
        if type(v) == "table" then
            target[k] = mergeDefaults(target[k], v)
        elseif target[k] == nil then
            target[k] = v
        end
    end
    return target
end
ns.mergeDefaults = mergeDefaults

-- ---------------------------------------------------------------------
-- Utility: chat printer (gold prefix)
-- ---------------------------------------------------------------------
function ns:Print(msg, ...)
    if select("#", ...) > 0 then msg = msg:format(...) end
    DEFAULT_CHAT_FRAME:AddMessage("|cffffd200[PetRoamer]|r " .. tostring(msg))
end

-- ---------------------------------------------------------------------
-- Utility: yards-per-map-unit lookup (approximate; good enough for TSP)
-- We use C_Map.GetMapWorldSize when available, fall back to ~10000 yards/unit
-- ---------------------------------------------------------------------
local mapSizeCache = {}
function ns:GetMapWorldSize(uiMapID)
    if not uiMapID then return 10000, 10000 end
    if mapSizeCache[uiMapID] then return mapSizeCache[uiMapID][1], mapSizeCache[uiMapID][2] end
    local w, h
    if C_Map.GetMapWorldSize then
        w, h = C_Map.GetMapWorldSize(uiMapID)
    end
    if not w or w == 0 then w, h = 10000, 10000 end
    mapSizeCache[uiMapID] = { w, h }
    return w, h
end

-- ---------------------------------------------------------------------
-- Utility: in-map straight-line distance in yards
-- ---------------------------------------------------------------------
function ns:Distance(mapID, x1, y1, x2, y2)
    local w, h = self:GetMapWorldSize(mapID)
    local dx = (x2 - x1) * w
    local dy = (y2 - y1) * h
    return math.sqrt(dx * dx + dy * dy)
end

-- ---------------------------------------------------------------------
-- Utility: weekly reset detection
-- ---------------------------------------------------------------------
function ns:GetWeeklyResetEpoch()
    -- C_DateAndTime.GetSecondsUntilWeeklyReset returns seconds from now
    if C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset then
        return time() + C_DateAndTime.GetSecondsUntilWeeklyReset()
    end
    return time() + 7 * 24 * 3600
end

function ns:CheckWeeklyReset()
    local now = time()
    if not PetRoamerDB or not PetRoamerDB.weeklyResetAt or now >= PetRoamerDB.weeklyResetAt then
        wipe(PetRoamerDB.completedWeekly)
        PetRoamerDB.weeklyResetAt = self:GetWeeklyResetEpoch()
        self:Print("Weekly reset detected. Refreshing route.")
        if self.Router and self.Router.BuildRoute then
            self.Router:BuildRoute()
        end
    end
end

-- ---------------------------------------------------------------------
-- Event frame
-- ---------------------------------------------------------------------
local f = CreateFrame("Frame")
ns.eventFrame = f

f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PET_JOURNAL_LIST_UPDATE")
f:RegisterEvent("NEW_PET_ADDED")
f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
f:RegisterEvent("ZONE_CHANGED")

-- Throttle: only recompute the route at most every N seconds
local lastRouteBuild = 0
local function maybeRebuildRoute(reason)
    local now = GetTime()
    if now - lastRouteBuild < 1.5 then return end
    lastRouteBuild = now
    if ns.Router and ns.Router.BuildRoute then
        ns.Router:BuildRoute(reason)
    end
end
ns.MaybeRebuildRoute = maybeRebuildRoute

f:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        PetRoamerDB     = mergeDefaults(PetRoamerDB     or {}, ns.defaults)
        PetRoamerCharDB = PetRoamerCharDB or { firstRunComplete = false }
        ns:Print("v%s loaded. Type |cff00ff00/petroamer|r or |cff00ff00/pr|r to open.", ns.VERSION)

    elseif event == "PLAYER_LOGIN" then
        ns:CheckWeeklyReset()
        if ns.UI and ns.UI.Init       then ns.UI:Init()       end
        if ns.HUD and ns.HUD.Init     then ns.HUD:Init()      end
        if ns.MapOverlay and ns.MapOverlay.Init then ns.MapOverlay:Init() end

    elseif event == "PLAYER_ENTERING_WORLD" then
        -- Wait a beat so BattlePetCompletionist + its expansion modules
        -- have all finished registering their pet data, then bootstrap.
        C_Timer.After(2.0, function()
            local added = ns.DB:BootstrapFromBPC()
            if added and added > 0 then
                ns:Print("Bootstrapped |cff00ff00%d|r wild-pet stops from BattlePetCompletionist (total DB: %d).",
                    added, ns.DB:Count())
            end
            local sum = ns.DB:GetSummary()
            ns:Print("Collection diff: |cffffd200%d|r missing of %d tracked (wild:%d  drop:%d  vendor:%d  weekly:%d  quest:%d  rep:%d).",
                sum.missingTotal, sum.total,
                sum.missing.wild, sum.missing.drop, sum.missing.vendor,
                sum.missing.weekly, sum.missing.quest, sum.missing.rep)
            maybeRebuildRoute("PLAYER_ENTERING_WORLD")
        end)

    elseif event == "PET_JOURNAL_LIST_UPDATE" or event == "NEW_PET_ADDED" then
        C_Timer.After(0.5, function() maybeRebuildRoute(event) end)

    elseif event == "ZONE_CHANGED_NEW_AREA" or event == "ZONE_CHANGED" then
        C_Timer.After(0.5, function() maybeRebuildRoute(event) end)
    end
end)

-- ---------------------------------------------------------------------
-- Movement tracker - polls player position; if we've moved enough,
-- ask the Router to resequence the *remaining* stops (cheap).
-- ---------------------------------------------------------------------
local moveTicker
local function startMovementTicker()
    if moveTicker then return end
    moveTicker = C_Timer.NewTicker(2.0, function()
        if not PetRoamerDB or not PetRoamerDB.settings then return end
        local mapID = C_Map.GetBestMapForUnit("player")
        if not mapID then return end
        local pos = C_Map.GetPlayerMapPosition(mapID, "player")
        if not pos then return end
        local x, y = pos:GetXY()
        if not x or x == 0 then return end

        local threshold = PetRoamerDB.settings.movementThreshold or 80
        if ns.state.playerMapID == mapID
           and ns.state.playerX
           and ns:Distance(mapID, ns.state.playerX, ns.state.playerY, x, y) < threshold then
            return
        end
        ns.state.playerMapID, ns.state.playerX, ns.state.playerY = mapID, x, y

        if ns.Router and ns.Router.Resequence then
            ns.Router:Resequence()
        end
        if ns.UI and ns.UI.Refresh then ns.UI:Refresh() end
        if ns.HUD and ns.HUD.Refresh then ns.HUD:Refresh() end
    end)
end

-- Kick off the movement ticker once we're in world
f:HookScript("OnEvent", function(self, event)
    if event == "PLAYER_ENTERING_WORLD" then startMovementTicker() end
end)
