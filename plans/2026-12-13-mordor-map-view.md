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
3. Add Mordor as the sixth region in Map View, with its button fifth between Gondor and Haradwaith. Calculate button widths from the button count and available panel width. Use separate Gondor and Mordor labels across all supported locales. Verify that all six names fit in normal and minimized windows.
4. Add Mordor placements for the existing Udûn Foothold and Draugardh skills in `data/skill_input.toml` and `src/SkillData.lua`. Start from the destination centers in FastRider, then convert them to Travel Window II’s top-left coordinates and spread nearby class and reputation shortcuts enough to keep each accessible. Retain the existing Gondor placements during the first implementation.
5. After reviewing the Gondor screenshot, remove the Gondor placements for the 23 Draugardh skill variants and keep their current Mordor positions. Keep the three Estolad Lân variants on Gondor and add them to Mordor, using FastRider’s center `(253, 412)` and spacing the class and reputation shortcuts apart. Add Bâr Thorenion to Mordor near the Cirith Gorgor access point and retain its existing Gondor marker. The Mordor position is provisional because the allegiance hall is an interior. Keep the existing Udûn Foothold placements on both maps.
6. Use the existing `REGION_HOTSPOTS` table for the Mordor exits. Place the Rohan, Rhovanion, and Gondor hotspots over the matching printed labels. Make the lower edge across Harondor and Near Harad a single Haradwaith hotspot. Check the screenshot-based coordinates in game.
7. Inspect neighboring maps for routes into Mordor. Use the displayed map artwork to place missing links and to distinguish existing Gondor destinations from routes that should go to Mordor. Apply the changes through `REGION_HOTSPOTS`.
8. Prepare the six v4.13.0 release metadata files using the changes since `v4.12.1`. Open a draft PR into `main` and use `Closes #331` so the issue closes when the PR merges.

