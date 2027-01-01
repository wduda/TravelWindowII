# Views and settings

## Initial view

[LoadSettings](../../src/SettingsManager.lua) applies account defaults first, then restores the built-in mode before reading the character settings. Older versions saved Grid at account level even without an explicit selection. A missing character mode now starts in Map View. Saved character modes and the map region still load independently. **Load Global Defaults** explicitly applies the saved account view. **Reset to Default** uses the built-in Map View default.

## Shared appearance settings

The General options and the context menu both use the icon and size tables in SettingsManager. The menu binds items directly to their callbacks and uses a shared refresh method to synchronize menu selections, open options and the main window. The toggle button applies its appearance from the same settings. Keeping these paths together also keeps older saved settings and loaded defaults on the same fallback path. [Settings metadata](../../src/SettingsManager.lua) · [Menu refresh](../../src/SettingsMenu.lua) · [Toggle button](../../src/TravelButton.lua)

The list and pulldown use a common skill-label font setting. The list also recalculates its row height and scrollbar sizing when it rebuilds. The pulldown uses the selected font for its labels. Check both views at each size when changing the shared font table. [Text list](../../src/TravelListTab.lua) · [Pulldown control](../../src/OrendarUIMods/ComboBox.lua)

The Mini main, Options and milestone windows share a 13 px red close square with 2 px top and right margins. Options previously used an 18 px square that reached the bottom of its 20 px title bar. The player confirmed in LOTRO that the Options and Map View headers now look consistent.

The player reported a Mini main window regression before the fix. The red square stayed near the left edge when placement depended on the title label's resize event. The main window positions it directly during initial layout and on every window resize. The fixed-width Options and milestone titles already have their final widths when the square is created. Check the right margin after loading into Map View, switching views and resizing in the client.

After the [UI helpers](../../src/utils/UI.lua) moved into the `utils` package, the player reported a missing global `CreateMiniCloseButton` at Mini startup in `OptionsWindow.lua`. Call both helpers through `TravelWindowII.src.utils`, as with `FontMetric`. The Lua harness now loads the helpers in a separate package and exercises the Options constructor. This reproduced the reported error and a missing `GetStandardEdges` in Map View. Check a fresh Mini load, the red squares on all three windows, and switching between Map View and Carousel in the client.

## Map layout and input

Region connectors use rectangles and artwork centers in the base 1024 × 768 map space. The hotspot and its mouse-transparent overlay are children of the stretched map control. Both the connector and the matching navigation button go through the region switch method. Right click opens the context menu. The creep map has no connectors. `/trav debug` exposes the base-map mouse coordinates for placing or checking connectors. [Map view](../../src/TravelMapTab.lua)

`Settings.mapViewRegion` stores a stable `MapType` value. Mordor is ID 8 and appears fifth in the button row. The region buttons share the available row width up to the 1,024 px base map width. At wider scales the row stays centered. `Settings.mapViewScale` sets the display size. The temporary 1,024 × 768 size in `UpdateMapSize` establishes the native frame before stretching it. [Map IDs and saved settings](../../src/SettingsManager.lua) · [Layout](../../src/TravelMapTab.lua)

The December 2026 client report described dead hotspots after load until a bottom button switched regions. The code used to build hotspots during construction before the tab was mounted. First layout and tray setup reset the map's stretch mode afterward. Current code builds hotspots after that layout and reattaches the edges after each stretch reset. The offline test modeled that stale-control sequence and confirmed the first click without a region switch. Keep a fresh load, an initial hotspot click, and a resize in the client checklist for future layout changes. [Hotspot initialization fix](https://github.com/wduda/TravelWindowII/commit/9fc1ac64b5c7718fb85ad9ff8ac1905e09c0850c)

Body shortcut borders use the shortcut's `found` state, including racial and creep entries. Visibility and border color are independent of whether the shortcut itself is enabled. The border and native icon share one scaled frame. The native artwork occupies an inset within the control, so measuring only the control bounds can miss clipping or uneven borders. Border-option changes rebuild the active map through `UpdateLayout`. The navigation tray uses its own layout and has no learned-state border.

The map background, stretched quickslots, border frames and navigation-tray quickslots each receive opacity updates. Stretch mode can prevent controls from following parent opacity automatically. Check the icon edges, hitboxes, opacity, right-click **Hide Skill** and repeated region switches at native and non-default scales after layout changes. [Map layout](../../src/TravelMapTab.lua) · [Options handlers](../../src/OptionsPanel.lua)

