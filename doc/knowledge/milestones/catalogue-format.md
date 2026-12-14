# Milestone catalogue format and provenance

The runtime catalogue is `src/MilestoneData.lua`. Each record has a stable numeric destination ID, a source marker ID for provenance, a coordinate world, geography, an evidence class and localized names. Outdoor entries have a position. Indoor entries keep their IDs and can be found by catalogue search. Content-layer flags describe availability, and shared tables hold the translated territory and world labels. [Milestone implementation PR](https://github.com/wduda/TravelWindowII/pull/332/files)

Character saves refer to the numeric destination ID. The local append-only allocation ledger maps the research GUID to that ID. A changed label, map source ID or source ordering must preserve the allocation. Reconcile upstream identity changes using the available position and area evidence before assigning new IDs. Keep retired IDs reserved.

## Evidence classes

An actual successful-use name is stronger evidence than a wiki label, Red Book nearest-landmark candidate or geographic fallback. Area, dungeon and territory describe where a stone stands. They can provide a useful caption while the exact native name remains unknown. Only nine of the 38 observed or reported names in the November inventory matched their zone name.

The November marker inventory joined all 351 records to the hierarchy using map database revision `2e707ebf14162607f586ecf2948f97fc212090d0` and Companion geography revision `7097ff870cdeace51b7b34debc38b6a9969ae0c4`. Its source subset included 329 hierarchy nodes extracted from `geoAreas.xml` and `dungeons.xml`. Keep source element kinds, containing-zone context and icon provenance distinct. The geographic region from that hierarchy can differ from the coordinate world used for matching.

The December Red Book export contributes nearest-landmark candidates only after one-to-one marker association. High- or medium-confidence candidates improve weak labels. The generated catalogue preserves the distinction between those inferences and native names. [Current coverage and sources](README.md#red-book-enrichment-december-8)

## Wiki coordinate screening

The supplied HTML contains 49 `locationList` tables and 309 rows with coordinates. One King's Gondor row has five cells, with a superfluous empty fifth cell; the extractor preserves the first four and records that recovery. No row was omitted for missing/unreadable coordinates. Names, links and table contexts are preserved in the extracted JSON. No translation was inferred.

| Screening result | Wiki rows |
|---|---:|
| One marker within 0.15 coordinate units, across all worlds | 260 |
| More than one nearby marker | 27 |
| No nearby marker | 22 |
| Total | 309 |

These rows reference 289 distinct marker candidates. The 260 single-candidate rows point to 259 distinct markers: Iridír and Sûru share one wiki coordinate and candidate marker. That is a collision to investigate, not permission to merge the names. The wiki also lists Ost Lontir and Tadrent in King's Gondor with the same coordinates. The local screening CSV records the competing candidates.

The 0.15 limit is an intentionally broad **research screening radius in the game's coordinate units**, not metres, not a calibrated binding tolerance, and not an authorization to save a binding. It is distinct from the old named-anchor screening limit of 0.1. The screen compares all world codes and does not silently infer them from wiki headings. This deliberately exposes overlapping Gondor/King's Gondor coordinates as ambiguous; real `;loc` matching must first require a reliable world/region code.

Examples that explain why the schema preserves uncertainty:

- The wiki says **Hobbiton** at `31.4S, 71.1W`, while the observed anchor name is **Hobbiton-Bywater**. A useful display label does not establish the string expected in `Return to …` success messages.
- **Ethring** has nearby markers in world 3 and world 4. Distance alone cannot choose the original Gondor or King's Gondor location.
- **Gath Forthnír** and **Thorin's Hall** have no nearby candidate in this screen. Interior/dungeon coordinate conventions and outdated wiki coordinates are possible explanations; the extractor does not force a distant match.
- **Ilzag Khûl** has a wiki coordinate `26.5S, 61.4W`. The author reports an anchor at latitude `-26.551659`, longitude `-61.44319`, world 5, zone `1879487057`. The nearest same-world marker is `1450876936`, at `-26.513954, -61.43104`, in that same zone. Its separation from the anchor is about `0.0396143`; the nearest other world-5 marker is about `3.42472` away. The name evidence is stronger than a wiki label, while the name-to-object association is still spatial.

The marker count by numeric world code is 1:96, 2:98, 3:25, 4:61, 5:58, 6:12, 14:1. There are 14 shared object template DIDs in this snapshot; a DID identifies an appearance/template, not an individual milestone. The author's approximate “~350 / ~10” account agrees in scale, but does not supersede the audited snapshot.

## Maintenance and validation

The generator and the local inputs are documented in the [maintenance guide](../../../tools/milestones/README.md). Preserve the pinned HTML and XML snapshots when exact regeneration matters. The research builder preserves competing coordinates and records source checksums in local audits. The runtime builder uses the existing ID ledger and checks the Red Book join before generating output.

When refreshing the catalogue, compare numeric IDs, source marker associations, observed names, position precision and translation coverage. Check successful-use matching with preserved English labels in a non-English UI. Review ambiguous wiki coordinates and competing marker phases before promoting a caption. Compare generated output from the same inputs to verify repeatability. Use the game client to check rounded location reports and boundary cases.
