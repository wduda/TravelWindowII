# Milestone maintenance tools

Run these commands from the root of a checkout that includes the milestone implementation. Catalogue generation uses the Python 3 standard library and PowerShell 7. The binding tests require Python 3.11 or later and the Lua 5.1 runtime supplied by Lupa. [Milestone implementation PR](https://github.com/wduda/TravelWindowII/pull/332)

## Rebuild the runtime catalogue

```text
python tools/milestones/build_catalogue.py <lotro-data>/lore/labels
```

The command reads `marker-inventory.json`, `geography-input.json` and `numeric-id-ledger.json` under `data/milestone-research/catalogue-proposal/`. It carries the current names, confirmation statuses and indoor flags forward from `src/MilestoneData.lua` by TWII destination ID, then writes the updated catalogue. The review CSV and JSON audits alongside the inputs retain marker IDs, geographic hierarchy, icon provenance and candidate details. Keep a backup of the existing ledgers with the research inputs. Saved characters refer to the numeric destinations allocated there, so carry the ledger forward and reserve retired IDs. Git ignores the entire `data/milestone-research/` directory.

For localized names, use Companion revision `7097ff870cdeace51b7b34debc38b6a9969ae0c4`. Supply its `lore/labels` directory with `en`, `fr`, `de`, `es` and `ru` subdirectories, or a cache named `<lang>-<table>.xml`. The generator reads `geoAreas`, `landmarks`, `dungeons` and `travelsMap` and uses an exact English name when it yields a unique translation. [Pinned translation sources](https://github.com/LotroCompanion/lotro-data/tree/7097ff870cdeace51b7b34debc38b6a9969ae0c4/lore/labels)

The checked-in catalogue already includes the 16 previously reviewed German and French caption rows. Use `--captions` with a local CSV when applying reviewed translation edits or providing missing translations for new destinations. Its `destinationId` and `EN` columns tie each override to the same stone and source label. [Local intake](../../inbox/README.md)

Each destination carries a scalar-name table keyed by `EN`, `DE`, `FR`, `ES` and `RU`. Territory and world names use shared tables. Missing translations are filled with the English label during generation. The runtime uses `SelectLCText` for display while retaining the English fields for successful-use matching. Milestone skill IDs and slot ordinals remain in `SkillData.lua`.

Milestone UI text uses the flat `LC.milestone…` keys in `LocaleStrings.lua`. The existing client-language detection and translation-key checks apply to all five UI languages.

## Red Book input

Use the optional `--redbook` flag to audit the selected English export against the inventory or supply context for new destinations. The default build uses Companion marker and geography data with the captions already in the checked-in catalogue. A raw export supplied for auditing belongs in the [local inbox](../../inbox/README.md).

The importer reads the exported Lua table as data. It requires a one-to-one match to the existing inventory using object-template DID and coordinates within 0.001 per axis. This accommodates export rounding. Matching areas distinguish coincident phases. The export's gameId is shared across multiple stones and is independent of the destination ID. The generated local `redbook-audit.json` records every join and source hash.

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
