"""Extract relevant, typed geography from the pinned Companion XML snapshot.

Reads XML as data. No downloads, plugin state or character exports are needed.
"""

import argparse
import csv
import hashlib
import json
import xml.etree.ElementTree as ET
from pathlib import Path

RESEARCH = Path(__file__).resolve().parents[2] / "data/milestone-research"
REVISION = "7097ff870cdeace51b7b34debc38b6a9969ae0c4"
HASHES = {
    "lore/geoAreas.xml": "56016a45641aa65f5694e8fe4f48839bd16efbd3a4ab96913b91f338c86a9b2b",
    "lore/dungeons.xml": "2a8af3a4291905db8cf6d40d6354750f0253fddf3f003fa0fab3a10748aa93bf",
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--geo-areas", type=Path, required=True)
    parser.add_argument("--dungeons", type=Path, required=True)
    args = parser.parse_args()
    nodes = {}
    for source, path in [
        ("lore/geoAreas.xml", args.geo_areas),
        ("lore/dungeons.xml", args.dungeons),
    ]:
        raw = path.read_bytes()
        if hashlib.sha256(raw).hexdigest() != HASHES[source]:
            raise ValueError(
                f"Unexpected source snapshot: {source}; review a new revision explicitly"
            )
        for element in ET.fromstring(raw):
            if element.tag not in {"region", "territory", "area", "dungeon"}:
                raise ValueError(f"Unexpected geography element: {element.tag}")
            entity = {
                "id": element.attrib["id"],
                "kind": element.tag,
                "name": element.attrib["name"],
                "sourceFile": source,
            }
            for key in ("parentId", "iconId", "basemapId"):
                if key in element.attrib:
                    entity[key] = element.attrib[key]
            if element.tag == "region":
                entity["worldCode"] = int(element.attrib["code"])
            if element.tag == "dungeon":
                position = element.find("position")
                if position is not None and position.get("zoneID"):
                    entity["parentId"] = position.attrib["zoneID"]
                    entity["parentRelation"] = "dungeonPosition.zoneID"
            if entity["name"] == "Unexplored Territory" or entity["name"].startswith(
                "TBD - "
            ):
                entity["nameStatus"] = "sourcePlaceholder"
            if entity["id"] in nodes:
                raise ValueError(f"Duplicate geography ID: {entity['id']}")
            nodes[entity["id"]] = entity
    regions = {n["worldCode"]: n for n in nodes.values() if n["kind"] == "region"}
    with (RESEARCH / "evidence/2026-11-08-milestone-catalogue.csv").open(
        encoding="utf-8-sig", newline=""
    ) as handle:
        markers = list(csv.DictReader(handle))
    needed = set()
    for marker in markers:
        # Coordinate-world identity is independent of the zone's parent region.
        needed.add(regions[int(marker["worldRegion"])]["id"])
        entity = nodes[marker["zoneId"]]
        seen = set()
        while True:
            if entity["id"] in seen:
                raise ValueError(f"Cyclic geography at {entity['id']}")
            seen.add(entity["id"])
            needed.add(entity["id"])
            if "parentId" not in entity:
                if entity["kind"] != "region":
                    raise ValueError(f"Incomplete geography at {entity['id']}")
                break
            entity = nodes[entity["parentId"]]
    result = {
        "schemaVersion": 1,
        "sourceRevision": REVISION,
        "sourceFiles": list(HASHES),
        "sourceSha256": HASHES,
        "note": "Relevant parent chains and all used coordinate regions. XML element tags supply kind. "
        "Dungeon parent is position.zoneID. Coordinate worlds must not be inferred from ancestry. "
        "Geographic names are not native milestone destination names.",
        "entities": [nodes[key] for key in sorted(needed, key=int)],
    }
    target = RESEARCH / "catalogue-proposal/geography-input.json"
    target.write_text(
        json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(f"Extracted {len(needed)} typed geography nodes for {len(markers)} markers")


if __name__ == "__main__":
    main()
