# Pet Roamer

A weekly "round-the-game" pet farming router for World of Warcraft. Reads
your live pet journal, figures out which pets you're missing, and builds the
shortest path through the entire world to fill in your collection — week
after week, automatically.

## Features

- **Auto-detects your collection** via `C_PetJournal` — never asks you to
  paste a list
- **Bootstraps the full pet database** from
  [Battle Pet Completionist](https://www.curseforge.com/wow/addons/battle-pet-completionist)
  if installed (1500+ wild pets across every expansion, with live name
  lookups in your client's locale)
- **Curated database** of 100+ vendor, drop, weekly, rep, and quest pets
  with structured cost and faction requirement data
- **Shortest-path routing** — nearest-neighbor TSP that respects
  continents, zones, and your current position. Recomputes as you move.
- **TomTom integration** if installed; clean Blizzard waypoint fallback
  otherwise
- **World map overlay** — numbered pins in route order, hover for details,
  click to set a waypoint
- **HUD banner** — always shows the next pet, zone, distance, and cost
- **Skip any pet from the queue** — × button, right-click, or
  `/pr skip <name>`. Skips persist across weekly resets.
- **Suppresses world-event pets** by default (Winter Veil, Hallow's End,
  etc.) so they don't clog your route when their event is dark
- **Auto-skips unaffordable pets** — pets gated by currency you don't have
  or reputation you haven't reached are filtered out automatically
- **Weekly reset detection** — clears completed weekly bosses, rebuilds
  the route

## Installation

1. Download the latest release
2. Extract so the folder is at
   `World of Warcraft/_retail_/Interface/AddOns/PetRoamer/`
3. Launch the game, enable Pet Roamer at the AddOns screen
4. Optional but recommended: install Battle Pet Completionist and TomTom

## Slash Commands

| Command | Action |
| --- | --- |
| `/pr` or `/petroamer` | Toggle the route panel |
| `/pr rebuild` | Force a fresh route build |
| `/pr bootstrap` | Re-pull wild pets from Battle Pet Completionist |
| `/pr next` | Mark the current stop done, advance |
| `/pr skip` | Skip the current/next stop |
| `/pr skip <name>` | Skip any pet in the route by partial name match |
| `/pr unskip <name>` | Restore a skipped pet |
| `/pr skiplist` | List all skipped pets |
| `/pr here` | Re-aim the waypoint to the current stop |
| `/pr hud` | Toggle the on-screen HUD |
| `/pr pins` | Toggle world map pins |
| `/pr tomtom` | Toggle TomTom integration |
| `/pr events` | Toggle world-event pet suppression |
| `/pr afford` | Toggle auto-skip of unaffordable pets |
| `/pr reset` | Wipe weekly completion + skip list |
| `/pr status` | Print missing-pet summary + current target |

## Configuration

All settings live under `PetRoamerDB.settings` and can be toggled via slash
commands. Defaults:

```lua
showHUD             = true
showMapPins         = true
autoSetWaypoint     = true
useTomTom           = true   -- if installed
movementThreshold   = 80     -- yards before route resequences
maxStopsPerWeek     = 60     -- cap to keep weekly runs sane
includeWildPets     = true
includeDrops        = true
includeVendor       = true
includeWeekly       = true
suppressWorldEvents = true   -- holiday pets hidden by default
autoSkipUnaffordable= true   -- pets you can't afford auto-skipped
```

## Extending the Curated Database

`PetDatabase.lua` is hand-curated for vendor, drop, weekly, and rep pets.
Wild pets are pulled live from Battle Pet Completionist if installed, so
you only need to edit the curated table for the gated stuff.

Schema is documented at the top of the file. Each entry supports:

- `speciesID`, `name`, `source`, `mapID`, `x`, `y`, `weekly`, `notes`
- Optional: `action`, `target`, `cost`, `prereq` (display fields)
- Optional: `costCurrencyID`, `costAmount` (powers auto-skip)
- Optional: `repFactionID`, `repStanding` (powers auto-skip)

After editing, `/reload` in game.

## Credits

- [TomTom](https://www.curseforge.com/wow/addons/tomtom) — Cladhaire et al
- [Battle Pet Completionist](https://www.curseforge.com/wow/addons/battle-pet-completionist) —
  GurliGebis (pet location data when present)

## License

GPL-3.0. See `LICENSE`.
