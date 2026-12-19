"""Compile pinned research evidence and localized names into MilestoneData.lua.

Numeric IDs are allocated once in a local ledger keyed by research GUID.
Never regenerate that ledger for a new snapshot or reuse retired numeric IDs.
"""

import argparse
import csv
import json
from collections import Counter, defaultdict
from pathlib import Path
from xml.etree import ElementTree

from redbook import associate, read_export, use_candidate

ROOT = Path(__file__).resolve().parents[2]
CATALOGUE = ROOT / "data/milestone-research/catalogue-proposal"
INVENTORY = CATALOGUE / "marker-inventory.json"
GEOGRAPHY = CATALOGUE / "geography-input.json"
LEDGER = CATALOGUE / "numeric-id-ledger.json"
OUTPUT = ROOT / "src/MilestoneData.lua"
REVISION = "7097ff870cdeace51b7b34debc38b6a9969ae0c4"
LANGUAGES = ("EN", "DE", "FR", "ES", "RU")
TABLES = ("landmarks", "geoAreas", "dungeons", "travelsMap")


def quoted(value):
    return json.dumps(value, ensure_ascii=False)


def read_labels(folder, lang):
    result = {}
    for table in TABLES:
        path = folder / lang / f"{table}.xml"
        if not path.is_file():
            path = folder / f"{lang}-{table}.xml"
        xml = ElementTree.parse(path).getroot()
        if xml.get("locale") != lang:
            raise ValueError(f"Expected locale {lang} in {path}")
        for item in xml.findall("label"):
            result[table, item.attrib["key"]] = item.attrib["value"]
    return result


def read_captions(path, records):
    captions = {}
    if path is None:
        return captions
    english_by_id = {str(row["destinationId"]): row["label"] for row in records}
    with path.open(encoding="utf-8-sig", newline="") as handle:
        for row in csv.DictReader(handle):
            key = row["destinationId"]
            if key in captions or english_by_id.get(key) != row["EN"]:
                raise ValueError(
                    f"Duplicate or unmatched supplemental caption for destination {key}"
                )
            captions[key] = row
    return captions


def place_names(folder, records, worlds, geography, captions_path):
    english = read_labels(folder, "en")
    captions = read_captions(captions_path, records)
    destinations = {row["destinationId"]: {"EN": row["label"]} for row in records}
    territories = {}
    for row in records:
        key = int(row["territoryId"])
        if key in territories and territories[key]["EN"] != row["territory"]:
            raise ValueError(f"Conflicting English labels for territory {key}")
        territories[key] = {"EN": row["territory"]}
    world_names = {code: {"EN": name} for code, (name, _) in worlds.items()}
    regions = {
        region["worldCode"]: region["id"]
        for region in geography["entities"]
        if region["kind"] == "region"
    }
    for lang in LANGUAGES[1:]:
        translated = read_labels(folder, lang.lower())
        names = defaultdict(set)
        for key, name in english.items():
            target = translated.get(key)
            if target and not any(c in target for c in "<>\n\r"):
                names[name].add(target)
        count = 0
        for row in records:
            matches = names[row["label"]]
            caption = captions.get(str(row["destinationId"]), {}).get(lang)
            target = next(iter(matches)) if len(matches) == 1 else caption
            if target:
                count += 1
            destinations[row["destinationId"]][lang] = target or row["label"]
        if lang in ("DE", "FR") and count != len(records):
            raise ValueError(
                f"{lang} has {count}/{len(records)} translated destination captions. "
                "Supply reviewed translations for the missing entries with --captions."
            )
        for key, values in territories.items():
            values[lang] = translated.get(("geoAreas", str(key))) or values["EN"]
        for code, values in world_names.items():
            source_id = regions[code]
            values[lang] = translated.get(("geoAreas", str(source_id))) or values["EN"]
        print(lang, count, "translated destination captions")
    return destinations, territories, world_names


def localized(values):
    return (
        "{" + ", ".join(f"{lang} = {quoted(values[lang])}" for lang in LANGUAGES) + "}"
    )


