-- =====================================================================
-- Pet Roamer - PetDatabase
-- =====================================================================
-- Seed database of pet objectives. Each entry describes WHERE to go to
-- attempt a pet you might be missing.
--
-- Schema:
--   speciesID  number   Battle pet species ID (matches C_PetJournal)
--   name       string   Display name
--   source     string   "wild" | "drop" | "vendor" | "weekly" | "quest" | "rep"
--   mapID      number   UiMapID of the zone the pin lives in
--   x, y       number   Map coords as 0..1 fractions
--   weekly     bool     True if this resets weekly (boss kill, weekly quest, etc)
--   notes      string   Short hint shown in the UI/tooltip
--
-- How-to-get fields (all optional):
--   action            string   Verb: "Buy", "Loot", "Kill", "Capture", "Complete", "Earn"
--   target            string   Specific NPC, boss, quest, or item being acted on
--   cost              string   Human-readable currency or material cost ("200 Apexis Crystals")
--   prereq            string   Required reputation/quest/unlock to be eligible (display only)
--
-- Structured affordability fields (optional - powers auto-skip):
--   costCurrencyID    number   currencyID for C_CurrencyInfo.GetCurrencyInfo
--   costAmount        number   amount required of that currency
--   repFactionID      number   factionID for C_Reputation/GetFactionInfoByID
--   repStanding       number   1=Hated 2=Hostile 3=Unfriendly 4=Neutral 5=Friendly
--                              6=Honored 7=Revered 8=Exalted (min required)
--
-- Bootstrapped wild pets get action="Capture" automatically.
--
-- Common currency IDs:
--   823  Apexis Crystal       (WoD)
--   241  Champion's Seal       (Argent Tournament)
--   777  Timeless Coin         (MoP - Timeless Isle)
--   1416 Pet Charm             (BfA+ pet battles)
--
-- Common faction IDs (rep-gated pets):
--   1073 Kalu'ak (Wrath)
--   1106 Argent Crusade
--   1090 Kirin Tor (Wrath)
--   1156 The Ashtongue Deathsworn
--
-- IMPORTANT: This is seed data. Add / correct entries freely - the addon
-- reads this table every login. Coordinates target a sensible "stand here"
-- spot (boss room, vendor, weekly NPC, or a wild-pet hotspot).
--
-- After editing, /reload in-game.
-- =====================================================================

local ADDON_NAME, ns = ...
ns.DB = ns.DB or {}

