"""Compile pinned research evidence and localized names into MilestoneData.lua.

Numeric IDs are allocated once in a local ledger keyed by research GUID.
Never regenerate that ledger for a new snapshot or reuse retired numeric IDs.
"""

import argparse
import csv
import json
import re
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


def place_names(folder, records, worlds, geography, captions_path, existing):
    english = read_labels(folder, "en")
    captions = read_captions(captions_path, records)
    destinations = {row["destinationId"]: {"EN": row["label"]} for row in records}
    territories = {}
    for row in records:
        key = int(row["territoryId"])
        if key in territories and territories[key]["EN"] != row["territory"]:
            raise ValueError(f"Conflicting English labels for territory {key}")
        territories[key] = {"EN": row["territory"]}
    world_names = {code: {"EN": name} for code, name in worlds.items()}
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
            destination = row["destinationId"]
            matches = names[row["label"]]
            caption = captions.get(str(destination), {}).get(lang)
            if destination in existing:
                target = caption or existing[destination]["names"][lang]
            else:
                target = next(iter(matches)) if len(matches) == 1 else caption
            if target:
                count += 1
            destinations[destination][lang] = target or row["label"]
        if lang in ("DE", "FR") and count != len(records):
            raise ValueError(
                f"{lang} has {count}/{len(records)} translated destination captions. "
                "Supply reviewed translations for the missing entries with --captions."
            )
        for key, values in territories.items():
            territory = translated.get(("geoAreas", str(key))) or values["EN"]
            # Companion marks feminine plural territory names with a grammar tag.
            values[lang] = territory.removesuffix("[fp]")
        for code, values in world_names.items():
            source_id = regions[code]
            values[lang] = translated.get(("geoAreas", str(source_id))) or values["EN"]
        print(lang, count, "destination captions populated")
    return destinations, territories, world_names


def localized(values):
    return (
        "{" + ", ".join(f"{lang} = {quoted(values[lang])}" for lang in LANGUAGES) + "}"
    )


def confirmation_status(evidence):
    if evidence in ("confirmed", "wikiCandidate") or evidence.startswith(
        ("observed", "reported")
    ):
        return "confirmed"
    return "unconfirmed"


def is_display_only(evidence):
    return evidence.startswith("geo") or evidence in (
        "ambiguousWikiCandidate",
        "wikiLabelCollision",
    )


def validate_map(value, destination):
    """Only carry literal, reviewed SkillData-style map entries into generated Lua."""
    location = r"\{MapType\.(ERIADOR|RHOVANION|ROHAN|GONDOR|MORDOR|HARADWAITH), ([0-9]+), ([0-9]+)\}"
    if not re.fullmatch(r"\{" + location + r"(?:, " + location + r")*\}", value):
        raise ValueError(f"Invalid map for destination {destination}")
    seen = set()
    for region, left, top in re.findall(location, value):
        x, y = int(left), int(top)
        if region in seen or x % 5 or y % 5 or not (3 <= x <= 1024 - 34 and 3 <= y <= 768 - 34):
            raise ValueError(f"Invalid {region} placement for destination {destination}")
        seen.add(region)


def read_existing_catalogue(path):
    # Read the generator's record layout as data, including hand-reviewed captions.
    text = path.read_text(encoding="utf-8-sig")
    _, separator, body = text.partition("    records = {\n")
    if not separator:
        raise ValueError(f"Expected a generated milestone catalogue in {path}")
    records = {}
    for block in re.findall(
        r"^        \{\n(.*?)^        \},$", body, re.MULTILINE | re.DOTALL
    ):
        fields = dict(re.findall(r"^            (\w+) = (.+),$", block, re.MULTILINE))
        destination = int(fields["id"])
        tokens = re.findall(r'([A-Z]{2}) = ("(?:[^"\\]|\\.)*")', fields["names"])
        names = {language: json.loads(value) for language, value in tokens}
        if (
            destination in records
            or set(names) != set(LANGUAGES)
            or not all(names.values())
        ):
            raise ValueError(f"Invalid existing caption for destination {destination}")
        evidence = json.loads(fields["nameStatus"])
        status = confirmation_status(evidence)
        records[destination] = {
            "names": names,
            "nameStatus": status,
            "displayOnly": status == "unconfirmed"
            and (fields.get("displayOnly") == "true" or is_display_only(evidence)),
            "indoors": fields.get("indoors") == "true",
        }
        if re.search(r"^\s*map\s*=", block, re.MULTILINE):
            if records[destination]["indoors"]:
                raise ValueError(f"Unexpected indoor placement for destination {destination}")
            validate_map(fields.get("map", ""), destination)
            records[destination]["map"] = fields["map"]
    if not records or len(records) != len(
        re.findall(r"^            id = ", body, re.MULTILINE)
    ):
        raise ValueError(f"Could not read all destination captions in {path}")
    return records


