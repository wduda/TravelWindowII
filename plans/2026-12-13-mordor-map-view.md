# Plan for the Mordor map in Map View

- Date — 2026-12-13
- Branch — `codex/mordor-map-view`
- Base — `main` (`f9fda4f`, v4.12.1 release metadata)
- Status — Implemented on `codex/mordor-map-view`. In-game validation pending.
- Issue — [#331: Add Mordor as the sixth Map View region](https://github.com/wduda/TravelWindowII/issues/331) (`feature`, open; verified 2026-12-13)

## Goal

Add Mordor as the sixth Free Peoples map, with six compact navigation buttons and destination markers calibrated against the Mordor map. Draugardh is the densest area to check in game.

## Implementation

1. Use the native 1024 × 768 Mordor overview asset `0x411A4333`, identified in MoorMap and FastRider. Confirm the artwork and marker alignment in the live client.
2. Append `MapType.MORDOR = 8` in `src/SettingsManager.lua`, preserving the existing map IDs 1–7 so current saved region IDs keep their meaning. Wire Mordor into `src/TravelMapTab.lua` and add its region name to the supported locales in `src/LocaleStrings.lua`.
3. Add Mordor as the sixth region button. Calculate button widths from the button count and available panel width. Use separate Gondor and Mordor labels across all supported locales. Verify that all six names fit in normal and minimized windows. Calibrate any new Mordor connectors after inspecting the live artwork.
4. Add Mordor placements for the existing Udûn Foothold and Draugardh skills in `data/skill_input.toml` and `src/SkillData.lua`. Start from the destination centers in FastRider, then convert them to Travel Window II’s top-left coordinates and spread nearby class and reputation shortcuts enough to keep each accessible. Retain the existing Gondor placements during the first implementation.
5. Playtest Draugardh with the full set of applicable skills visible. Use the map debug coordinate readout to check the initial placements against the artwork. Review the existing Gondor column during the same pass before deciding whether to remove duplicate placements there.

| Destination | FastRider center (x, y) |
| --- | --- |
| Udûn Foothold | 385, 197 |
| Khos Ujir | 757, 157 |
| Dhol Têg | 757, 219 |
| Khel Wêro | 801, 227 |
| Kol Sákla | 827, 225 |
| Kûs Chela | 827, 157 |
| Urotar | 827, 172 |

## In-game acceptance checks

- The six region buttons fit and switch to the correct maps in standard and minimized windows at supported scales. The current region button is disabled.
- Mordor displays the right background and is restored after reloading the plugin. Existing saved region IDs still select the expected maps.
- Draugardh markers remain individually clickable at the smallest supported scale. Hover information and learned or unlearned borders behave as they do on the other maps.
- Existing region buttons, map connectors, and the navigation panel's milestone and housing shortcuts still work. Monster Players still see their own map without the Free Peoples navigation row.

## Offline validation

All plugin Lua files compile under Lua 5.1. The 26 Mordor skill placements match between the TOML source and the Lua data and retain their Gondor positions. A mocked Map View verified selection and reload, button layout and marker spacing at scales 1, 1.25, and 3 in both window modes, all five labels, the shortcut tray, and Monster Player map isolation.

## GitHub tracking

On 2026-12-13, searched open and closed issues in `wduda/TravelWindowII` using GitHub CLI (`gh issue list --state all`) for `Mordor`, `Draugardh`, and `"Map View"`. Mordor and Draugardh returned no issues; the Map View results addressed other features and bugs. No matching issue was found.

Created [#331: Add Mordor as the sixth Map View region](https://github.com/wduda/TravelWindowII/issues/331) with the repository's existing `feature` label and verified its URL, title, open state, label, and body with `gh issue view`. No release milestone was selected.

The issue records six compact navigation buttons, per-skill Mordor coordinates, Draugardh marker density, and the open decision about the existing Mordor column in Gondor. Live-client review will confirm the chosen background, marker positions, connector artwork, and whether to retain the duplicate Gondor placements.