ns.DB.pets = {
    -- ==========================================================
    -- WRATH OF THE LICH KING - Northrend
    -- ==========================================================
    { speciesID = 47,   name = "Mr. Bigglesworth",        source = "drop",   mapID = 123,  x = 0.50, y = 0.50, weekly = false,  notes = "Naxxramas - drops from Kel'Thuzad.",
      action = "Kill", target = "Kel'Thuzad (Naxxramas, Wrath)", cost = "Free (low drop rate)", prereq = "Solo-clear at max level" },
    { speciesID = 215,  name = "Tiny Snowman",             source = "vendor", mapID = 125,  x = 0.49, y = 0.42, weekly = false,  notes = "Winter Veil only - holiday vendor.", _worldEvent = true },
    { speciesID = 219,  name = "Father Winter's Helper",   source = "drop",   mapID = 125,  x = 0.49, y = 0.42, weekly = false,  notes = "Stolen Present (Winter Veil).",      _worldEvent = true },
    { speciesID = 220,  name = "Winter's Little Helper",   source = "drop",   mapID = 125,  x = 0.49, y = 0.42, weekly = false,  notes = "Stolen Present (Winter Veil).",      _worldEvent = true },

    -- ==========================================================
    -- CATACLYSM - Wild captures + raids
    -- ==========================================================
    { speciesID = 379,  name = "Lashtail Hatchling",       source = "drop",   mapID = 50,   x = 0.39, y = 0.71, weekly = false,  notes = "Northern Stranglethorn - Saurok hunts." },
    { speciesID = 384,  name = "Mr. Grubbs",               source = "drop",   mapID = 26,   x = 0.45, y = 0.55, weekly = false,  notes = "Eastern Plaguelands - Crypt Fiend Parts." },

    -- ==========================================================
    -- MISTS OF PANDARIA - Major source for the weekly farm
    -- ==========================================================
    { speciesID = 1153, name = "Galleon Tendril",          source = "weekly", mapID = 379,  x = 0.66, y = 0.69, weekly = true,   notes = "Galleon world boss (Valley of the Four Winds border)." },
    { speciesID = 1163, name = "Son of Animus",            source = "weekly", mapID = 422,  x = 0.55, y = 0.32, weekly = true,   notes = "Sha of Anger weekly - Kun-Lai Summit." },
    { speciesID = 1349, name = "Pandaren Air Spirit",      source = "wild",   mapID = 371,  x = 0.45, y = 0.32, weekly = false,  notes = "Jade Forest - skies." },
    { speciesID = 1463, name = "Cinder Kitten",            source = "wild",   mapID = 388,  x = 0.49, y = 0.61, weekly = false,  notes = "Townlong Steppes." },
    -- Timeless Isle bag pets
    { speciesID = 1474, name = "Skywisp Moth",             source = "wild",   mapID = 554,  x = 0.55, y = 0.42, weekly = false,  notes = "Timeless Isle - capturable." },
    { speciesID = 1475, name = "Ashwing Moth",             source = "wild",   mapID = 554,  x = 0.57, y = 0.48, weekly = false,  notes = "Timeless Isle - capturable." },
    { speciesID = 1531, name = "Death Adder Hatchling",    source = "drop",   mapID = 554,  x = 0.59, y = 0.45, weekly = false,  notes = "Timeless Isle - Garnia rare." },
    { speciesID = 1538, name = "Bonkers",                  source = "drop",   mapID = 554,  x = 0.54, y = 0.58, weekly = false,  notes = "Timeless Isle - Bufo rare." },

    -- ==========================================================
    -- WARLORDS OF DRAENOR
    -- ==========================================================
    { speciesID = 1657, name = "Lost Netherpup",           source = "quest",  mapID = 534,  x = 0.43, y = 0.69, weekly = false,  notes = "Tanaan Jungle - 'A Curious Pup' quest reward.",
      action = "Buy", target = "Apexis Crystal vendor (Lion's Watch / Vol'mar)", cost = "200 Apexis Crystals", prereq = "Tanaan Jungle unlocked",
      costCurrencyID = 823, costAmount = 200 },
    { speciesID = 1675, name = "Sentinel's Companion",     source = "vendor", mapID = 543,  x = 0.42, y = 0.40, weekly = false,  notes = "Gorgrond garrison vendor." },
    -- WoD safari rare pets (wild)
    { speciesID = 1471, name = "Cerulean Moth",            source = "wild",   mapID = 542,  x = 0.42, y = 0.57, weekly = false,  notes = "Spires of Arak." },

    -- ==========================================================
    -- LEGION - Broken Isles
    -- ==========================================================
    { speciesID = 1882, name = "Bredda's Marmot",          source = "vendor", mapID = 634,  x = 0.55, y = 0.49, weekly = false,  notes = "Stormheim - Bredda Tenderhide vendor." },
    { speciesID = 1890, name = "Dibbler",                  source = "drop",   mapID = 680,  x = 0.45, y = 0.61, weekly = false,  notes = "Suramar - Withered Army Training reward chest." },
    { speciesID = 1942, name = "Pygmy Cow",                source = "drop",   mapID = 650,  x = 0.41, y = 0.60, weekly = false,  notes = "Highmountain - Calving Season WQ." },
    { speciesID = 2008, name = "Trashy",                   source = "vendor", mapID = 646,  x = 0.51, y = 0.74, weekly = false,  notes = "Dalaran (Broken Isles) - Trader Joseph." },

    -- ==========================================================
    -- BATTLE FOR AZEROTH
    -- ==========================================================
    { speciesID = 2406, name = "Whomper",                  source = "weekly", mapID = 942,  x = 0.71, y = 0.71, weekly = true,   notes = "Stormsong Valley - weekly emissary cache." },
    { speciesID = 2473, name = "Baby Stonehide",           source = "wild",   mapID = 896,  x = 0.42, y = 0.61, weekly = false,  notes = "Drustvar." },
    { speciesID = 2547, name = "Bloodthorn Hatchling",     source = "drop",   mapID = 864,  x = 0.69, y = 0.52, weekly = false,  notes = "Vol'dun - rare in Atul'Aman." },
    { speciesID = 2614, name = "Mechantula",               source = "drop",   mapID = 1462, x = 0.71, y = 0.31, weekly = false,  notes = "Mechagon - Junkyard rares." },
    { speciesID = 2622, name = "Echoing Oozeling",         source = "drop",   mapID = 1462, x = 0.46, y = 0.43, weekly = false,  notes = "Mechagon - HK-8 Aerial Oppression Unit." },

    -- ==========================================================
    -- SHADOWLANDS
    -- ==========================================================
    { speciesID = 2906, name = "Larion Cub",               source = "rep",    mapID = 1533, x = 0.49, y = 0.78, weekly = false,  notes = "Bastion - Stewards Renown reward." },
    { speciesID = 2941, name = "Slime Serpent",            source = "drop",   mapID = 1536, x = 0.47, y = 0.42, weekly = false,  notes = "Plaguefall (M+) - Globgrog." },
    { speciesID = 2962, name = "Smelly Wreckrider",        source = "weekly", mapID = 1525, x = 0.46, y = 0.71, weekly = true,   notes = "Revendreth - weekly Theatre of Pain quest line." },
    { speciesID = 3024, name = "Subdued Lasher",           source = "drop",   mapID = 1565, x = 0.49, y = 0.61, weekly = false,  notes = "Ardenweald - Mistveil Tangle WQ." },
    { speciesID = 3084, name = "Cipher of Veiled Wings",   source = "wild",   mapID = 1970, x = 0.42, y = 0.51, weekly = false,  notes = "Zereth Mortis." },
    { speciesID = 3133, name = "Korthian Specimen",        source = "drop",   mapID = 1961, x = 0.46, y = 0.45, weekly = false,  notes = "Korthia - rare/relic drops." },

    -- ==========================================================
    -- DRAGONFLIGHT
    -- ==========================================================
    { speciesID = 3262, name = "Patrol Bot 0G-IT",         source = "drop",   mapID = 2025, x = 0.55, y = 0.60, weekly = false,  notes = "Thaldraszus - Algeth'ar Academy M+." },
    { speciesID = 3268, name = "Mossy Mistfoal",           source = "wild",   mapID = 2023, x = 0.51, y = 0.53, weekly = false,  notes = "Ohn'ahran Plains." },
    { speciesID = 3304, name = "Pebble (Stonewing)",       source = "drop",   mapID = 2022, x = 0.71, y = 0.42, weekly = false,  notes = "Waking Shores - Rumbling Hatchling rare." },
    { speciesID = 3334, name = "Aquatic Stagshell",        source = "wild",   mapID = 2024, x = 0.48, y = 0.62, weekly = false,  notes = "Azure Span - Imbu/Iskaara area." },
    { speciesID = 3431, name = "Glittering Diamondshell",  source = "weekly", mapID = 2133, x = 0.45, y = 0.62, weekly = true,   notes = "Zaralek Cavern - weekly Researchers Under Fire." },
    { speciesID = 3573, name = "Whelpling of Slime",       source = "drop",   mapID = 2200, x = 0.42, y = 0.55, weekly = false,  notes = "Emerald Dream - Smolderon raid (Amirdrassil M)." },

    -- ==========================================================
    -- THE WAR WITHIN - Khaz Algar
    -- ==========================================================
    { speciesID = 3815, name = "Bloomy",                   source = "drop",   mapID = 2248, x = 0.49, y = 0.40, weekly = false,  notes = "Isle of Dorn - Spongey rare." },
    { speciesID = 3822, name = "Snufflegold",              source = "vendor", mapID = 2248, x = 0.45, y = 0.39, weekly = false,  notes = "Dornogal vendor (Dorn)." },
    { speciesID = 3835, name = "Glimmerflit",              source = "wild",   mapID = 2215, x = 0.52, y = 0.61, weekly = false,  notes = "Hallowfall - around the Beacon." },
    { speciesID = 3847, name = "Echoling",                 source = "drop",   mapID = 2214, x = 0.41, y = 0.66, weekly = false,  notes = "The Ringing Deeps - rare The Speaker." },
    { speciesID = 3859, name = "Silken Spinner",           source = "wild",   mapID = 2255, x = 0.58, y = 0.31, weekly = false,  notes = "Azj-Kahet - silk caverns." },
    { speciesID = 3877, name = "Delveling",                source = "weekly", mapID = 2248, x = 0.47, y = 0.41, weekly = true,   notes = "Delver's Bounty weekly chest." },
    { speciesID = 3891, name = "Nerubian Egg-Tender",      source = "drop",   mapID = 2255, x = 0.61, y = 0.48, weekly = false,  notes = "Nerub-ar Palace raid (any difficulty)." },

    -- ==========================================================
    -- WORLD BOSSES / WEEKLY (cross-expansion)
    -- ==========================================================
    { speciesID = 1349, name = "Sky-Bo",                   source = "weekly", mapID = 379,  x = 0.55, y = 0.49, weekly = true,   notes = "MoP Sky Crystal weekly assemble." },

    -- ==========================================================
    -- KALU'AK / REPUTATION WEEKLY (Wrath)
    -- ==========================================================
    { speciesID = 196,  name = "Tuskarr Kite",             source = "rep",    mapID = 114,  x = 0.39, y = 0.56, weekly = false,  notes = "Kalu'ak (Wrath) - Exalted reward vendor.",
      action = "Buy", target = "Sairuk (Kaskala, Borean Tundra)", cost = "50g", prereq = "Exalted with The Kalu'ak (Wrath)",
      repFactionID = 1073, repStanding = 8 },
    { speciesID = 195,  name = "Nuts'",                    source = "vendor", mapID = 114,  x = 0.39, y = 0.56, weekly = false,  notes = "Kaskala vendor (Borean Tundra).",
      action = "Buy", target = "Sairuk (Kaskala)", cost = "40s" },

    -- ==========================================================
    -- ARGENT TOURNAMENT (weekly grounds)
    -- ==========================================================
    { speciesID = 138,  name = "Argent Squire",            source = "vendor", mapID = 118,  x = 0.76, y = 0.21, weekly = false,  notes = "Argent Tournament Grounds vendor (Alliance).",
      action = "Buy", target = "Veteran Crusader Aliocha Segard", cost = "40 Champion's Seals", prereq = "Argent Crusade Exalted (Alliance)",
      costCurrencyID = 241, costAmount = 40, repFactionID = 1106, repStanding = 8 },
    { speciesID = 139,  name = "Argent Gruntling",         source = "vendor", mapID = 118,  x = 0.76, y = 0.21, weekly = false,  notes = "Argent Tournament Grounds vendor (Horde).",
      action = "Buy", target = "Veteran Crusader Aliocha Segard", cost = "40 Champion's Seals", prereq = "Argent Crusade Exalted (Horde)",
      costCurrencyID = 241, costAmount = 40, repFactionID = 1106, repStanding = 8 },

    -- ==========================================================
    -- OLD-WORLD CLASSIC DUNGEON DROPS (iconic)
    -- ==========================================================
    { speciesID = 42,   name = "Anubisath Idol",           source = "drop",   mapID = 56,   x = 0.50, y = 0.50, weekly = false,  notes = "Temple of Ahn'Qiraj (AQ40) - Battleguard Sartura.",
      action = "Kill", target = "Battleguard Sartura (AQ40)", cost = "Free - solo run" },
    { speciesID = 68,   name = "Whiskers the Rat",         source = "drop",   mapID = 209,  x = 0.50, y = 0.50, weekly = false,  notes = "Deadmines - Captain Greenskin.",
      action = "Kill", target = "Captain Greenskin (Deadmines)", cost = "Free - solo run" },
    { speciesID = 1130, name = "Captured Forest Sprite",   source = "drop",   mapID = 233,  x = 0.50, y = 0.50, weekly = false,  notes = "Dire Maul East.",
      action = "Kill", target = "Tendris Warpwood (DM East)", cost = "Free - solo run" },
    { speciesID = 1929, name = "Hatespark the Tiny",       source = "drop",   mapID = 230,  x = 0.50, y = 0.50, weekly = false,  notes = "Blackrock Depths - Magmus.",
      action = "Kill", target = "Magmus (BRD)", cost = "Free - solo run" },

    -- ==========================================================
    -- BURNING CRUSADE - dungeon/raid drops
    -- ==========================================================
    { speciesID = 1170, name = "Tiny Sporebat",            source = "drop",   mapID = 348,  x = 0.50, y = 0.50, weekly = false,  notes = "Botanica - Warp Splinter (Tempest Keep).",
      action = "Kill", target = "Warp Splinter (Botanica)", cost = "Free - solo run" },
    { speciesID = 1133, name = "Phoenix Hatchling",         source = "drop",   mapID = 350,  x = 0.50, y = 0.50, weekly = false,  notes = "Magisters' Terrace - Kael'thas Sunstrider (Heroic).",
      action = "Kill", target = "Kael'thas (Magisters' Terrace H)", cost = "Free - solo run" },
    { speciesID = 1138, name = "Sand Kitten",               source = "wild",   mapID = 71,   x = 0.50, y = 0.50, weekly = false,  notes = "Tanaris - wild capture.",
      action = "Capture" },

    -- ==========================================================
    -- WRATH - dungeon/raid drops & vendor pets
    -- ==========================================================
    { speciesID = 1131, name = "Pengu",                     source = "rep",    mapID = 114,  x = 0.39, y = 0.56, weekly = false,  notes = "Kalu'ak (Wrath) reward vendor.",
      action = "Buy", target = "Sairuk (Kaskala)", cost = "50g", prereq = "Revered with The Kalu'ak",
      repFactionID = 1073, repStanding = 7 },
    { speciesID = 1132, name = "Magical Crawdad",           source = "drop",   mapID = 122,  x = 0.50, y = 0.50, weekly = false,  notes = "Mr. Pinchy (Terokkar Forest fishing).",
      action = "Fish", target = "Mr. Pinchy in Terokkar pools", cost = "Free - RNG" },
    { speciesID = 1156, name = "Mojo",                      source = "drop",   mapID = 117,  x = 0.50, y = 0.50, weekly = false,  notes = "Zul'Aman - kiss any frog after Hex Lord Malacrass.",
      action = "Quest", target = "Speak to Kazra'jin (ZA)", cost = "Free - solo" },

    -- ==========================================================
    -- CATACLYSM - vendor & rep
    -- ==========================================================
    { speciesID = 286,  name = "Guild Page (Alliance)",     source = "rep",    mapID = 84,   x = 0.62, y = 0.74, weekly = false,  notes = "Guild Vendor reward.",
      action = "Buy", target = "Guild Vendor (Stormwind)", cost = "300g", prereq = "Guild Level 25, Honored with guild" },
    { speciesID = 287,  name = "Guild Herald (Alliance)",   source = "rep",    mapID = 84,   x = 0.62, y = 0.74, weekly = false,  notes = "Guild Vendor reward.",
      action = "Buy", target = "Guild Vendor (Stormwind)", cost = "300g", prereq = "Guild Level 25, Revered with guild" },
    { speciesID = 295,  name = "Tiny Shale Spider",         source = "drop",   mapID = 207,  x = 0.31, y = 0.59, weekly = false,  notes = "Deepholm - Crysa-Jul rare.",
      action = "Kill", target = "Crysa-Jul rare", cost = "Free" },
    { speciesID = 351,  name = "Sand Scarab",               source = "vendor", mapID = 249,  x = 0.50, y = 0.50, weekly = false,  notes = "Uldum vendor - Blastenheimer."},

    -- ==========================================================
    -- MISTS OF PANDARIA - rep / vendor / world bosses
    -- ==========================================================
    { speciesID = 1271, name = "Azure Crane Chick",         source = "rep",    mapID = 422,  x = 0.55, y = 0.42, weekly = false,  notes = "Order of the Cloud Serpent reward.",
      action = "Buy", target = "Mistweaver Ku (Arboretum, Jade Forest)", cost = "100g", prereq = "Exalted with Order of the Cloud Serpent",
      repFactionID = 1271, repStanding = 8 },
    { speciesID = 1284, name = "Jade Owl",                  source = "vendor", mapID = 379,  x = 0.49, y = 0.56, weekly = false,  notes = "Jewelcrafting recipe.",
      action = "Craft", target = "Jewelcrafting profession", cost = "Materials + skill 600" },
    { speciesID = 1352, name = "Tiny Goldfish",             source = "rep",    mapID = 376,  x = 0.45, y = 0.60, weekly = false,  notes = "Anglers (MoP) faction reward.",
      action = "Buy", target = "Nat Pagle (Krasarang Anglers Wharf)", cost = "500g", prereq = "Exalted with The Anglers",
      repFactionID = 1302, repStanding = 8 },
    { speciesID = 1320, name = "Sky Lantern",               source = "vendor", mapID = 379,  x = 0.66, y = 0.69, weekly = false,  notes = "Vendor for Timeless Coins.",
      action = "Buy", target = "Mistweaver Ai (Timeless Isle)", cost = "5,000 Timeless Coins",
      costCurrencyID = 777, costAmount = 5000 },
    { speciesID = 1551, name = "Yu'la, Broodling of Yu'lon", source = "drop",  mapID = 554,  x = 0.50, y = 0.50, weekly = false,  notes = "Celestial Tournament reward.",
      action = "Win", target = "Celestial Tournament (Timeless Isle)", cost = "3 Celestial Coins" },

    -- ==========================================================
    -- WARLORDS OF DRAENOR - garrison / Apexis vendors
    -- ==========================================================
    { speciesID = 1707, name = "Sky Fry",                   source = "vendor", mapID = 525,  x = 0.43, y = 0.30, weekly = false,  notes = "Garrison Stables Lv3.",
      action = "Buy", target = "Garrison Stables vendor", cost = "Garrison resources", prereq = "Stables Lv3" },
    { speciesID = 1798, name = "Trunks",                    source = "vendor", mapID = 534,  x = 0.43, y = 0.69, weekly = false,  notes = "Tanaan vendor reward.",
      action = "Buy", target = "Apexis vendor (Lion's Watch/Vol'mar)", cost = "200 Apexis Crystals",
      costCurrencyID = 823, costAmount = 200 },
    { speciesID = 1660, name = "Trashy",                    source = "drop",   mapID = 543,  x = 0.50, y = 0.50, weekly = false,  notes = "Lumber Mill follower mission reward (RNG).",
      action = "Mission", target = "Garrison follower mission" },
    { speciesID = 1932, name = "Lil' Leftovers",            source = "weekly", mapID = 1955, x = 0.45, y = 0.45, weekly = true,   notes = "Sethekk Hollow Cooking Awakened weekly cache.",
      action = "Complete", target = "Sethekk Hollow weekly" },

    -- ==========================================================
    -- LEGION - Pet Charm vendors, rep, dungeon drops
    -- ==========================================================
    { speciesID = 1890, name = "Court Scribe",              source = "vendor", mapID = 680,  x = 0.45, y = 0.61, weekly = false,  notes = "Suramar - Withered Army Training reward chest.",
      action = "Buy", target = "First Arcanist Thalyssra (after WAT chest)", cost = "700 Ancient Mana",
      costCurrencyID = 1155, costAmount = 700 },
    { speciesID = 1934, name = "Stardust",                  source = "vendor", mapID = 627,  x = 0.42, y = 0.66, weekly = false,  notes = "Dalaran (Broken Isles) - Breanni.",
      action = "Buy", target = "Breanni (Magical Menagerie, Dalaran)", cost = "200 Polished Pet Charms",
      costCurrencyID = 1416, costAmount = 200 },
    { speciesID = 1942, name = "Pygmy Cow",                 source = "drop",   mapID = 650,  x = 0.41, y = 0.60, weekly = false,  notes = "Highmountain - Calving Season WQ.",
      action = "Complete", target = "Calving Season world quest", cost = "Free" },
    { speciesID = 2008, name = "Trashtail",                 source = "vendor", mapID = 646,  x = 0.51, y = 0.74, weekly = false,  notes = "Dalaran - Trader Joseph.",
      action = "Buy", target = "Trader Joseph (Dalaran)", cost = "50 Polished Pet Charms",
      costCurrencyID = 1416, costAmount = 50 },
    { speciesID = 1937, name = "Wondrous Wisdomball",       source = "rep",    mapID = 641,  x = 0.42, y = 0.55, weekly = false,  notes = "Dreamweavers (Legion) Exalted.",
      action = "Buy", target = "Dreamweaver Quartermaster (Val'sharah)", cost = "500g", prereq = "Exalted with Dreamweavers",
      repFactionID = 1883, repStanding = 8 },
    { speciesID = 1956, name = "Stormwing Whelpling",       source = "rep",    mapID = 634,  x = 0.55, y = 0.49, weekly = false,  notes = "Valarjar (Legion) Exalted.",
      action = "Buy", target = "Valdemar Stormseeker (Stormheim)", cost = "500g", prereq = "Exalted with Valarjar",
      repFactionID = 1948, repStanding = 8 },

    -- ==========================================================
    -- BATTLE FOR AZEROTH - rep pets / weekly / dungeon drops
    -- ==========================================================
    { speciesID = 2453, name = "Snapper",                   source = "rep",    mapID = 942,  x = 0.55, y = 0.60, weekly = false,  notes = "Storm's Wake Exalted.",
      action = "Buy", target = "Cyrus Crestfall (Boralus)", cost = "500g", prereq = "Exalted with Storm's Wake",
      repFactionID = 2162, repStanding = 8 },
    { speciesID = 2456, name = "Cap'n Crackers",            source = "rep",    mapID = 895,  x = 0.55, y = 0.45, weekly = false,  notes = "Proudmoore Admiralty Exalted.",
      action = "Buy", target = "Proudmoore Quartermaster", cost = "500g", prereq = "Exalted with Proudmoore Admiralty",
      repFactionID = 2160, repStanding = 8 },
    { speciesID = 2515, name = "Sandclaw Nestseeker",       source = "rep",    mapID = 864,  x = 0.45, y = 0.55, weekly = false,  notes = "Voldunai Exalted.",
      action = "Buy", target = "Voldunai Quartermaster", cost = "500g", prereq = "Exalted with Voldunai",
      repFactionID = 2158, repStanding = 8 },
    { speciesID = 2557, name = "Spawn of G'huun",           source = "drop",   mapID = 1148, x = 0.50, y = 0.50, weekly = false,  notes = "Uldir raid - G'huun.",
      action = "Kill", target = "G'huun (Uldir)", cost = "Free - solo at max level" },
    { speciesID = 2620, name = "Spool of Worms",            source = "drop",   mapID = 1462, x = 0.36, y = 0.74, weekly = false,  notes = "Mechagon - Operation Mechagon dungeon.",
      action = "Kill", target = "OOX-Avenger/MR (Mechagon)", cost = "Free - solo" },
    { speciesID = 2784, name = "Twilight Hatchling",        source = "drop",   mapID = 1355, x = 0.52, y = 0.52, weekly = false,  notes = "Nazjatar - Twilight Prophet Graeme rare.",
      action = "Kill", target = "Twilight Prophet Graeme rare" },

    -- ==========================================================
    -- SHADOWLANDS - covenant Renown / vendor / drops
    -- ==========================================================
    { speciesID = 2848, name = "Cinderweb Recluse",         source = "rep",    mapID = 1565, x = 0.41, y = 0.51, weekly = false,  notes = "Court of Night Renown reward.",
      action = "Buy", target = "Watcher Vesperbloom (Heart of the Forest)", cost = "150 Grateful Offerings",
      costCurrencyID = 1885, costAmount = 150 },
    { speciesID = 2901, name = "Wildseed Cradle",           source = "rep",    mapID = 1565, x = 0.49, y = 0.50, weekly = false,  notes = "Night Fae Covenant Renown reward.",
      action = "Earn", target = "Night Fae Renown 22", prereq = "Night Fae covenant" },
    { speciesID = 2934, name = "Bone Wraith",               source = "drop",   mapID = 1536, x = 0.50, y = 0.40, weekly = false,  notes = "Theater of Pain dungeon - Mordretha.",
      action = "Kill", target = "Mordretha (Theater of Pain)" },
    { speciesID = 2966, name = "Tiny Bubble",               source = "vendor", mapID = 1543, x = 0.50, y = 0.50, weekly = false,  notes = "Ve'nari (Maw vendor).",
      action = "Buy", target = "Ve'nari (Ve'nari's Refuge, The Maw)", cost = "1,500 Stygia",
      costCurrencyID = 1767, costAmount = 1500 },
    { speciesID = 3022, name = "Sun Sproutling",            source = "weekly", mapID = 1565, x = 0.51, y = 0.60, weekly = true,   notes = "Ardenweald weekly Wild Seed of Regrowth.",
      action = "Complete", target = "Tend to the Tirnenn weekly", cost = "Free" },

    -- ==========================================================
    -- DRAGONFLIGHT - faction rep pets
    -- ==========================================================
    { speciesID = 3245, name = "Wildseed Cradle Whelpling", source = "rep",    mapID = 2024, x = 0.44, y = 0.40, weekly = false,  notes = "Iskaara Tuskarr Renown reward.",
      action = "Earn", target = "Iskaara Tuskarr Renown 17", prereq = "Renown 17 with Iskaara Tuskarr",
      repFactionID = 2511, repStanding = 8 },
    { speciesID = 3267, name = "Tea-Brewing Wagon",         source = "rep",    mapID = 2023, x = 0.41, y = 0.66, weekly = false,  notes = "Maruuk Centaur Renown reward.",
      action = "Earn", target = "Maruuk Centaur Renown 13", prereq = "Renown 13 with Maruuk Centaur",
      repFactionID = 2503, repStanding = 8 },
    { speciesID = 3295, name = "Cobalt Raven",              source = "rep",    mapID = 2025, x = 0.55, y = 0.55, weekly = false,  notes = "Valdrakken Accord Renown reward.",
      action = "Earn", target = "Valdrakken Accord Renown 22", prereq = "Renown 22 with Valdrakken Accord",
      repFactionID = 2510, repStanding = 8 },
    { speciesID = 3357, name = "Niffen Diggalot",           source = "rep",    mapID = 2133, x = 0.40, y = 0.55, weekly = false,  notes = "Loamm Niffen Renown reward.",
      action = "Earn", target = "Loamm Niffen Renown 12", prereq = "Renown 12 with Loamm Niffen",
      repFactionID = 2564, repStanding = 8 },
    { speciesID = 3382, name = "Dreamtouched Faerie Dragon", source = "rep",   mapID = 2200, x = 0.50, y = 0.50, weekly = false,  notes = "Dream Wardens Renown.",
      action = "Earn", target = "Dream Wardens Renown 14", prereq = "Renown 14 with Dream Wardens",
      repFactionID = 2574, repStanding = 8 },
    { speciesID = 3450, name = "Otterworldly Otter",        source = "drop",   mapID = 2025, x = 0.62, y = 0.62, weekly = false,  notes = "Aberrus the Shadowed Crucible raid - Echo of Neltharion.",
      action = "Kill", target = "Echo of Neltharion (Aberrus)" },
    { speciesID = 3514, name = "Smolderon Ember",           source = "drop",   mapID = 2200, x = 0.50, y = 0.50, weekly = false,  notes = "Amirdrassil raid drop.",
      action = "Kill", target = "Fyrakk (Amirdrassil)" },

    -- ==========================================================
    -- THE WAR WITHIN - Khaz Algar faction rep pets
    -- ==========================================================
    { speciesID = 3795, name = "Glittering Glimmerfly",     source = "rep",    mapID = 2248, x = 0.45, y = 0.39, weekly = false,  notes = "Council of Dornogal Renown reward.",
      action = "Earn", target = "Council of Dornogal Renown 12", prereq = "Renown 12 with Council of Dornogal",
      repFactionID = 2590, repStanding = 8 },
    { speciesID = 3823, name = "Crusty",                    source = "rep",    mapID = 2214, x = 0.55, y = 0.55, weekly = false,  notes = "The Assembly of the Deeps Renown reward.",
      action = "Earn", target = "Assembly of the Deeps Renown 11", prereq = "Renown 11 with The Assembly of the Deeps",
      repFactionID = 2594, repStanding = 8 },
    { speciesID = 3841, name = "Mister Mire",               source = "rep",    mapID = 2215, x = 0.48, y = 0.55, weekly = false,  notes = "Hallowfall Arathi Renown reward.",
      action = "Earn", target = "Hallowfall Arathi Renown 15", prereq = "Renown 15 with Hallowfall Arathi",
      repFactionID = 2570, repStanding = 8 },
    { speciesID = 3868, name = "Silken Webdrake",           source = "rep",    mapID = 2255, x = 0.55, y = 0.45, weekly = false,  notes = "The Severed Threads Renown reward.",
      action = "Earn", target = "Severed Threads Renown 17", prereq = "Renown 17 with The Severed Threads",
      repFactionID = 2600, repStanding = 8 },
    { speciesID = 3892, name = "Ascendant Echo",            source = "drop",   mapID = 2255, x = 0.61, y = 0.48, weekly = false,  notes = "Nerub-ar Palace raid - Queen Ansurek.",
      action = "Kill", target = "Queen Ansurek (Nerub-ar Palace)" },

    -- ==========================================================
    -- DALARAN / BREANNI - perennial Pet Charm vendor pets
    -- ==========================================================
    { speciesID = 1942, name = "Trunks (Breanni)",          source = "vendor", mapID = 627,  x = 0.42, y = 0.66, weekly = false,  notes = "Breanni in Magical Menagerie (Dalaran, Legion).",
      action = "Buy", target = "Breanni (Dalaran)", cost = "100 Polished Pet Charms",
      costCurrencyID = 1416, costAmount = 100 },
    { speciesID = 2010, name = "Brightpaw",                 source = "vendor", mapID = 627,  x = 0.42, y = 0.66, weekly = false,  notes = "Breanni in Magical Menagerie.",
      action = "Buy", target = "Breanni (Dalaran)", cost = "200 Polished Pet Charms",
      costCurrencyID = 1416, costAmount = 200 },
    { speciesID = 2401, name = "Stitchwork",                source = "vendor", mapID = 1462, x = 0.34, y = 0.71, weekly = false,  notes = "Pet Charm vendor.",
      action = "Buy", target = "Pet Charm vendor (Boralus/Dazar'alor)", cost = "200 Polished Pet Charms",
      costCurrencyID = 1416, costAmount = 200 },
}

