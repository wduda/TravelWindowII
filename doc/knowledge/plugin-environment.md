# Plugin environment

Travel Window II targets LOTRO's Lua 5.1 and Turbine plugin APIs. Use the existing source conventions and treat Turbine utility classes as external libraries. The [repository instructions](../../AGENTS.md) define the editing boundaries.

## Loading and shared events

The plugin manifest loads TravelWindowII.src.Main. The source initializer imports the shared classes, settings, skill definitions, localization and milestone modules before Main constructs the windows and registers callbacks. [Manifest](../../TravelWindowII.plugin) · [Initializer](../../src/__init__.lua) · [Main](../../src/Main.lua)

Main registers the existing chat dispatcher with Turbine.Chat.Received and removes that callback on unload. Milestone observation passes through that dispatcher. Store shutdown invalidates outstanding loads and coordinates pending saves. New event consumers should follow the same ownership and cleanup path. [Chat dispatcher](../../src/TravelWindow.lua) · [Callback helpers](../../src/utils/Callbacks.lua)

## Native quickslots and command dispatch

Native skill quickslots provide the game's icon and tooltip in the milestone picker and comparison header. The two labels beside each picker icon sit on a mouse-transparent, opaque panel above square Alias quickslots for the localized `/loc` command. The tiles cover the text area because widening one native Alias control leaves a square hit area. TWII handles the location reply from Standard chat while that row has an active request.

The player confirmed that covering the Alias tiles on the former **Use my location** button hid the repeated command text. Clicking the button still failed. The separate edit page, inline location command and token handler were removed. The single-skill comparison now uses a **Use my location** text row. It shares the picker's `LocationRow` implementation, including square Alias tiles, a mouse-transparent label and deferred handling of the Standard chat reply. No native button covers the tiles. The comparison uses ordinary buttons for confirmation, catalogue search and forgetting. [Window code](../../src/MilestoneWindow.lua) · [Offline checks](../../tools/milestones/test_bindings.py)