After-battle Osgiliath and Henneth Annûn share positioning data across several travel families. Coordinate changes should preserve overlap-group behavior and keep Osgiliath south of Henneth Annûn in the after-battle map. [Skill definitions](../../src/SkillData.lua)

### Shared class destinations

Guide, Muster and Sail share one position per destination on each overview. `TravelInfo:GetClassSkills()` selects the character's class, so only one of these skills can appear. Keep reputation shortcuts separate because they can appear alongside the class skill. The offline [placement test](../../tools/milestones/test_map_placement.py) compares the map copies and coordinates in both skill tables, then groups class skills by the English destination shown in the list. This joins Guide and Muster for Evendim with Sail to Tinnudir while keeping the two Dol Amroth phases distinct.

At Thorin's Hall on Eriador, Guide uses (305, 270). Dwarf Return to Thorin's Gate and Stout-axe Travel to Thorin's Hall share (345, 270) because `TravelDictionary` selects one racial skill. Reputation Return to Thorin's Gate uses (345, 310). Although the two Returns have the same English name, the racial ID is `0x70006346` and the reputation ID is `0x7001BF91`. The preview groups skills by origin and lists their sources on hover. The original Dwarf frame overlapped Guide by 26 px, so hovering in that intersection showed Guide in both hover results.

An enabled reputation skill can have an unlearned border if the client accepts its shortcut. Keep it clear of the racial and class frames regardless of vendor or Store eligibility. Purchase restrictions for Man and Stout-axe characters remain unverified. The offline checks found at least 35 px of separation along one axis between every pair of regular shortcuts that can appear together. The visible frames are 31 px wide. Milestones reserve 37 px, giving at least 40 px on the 5 px grid against regular shortcuts. Twelve milestone origins moved one grid step to maintain that clearance.

Check Tinnudir on Eriador and King's Dol Amroth on Gondor and Haradwaith. The King's Dol Amroth Return and class frames are 40 px apart on both maps. Verify the gap and the nearby Haradwaith exit to Gondor in the client.

## Mordor artwork and travel placements

The v4.13.0 Mordor overview is the native 1,024 × 768 image `0x411A4333`, identified in installed MoorMap and FastRider data and checked against the installed English client's `client_local_English.dat`. MoorMap identifies the separate 1,024 × 768 Draugardh overview as `0x4128455B`. Its extra detail helped calibrate shortcuts on the regional overview. The exact client build of the screenshots was not recorded. [Native map artwork review](evidence/map-view/2026-12-mordor-map-review.png) · [Draugardh stable-master evidence](evidence/map-view/2026-12-draugardh-kol-sakla.png)