-- ---------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------
-- ---------------------------------------------------------------------
-- Standing labels (1-8 plus Renown fallback)
-- ---------------------------------------------------------------------
local STANDING_LABELS = {
    [1]="Hated", [2]="Hostile", [3]="Unfriendly", [4]="Neutral",
    [5]="Friendly", [6]="Honored", [7]="Revered", [8]="Exalted",
}
function ns.DB:StandingLabel(s) return STANDING_LABELS[s] or ("Standing " .. tostring(s)) end

-- ---------------------------------------------------------------------
-- Format a pet's how-to-get info as a human-readable string.
-- Used by tooltips, HUD, slash status.
-- ---------------------------------------------------------------------
function ns.DB:FormatAction(p)
    if not p then return "" end
    local parts = {}

    if p.action and p.target then
        table.insert(parts, p.action .. ": " .. p.target)
    elseif p.action then
        table.insert(parts, p.action)
    end

    if p.cost then
        table.insert(parts, "Cost: " .. p.cost)
    end

    if p.repFactionID and p.repStanding then
        table.insert(parts, ("Rep: %s with faction #%d"):format(self:StandingLabel(p.repStanding), p.repFactionID))
    end

    if p.prereq then
        table.insert(parts, "Prereq: " .. p.prereq)
    end

    if #parts == 0 then
        if p.source == "wild" then return "Action: Capture wild pet in zone" end
        return ""
    end
    return table.concat(parts, "  |  ")
