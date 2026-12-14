# Milestone maintenance tools

Run these commands from the root of a checkout that includes the milestone implementation. Catalogue generation uses the Python 3 standard library and PowerShell 7. The binding tests require Python 3.11 or later and the Lua 5.1 runtime supplied by Lupa. [Milestone implementation PR](https://github.com/wduda/TravelWindowII/pull/332)

## Rebuild the runtime catalogue

```text
python tools/milestones/build_catalogue.py <lotro-data>/lore/labels --redbook <local-milestone-export.lua> --captions inbox/milestone-catalogue-captions.csv
```

The command reads three local JSON files under `data/milestone-research/catalogue-proposal/`: `marker-inventory.json`, `geography-input.json` and `numeric-id-ledger.json`. It also reads the English Red Book export passed on the command line. It writes `src/MilestoneData.lua` and puts the review CSV, geographic fallback report and JSON audits alongside its local inputs. Keep a backup of the existing ledgers with the research inputs. Saved characters refer to the numeric destinations allocated there, so carry the ledger forward and reserve retired IDs. Git ignores the entire `data/milestone-research/` directory.

For localized names, use Companion revision `7097ff870cdeace51b7b34debc38b6a9969ae0c4`. Supply its `lore/labels` directory with `en`, `fr`, `de`, `es` and `ru` subdirectories, or a cache named `<lang>-<table>.xml`. The generator reads `geoAreas`, `landmarks`, `dungeons` and `travelsMap` and uses an exact English name when it yields a unique translation. [Pinned translation sources](https://github.com/LotroCompanion/lotro-data/tree/7097ff870cdeace51b7b34debc38b6a9969ae0c4/lore/labels)

The current catalogue also uses a local CSV with 16 reviewed German and French caption rows for names without an unambiguous exact match. Keep that CSV with the local inputs and pass it with `--captions` to reproduce the current catalogue. Its `destinationId` and `EN` columns tie each override to the same stone and source label across rebuilds. Future sets of source labels with full German and French coverage can omit the CSV. [Local intake](../../inbox/README.md)

Each destination carries a scalar-name table keyed by `EN`, `DE`, `FR`, `ES` and `RU`. Territory and world names use shared tables. Missing translations are filled with the English label during generation. The runtime uses `SelectLCText` for display while retaining the English fields for successful-use matching. Milestone skill IDs and slot ordinals remain in `SkillData.lua`.

Milestone UI text uses the flat `LC.milestone…` keys in `LocaleStrings.lua`. The existing client-language detection and translation-key checks apply to all five UI languages.

## Red Book input

Put new raw exports in the [local inbox](../../inbox/README.md) and pass the selected English export with `--redbook`. The plugin and offline tests use the checked-in catalogue directly. To reproduce the current catalogue exactly, use the December 8, 2026 export identified by filename and SHA-256 in `src/MilestoneData.lua`.

The importer reads the exported Lua table as data. It requires a one-to-one match to the existing inventory using object-template DID and coordinates within 0.001 per axis. This accommodates export rounding. Matching areas distinguish coincident phases. The export's gameId is shared across multiple stones and is independent of the destination ID. The generated local `redbook-audit.json` records every join and source hash.

High/medium nearest-landmark names can replace geographic fallbacks and ambiguous wiki captions. Observed/reported names and unambiguous wiki labels retain priority. A Red Book caption remains a candidate until actual successful-use text corroborates it. Indoor records have no runtime world coordinates. Content layers remain explicit metadata. The original source retains its RB numbers, and generated runtime data omits them.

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

## Run the binding tests

```text
python -m pip install -r tools/milestones/requirements-test.txt
python -B -m unittest discover -s tools/milestones -p "test_*.py"
```

Run in a checkout containing the milestone feature and its matching skill definitions. The tests compile the plugin's Lua files, load the actual milestone modules and exercise binding, travel-message attribution, character saves, account-wide real-name collection, the two-click native picker, localized labels, undo and sorting. The harness simulates game UI and storage callbacks in memory. The [client checks](../../doc/knowledge/milestones/README.md#client-checks) cover the corresponding behavior in LOTRO.

Collected game names are stored under the Account-scope key TravelWindowII_MilestoneNames. Each numeric destination ID has language entries containing the latest display name and all distinct observed names. Use this evidence when reviewing catalogue captions. The collector keeps the generated MilestoneData.lua intact until a deliberate catalogue update.

When regenerating travel skills, see the [milestone slot metadata notes](skill-metadata.md).
