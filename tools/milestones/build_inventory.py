#!/usr/bin/env python3
"""Offline catalogue research. Reads supplied HTML as data; never executes it.
PowerShell: & '<python-path>' <this-file> --wiki '<snapshot-path>'
"""

import argparse
import csv
import hashlib
import html.parser
import json
import math
import re
import uuid
from pathlib import Path

RESEARCH = Path(__file__).resolve().parents[2] / "data/milestone-research"
CATALOGUE = RESEARCH / "catalogue-proposal"
REV = "2e707ebf14162607f586ecf2948f97fc212090d0"
URL = "https://lotro-wiki.com/wiki/Milestone?oldid=2078902"
MARKER_ALIASES = Path(__file__).with_name("marker-id-aliases.json")


def clean(s):
    return re.sub(r"\s+", " ", s).strip()


class Tables(html.parser.HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.stack, self.tables = [], []

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "table":
            obj = {
                "id": attrs.get("id"),
                "class": attrs.get("class", ""),
                "parent": self.stack[-1] if self.stack else None,
                "rows": [],
                "row": None,
                "cell": None,
            }
            self.stack.append(obj)
            self.tables.append(obj)
        elif self.stack:
            obj = self.stack[-1]
            if tag == "tr":
                obj["row"] = []
            elif tag in ("td", "th"):
                obj["cell"] = {"tag": tag, "text": "", "links": []}
            elif tag == "a" and obj["cell"] is not None:
                link = attrs.get("href", "")
                if link.startswith("/wiki/") and not link.startswith("/wiki/File:"):
                    obj["cell"]["links"].append(link)
            elif tag == "br" and obj["cell"] is not None:
                obj["cell"]["text"] += " "

    def handle_endtag(self, tag):
        if not self.stack:
            return
        obj = self.stack[-1]
        if tag in ("td", "th") and obj["cell"] is not None:
            if obj["row"] is not None:
                obj["row"].append(obj["cell"])
            obj["cell"] = None
        elif tag == "tr":
            if obj["row"]:
                obj["rows"].append(obj["row"])
            obj["row"] = None
        elif tag == "table":
            self.stack.pop()

    def handle_data(self, data):
        if self.stack and self.stack[-1]["cell"] is not None:
            self.stack[-1]["cell"]["text"] += data


def title(table):
    for row in table["rows"]:
        if row and row[0]["tag"] == "th":
            return clean(re.sub(r"\[(?:hide|show)\]", "", row[0]["text"]))
    return ""


def resolve_marker_ids(markers, ledger, aliases, numeric_ids, additions):
    research_ids = {
        destination: research for research, destination in numeric_ids.items()
    }
    if len(research_ids) != len(numeric_ids):
        raise ValueError("Expected unique TWII destination IDs")
    marker_ids = [marker["markerId"] for marker in markers]
    if not marker_ids or len(set(marker_ids)) != len(marker_ids):
        raise ValueError("Expected a nonempty inventory with unique marker IDs")
    resolved = dict(ledger)
    for marker_id, destination in aliases.items():
        research_id = research_ids.get(destination)
        if not research_id:
            raise ValueError(
                f"Unknown TWII destination {destination} for marker {marker_id}"
            )
        if resolved.setdefault(marker_id, research_id) != research_id:
            raise ValueError(
                f"Reviewed alias conflicts with the identity ledger for marker {marker_id}"
            )
    unknown = set(marker_ids) - resolved.keys()
    if unknown - additions:
        raise ValueError(
            "Review unfamiliar marker IDs before allocating destinations: "
            + ", ".join(sorted(unknown - additions))
        )
    if additions - set(marker_ids):
        raise ValueError("Every --new-marker ID must appear in the supplied inventory")
    active = [resolved[marker_id] for marker_id in marker_ids if marker_id in resolved]
    if len(set(active)) != len(active):
        raise ValueError("Two active markers resolve to the same TWII destination")
    for marker_id in sorted(unknown):
        ledger[marker_id] = resolved[marker_id] = "milestone-" + str(uuid.uuid4())
    return resolved


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--wiki", required=True)
    ap.add_argument(
        "--markers",
        type=Path,
        help="Refreshed marker CSV with the pinned export's columns",
    )
    ap.add_argument(
        "--marker-revision", help="Source revision for a refreshed marker CSV"
    )
    ap.add_argument(
        "--new-marker",
        action="append",
        default=[],
        help="Reviewed new stone's source marker ID",
    )
    ap.add_argument(
        "--maximum-distance",
        type=float,
        default=0.15,
        help="Research screening only; coordinate units, not metres",
    )
    args = ap.parse_args()
    if bool(args.markers) != bool(args.marker_revision):
        ap.error("Pass --markers and --marker-revision together")
    wiki_path = Path(args.wiki)
    raw = wiki_path.read_bytes()
    if (
        hashlib.sha256(raw).hexdigest()
        != "86f46eafc365a03b8a7060638e23f32b662a6acf88af82d2cbb13b0d1a736a6c"
    ):
        raise ValueError("Expected the pinned wiki snapshot for revision 2078902")
    parser = Tables()
    parser.feed(raw.decode("utf-8-sig"))
    marker_path = (
        args.markers or RESEARCH / "evidence/2026-11-08-milestone-catalogue.csv"
    )
    revision = args.marker_revision or REV
    with marker_path.open(encoding="utf-8-sig", newline="") as f:
        markers = list(csv.DictReader(f))
    named = json.loads(
        (RESEARCH / "named-catalogue/named-milestones.json").read_text(
            encoding="utf-8-sig"
        )
    )
    names_by_id = {r["id"]: r for r in named["records"]}
    author = json.loads(
        (CATALOGUE / "author-example-input.json").read_text(encoding="utf-8-sig")
    )
    author_marker_id = author["candidateMarkerId"]
    ledger_path = CATALOGUE / "identity-ledger.json"
    ledger = json.loads(ledger_path.read_text(encoding="utf-8-sig"))
    if not ledger or len(set(ledger.values())) != len(ledger):
        raise ValueError("Expected a populated marker ledger with unique research IDs")
    numeric_ids = json.loads(
        (CATALOGUE / "numeric-id-ledger.json").read_text(encoding="utf-8")
    )["idsByResearchId"]
    aliases = json.loads(MARKER_ALIASES.read_text(encoding="utf-8"))
    resolved = resolve_marker_ids(
        markers, ledger, aliases, numeric_ids, set(args.new_marker)
    )
    for named_record in named["records"]:
        key = named_record["marker"]["sourceId"]
        if key in resolved and resolved[key] != named_record["id"]:
            raise ValueError(f"Conflicting research identity for marker {key}")

    def write(name, data):
        (CATALOGUE / name).write_text(
            json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
        )

    author_id = resolved[author_marker_id]
    author_marker = next(
        (m for m in markers if resolved[m["markerId"]] == author_id), None
    )
    author_association = None
    if author_marker:
        author_distance = math.hypot(
            float(author_marker["latitude"]) - author["position"]["latitude"],
            float(author_marker["longitude"]) - author["position"]["longitude"],
        )
        assert author_marker["worldRegion"] == str(author["position"]["worldRegion"])
        assert (
            author_marker["zoneId"] == author["position"]["zoneId"]
            and author_distance < 0.1
        )
        names_by_id[author_id] = {
            "name": author["name"],
            "nameStatus": author["nameStatus"],
        }
        author_association = {
            "markerId": author_marker["markerId"],
            "sameWorldAndZone": True,
            "distanceCoordinateUnits": author_distance,
            "status": "spatialCandidateNotExplicitUpstreamLink",
        }
    rows, incomplete, recovered = [], [], []
    for table in parser.tables:
        if "locationList" not in table["class"].split():
            continue
        heading = title(table)
        parent_heading = title(table["parent"]) if table["parent"] else ""
        headers = [
            clean(c["text"])
            for r in table["rows"]
            for c in r
            if c["tag"] == "th" and len(r) > 1
        ]
        for ordinal, row in enumerate(table["rows"]):
            if not row or row[0]["tag"] != "td":
                continue
            cells = [clean(c["text"]) for c in row]
            observation_id = str(table["id"]) + "-row-" + str(ordinal)
            if len(cells) > 4 and not any(cells[4:]):
                recovered.append(
                    {
                        "id": observation_id,
                        "originalCellCount": len(cells),
                        "action": "ignored trailing empty cells only",
                    }
                )
                cells = cells[:4]
            coord = re.search(
                r"\[\s*([0-9]+(?:\.[0-9]+)?)\s*([NS])\s*,\s*([0-9]+(?:\.[0-9]+)?)\s*([EW])\s*\]",
                " ".join(cells),
            )
            if len(cells) != 4 or not coord:
                incomplete.append(
                    {"id": observation_id, "heading": heading, "cells": cells}
                )
                continue
            lat_text, ns, lon_text, ew = coord.groups()
            lat, lon = (
                float(lat_text) * (1 if ns == "N" else -1),
                float(lon_text) * (1 if ew == "E" else -1),
            )
            lat_quantum = 10 ** -len(lat_text.split(".")[1]) if "." in lat_text else 1
            lon_quantum = 10 ** -len(lon_text.split(".")[1]) if "." in lon_text else 1
            candidates = []
            for marker in markers:
                distance = math.hypot(
                    float(marker["latitude"]) - lat, float(marker["longitude"]) - lon
                )
                if distance <= args.maximum_distance:
                    candidates.append(
                        {
                            "markerId": marker["markerId"],
                            "catalogueId": ledger[marker["markerId"]],
                            "worldRegion": int(marker["worldRegion"]),
                            "zoneId": marker["zoneId"],
                            "zoneName": marker["zoneName"],
                            "geography": marker["geography"],
                            "distanceCoordinateUnits": distance,
                        }
                    )
            candidates.sort(key=lambda c: (c["distanceCoordinateUnits"], c["markerId"]))
            status = (
                "noNearbyMarker"
                if not candidates
                else "oneSpatialCandidate"
                if len(candidates) == 1
                else "ambiguousSpatialCandidates"
            )
            row_obj = {
                "id": observation_id,
                "sourceUrl": URL,
                "tableId": table["id"],
                "heading": heading,
                "outerHeading": parent_heading,
                "columnHeaders": headers,
                "rawCells": cells,
                "displayLabel": cells[0],
                "displayLabelStatus": "wikiSettlementOrAreaLabelNotVerifiedNativeDestination",
                "displayLabelLanguage": "en",
                "sourceTextHasReplacementCharacter": "\ufffd" in " ".join(cells),
                "pagePath": row[0]["links"][0] if row[0]["links"] else None,
                "secondColumn": cells[1],
                "notes": cells[3],
                "position": {
                    "kind": "wikiListedLocation",
                    "worldRegion": None,
                    "latitude": lat,
                    "longitude": lon,
                    "rawText": coord.group(0),
                    "latitudeQuantum": lat_quantum,
                    "longitudeQuantum": lon_quantum,
                    "roundingAssumption": "unknown; half-quantum error applies only if rounded, not truncated",
                },
                "screeningStatus": status,
                "candidates": candidates,
            }
            rows.append(row_obj)
    wiki_for_marker = {}
    for row in rows:
        for candidate in row["candidates"]:
            wiki_for_marker.setdefault(candidate["markerId"], []).append(
                {
                    "observationId": row["id"],
                    "label": row["displayLabel"],
                    "screeningStatus": row["screeningStatus"],
                }
            )
    geo = json.loads(
        (CATALOGUE / "geography-input.json").read_text(encoding="utf-8-sig")
    )
    geo_by_id = {g["id"]: g for g in geo["entities"]}
    geo_by_world = {g["worldCode"]: g for g in geo["entities"] if g["kind"] == "region"}
    missing_zones = {m["zoneId"] for m in markers} - geo_by_id.keys()
    missing_worlds = {int(m["worldRegion"]) for m in markers} - geo_by_world.keys()
    if missing_zones or missing_worlds:
        raise ValueError(
            f"Geography input is missing zones {sorted(missing_zones)} or worlds {sorted(missing_worlds)}"
        )
    inventory = []
    for marker in markers:
        research_id = resolved[marker["markerId"]]
        named_record = names_by_id.get(research_id)
        zone = geo_by_id[marker["zoneId"]]
        hierarchy, node, seen = [], zone, set()
        while node and node["id"] not in seen:
            hierarchy.append(node)
            seen.add(node["id"])
            node = geo_by_id.get(node.get("parentId"))
        assert hierarchy[-1]["kind"] == "region"
        assert sum(node["kind"] == "territory" for node in hierarchy) == 1
        inventory.append(
            {
                "id": research_id,
                "identityStatus": "newAuthorExampleDestinationId"
                if research_id == author_id
                else "existingObservedDestinationId"
                if named_record
                else "provisionalResearchMarkerId",
                "names": {"en": named_record["name"]} if named_record else {},
                "nameStatus": named_record["nameStatus"] if named_record else "unknown",
                "nameEvidence": "author-example-input.json"
                if research_id == author_id
                else "../named-catalogue/named-milestones.json"
                if named_record
                else None,
                "marker": {
                    "sourceId": marker["markerId"],
                    "templateDid": marker["objectDid"],
                    "sourceFile": marker["sourceFile"],
                    "sourceRevision": revision,
                },
                "position": {
                    "kind": "milestoneObject",
                    "worldRegion": int(marker["worldRegion"]),
                    "latitude": float(marker["latitude"]),
                    "longitude": float(marker["longitude"]),
                    "sourceLatitude": marker["latitude"],
                    "sourceLongitude": marker["longitude"],
                },
                "coordinateWorld": geo_by_world[int(marker["worldRegion"])],
                "zone": zone,
                "hierarchy": hierarchy,
                "wikiCandidateReferences": wiki_for_marker.get(marker["markerId"], []),
            }
        )
    named_count = sum(bool(record["names"]) for record in inventory)
    author_count = int(author_association is not None)
    counts = {
        s: sum(r["screeningStatus"] == s for r in rows)
        for s in ("oneSpatialCandidate", "ambiguousSpatialCandidates", "noNearbyMarker")
    }
    worlds = {
        str(world): sum(int(m["worldRegion"]) == world for m in markers)
        for world in sorted({int(m["worldRegion"]) for m in markers})
    }
    single_candidate_labels = {}
    for row in rows:
        if row["screeningStatus"] == "oneSpatialCandidate":
            key = row["candidates"][0]["markerId"]
            single_candidate_labels.setdefault(key, set()).add(row["displayLabel"])
    audit = {
        "schemaVersion": 1,
        "researchDate": "2026-11-14",
        "purpose": "Offline screening demonstration only; no wiki names promoted to canonical native names",
        "wiki": {
            "url": URL,
            "revision": 2078902,
            "snapshotSha256": hashlib.sha256(raw).hexdigest(),
            "locationTables": sum(
                "locationList" in t["class"].split() for t in parser.tables
            ),
            "rowsWithCoordinates": len(rows),
            "incompleteRows": incomplete,
            "recoveredRowShapes": recovered,
            "rowsWithReplacementCharacter": [
                r["id"] for r in rows if r["sourceTextHasReplacementCharacter"]
            ],
        },
        "markers": {
            "count": len(markers),
            "worldCounts": worlds,
            "templateDidCount": len({m["objectDid"] for m in markers}),
            "withPreviouslyObservedName": named_count - author_count,
            "withoutPreviouslyObservedName": len(markers) - named_count + author_count,
            "withoutObservedOrReportedName": len(markers) - named_count,
            "additionalAuthorExampleNames": author_count,
            "withObservedOrReportedName": named_count,
        },
        "screening": {
            "allWorldsCompared": True,
            "maximumDistanceCoordinateUnits": args.maximum_distance,
            "approvedRuntimeTolerance": False,
            "counts": counts,
            "distinctMarkersReferenced": len(wiki_for_marker),
            "distinctMarkersWithOneCandidateWikiRow": len(single_candidate_labels),
            "multipleWikiLabelsForSameSingleCandidate": {
                key: sorted(values)
                for key, values in single_candidate_labels.items()
                if len(values) > 1
            },
        },
        "authorExampleAssociation": author_association,
    }
    write("identity-ledger.json", dict(sorted(ledger.items())))
    write(
        "wiki-observations.json",
        {"schemaVersion": 1, "source": audit["wiki"], "rows": rows},
    )
    write(
        "marker-inventory.json",
        {
            "schemaVersion": 1,
            "purpose": audit["purpose"],
            "sourceRevisions": {**named["sourceRevisions"], "lotroMapsDb": revision},
            "geographySource": {
                key: geo[key]
                for key in ("sourceRevision", "sourceFiles", "sourceSha256")
            },
            "records": inventory,
        },
    )
    with (CATALOGUE / "wiki-screening.csv").open(
        "w", encoding="utf-8", newline=""
    ) as f:
        writer = csv.writer(f)
        writer.writerow(
            [
                "observationId",
                "label",
                "outerHeading",
                "heading",
                "secondColumn",
                "coordinate",
                "status",
                "candidateMarkerIds",
                "candidateWorldCodes",
            ]
        )
        for row in rows:
            writer.writerow(
                [
                    row["id"],
                    row["displayLabel"],
                    row["outerHeading"],
                    row["heading"],
                    row["secondColumn"],
                    row["position"]["rawText"],
                    row["screeningStatus"],
                    "|".join(c["markerId"] for c in row["candidates"]),
                    "|".join(str(c["worldRegion"]) for c in row["candidates"]),
                ]
            )
    write("audit.json", audit)
    print(
        f"Screened {len(rows)} wiki observations against {len(inventory)} milestone markers"
    )


if __name__ == "__main__":
    main()