end

function ns.DB:Iter()
    local i = 0
    return function()
        i = i + 1
        return self.pets[i]
    end
end

function ns.DB:Count() return #self.pets end

-- Group pets by mapID -> list of pets
function ns.DB:GetByMap()
    local byMap = {}
    for _, p in ipairs(self.pets) do
        byMap[p.mapID] = byMap[p.mapID] or {}
        table.insert(byMap[p.mapID], p)
    end
    return byMap
end

-- Continent grouping (very rough) - speeds up cross-zone sequencing
-- maps a UiMapID to a continent bucket name
ns.DB.continent = {
    -- Eastern Kingdoms
    [37]=1, [50]=1, [26]=1, [52]=1, [56]=1, [209]=1, [230]=1, [233]=1, [21]=1,
    -- Kalimdor
    [1]=2, [7]=2,
    -- Outland
    [100]=3, [102]=3, [104]=3, [105]=3, [107]=3, [108]=3, [109]=3,
    -- Northrend
    [113]=4, [114]=4, [115]=4, [116]=4, [117]=4, [118]=4, [119]=4, [120]=4, [121]=4, [123]=4, [125]=4, [127]=4,
    -- Pandaria
    [371]=5, [376]=5, [379]=5, [388]=5, [390]=5, [418]=5, [422]=5, [424]=5, [554]=5,
    -- Draenor
    [525]=6, [534]=6, [535]=6, [539]=6, [542]=6, [543]=6, [550]=6,
    -- Broken Isles / Legion
    [619]=7, [630]=7, [634]=7, [641]=7, [646]=7, [650]=7, [680]=7, [882]=7,
    -- BfA
    [862]=8, [863]=8, [864]=8, [875]=8, [876]=8, [895]=8, [896]=8, [942]=8, [1355]=8, [1462]=8,
    -- Shadowlands
    [1525]=9, [1533]=9, [1536]=9, [1543]=9, [1550]=9, [1565]=9, [1961]=9, [1970]=9,
    -- Dragonflight
    [1978]=10, [2022]=10, [2023]=10, [2024]=10, [2025]=10, [2133]=10, [2151]=10, [2200]=10,
    -- War Within
    [2214]=11, [2215]=11, [2248]=11, [2255]=11, [2274]=11,
}