def main(labels_folder, redbook_path, captions_path):
    inventory = json.loads(INVENTORY.read_text(encoding="utf-8"))
    records = inventory["records"]
    existing = read_existing_catalogue(OUTPUT)
    redbook_rows, redbook_source, redbook_records = [], None, {}
    if redbook_path:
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

    worlds = {
        1: "Eriador",
        2: "Rhovanion",
        3: "Gondor",
        4: "Gondor (After Battle) / Mordor",
        5: "Haradwaith",
        6: "Mordor (Outer)",
        14: "Tales of Yore",
    }
    runtime_fields = []
    confirmed = 0
    fallbacks = []
    review_rows = []
    redbook_audit = []
    for record in sorted(records, key=lambda r: ids[r["id"]]):
        destination = ids[record["id"]]
        previous = existing.get(destination)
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
            label, quality = name, record["nameStatus"]
        elif strong_labels:
            label = " / ".join(strong_labels)
            quality = (
                "wikiCandidate" if len(strong_labels) == 1 else "wikiLabelCollision"
            )
        elif labels:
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
        source = redbook_records.get(record["id"], {})
        indoors = source.get("indoors", zone["kind"] == "dungeon")
        if not previous and source and use_candidate(quality, source):
            label, quality = source["placeName"], "redbookLandmarkCandidate"
        status = confirmation_status(quality)
        display_only = is_display_only(quality)
        if previous:
            label = previous["names"]["EN"]
            status = previous["nameStatus"]
            indoors = previous["indoors"]
            display_only = previous["displayOnly"]
        if label != original_label or not display_only:
            label_source = None
        confirmed += status == "confirmed"
        if source:
            redbook_audit.append(
                {
                    "destinationId": destination,
                    "sourceMarkerId": record["marker"]["sourceId"],
                    "originalLabel": original_label,
                    "originalNameStatus": original_quality,
                    "label": label,
                    "nameStatus": status,
                    "coordinateDifference": {
                        "latitude": abs(p["latitude"] - source["latitude"]),
                        "longitude": abs(p["longitude"] - source["longitude"]),
                    },
                    "redbook": source,
                }
            )
        fields = [
            f"id = {destination}",
            f"worldRegion = {p['worldRegion']}",
            f"nameStatus = {quoted(status)}",
            f"territoryId = {territory['id']}",
        ]
        if display_only:
            fields.append("displayOnly = true")
        if indoors:
            fields.append("indoors = true")
        else:
            fields += [
                f"latitude = {p['latitude']!r}",
                f"longitude = {p['longitude']!r}",
            ]
            if previous and "map" in previous:
                fields.append("map = " + previous["map"])
        runtime_fields.append(fields)
        review_row = {
            "destinationId": destination,
            "label": label,
            "nameStatus": status,
            "displayOnly": display_only,
            "inventoryNameEvidence": original_quality,
            "worldRegion": p["worldRegion"],
            "latitude": "" if indoors else p["latitude"],
            "longitude": "" if indoors else p["longitude"],
            "indoors": str(indoors).lower(),
            "layer": source.get("layer", ""),
            "redbookPlace": source.get("placeName", ""),
            "redbookConfidence": source.get("placeConf", ""),
            "redbookDistance": source.get("placeDist", ""),
            "wikiLabels": " | ".join(labels),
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
        if display_only:
            fallbacks.append(review_row)
    geography = json.loads(GEOGRAPHY.read_text(encoding="utf-8"))
    if geography["sourceRevision"] != REVISION:
        raise ValueError(
            "Expected the pinned geography revision for translation matching"
        )
    destinations, territories, world_names = place_names(
        labels_folder, review_rows, worlds, geography, captions_path, existing
    )
    lines = [
        "-- Generated by tools/milestones/build_catalogue.py",
        "-- Confirmed names have native evidence or an unambiguous wiki match.",
        "-- Numeric IDs belong to TWII; never replace them with row positions or source IDs.",
        "-- Optional map entries are reviewed {MapType, left, top} origins on 1024 x 768 artwork.",
        "MilestoneData = {",
        "    worlds = {",
    ]
    for code in world_names:
        lines.append(f"        [{code}] = {localized(world_names[code])},")
    lines += ["    },", "    territories = {"]
    for key, values in sorted(territories.items()):
        lines.append(f"        [{key}] = {localized(values)},")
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
        "# Display-only caption review queue",
        "",
        "Generated by `build_catalogue.py`. Geographic and ambiguous captions are excluded from name-based destination resolution. IDs remain distinct even when labels repeat.",
        "",
        "Placeholder area names remain in the Area column; the label then uses the containing territory.",
        "",
        "| ID | Display label | Inventory evidence | Area / dungeon | Territory | World | Marker ID |",
        "|---:|---|---|---|---|---:|---|",
    ]
    for row in fallbacks:
        cells = [
            row[k]
            for k in (
                "destinationId",
                "label",
                "inventoryNameEvidence",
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
        "redbookSource": redbook_source,
        "counts": {
            "markers": len(records),
            "confirmedNames": confirmed,
            "unconfirmedNames": len(records) - confirmed,
            "displayOnlyCaptions": len(fallbacks),
            "indoorMarkers": sum(row["indoors"] == "true" for row in review_rows),
            "conditionalLayerMarkers": sum(row["layer"] != 0 for row in redbook_rows)
            if redbook_source
            else None,
            "zoneTypes": dict(Counter(r["zoneType"] for r in review_rows)),
            "withIcon": sum(bool(r["iconId"]) for r in review_rows),
            "coordinateRegionDiffersFromAncestor": sum(
                r["coordinateRegionId"] != r["geographicRegionId"] for r in review_rows
            ),
        },
        "nativeNameRule": "Existing catalogue names and confirmation statuses are retained. Native evidence and unambiguous wiki matches confirm new names. Ambiguous wiki, geographic and nearest-landmark captions remain unconfirmed.",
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
    if redbook_source:
        redbook_report = {
            "schemaVersion": 1,
            "source": redbook_source,
            "matching": "Object-template DID, regionNo when supplied and coordinates within 0.001 per axis. Area resolves remaining ties. A complete one-to-one association is required.",
            "counts": {
                "matched": len(redbook_records),
                "indoor": sum(row["indoors"] for row in redbook_rows),
                "conditionalLayer": sum(row["layer"] != 0 for row in redbook_rows),
                "confidence": dict(Counter(row["placeConf"] for row in redbook_rows)),
                "layers": dict(
                    sorted(Counter(row["layer"] for row in redbook_rows).items())
                ),
            },
            "records": redbook_audit,
        }
        (CATALOGUE / "redbook-audit.json").write_text(
            json.dumps(redbook_report, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
    print(
        f"Generated {len(records)} records: {confirmed} confirmed, {len(records) - confirmed} unconfirmed"
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "labels", type=Path, help="Companion lore/labels directory or flat XML cache"
    )
    parser.add_argument(
        "--redbook",
        type=Path,
        help="Optional local English Red Book milestone export for enrichment and audit",
    )
    parser.add_argument(
        "--captions",
        type=Path,
        help="Path to a local CSV of reviewed supplemental translations",
    )
    args = parser.parse_args()
    missing = [
        path
        for path in (INVENTORY, GEOGRAPHY, LEDGER, OUTPUT, args.redbook, args.captions)
        if path is not None and not path.is_file()
    ]
    if missing:
        paths = "\n".join(f"  {path}" for path in missing)
        parser.error(
            f"Missing local catalogue inputs:\n{paths}\nSee tools/milestones/README.md."
        )
    main(args.labels, args.redbook, args.captions)