Use the printed map exits and available native link data to choose connector destinations. Rohan and Haradwaith had hotspots over **To Mordor** that opened Gondor. The corrected exits open Mordor, and their separately printed Gondor exits still work. Gondor has its own printed Mordor exit. Mordor offers a one-way exit to Rhovanion, whose artwork has no printed return exit. The unmarked area below South Mirkwood is inactive. The broad Haradwaith click area on Mordor runs from Harondor to Near Harad. [LOTRO Companion map links](https://github.com/LotroCompanion/lotro-maps-db/blob/d548c6a8af357a21a769b61fdd38595c5e48399e/links.xml)

FastRider's overview centers supplied initial anchors. Client review then moved four Draugardh destinations, including Kol Sákla to the east of the lake. TWII stores the upper left of each quickslot frame. Convert a measured center to that origin, place the class shortcut beside the Return shortcut, and snap additions or moves to a 5 px grid. A 30 px gap can still intersect the 31 px frames at base scale. For example, Haerondir was adjusted one grid row north of its nearest grid position to clear Camp of the Host. [Source placements](../../data/skill_input.toml) · [Runtime placements](../../src/SkillData.lua)

The Gondor review showed Draugardh shortcuts stacked at the eastern edge. Those destinations are now Mordor-only. After-battle Osgiliath, Bâr Thorenion, Camp of the Host, Estolad Lân, Haerondir, Henneth Annûn, and Udûn Foothold have placements on both maps. War-stead remains on Gondor. These copies use per-skill placement lists, so a coordinate correction can affect one map without replacing the other. [Gondor screenshot before calibration](evidence/map-view/2026-12-gondor-before-calibration.png) · [Tracking issue](https://github.com/wduda/TravelWindowII/issues/331) · [Merged feature](https://github.com/wduda/TravelWindowII/pull/333)

Offline verification compared the TOML and Lua data for 43 Mordor skill variants and 59 added or moved placements. It also checked seven routes, the inactive South Mirkwood area, region persistence, and marker spacing at 1×, 1.25×, and 3× in both window modes. The maintainer reported completing in-game testing and the release on December 14, 2026. Individual client checks were not reported separately. [Published v4.13.0 release](https://github.com/wduda/TravelWindowII/releases/tag/v4.13.0)

## Milestone quickslots on region maps

### Binding and coverage

Map View starts with learned, enabled tray skills. The native skill ID indexes the current character's saved binding through `MilestoneTracking.DestinationId`. The bound TWII ID then retrieves the record from `src/MilestoneData.lua` through the catalogue index. Account-wide observed names and text-only observations supply captions. Placement requires a numeric binding. `TravelMapTab` uses the native skill quickslot and existing artwork layout, click tracking, and region switch paths. On a binding change, undo or successful character load, `MilestoneStore` refreshes labels and the active map. Caption-only changes leave map controls intact. The tray reuses its controls while its ordered skills and settings stay unchanged. A rejected native shortcut is retried at the next layout. [Binding model](milestones/README.md) · [Map layout](../../src/TravelMapTab.lua)

Each reviewed destination stores one or more `{MapType, left, top}` entries in [MilestoneData.lua](../../src/MilestoneData.lua). The coordinates are fixed 5 px grid origins on the 1,024 × 768 artwork. The coordinate world is used for physical matching. The saved `MapType` selects the artwork. Class, reputation and racial icons are added first. For each enabled milestone in tray order the map checks the matching entry's 37 × 37 px footprint, including the native inset, against bounds, region exits and occupied slots. It draws the first skill that fits using `AddSingleShortcut`. An unsupported, unidentified or blocked skill appears only in the tray. Scaling follows the ordinary shortcut layout. The Classic margin of 10 px applies once to both the artwork and the scaled frames. Mini has no margin. No geographic projection or search for a different position runs in the client.

The code-only flag `self.keepMappedMilestonesInTray` in the `TravelMapTab` constructor defaults to `true`. Map placement leaves tray membership and order intact. Setting it to `false` omits only shortcuts successfully placed on the current map. No saved setting or Options control is involved.

### Coverage and placement review

The [interactive preview](../../tools/milestones/README.md#interactive-map-preview) rebuilds the six overlays from the working checkout and locally retained artwork. Use the list to inspect coincident frames or isolate one destination alongside the existing travel shortcuts and exits.

The December 21 area join supplied 339 candidates. Artwork review retained 337 of 351 destinations, with 12 appearing on a second map. For each overview, use the local painted town, road, shoreline or region label and nearby regular travel skills to estimate a center. Subtract 15.5 px per axis for the visible frame, snap to a free grid origin, then check the overlay against the art. The table measures the **display offset** from those chosen centers to the frame centers in the initial review. It includes deliberate shifts to clear other icons. These are approximate targets, so the numbers cannot establish geographic accuracy. The ignored local `inbox/redbook-2026-12-21/placement-review.csv` records the area paths, targets and offsets for this review.

| Artwork | Saved ID | Primary | Extra | Median offset | Maximum offset | Visual references |
|---|---:|---:|---:|---:|---:|---|
| Eriador | 3 | 86 | 1 | 15.0 px | 65.8 px | Shire villages, Bree, Gates of Moria, Dunland exit |
| Rhovanion | 4 | 57 | 1 | 14.2 px | 46.0 px | Erebor, Lake-town, Moria, Caras Galadhon |
| Rohan | 5 | 40 | 0 | 2.1 px | 26.6 px | Isengard, Helm's Deep, Edoras, Great River |
| Gondor | 6 | 61 | 7 | 10.3 px | 33.5 px | Dol Amroth, Pelargir, Minas Tirith, Osgiliath |
| Mordor | 8 | 37 | 0 | 17.6 px | 64.9 px | Osgiliath, Minas Morgul, Draugardh lake and existing skills |
| Haradwaith | 7 | 56 | 3 | 19.6 px | 51.3 px | Shield Isles, Umbar Baharbêl, Ikorbân, Mûr Ghala |

The subsequent Haradwaith adjustment uses the supplied Mûr Ghala zone map for the Hatokáli Fells and Varghedin's fan-made Middle-earth map for the relative positions of individual stones. Hanamíku (118) and Ingarûma (344) moved 65 px east toward the river fork. Nashûbu (322) moved northeast of Hanamíku, directly above Ingarûma. Check these three together on the client overview. The fan map combines zone artwork at a different scale, so its label positions are useful for direction and ordering only.

The additional copies follow existing travel skills. Eriador shows the Twenty-first Hall (154) at the Gates of Moria. Rhovanion also shows Stangard (218). Gondor adds Haerondir (78), Udûn (104), City Stables in after-battle Minas Tirith (108), Camp of the Host (147), Henneth Annûn (204), Osgiliath after battle (270) and Estolad Lân (300). Haradwaith adds King's Dol Amroth (213) and the two Lond Cirion stones (246 and 278). The original Dol Amroth (122) stays on Gondor. The eleven Neaths destinations share the Umbar Baharbêl landmark on Haradwaith. Their area paths lead to that city and their exported cells are zero. The overview represents the city as a whole.

The 14 tray-only destinations are the five interiors (62, 92, 177, 230, 240), four inaccessible Hithaeglir records (82, 109, 255, 294), two off-map records (115, 171), Wistmead (18), Winter-home (153) and The Cracked Flagon (292). The last two have area matches but lack a clear festival anchor on the overview. A placement neither confirms a provisional caption nor establishes that a layer is active.

The Gates of Moria are painted near (934, 493) on Eriador. Echad Dúnann (138, world 1) uses that side of the boundary. Durin's Threshold (22, world 2) and Amdân (3, Tales of Yore, world 14) use the Moria area on Rhovanion. Extending the initial Eriador projection to Echad Dúnann would put it at (780, 572), well southwest of the gate despite lying within the canvas.

### Measuring the Eriador artwork

The measurements use the uncropped 1,024 × 768 asset extracted from the English client for the December map review. Read the centers of the painted buildings, towers, and road crossing from a pixel grid over the artwork. Use signed east and north from the local DAT landmark export described in the milestone research. Match the depicted landmark to the source record. A painted town can cover several nearby stones or gates, so its center is an approximate visual reference. The existing Eriador screenshot shows the earlier regular-skill layout for context. [Landmark sources](milestones/research.md) · [Earlier Eriador Map View](../../screenshots/eriador-map.png)

| Landmark | Source ID | East | North | Artwork (x, y) | Overview check | Local fit |
|---|---|---:|---:|---|---|---|
| Celondim | `70003B55` | -92.540080 | -28.103416 | (347, 372) | Fit | Fit |
| Bree-town | `70003C0B` | -51.629550 | -30.036844 | (594, 404) | Fit | Fit |
| Bridge of Rivendell | `70003D00` | -4.478945 | -30.278837 | (864, 400) | Fit | |
| Annúminas | `70009F04` | -69.345190 | -17.906485 | (471, 262) | Fit | |
| Herne | `70061BE6` | -45.276073 | -50.004665 | (663, 496) | Fit | |
| Michel Delving | `700157D7` | -75.735630 | -34.385654 | (425, 425) | Held out | Fit |
| Hobbiton | `70003B84` | -71.081900 | -31.361551 | (455, 402) | Held out | 12.4 px |
| Brandywine Bridge | `70003BAF` | -63.120300 | -31.360195 | (544, 401) | Held out | 28.4 px |
| Weathertop | `70003C84` | -36.857900 | -31.207040 | (716, 390) | Held out | 45.3 px |
| Caras Gelebren | `70061BE0` | -22.035194 | -53.774136 | (762, 522) | Held out | |
| Tharbad | `70061BED` | -39.757130 | -57.301560 | (705, 536) | Held out | |
| Thorin's Hall | `70009344` | -103.200485 | -13.480888 | (293, 335) | Held out | |
| Castle of Carn Dûm | `70010351` | -33.574890 | 14.002148 | (750, 166) | Held out | |

Using Euclidean error in base artwork pixels, MoorMap's Eriador candidate (`x = 6.5e + 951`, `y = -6.5n + 186`) gives 43.4 px RMS and 73.1 px maximum on the eight overview holdouts. Fitting the five overview anchors by ordinary least squares gives 52.1 px RMS for separate axis scales and 67.6 px RMS for a full affine fit on those same holdouts. The artwork supports a local calibration for the reviewed destinations. The larger residuals at the bridge and Weathertop rule out using that fit to fill the surrounding region. [MoorMap projection research](milestones/research.md#5-coordinates-and-map-presentation)

The original local fit used `x = 6.23957140e + 4.27436300n + 1044.53464` and `y = 0.43898163e - 7.26224559n + 208.529486`, where `e` and `n` are signed coordinate-world values. Its independent checks above measure the projection. The following comparison measures the fixed layout against the painted landmarks. The four offsets have an RMS of 32.2 px after the Michel Delving travel shortcuts moved east. Its milestone now sits west of the travel group to leave room for both Michel Delving and Hobbiton-Bywater. Celondim stays west of the estuary with Sail to Celondim visible.

| Destination | Former projected center | Fixed frame origin | Display center to landmark |
|---|---|---|---:|
| Michel Delving | (432.0, 418.7) | (360, 430) | 53.6 px |
| Bree | (593.7, 419.5) | (580, 395) | 6.7 px |
| Celondim | (349.0, 373.3) | (305, 340) | 31.2 px |
| Hobbiton-Bywater | (466.7, 405.4) | (455, 390) | 15.9 px |

### Red Book map geometry

The December 21, 2026 EN, DE and FR Maps exports agree on the geometry of all 232 map IDs and include all six Free Peoples overview image IDs. Of the 351 milestones, 343 resolve to a named `onMap` in the same coordinate world and within its bounds. For 218 of these, all required parent rectangles are available. The remaining 125 lack at least one rectangle. Eight lack a map name, including all five interiors. [Milestone source review](milestones/README.md#red-book-exports-december-21)

For a map's exported bounds and pixels per degree `p`, use `x = (longitude - west) × p` and `y = (north - latitude) × p`. At each parent, scale the child pixels by the parent rectangle's width and height divided by the child's canvas dimensions and add the rectangle's upper-left origin. The 218 results differ from direct projection onto their respective overviews by at most 0.81 px. The rectangles reproduce the same geographic projection with rounding. Direct Red Book projection misses the eight Eriador holdouts by 43.6 px RMS and 71.8 px maximum. The projected Michel Delving stone is about 45 px from the painted town. Use the hierarchy to select candidates and inspect each artwork separately.

The inventory's zone ID in hexadecimal matches a map's `areas` list, coordinate world and bounds for 339 stones. Of these, 245 agree with the detailed `onMap` and 93 more share its overview. Celondim (141) belongs to the Ered Luin area while the Falathlorn Homesteads rectangle also covers the stone. The one overview conflict is Haldirith (188). Its Thinglad area belongs to The Great River under Rohan, while `onMap` selects Lothlórien under Rhovanion. The two overview rows have identical bounds and scale despite different artwork. Both project the stone near (500, 381), far south of the Great River label on Rohan. Haldirith uses Rohan alone at (470, 85), below the exit and west of the Stangard shortcuts.

### Verification

The [Lua 5.1 tests](../../tools/milestones/test_map_placement.py) cover tracked rebind, undo, separate characters, deferred load, text-only observations, duplicate bindings and visibility. They check all 349 positions against every combination of Hunter, Warden or Mariner, all reputation skills and one of eight racial skills. Each saved starting map has a native skill fixture and a first connector click before button navigation in Classic and Mini. Resize checks cover 1× and 1.25× on all six, plus 3× on Eriador. An offline overlay review caught two Lond Cirion frames on the Haradwaith title. They now flank the existing travel skills.

The following checks require the LOTRO client.

1. Save each region, reload into Map View and click an exit before using a region button. On Rohan try **To Rhovanion**. Haldirith should disappear from the artwork while Stangard stays visible there. Both should retain their tray positions. Switch back, repeat after resize and check the Eregion–Moria boundary above.
2. With class and reputation skills visible, use `/trav debug` to check the artwork at 1× and a non-default scale in Classic and Mini. Inspect Celondim beside Sail, Grimbold's Camp beside the Dunland exit, Moria, Edoras, both Dol Amroths, Jorbalukh and Kol Sákla near the lake, and Umbar's city icon. Check borders and opacity. Bind two skills near the Twenty-first Hall and verify that competing frames respect tray order. Try the same skill from the map and tray.
3. Hover the center and edges for the native Return Home slot number and bound destination. Left-click and verify arrival at the correct stone, including the intended story phase and **Hide On Travel**. Right-click for **Hide Skill**, re-enable it in options, then try the neighboring shortcuts and exits.
4. In Eriador check a Dwarf or Stout-axe Hunter at Thorin's Hall with the reputation skill enabled. Hover and click Guide, the racial and any available reputation shortcut individually. Verify the source of each Return and check the gap at both scales.
5. Rebind the same skill across maps and to an interior. Check immediate movement, undo, persistence after reload and a different assignment on a second character.
