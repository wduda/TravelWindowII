# Milestone maintenance tools

Run these commands from the root of a checkout that includes the milestone implementation. Catalogue generation uses the Python 3 standard library and PowerShell 7. The binding tests require Python 3.11 or later and the Lua 5.1 runtime supplied by Lupa. [Milestone implementation PR](https://github.com/wduda/TravelWindowII/pull/332)

## Rebuild the runtime catalogue

```text
python tools/milestones/build_catalogue.py <lotro-data>/lore/labels
```

The command reads `marker-inventory.json`, `geography-input.json` and `numeric-id-ledger.json` under `data/milestone-research/catalogue-proposal/`. It carries the current names, confirmation statuses, indoor flags and reviewed map positions forward from `src/MilestoneData.lua` by TWII destination ID, then writes the updated catalogue. The review CSV and JSON audits alongside the inputs retain marker IDs, geographic hierarchy, icon provenance and candidate details. Keep a backup of the existing ledgers with the research inputs. Saved characters refer to the numeric destinations allocated there, so carry the ledger forward and reserve retired IDs. Git ignores the entire `data/milestone-research/` directory.

For localized names, use Companion revision `7097ff870cdeace51b7b34debc38b6a9969ae0c4`. Supply its `lore/labels` directory with `en`, `fr`, `de`, `es` and `ru` subdirectories, or a cache named `<lang>-<table>.xml`. The generator reads `geoAreas`, `landmarks`, `dungeons` and `travelsMap` and uses an exact English name when it yields a unique translation. [Pinned translation sources](https://github.com/LotroCompanion/lotro-data/tree/7097ff870cdeace51b7b34debc38b6a9969ae0c4/lore/labels)

The checked-in catalogue already includes the 16 previously reviewed German and French caption rows. Use `--captions` with a local CSV when applying reviewed translation edits or providing missing translations for new destinations. Its `destinationId` and `EN` columns tie each override to the same stone and source label. [Local intake](../../inbox/README.md)

Each destination carries a scalar-name table keyed by `EN`, `DE`, `FR`, `ES` and `RU`. Territory and world names use shared tables. Missing translations are filled with the English label during generation. The runtime uses `SelectLCText` for display while retaining the English, German and French fields for successful-use matching. Milestone skill IDs and slot ordinals remain in `SkillData.lua`.

Milestone UI text uses the flat `LC.milestone…` keys in `LocaleStrings.lua`. The existing client-language detection and translation-key checks apply to all five UI languages.

### Review map positions

Use the [area and artwork checks](../../doc/knowledge/views-and-settings.md#milestone-quickslots-on-region-maps) to choose each overview. Edit the destination's single `map` line in `src/MilestoneData.lua` using the [catalogue format](../../doc/knowledge/milestones/catalogue-format.md). The builder checks literal map names, distinct overviews, full frame bounds and the 5 px grid. Run the map tests with the binding suite to check other shortcuts and region exits. New destinations stay in the tray until reviewed. Leave the learned skill definitions in `SkillData.lua` and `skill_input.toml` on `MapType.NONE`.

### Interactive map preview

Run the following from the checkout root with the same Python environment as the [binding tests](#run-the-binding-tests).

```powershell
python -B tools/milestones/build_map_preview.py
Start-Process ./data/milestone-research/map-preview/Milestone-maps.html
```

The [builder](build_map_preview.py) fills the [HTML template](map_preview.html) from the current Lua catalogue, travel skills and region exits using the offline Map View fixture. Rebuild and refresh the browser after editing placements. The generated page works offline. Search by destination name or TWII ID, click a frame or list entry, and toggle the other milestones, regular shortcuts and exits. Select a shared location from the list to inspect each stone separately. Switching regions keeps the current destination selected if it appears on both.

Hover over a blue square for the skill names and their classes or sources. A shared square lists every skill at that position. Where two squares partially overlap, hovering over the intersection shows both sets of skills. Tab to focus one square at a time and press Escape to dismiss the tooltip.

The local artwork folder is `data/milestone-research/map-preview/artwork/`. For a new checkout supply uncropped 1,024 × 768 PNGs named `Eriador.png`, `Rhovanion.png`, `Rohan.png`, `Gondor.png`, `Mordor.png` and `Haradwaith.png` there or pass `--artwork <folder>`. An optional `areas.json` in that folder maps TWII destination IDs to local area labels. Missing entries use the catalogue territory. Keep the artwork and generated HTML in ignored local storage.

The preview shows every candidate and all classes and races together. In game the character's bindings and available space determine which icons appear on the map. All enabled, learned milestone skills remain in the tray by default. Check native tooltips and clicks in LOTRO.

## Red Book input

Use the optional `--redbook` flag to audit the selected English export against the inventory or supply context for new destinations. The default build uses Companion marker and geography data with the captions already in the checked-in catalogue. A raw export supplied for auditing belongs in the [local inbox](../../inbox/README.md).

The importer reads the exported Lua table as data. Both milestone-only exports and combined milestone and camp site exports are supported, including the empty trailing `comments` table. The header count covers all rows. Camp sites are counted and excluded before milestone matching. Use `read_export(path, language="de")` or `language="fr"` for offline comparisons. The catalogue builder expects English.

Each milestone must match exactly one inventory record by object-template DID, coordinate world (`regionNo` when supplied) and coordinates within 0.001 per axis. This accommodates export rounding. Matching areas break remaining ties, including coincident phases in older English files. The export's gameId is shared across multiple stones and is independent of the destination ID. The generated local `redbook-audit.json` records every join and source hash.

For new destinations, the default build uses available name evidence, wiki labels and then the containing area or dungeon. A source placeholder uses the territory. If an export is supplied, high- or medium-confidence nearest-landmark hints can supply a candidate where the base caption is weak. These hints and geographic captions remain provisional until corroborated in-game. Without an export, new dungeon markers are treated as indoor. Indoor records have no runtime world coordinates. The Red Book audit retains content layers when an export is supplied.

## Refresh the research inputs

Run the following from PowerShell with the original source files and existing identity ledgers available locally. A fresh checkout contains the generated runtime catalogue and needs the local inputs only for regeneration.

```powershell
./tools/milestones/build_named_catalogue.ps1
python tools/milestones/build_geography.py --geo-areas <lotro-data>/lore/geoAreas.xml --dungeons <lotro-data>/lore/dungeons.xml
python tools/milestones/build_inventory.py --wiki <original-html-snapshot>
```

1. The PowerShell builder joins the local `data/milestone-research/evidence/2026-11-08-named-database-input.json` observations to the marker CSV in the same directory. It writes the named JSON, CSV and identity ledger under `named-catalogue/`. When using a separate output folder, copy its existing identity ledger there first.
2. The geography builder checks the two pinned XML file hashes and extracts the relevant hierarchy into `catalogue-proposal/geography-input.json`. [Geography evidence](../../doc/knowledge/milestones/catalogue-format.md)
3. The inventory builder screens the original HTML snapshot of wiki revision 2078902 against marker positions. It checks the original file's SHA-256, retains competing matches for inspection and preserves the marker-to-research-ID ledger. A freshly served copy of the wiki page can have different HTML. An existing local inventory lets the runtime builder run without fetching the wiki. [Source page revision](https://lotro-wiki.com/wiki/Milestone?oldid=2078902)

For a refreshed CSV, pass `--markers <csv> --marker-revision <revision>` to the inventory builder. Supply geography covering all referenced zones and coordinate worlds. Review unfamiliar IDs against the previous snapshot using world, coordinates, parent area, object template and content-phase evidence where available. Record a confirmed replacement in `tools/milestones/marker-id-aliases.json` under its known TWII destination ID. The seven historical old/new pairs are listed there. The importer rejects conflicting aliases and two active markers claiming the same destination. For a genuinely new stone, pass `--new-marker <id>` after review. The next catalogue build appends its numeric destination ID.

## Run the binding tests

```text
python -m pip install -r tools/milestones/requirements-test.txt
python -B -m unittest discover -s tools/milestones -p "test_*.py"
```

Run in a checkout containing the milestone feature and its matching skill definitions. The tests compile the plugin's Lua files, load the actual milestone modules and exercise binding, travel-message attribution, character saves, account-wide real-name collection, the picker rows and location capture, localized labels, undo and sorting. The harness simulates game UI and storage callbacks in memory. The [client checks](../../doc/knowledge/milestones/README.md#client-checks) cover the corresponding behavior in LOTRO.

Collected game names are stored under the Account-scope key TravelWindowII_MilestoneNames. Each numeric destination ID has language entries containing the latest display name and all distinct observed names. Use this evidence when reviewing catalogue captions. The collector keeps the generated MilestoneData.lua intact until a deliberate catalogue update.

When regenerating travel skills, see the [milestone slot metadata notes](skill-metadata.md).
