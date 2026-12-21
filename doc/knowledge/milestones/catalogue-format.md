# Milestone catalogue format and provenance

`src/MilestoneData.lua` is the authoritative catalogue for destination IDs, names, and name evidence status. The runtime keeps the coordinate world, territory, and either an outdoor position or an indoor flag. Shared tables hold translated territory and world labels. The inventory and build audits retain source IDs, geographic hierarchy, icon provenance and Red Book evidence, including content layers when available. [Milestone implementation PR](https://github.com/wduda/TravelWindowII/pull/332/files)

A destination can also have a `map` list, for example `{{MapType.RHOVANION, 240, 710}, {MapType.ROHAN, 525, 130}}` for Stangard (218). Each entry stores one reviewed shortcut origin in that overview's artwork pixels. Physical coordinates are unchanged. The builder carries reviewed placements forward by destination ID. A missing list leaves the skill in the tray. [Calibration and coverage](../views-and-settings.md#milestone-quickslots-on-region-maps)

Character saves refer to the numeric destination ID. The local append-only allocation ledger maps the research GUID to that ID. A changed label, map source ID or source ordering must preserve the allocation. The feature's `tools/milestones/marker-id-aliases.json` associates seven historical ID changes with their existing TWII destinations. These changes came from comparing two revisions of the Companion map database at identical world coordinates. Red Book enrichment was a separate join. Refreshed imports require either a reviewed alias or an explicit indication that an unfamiliar marker is a new destination. Keep retired IDs reserved. [Maintenance workflow](../../../tools/milestones/README.md#refresh-the-research-inputs)

## Evidence classes

An actual successful-use name is stronger evidence than a wiki label, Red Book nearest-landmark candidate or geographic fallback. Area, dungeon and territory describe where a stone stands. They can provide a useful caption while the exact native name remains unknown. Only nine of the 38 observed or reported names in the November inventory matched their zone name.

Catalogue captions use the place name directly in all supported languages. The catalogue marks names backed by native evidence or an unambiguous wiki match `confirmed`. Ambiguous wiki, Red Book and geographic captions remain `unconfirmed`. An exact game message can corroborate a provisional destination name. Generic geographic and ambiguous captions are display-only until confirmed. A destination name learned from successful travel takes priority over the caption. [Client evidence](README.md#client-checks)

The November marker inventory joined all 351 records to the hierarchy using map database revision `2e707ebf14162607f586ecf2948f97fc212090d0` and Companion geography revision `7097ff870cdeace51b7b34debc38b6a9969ae0c4`. Its source subset included 329 hierarchy nodes extracted from `geoAreas.xml` and `dungeons.xml`. Keep source element kinds, containing-zone context and icon provenance distinct. The geographic region from that hierarchy can differ from the coordinate world used for matching.

The December Red Book export supplied nearest-landmark candidates after one-to-one marker association. The catalogue retains those captions and their confirmation status when rebuilding without the export. New stones use available native evidence, then wiki or geographic captions. Red Book's candidate name, distance and confidence fields leave the landmark type unspecified. [Current coverage and sources](README.md#red-book-enrichment-december-8)

The catalogue has 351 destinations. The 290 confirmed names comprise 61 with native evidence and 229 unambiguous wiki matches accepted by the maintainer. The 61 unconfirmed captions comprise 53 Red Book candidates and 8 geographic fallbacks. The local checklist tracks 54 ready to verify and 7 blocked. Source metadata moved out of the runtime catalogue, reducing it from about 339 KB to 142 KB before the confirmation-status cleanup. The same 351 IDs, captions and positions survived the change.

**Annunlos (The Lone-lands), destination 63.** The player confirmed the English in-game name shown under Current in Milestone Bindings. The Record suggestion used the wiki name The Forsaken Inn. The marker inventory also identifies the area as Annunlos. The English caption changed while the destination ID, Eriador placement and other languages stayed the same.

## Direct DAT extraction and native names

Sirhexalot's DAT exporter reads class 804 and joins object definitions to placements with world, cell and layer information. Its published December 13 build has 351 milestone positions on 14 templates, all with the English name `Milestone`. Separately, four campfire templates supply 129 camp-site positions. The 351 milestone positions joined one-to-one to the TWII inventory by template DID, coordinate world and a tolerance of 0.001 per axis. This verifies placements and provides independent source data for map research. [Exporter source](https://github.com/Sirhexalot/lotro-dat-exporter/blob/abd2f43b4bcdc1693f371f17d9027b753406e50b/llb/catalogue/milestones.py) · [Published data](https://github.com/Sirhexalot/lotro-data-catalogue/blob/main/2026-12-13/milestones.json.gz)

The DAT landmark catalogue matched 47 of 60 previously confirmed names when choosing the nearest landmark in the same coordinate world. The containing area or dungeon matched 13 of those names. This is a comparison against the known subset. Annâk-khurfu and Hall of Vérnozal match their dungeon names. Thorin's Hall - The Great Hall matches a landmark label, while its containing dungeon is Thorin's Hall. LOTRO Companion's character travel registry supplies a populated native binding name directly, including destinations away from stable-masters. [DAT landmarks](https://github.com/Sirhexalot/lotro-data-catalogue/blob/main/2026-12-13/landmarks.json.gz) · [Companion binding evidence](research-history.md#registry-and-anchor-contract)

## Wiki coordinate screening

The supplied HTML contains 49 `locationList` tables and 309 rows with coordinates. One King's Gondor row has five cells, with a superfluous empty fifth cell; the extractor preserves the first four and records that recovery. No row was omitted for missing/unreadable coordinates. Names, links and table contexts are preserved in the extracted JSON. No translation was inferred.

| Screening result | Wiki rows |
|---|---:|
| One marker within 0.15 coordinate units, across all worlds | 260 |
| More than one nearby marker | 27 |
| No nearby marker | 22 |
| Total | 309 |

These rows reference 289 distinct marker candidates. The 260 single-candidate rows point to 259 distinct markers: Iridír and Sûru share one wiki coordinate and candidate marker. That is a collision to investigate, not permission to merge the names. The wiki also lists Ost Lontir and Tadrent in King's Gondor with the same coordinates. The local screening CSV records the competing candidates.

The 0.15 limit is an intentionally broad **research screening radius in the game's coordinate units**, not metres, not a calibrated binding tolerance, and not an authorization to save a binding. It is distinct from the old named-anchor screening limit of 0.1. The screen compares all world codes and does not silently infer them from wiki headings. This deliberately exposes overlapping Gondor/King's Gondor coordinates as ambiguous. The runtime matcher restricts candidates to the numeric world reported by `/loc` before comparing distances.

Examples that explain why the schema preserves uncertainty:

- The wiki says **Hobbiton** at `31.4S, 71.1W`, while the observed anchor name is **Hobbiton-Bywater**. A useful display label does not establish the string expected in `Return to …` success messages.
- **Ethring** has nearby markers in world 3 and world 4. Distance alone cannot choose the original Gondor or King's Gondor location.
- **Gath Forthnír** and **Thorin's Hall** have no nearby candidate in this screen. Interior/dungeon coordinate conventions and outdated wiki coordinates are possible explanations; the extractor does not force a distant match.
- **Ilzag Khûl** has a wiki coordinate `26.5S, 61.4W`. The author reports an anchor at latitude `-26.551659`, longitude `-61.44319`, world 5, zone `1879487057`. The nearest same-world marker is `1450876936`, at `-26.513954, -61.43104`, in that same zone. Its separation from the anchor is about `0.0396143`; the nearest other world-5 marker is about `3.42472` away. The name evidence is stronger than a wiki label, while the name-to-object association is still spatial.

The marker count by numeric world code is 1:96, 2:98, 3:25, 4:61, 5:58, 6:12, 14:1. There are 14 shared object template DIDs in this snapshot; a DID identifies an appearance/template, not an individual milestone. The author's approximate “~350 / ~10” account agrees in scale, but does not supersede the audited snapshot.

## Maintenance and validation

The generator and the local inputs are documented in the [maintenance guide](../../../tools/milestones/README.md). Preserve the pinned HTML and XML snapshots when exact regeneration matters. The research builder preserves competing coordinates and records source checksums in local audits. The runtime builder uses the existing ID ledger and validates the join whenever a Red Book export is supplied.

When refreshing the catalogue, compare numeric IDs, source marker associations, observed names, position precision and translation coverage. Check successful-use matching with preserved English labels in a non-English UI. Review ambiguous wiki coordinates and competing marker phases before promoting a caption. Compare generated output from the same inputs to verify repeatability. Use the game client to check rounded location reports and boundary cases.