function ns.DB:ContinentOf(mapID)
    -- Map ID is in the explicit table?
    local c = self.continent[mapID]
    if c then return c end

    -- Heuristic bucket by ID range so freshly-bootstrapped maps from BPC
    -- still get a reasonable continent assignment.
    if mapID >= 2200 then return 11 end  -- TWW / future
    if mapID >= 1978 then return 10 end  -- Dragonflight
    if mapID >= 1525 then return 9  end  -- Shadowlands
    if mapID >= 862  then return 8  end  -- BfA
    if mapID >= 619  then return 7  end  -- Legion
    if mapID >= 525  then return 6  end  -- Draenor
    if mapID >= 371  then return 5  end  -- Pandaria
    if mapID >= 113  then return 4  end  -- Northrend
    if mapID >= 100  then return 3  end  -- Outland
    return 99
end

-- ---------------------------------------------------------------------
-- BPC bootstrap: read every wild pet location from BattlePetCompletionist
-- and merge into our pets[] table.
--
-- BPC stores DataModule.PetData[mapID][speciesID] = "xxxYYYxxxYYY..." where
-- each spawn is a 6-char pair (3 digits x, 3 digits y, each /1000 of map).
--
-- We collapse all spawns of one species in one map into a single centroid
-- pin (one "stop" is enough - you only need ONE chance per pet).
-- ---------------------------------------------------------------------
local function tryGetBPCData()
    if not _G.LibStub then return nil end
    local ok, AceAddon = pcall(LibStub, "AceAddon-3.0", true)
    if not ok or not AceAddon then return nil end
    local ok2, BPC = pcall(AceAddon.GetAddon, AceAddon, "BattlePetCompletionist", true)
    if not ok2 or not BPC then return nil end
    if not BPC.GetModule then return nil end
    local DataModule = BPC:GetModule("DataModule", true)
    if not DataModule or not DataModule.PetData then return nil end
    return DataModule