The installed English client’s artwork and the LOTRO Companion [map links](https://github.com/LotroCompanion/lotro-maps-db/blob/d548c6a8af357a21a769b61fdd38595c5e48399e/links.xml) agree on the printed exits from Rohan, Gondor, and Haradwaith. Rohan and Haradwaith already had hotspots over their Mordor labels. Those now go to Mordor, and their separate Gondor exits still go to Gondor. Gondor’s new hotspot covers its printed exit. The unmarked area below South Mirkwood on Rhovanion has no hotspot. Mordor’s printed exit to Rhovanion remains active.

| Destination | FastRider center (x, y) |
| --- | --- |
| Udûn Foothold | 385, 197 |
| Khos Ujir | 757, 157 |
| Dhol Têg | 757, 219 |
| Khel Wêro | 801, 227 |
| Kol Sákla | 827, 225 |
| Kûs Chela | 827, 157 |
| Urotar | 827, 172 |

After comparison with the detailed Draugardh map, shift every variant of Kol Sákla 96 px east onto the far side of the lake, Urotar 16 px east, Kûs Chela 16 px west, and Dhol Têg 32 px west. Nudge Kûs Chela 12 px north as well so its class shortcut clears the Khos Ujir return shortcut. Retain the spacing between class and reputation variants.

Use the following in-game coordinates as the centers of the Return and Journey shortcuts. Place the class variants beside them and keep the original Gondor positions for Estolad Lân and after-battle Osgiliath. Bâr Thorenion's calibrated position leaves room for Haerondir at its requested Mordor center.

| Destination | Mordor center (x, y) | Gondor center (x, y) |
| --- | --- | --- |
| Estolad Lân | 255, 390 | Existing placement |
| After-battle Osgiliath | 125, 380 | Existing placement |
| Henneth Annûn | 155, 210 | 860, 255 |
| Haerondir | 175, 135 | 880, 175 |
| Udûn Foothold | 255, 180 | 960, 240 |
| Bâr Thorenion | 175, 280 | 895, 280 |
| Camp of the Host | 155, 165 (anchor) | 865, 210 |
| War-stead | — | 720, 225 |

Round the Camp of the Host's Mordor marker placement one pixel south to prevent its click area from overlapping Haerondir's.

Snap changed and newly added Gondor and Mordor map coordinates to a 5 px grid without changing existing placements. Place Haerondir one grid step north of the nearest grid position on Mordor to keep the 31 px shortcut frames clear of Camp of the Host.

## In-game acceptance checks

- The six region buttons fit and switch to the correct maps in standard and minimized windows at supported scales. Mordor is fifth, between Gondor and Haradwaith. The current region button is disabled.
- On Mordor, hovering over the printed Rohan, Rhovanion, and Gondor exits shows the connector highlight and clicking switches to that region. Clicking from Harondor through Near Harad along the bottom switches to Haradwaith. Right-clicking a hotspot opens the usual menu.
- The printed Mordor exits on Rohan, Gondor, and Haradwaith open Mordor. The area below South Mirkwood does not open a region, and Rhovanion's Rohan exit still works. The Bâr Thorenion shortcut remains accessible on Gondor.
- After reloading the plugin, hover and click an exit on the saved starting map before using any region button. Repeat after entering Map View from another view and after resizing.
- Mordor displays the right background and is restored after reloading the plugin. Existing saved region IDs still select the expected maps.
- Draugardh markers remain individually clickable at the smallest supported scale. Hover information and learned or unlearned borders behave as they do on the other maps.
- Draugardh destinations appear only on Mordor. Estolad Lân and Bâr Thorenion appear on both maps. Check the calibrated placements against the artwork.
- Existing region buttons, map connectors, and the navigation panel's milestone and housing shortcuts still work. Monster Players still see their own map without the Free Peoples navigation row.

## Offline validation

For the first implementation, all plugin Lua files compiled under Lua 5.1. The TOML and Lua data agreed on the 26 initial Mordor placements. A mocked Map View verified selection and reload, button layout and marker spacing at scales 1, 1.25, and 3 in both window modes, all five locales, the shortcut tray, and Monster Player map isolation.

After the screenshot adjustments and clarification, Lua 5.1 syntax and TOML-to-Lua agreement passed for all 30 Mordor skill variants. A mocked Map View confirmed Draugardh appears only on Mordor, Estolad Lân and Bâr Thorenion appear on both maps, and the Mordor markers have separate click areas across the same test scales and window modes.

The mocked Map View also confirmed Mordor is the fifth button, its three inbound and four outbound routes switch to the expected maps, and the adjacent Gondor and Rohan exits still work. It exercised the existing hover, menu, map switching, and cleanup behavior and confirmed that the Gondor exit clears the Bâr Thorenion shortcut. Verify the visual alignment and actual hover areas in the LOTRO client.

After the western Mordor and eastern Gondor calibration, the TOML and Lua data agree on all 40 Mordor variants. The mocked Map View found no overlap between the moved markers and nearby shortcuts at scales 1, 1.25, and 3.

Startup created hotspots during construction before the tab was mounted. Initial sizing and shortcut tray setup then reset the map's stretch mode. A region switch rebuilt those controls, which explains why a bottom button restored interaction. Build the first hotspots after mounting the tab and refresh them after each stretch reset. The offline check models the reported stretch invalidation. The first click after a native LOTRO reload still needs testing.

## GitHub tracking

On 2026-12-13, searched open and closed issues in `wduda/TravelWindowII` using GitHub CLI (`gh issue list --state all`) for `Mordor`, `Draugardh`, and `"Map View"`. Mordor and Draugardh returned no issues; the Map View results addressed other features and bugs. No matching issue was found.

Created [#331: Add Mordor as the sixth Map View region](https://github.com/wduda/TravelWindowII/issues/331) with the repository's existing `feature` label and verified its URL, title, open state, label, and body with `gh issue view`. No release milestone was selected.

The issue records six compact navigation buttons, per-skill Mordor coordinates, Draugardh marker density, and the initial question about the Mordor column in Gondor. The screenshot review resolved which markers to move. The updated marker positions and any additions to connector artwork still need live-client review.