The inspected API has a whole-control mouse-visibility flag. A decorative number badge can let mouse input through to a native quickslot, but an Alias wearing a skill icon still shows its own tooltip. The inspected members expose no tooltip override or separate hover and click routing. Changing the Alias during mouse handling can interfere with native activation. [Quickslot members](https://github.com/Goldbishop/Lotro_LUA/blob/fe36613c8a4f83e68089fbe135d455deb77b0db1/SSG/Turbine_UI_Lotro_Quickslot%24Members.html) · [Garan's dispatch observation](https://www.lotrointerface.com/forums/showthread.php?t=2046)

The control and Alias must remain alive during native command dispatch. Both layouts process a received location on a later UI update before changing pages. The picker icon selects the skill for review. The comparison icon is for tooltip inspection only. Both use the same helper to clear the native shortcut during a left click and restore it on a later update. The player confirmed the single-skill flow in game. The exact native event order remains unverified. [Earlier picker observations](milestones/game-and-skill-behavior.md#picker-and-window-interaction-findings)

### Map View maintenance

Map controls follow three earlier corrections. [Guard native shortcut assignment](https://github.com/wduda/TravelWindowII/commit/9ac97dd) before attaching a frame because clients can reject unknown skills. [Use the learned flag](https://github.com/wduda/TravelWindowII/commit/04e5782) for the border and the enabled setting for visibility. [Stretch the complete frame](https://github.com/wduda/TravelWindowII/commit/73e9f4d) with its native inset so the border and icon resize together. [Current sizes and placement checks](views-and-settings.md#shared-class-destinations)

Use `/trav debug` for the map coordinate readout. The old `debug found` branch simulated learning by modifying a live shortcut and was removed. Use the [offline map fixture](../../tools/milestones/map_test_environment.py) for synthetic learned states. The separate `/trav scan` command opens the native skill ID browser.

## PluginData and asynchronous completion

The milestone feature uses two documents. Character-scope `TravelWindowII_Milestones` stores numeric bindings and history. Account-scope `TravelWindowII_MilestoneNames` stores game-reported text keyed by numeric destination and source language. These stores are separate from ordinary display settings. `TravelWindowII_MilestoneDebug.plugindata` came from the earlier diagnostic prototype. See `src/MilestoneStore.lua` and `src/MilestoneNames.lua` in the [milestone implementation PR](https://github.com/wduda/TravelWindowII/pull/332/files).

Stored numeric identities use invariant decimal strings because the project has documented locale-related numeric persistence problems. Load can complete through an immediate return, a callback, or both. The documented `nil` return can mean either a missing file or a deferred callback, so it leaves an unresolved read in the loading state. Explicit first-use initialization resolves that state after player confirmation. Validation failures leave the store in an invalid state and surface a retry message. [SSG Load reference](https://github.com/Goldbishop/Lotro_LUA/blob/fe36613c8a4f83e68089fbe135d455deb77b0db1/SSG/Turbine_PluginData_Load.html)

Writes are serialized. Changes arriving during a save produce a later snapshot after successful completion. A successful dispatch only means the call returned. Acknowledgment comes from the save callback. A dispatch exception can occur after a write has started, so the implementation retains its write barrier until the callback resolves that operation. Generation checks prevent a late load from replacing a newer initialized state. The API references leave disk durability and unload callback behavior unspecified. [SSG Save reference](https://github.com/Goldbishop/Lotro_LUA/blob/fe36613c8a4f83e68089fbe135d455deb77b0db1/SSG/Turbine_PluginData_Save.html) · [Binding test instructions](../../tools/milestones/README.md#run-the-binding-tests)

## Localization

LocaleStrings.lua owns the shared language detection, GLocale and flat LC UI resources. It detects language from the native mushroom item name and supports the project's English, German, French, Spanish and Russian resource tables. Feature UI strings use this mechanism. [Shared locale resources](../../src/LocaleStrings.lua)

SelectLCText selects localized scalar values without discarding the other language entries. The milestone data uses scalar-name tables so its English labels remain available for combat-text matching after the display language is selected. SkillData uses its existing localized skill-record handling. Milestone chat recognition has separate English, German and French patterns. [Locale selector](../../src/IndexedDictionary.lua) · [Milestone implementation PR](https://github.com/wduda/TravelWindowII/pull/332/files)

### In-game release notes

Starting with v5.0.0, add one table per change in [ChangelogData.lua](../../src/ChangelogData.lua). Keep `EN` identical to the bullet in [CHANGELOG.md](../../CHANGELOG.md) and supply `DE`, `FR`, `ES` and `RU` alongside it. Keep the same `major:`, `feat:` or `fix:` prefix in every language. [LocaleStrings.lua](../../src/LocaleStrings.lua) supplies the display labels.

[UpdateNotificationWindow.lua](../../src/UpdateNotificationWindow.lua) selects each line with `SelectLCText` when the window opens. Missing or blank translations fall back to the full English line. Earlier releases use plain English strings, so upgrades across v5.0.0 can show both formats together. The release workflow still reads English Markdown.

[Offline tests](../../tools/milestones/test_update_notification.py) cover all five UI languages, skipped releases, fallback, reminders and manual reopening. In LOTRO, check line wrapping, accented characters and Cyrillic where available. In both Classic and Mini, scroll to the last line, check the checkbox and reminder button for clipping, then close and reopen with `/trav update`.

## Verification

The offline harness compiles the plugin under Lua 5.1 and loads actual source modules with simulated UI and PluginData. It checks state transitions, attribution, localization and save behavior. Native rendering, disk callbacks and input dispatch require LOTRO client checks. The milestone reference records which results have been reported in game and which checks remain pending. [Test instructions](../../tools/milestones/README.md#run-the-binding-tests) · [Client checks](milestones/README.md#client-checks)

## Release packaging

The manually dispatched workflow validates its version tag, checks out that tag, packages the plugin and creates a draft GitHub release. The archive excludes developer materials and maintenance inputs. The release body comes from the newest version heading in the tagged changelog. When changing packaging, check that the archive has the expected top-level plugin directory, both manifests and the required resources, and that the draft release preserves the changelog's line breaks. [Release workflow](../../.github/workflows/release.yml)

For v4.13.0, both manifests and all four release-note files were checked before the annotated tag was pushed on merged `main` at `aa802e7`. Dispatching the workflow with `tag=v4.13.0` produced the draft, its three changelog entries, and `TravelWindowII-v4.13.0.zip`. The maintainer then published the release. [Successful workflow run](https://github.com/wduda/TravelWindowII/actions/runs/49360476192) · [Published release](https://github.com/wduda/TravelWindowII/releases/tag/v4.13.0)