end

function ns.DB:BootstrapFromBPC()
    local DataModule = tryGetBPCData()
    if not DataModule then
        return 0, "BattlePetCompletionist not detected; running with curated DB only."
    end

    -- Build a (speciesID,mapID) set of what's already in our table to dedup
    local have = {}
    for _, p in ipairs(self.pets) do
        have[p.speciesID * 100000 + p.mapID] = true
    end

    local added = 0
    for mapID, mapPets in pairs(DataModule.PetData) do
        for speciesID, coordStr in pairs(mapPets) do
            local key = speciesID * 100000 + mapID
            if not have[key] and type(coordStr) == "string" then
                local sx, sy, n = 0, 0, 0
                for xRaw, yRaw in coordStr:gmatch("(%d%d%d)(%d%d%d)") do
                    sx = sx + tonumber(xRaw) / 1000
                    sy = sy + tonumber(yRaw) / 1000
                    n = n + 1
                end
                if n > 0 then
                    local cx = sx / n
                    local cy = sy / n
                    -- Pull the live name; if the pet's locked behind a faction
                    -- we don't know, just skip rather than show a "nil" stop.
                    local name = C_PetJournal and C_PetJournal.GetPetInfoBySpeciesID
                                  and C_PetJournal.GetPetInfoBySpeciesID(speciesID)
                    if name then
                        table.insert(self.pets, {
                            speciesID = speciesID,
                            name      = name,
                            source    = "wild",
                            mapID     = mapID,
                            x         = cx,
                            y         = cy,
                            weekly    = false,
                            notes     = ("Wild capture - %d known spawn%s in this zone."):format(n, n == 1 and "" or "s"),
                            _fromBPC  = true,
                        })
                        have[key] = true
                        added = added + 1
                    end
                end
            end
        end
    end

    return added
end

-- ---------------------------------------------------------------------
-- Summary stats: total in DB, owned, missing, broken down by source.
-- Used by Router / UI / slash status.
-- ---------------------------------------------------------------------
function ns.DB:GetSummary()
    local total = 0
    local owned = 0
    local missing = { wild = 0, drop = 0, vendor = 0, weekly = 0, quest = 0, rep = 0, other = 0 }
    local missingTotal = 0

    for _, p in ipairs(self.pets) do
        total = total + 1
        local isOwned = false
        if C_PetJournal and C_PetJournal.GetNumCollectedInfo then
            local n = C_PetJournal.GetNumCollectedInfo(p.speciesID)
            isOwned = (n or 0) > 0
        end
        if isOwned and not p.weekly then
            owned = owned + 1
        else
            missingTotal = missingTotal + 1
            local bucket = missing[p.source] and p.source or "other"
            missing[bucket] = missing[bucket] + 1
        end
    end

    return {
        total        = total,
        owned        = owned,
        missingTotal = missingTotal,
        missing      = missing,
    }
end