def main(labels_folder, redbook_path, captions_path):
    inventory = json.loads(INVENTORY.read_text(encoding="utf-8"))
    records = inventory["records"]
    redbook_rows, redbook_source = read_export(redbook_path)
    redbook_records = associate(redbook_rows, records)
    assert len({r["id"] for r in records}) == len(records)
    assert len({r["marker"]["sourceId"] for r in records}) == len(records)
    ledger = json.loads(LEDGER.read_text(encoding="utf-8"))
    if ledger.get("schemaVersion") != 1 or not ledger.get("idsByResearchId"):
        raise ValueError("A populated version-1 destination ledger is required")
    ids = ledger["idsByResearchId"]
    if (
        any(type(value) is not int or value <= 0 for value in ids.values())
        or len(set(ids.values())) != len(ids)
        or type(ledger.get("nextId")) is not int
        or ledger["nextId"] <= max(ids.values())
    ):
        raise ValueError(
            "Destination IDs must be unique positive integers and nextId must exceed every allocated ID"
        )
    for record in sorted(records, key=lambda r: r["id"]):
        if record["id"] not in ids:
            ids[record["id"]] = ledger["nextId"]
            ledger["nextId"] += 1

    # Companion region labels plus MoorMap's inspected inline-location alias.
    # The location resolver uses these English world aliases.
    worlds = {
        1: ("Eriador", ["Eriador"]),
        2: ("Rhovanion", ["Rhovanion"]),
        3: ("Gondor", ["Gondor"]),
        4: ("Gondor (After Battle) / Mordor", ["Gondor (After Battle)", "Mordor"]),
        5: ("Haradwaith", ["Haradwaith"]),
        6: ("Mordor (Outer)", ["Mordor (Outer)"]),
        14: ("Tales of Yore", ["Tales of Yore"]),
    }
    runtime_fields = []
    named, wiki_only = 0, 0
    fallback_counts = Counter()
    fallbacks = []
    review_rows = []
    redbook_audit = []
    redbook_count = 0
    for record in sorted(records, key=lambda r: ids[r["id"]]):
        p, zone, hierarchy = record["position"], record["zone"], record["hierarchy"]
        territory = next(r for r in hierarchy if r["kind"] == "territory")
        geographic_region = hierarchy[-1]
        assert geographic_region["kind"] == "region"
        icon_source = next((r for r in hierarchy if r.get("iconId")), None)
        icon = icon_source["iconId"] if icon_source else None
        label_source = None
        labels = sorted({r["label"] for r in record["wikiCandidateReferences"]})
        strong_labels = sorted(
            {
                r["label"]
                for r in record["wikiCandidateReferences"]
                if r["screeningStatus"] == "oneSpatialCandidate"
            }
        )
        name = record["names"].get("en")
        if name:
            named += 1
            label, quality = name, record["nameStatus"]
        elif strong_labels:
            wiki_only += 1
            label = " / ".join(strong_labels)
            quality = (
                "wikiCandidate" if len(strong_labels) == 1 else "wikiLabelCollision"
            )
        elif labels:
            wiki_only += 1
            label, quality = " / ".join(labels), "ambiguousWikiCandidate"
        else:
            # A location label is useful for review, but is not an anchor name.
            label_source = (
                territory if zone.get("nameStatus") == "sourcePlaceholder" else zone
            )
            assert (
                label_source.get("name")
                and label_source.get("nameStatus") != "sourcePlaceholder"
            )
            label = label_source["name"]
            quality = {
                "area": "geoAreaFallback",
                "dungeon": "geoDungeonFallback",
                "territory": "geoTerritoryFallback",
            }[label_source["kind"]]
        original_label, original_quality = label, quality
        source = redbook_records[record["id"]]
        if use_candidate(quality, source):
            redbook_count += 1
            if quality in ("ambiguousWikiCandidate", "wikiLabelCollision"):
                wiki_only -= 1
            label, quality = source["placeName"], "redbookLandmarkCandidate"
            label_source = None
        if label_source:
            fallback_counts[quality] += 1
        landmark = [f"confidence = {quoted(source['placeConf'])}"]
        for field in ("area", "territory", "region"):
            landmark.append(f"{field} = {quoted(source[field])}")
        if source.get("placeName"):
            landmark += [
                f"name = {quoted(source['placeName'])}",
                f"distance = {source['placeDist']!r}",
            ]
        redbook_audit.append(
            {
                "destinationId": ids[record["id"]],
                "sourceMarkerId": record["marker"]["sourceId"],
                "originalLabel": original_label,
                "originalNameStatus": original_quality,
                "label": label,
                "nameStatus": quality,
                "coordinateDifference": {
                    "latitude": abs(p["latitude"] - source["latitude"]),
                    "longitude": abs(p["longitude"] - source["longitude"]),
                },
                "redbook": source,
            }
        )
        fields = [
            f"id = {ids[record['id']]}",
            f"sourceMarkerId = {quoted(record['marker']['sourceId'])}",
            f"worldRegion = {p['worldRegion']}",
            f"indoors = {str(source['indoors']).lower()}",
            f"layer = {source['layer']}",
            "redbook = {" + ", ".join(landmark) + "}",
            f"zoneId = {record['zone']['id']}",
            f"zoneType = {quoted(zone['kind'])}",
            f"nameStatus = {quoted(quality)}",
            f"area = {quoted(zone['name'])}",
            f"territoryId = {territory['id']}",
            f"coordinateRegionId = {record['coordinateWorld']['id']}",
            f"geographicRegionId = {geographic_region['id']}",
        ]
        if not source["indoors"]:
            fields += [
                f"latitude = {p['latitude']!r}",
                f"longitude = {p['longitude']!r}",
            ]
        if icon:
            fields += [f"iconId = {icon}", f"iconSourceId = {icon_source['id']}"]
        if labels:
            fields.append("wikiLabels = {" + ", ".join(quoted(s) for s in labels) + "}")
        runtime_fields.append(fields)
        review_row = {
            "destinationId": ids[record["id"]],
            "label": label,
            "nameStatus": quality,
            "worldRegion": p["worldRegion"],
            "latitude": "" if source["indoors"] else p["latitude"],
            "longitude": "" if source["indoors"] else p["longitude"],
            "indoors": str(source["indoors"]).lower(),
            "layer": source["layer"],
            "redbookPlace": source.get("placeName", ""),
            "redbookConfidence": source["placeConf"],
            "redbookDistance": source.get("placeDist", ""),
            "zoneId": zone["id"],
            "zoneType": zone["kind"],
            "area": zone["name"],
            "areaNameStatus": zone.get("nameStatus", "sourceName"),
            "territory": territory["name"],
            "territoryId": territory["id"],
            "coordinateRegionId": record["coordinateWorld"]["id"],
            "geographicRegionId": geographic_region["id"],
            "geographicRegion": geographic_region["name"],
            "iconId": icon or "",
            "iconSourceId": icon_source["id"] if icon_source else "",
            "labelSourceId": label_source["id"] if label_source else "",
            "sourceMarkerId": record["marker"]["sourceId"],
            "templateDid": record["marker"]["templateDid"],
            "researchId": record["id"],
        }
        review_rows.append(review_row)
        if label_source:
            fallbacks.append(review_row)
    geography = json.loads(GEOGRAPHY.read_text(encoding="utf-8"))
    if geography["sourceRevision"] != REVISION:
        raise ValueError(
            "Expected the pinned geography revision for translation matching"
        )
    destinations, territories, world_names = place_names(
        labels_folder, review_rows, worlds, geography, captions_path
    )
    lines = [
        "-- Generated by tools/milestones/build_catalogue.py",
        "-- Wiki and geographic labels are candidates. Preserve their evidence status.",
        "-- Numeric IDs belong to TWII; never replace them with row positions or source IDs.",
        "MilestoneData = {",
        "    schemaVersion = 3,",
        "    catalogueVersion = 3,",
        "    redbookSource = {"
        + ", ".join(
            f"{key} = {quoted(redbook_source[key])}"
            for key in ("file", "sha256", "exportedAt", "language")
        )
        + "},",
        "    sourceRevision = "
        + quoted(inventory["sourceRevisions"]["lotroMapsDb"])
        + ",",
        "    geographyRevision = "
        + quoted(inventory["geographySource"]["sourceRevision"])
        + ",",
        "    worlds = {",
    ]
    for code, (name, aliases) in worlds.items():
        lines.append(f"        [{code}] = {localized(world_names[code])},")
    lines += ["    },", "    territories = {"]
    for key, values in sorted(territories.items()):
        lines.append(f"        [{key}] = {localized(values)},")
    lines += ["    },", "    worldAliases = {"]
    for code, (_, aliases) in worlds.items():
        for alias in aliases:
            lines.append(f"        [{quoted(alias.lower())}] = {code},")
    lines += ["    },", "    records = {"]
    for row, fields in zip(review_rows, runtime_fields):
        fields.append("names = " + localized(destinations[row["destinationId"]]))
        lines.append("        {")
        lines.extend("            " + field + "," for field in fields)
        lines.append("        },")
    lines += ["    }", "}", ""]
    LEDGER.write_text(
        json.dumps(ledger, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    OUTPUT.write_text("\n".join(lines), encoding="utf-8")
    with (CATALOGUE / "debug-catalogue.csv").open(
        "w", encoding="utf-8", newline=""
    ) as handle:
        writer = csv.DictWriter(handle, fieldnames=list(review_rows[0]))
        writer.writeheader()
        writer.writerows(review_rows)
    fallback_report = [
        "# Geographic fallback review queue",
        "",
        "Generated by `build_catalogue.py`. These are geographic labels, **not established native milestone names**.",
        "They are excluded from exact skill-name prediction and name-based destination resolution. IDs remain distinct even when labels repeat.",
        "",
        "Placeholder area names remain in the Area column; the label then uses the containing territory.",
        "",
        "| ID | Display label | Evidence class | Area / dungeon | Territory | World | Marker ID |",
        "|---:|---|---|---|---|---:|---|",
    ]
    for row in fallbacks:
        cells = [
            row[k]
            for k in (
                "destinationId",
                "label",
                "nameStatus",
                "area",
                "territory",
                "worldRegion",
                "sourceMarkerId",
            )
        ]
        fallback_report.append(
            "| " + " | ".join(str(c).replace("|", "\\|") for c in cells) + " |"
        )
    (CATALOGUE / "geographic-fallbacks.md").write_text(
        "\n".join(fallback_report) + "\n", encoding="utf-8"
    )
    audit = {
        "schemaVersion": 1,
        "catalogueVersion": 3,
        "sourceRevisions": inventory["sourceRevisions"],
        "geographySource": inventory["geographySource"],
        "counts": {
            "markers": len(records),
            "withObservedOrReportedName": named,
            "withWikiLabelOnly": wiki_only,
            "withGeographicLabelOnly": len(fallbacks),
            "withRedbookLandmarkCandidate": redbook_count,
            "indoorMarkers": sum(row["indoors"] for row in redbook_rows),
            "conditionalLayerMarkers": sum(row["layer"] != 0 for row in redbook_rows),
            "geographicLabelClasses": dict(fallback_counts),
            "zoneTypes": dict(Counter(r["zoneType"] for r in review_rows)),
            "withIcon": sum(bool(r["iconId"]) for r in review_rows),
            "coordinateRegionDiffersFromAncestor": sum(
                r["coordinateRegionId"] != r["geographicRegionId"] for r in review_rows
            ),
        },
        "nativeNameRule": "Only existing observed/reported names populate inventory.names. Wiki, geographic and nearest-landmark labels remain candidates until corroborated by actual successful use.",
        "placeholderMarkerIds": [
            r["sourceMarkerId"]
            for r in review_rows
            if r["areaNameStatus"] == "sourcePlaceholder"
        ],
        "fallbackDestinationIds": [r["destinationId"] for r in fallbacks],
    }
    (CATALOGUE / "geography-audit.json").write_text(
        json.dumps(audit, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    (CATALOGUE / "redbook-audit.json").write_text(
        json.dumps(
            {
                "schemaVersion": 1,
                "source": redbook_source,
                "matching": "Object-template DID and coordinates within 0.001 per axis. Area resolves coincident phases. A complete one-to-one association is required.",
                "counts": {
                    "matched": len(redbook_records),
                    "indoor": sum(row["indoors"] for row in redbook_rows),
                    "conditionalLayer": sum(row["layer"] != 0 for row in redbook_rows),
                    "landmarkCandidateCaptions": redbook_count,
                    "changedEnglishCaptions": sum(
                        row["label"] != row["originalLabel"] for row in redbook_audit
                    ),
                    "confidence": dict(
                        Counter(row["placeConf"] for row in redbook_rows)
                    ),
                    "layers": dict(
                        sorted(Counter(row["layer"] for row in redbook_rows).items())
                    ),
                },
                "records": redbook_audit,
            },
            ensure_ascii=False,
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )
    print(
        f"Generated {len(records)} records: {named} observed/reported, {wiki_only} wiki-labelled, {len(fallbacks)} geography-labelled, {redbook_count} Red Book candidates"
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "labels", type=Path, help="Companion lore/labels directory or flat XML cache"
    )
    parser.add_argument(
        "--redbook",
        type=Path,
        required=True,
        help="Path to a local English Red Book milestone export",
    )
    parser.add_argument(
        "--captions",
        type=Path,
        help="Path to a local CSV of reviewed supplemental translations",
    )
    args = parser.parse_args()
    missing = [
        path
        for path in (INVENTORY, GEOGRAPHY, LEDGER, args.redbook, args.captions)
        if path is not None and not path.is_file()
    ]
    if missing:
        paths = "\n".join(f"  {path}" for path in missing)
        parser.error(
            f"Missing local catalogue inputs:\n{paths}\nSee tools/milestones/README.md."
        )
    main(args.labels, args.redbook, args.captions)
