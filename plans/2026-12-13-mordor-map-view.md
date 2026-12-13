# Plan for the Mordor map in Map View

- Date — 2026-12-13
- Branch — `codex/mordor-map-view`
- Base — `main` (`f9fda4f`, v4.12.1 release metadata)
- Status — Planned enhancement for the live LOTRO client

## Goal

Add Mordor as the sixth Free Peoples map, with six compact navigation buttons and destination markers calibrated against the Mordor map. Draugardh is the densest area to check in game.

## Implementation

1. Identify the Mordor map background resource in the live client. Confirm its coverage and how its landmarks align with the existing 1024 × 768 map coordinate space before placing markers.
2. Append `MapType.MORDOR` in `src/SettingsManager.lua` so current saved region IDs keep their meaning. Wire Mordor into `src/TravelMapTab.lua` and add its region name to the supported locales in `src/LocaleStrings.lua`.
3. Add Mordor to the region buttons and calculate widths and spacing from the button count and available space. Verify that all six names fit in normal and minimized windows. Check the existing in-map connector layout against the new map and add Mordor transitions where the live map artwork supports them.
4. Review the existing Mordor and Draugardh destinations in `src/SkillData.lua` and reconcile map placements with `data/skill_input.toml` where applicable. Use the existing per-skill map placement list to add Mordor coordinates and, where needed, retain a second placement on Gondor. Use the map debug coordinate readout to calibrate positions against the background.
5. Playtest Draugardh with the full set of applicable skills visible. Move overlapping markers enough to keep each one clickable and close to its destination. Review the existing Gondor column in the same pass and decide whether to retain those entries on both maps or move them to Mordor.

## In-game acceptance checks

- The six region buttons fit and switch to the correct maps in standard and minimized windows at supported scales. The current region button is disabled.
- Mordor displays the right background and is restored after reloading the plugin. Existing saved region IDs still select the expected maps.
- Draugardh markers remain individually clickable at the smallest supported scale. Hover information and learned or unlearned borders behave as they do on the other maps.
- Existing region buttons, map connectors, and the navigation panel's milestone and housing shortcuts still work. Monster Players still see their own map without the Free Peoples navigation row.
