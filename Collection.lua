-- =====================================================================
-- Pet Roamer - Collection
-- =====================================================================
-- Reads C_PetJournal to determine which species the player owns and
-- exposes the list of *missing* pets from PetDatabase.
-- =====================================================================

local ADDON_NAME, ns = ...
ns.Collection = ns.Collection or {}
local Collection = ns.Collection

-- ---------------------------------------------------------------------
-- World-event / holiday detection
-- ---------------------------------------------------------------------
-- Blizzard exposes the localized source label as the global
-- BATTLE_PET_SOURCE_7 (= "World Event" in enUS). We compare against that
-- so this works in every locale.
--
-- C_PetJournal.GetPetInfoBySpeciesID returns:
--   name, icon, petType, companionID, tooltipSource, description, isWild,
--   canBattle, isTradable, isUnique, obtainable
--
-- tooltipSource is a localized string like "World Event: Winter Veil".
-- We strip color codes and check the prefix.
-- ---------------------------------------------------------------------
local worldEventCache = {}
local function stripColor(s)
    if not s then return nil end
    return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

function Collection:IsWorldEvent(speciesID)
    if not speciesID then return false end
    local cached = worldEventCache[speciesID]
    if cached ~= nil then return cached end

    if not C_PetJournal or not C_PetJournal.GetPetInfoBySpeciesID then return false end
    local _, _, _, _, tooltipSource = C_PetJournal.GetPetInfoBySpeciesID(speciesID)
    local clean = stripColor(tooltipSource)
    local isEvent = false

    if clean then
        local label = _G.BATTLE_PET_SOURCE_7  -- "World Event" (localized)
        if label and clean:find(label, 1, true) then
            isEvent = true
        else
            -- Belt-and-suspenders fallback: known event names regardless of locale
            local keywords = {
                "World Event",
                "Winter Veil", "Hallow's End", "Hallowed Wickerman",
                "Brewfest", "Noblegarden", "Midsummer", "Love is in the Air",
                "Pilgrim", "Lunar Festival", "Day of the Dead",
            }
            for _, k in ipairs(keywords) do
                if clean:find(k, 1, true) then isEvent = true; break end
            end
        end
    end

    worldEventCache[speciesID] = isEvent
    return isEvent
end

function Collection:ClearWorldEventCache()
    wipe(worldEventCache)
end

-- ---------------------------------------------------------------------
-- Affordability check - returns (canAfford, reason)
-- A pet is "unaffordable" if either:
--   - It has a costCurrencyID and player doesn't have costAmount of it
--   - It has a repFactionID and player's standing < repStanding
-- Pets with no cost/rep fields are always affordable.
-- ---------------------------------------------------------------------
function Collection:GetCurrencyAmount(currencyID)
    if not C_CurrencyInfo or not C_CurrencyInfo.GetCurrencyInfo or not currencyID then return 0 end
    local ok, info = pcall(C_CurrencyInfo.GetCurrencyInfo, currencyID)
    if not ok or not info then return 0 end
    return info.quantity or 0
end

function Collection:GetFactionStanding(factionID)
    if not factionID then return 0 end
    -- Modern API (Dragonflight+)
    if C_Reputation and C_Reputation.GetFactionDataByID then
        local ok, data = pcall(C_Reputation.GetFactionDataByID, factionID)
        if ok and data and data.currentStanding then
            return data.reaction or data.currentReactionThreshold or 0
        end
    end
    -- Legacy API
    if GetFactionInfoByID then
        local _, _, standingID = GetFactionInfoByID(factionID)
        return standingID or 0
    end
    return 0
end

function Collection:CanAfford(p)
    if not p then return true end

    if p.costCurrencyID and p.costAmount then
        local have = self:GetCurrencyAmount(p.costCurrencyID)
        if have < p.costAmount then
            return false, ("need %d of currency %d (have %d)"):format(p.costAmount, p.costCurrencyID, have)
        end
    end

    if p.repFactionID and p.repStanding then
        local standing = self:GetFactionStanding(p.repFactionID)
        if standing < p.repStanding then
            return false, ("standing %d, need %d (faction %d)"):format(standing, p.repStanding, p.repFactionID)
        end
    end

    return true
end

-- ---------------------------------------------------------------------
-- Does the player own at least one of this species?
-- ---------------------------------------------------------------------
function Collection:OwnsSpecies(speciesID)
    if not speciesID or not C_PetJournal or not C_PetJournal.GetNumCollectedInfo then
        return false
    end
    local numCollected = C_PetJournal.GetNumCollectedInfo(speciesID)
    return (numCollected or 0) > 0
end

-- ---------------------------------------------------------------------
-- Inverse helper for readability
-- ---------------------------------------------------------------------
function Collection:IsMissing(speciesID)
    return not self:OwnsSpecies(speciesID)
end

-- ---------------------------------------------------------------------
-- Returns array of pet-entries (from PetDatabase.pets) that the player
-- still needs AND that haven't been completed this week (if weekly) or
-- manually skipped.
-- ---------------------------------------------------------------------
function Collection:GetMissingPets()
    local out, settings = {}, (PetRoamerDB and PetRoamerDB.settings) or {}
    local completedWeekly = (PetRoamerDB and PetRoamerDB.completedWeekly) or {}
    local skipped         = (PetRoamerDB and PetRoamerDB.skipped) or {}

    for _, p in ipairs(ns.DB.pets) do
        local include = true

        -- Source filters
        if p.source == "wild"   and not settings.includeWildPets then include = false end
        if p.source == "drop"   and not settings.includeDrops    then include = false end
        if p.source == "vendor" and not settings.includeVendor   then include = false end
        if p.source == "weekly" and not settings.includeWeekly   then include = false end

        -- Already owned?
        if include and self:OwnsSpecies(p.speciesID) and not p.weekly then
            include = false
        end

        -- Weekly already completed?
        if include and p.weekly and completedWeekly[p.speciesID] then
            include = false
        end

        -- Manually skipped?
        if include and skipped[p.speciesID] then
            include = false
        end

        -- World event / holiday pets - suppressed by default. Either the
        -- DB entry flags them, or we detect via tooltipSource.
        if include and settings.suppressWorldEvents then
            if p._worldEvent or self:IsWorldEvent(p.speciesID) then
                include = false
            end
        end

        -- Auto-skip pets we can't currently afford (currency or reputation gated)
        if include and settings.autoSkipUnaffordable then
            local canAfford = self:CanAfford(p)
            if not canAfford then include = false end
        end

        if include then table.insert(out, p) end
    end

    return out
end

-- ---------------------------------------------------------------------
-- Mark a pet as completed for the current week (only relevant for weekly pets)
-- ---------------------------------------------------------------------
function Collection:MarkCompleted(speciesID)
    if not PetRoamerDB then return end
    PetRoamerDB.completedWeekly[speciesID] = true
end

function Collection:Skip(speciesID)
    if not PetRoamerDB then return end
    PetRoamerDB.skipped[speciesID] = true
end

function Collection:Unskip(speciesID)
    if not PetRoamerDB then return end
    PetRoamerDB.skipped[speciesID] = nil
end

function Collection:ClearSkips()
    if not PetRoamerDB then return end
    wipe(PetRoamerDB.skipped)
end
