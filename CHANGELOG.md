# Changelog

## 1.1.0 (2026-05-17)

- **Curated DB expanded to 105 entries** across all retail expansions
  with structured cost and reputation data
- **Per-row skip UI**: × button on every route stop, right-click
  alternative, and `/pr skip <name>` / `/pr unskip <name>` slash commands
- **World-event suppression** (`/pr events`): holiday/seasonal pets hidden
  by default
- **Auto-skip unaffordable pets** (`/pr afford`): pets gated by currency or
  reputation you don't have are filtered out automatically
- **Action / cost / rep display**: each pet shows the action ("Buy",
  "Kill", "Capture"), vendor or target, currency cost, and reputation
  requirement in tooltips, the HUD, and the panel rows
- **Live currency + rep checks** in tooltips with green/red color coding
- **Battle Pet Completionist auto-bootstrap**: every wild pet across every
  expansion pulled at runtime if BPC is installed

## 1.0.0 (2026-05-17)

- Initial release
- Pet journal integration, nearest-neighbor route building
- TomTom + Blizzard waypoint bridge
- World map pin overlay
- HUD and main route panel
- Slash commands and weekly reset detection
