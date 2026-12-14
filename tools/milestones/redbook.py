"""Read a Red Book milestone export as data and associate existing markers."""

import hashlib
import json
import math
import re
from pathlib import Path

# The export rounds some coordinates to three decimal places. This bound
# accommodates that precision and the small difference between source floats.
# It is independent of the runtime location-identification radius.
MAX_COORDINATE_DIFFERENCE = 0.001
TOKEN = re.compile(
    r'\s*(\w+)\s*=\s*("(?:\\.|[^"\\])*"|-?\d+(?:\.\d+)?|true|false)\s*(?:,|$)'
)


def read_export(path):
    raw = Path(path).read_bytes()
    text = raw.decode("utf-8-sig").replace("\r\n", "\n")
    header, separator, body = text.partition("Milestones = {")
    if not separator or not body.rstrip().endswith("}"):
        raise ValueError("Expected a Red Book Milestones table")
    metadata = dict(re.findall(r"^-- (\w+): (.+)$", header, re.MULTILINE))
    if metadata.get("language") != "en" or metadata.get("table") != "milestones":
        raise ValueError("Expected an English milestone export")
    if not metadata.get("exportedAt"):
        raise ValueError("Expected a Red Book export timestamp")
    rows = []
    for line in body.rstrip()[:-1].splitlines():
        line = line.strip()
        if not line:
            continue
        if not line.startswith("{ ") or not line.endswith(" },"):
            raise ValueError("Unsupported Red Book row format")
        content = line[2:-3]
        row, offset = {}, 0
        for token in TOKEN.finditer(content):
            if content[offset : token.start()].strip() or token[1] in row:
                raise ValueError("Invalid or repeated Red Book field")
            row[token[1]] = json.loads(token[2])
            offset = token.end()
        if content[offset:].strip():
            raise ValueError("Unsupported Red Book field value")
        for key in ("area", "territory", "region", "gameId"):
            if not isinstance(row.get(key), str) or not row[key]:
                raise ValueError(f"Missing Red Book {key}")
        if not re.fullmatch(r"[0-9A-Fa-f]{8}", row["gameId"]):
            raise ValueError("Invalid Red Book game object template")
        for key in ("latitude", "longitude"):
            if type(row.get(key)) not in (int, float) or not math.isfinite(row[key]):
                raise ValueError(f"Invalid Red Book {key}")
        if (
            type(row.get("indoors")) is not bool
            or type(row.get("layer")) is not int
            or row["layer"] < 0
        ):
            raise ValueError("Invalid Red Book indoor or layer metadata")
        if row.get("language") != "en" or row.get("placeConf") not in (
            "high",
            "medium",
            "low",
            "none",
        ):
            raise ValueError("Invalid Red Book language or confidence")
        if "placeName" in row:
            if not isinstance(row["placeName"], str) or not row["placeName"].strip():
                raise ValueError("Invalid Red Book place name")
            if (
                type(row.get("placeDist")) not in (int, float)
                or not math.isfinite(row["placeDist"])
                or row["placeDist"] < 0
            ):
                raise ValueError("Invalid Red Book landmark distance")
        row.pop("rbId", None)
        rows.append(row)
    if len(rows) != int(metadata.get("records", "-1")) or not rows:
        raise ValueError("Red Book row count differs from its export header")
    return rows, {
        "file": Path(path).name,
        "sha256": hashlib.sha256(raw).hexdigest(),
        "exportedAt": metadata.get("exportedAt"),
        "language": "EN",
        "records": len(rows),
    }


def associate(rows, inventory):
    """Require a complete, one-to-one association before producing output."""
    associated = {}
    for row in rows:
        candidates = [
            record
            for record in inventory
            if int(record["marker"]["templateDid"]) == int(row["gameId"], 16)
            and abs(record["position"]["latitude"] - row["latitude"])
            <= MAX_COORDINATE_DIFFERENCE
            and abs(record["position"]["longitude"] - row["longitude"])
            <= MAX_COORDINATE_DIFFERENCE
        ]
        if len(candidates) > 1:
            candidates = [
                record for record in candidates if record["zone"]["name"] == row["area"]
            ]
        if len(candidates) != 1:
            raise ValueError(
                f"Expected one existing marker for {row['area']} at "
                f"{row['latitude']}, {row['longitude']}. Found {len(candidates)}"
            )
        identity = candidates[0]["id"]
        if identity in associated:
            raise ValueError(
                f"Competing Red Book rows for research identity {identity}"
            )
        associated[identity] = row
    missing = {record["id"] for record in inventory} - associated.keys()
    if missing:
        raise ValueError(
            f"Red Book export leaves {len(missing)} existing markers unmatched"
        )
    return associated


def use_candidate(name_status, row):
    return (
        not row["indoors"]
        and bool(row.get("placeName"))
        and row["placeConf"] in ("high", "medium")
        and name_status
        in (
            "geoAreaFallback",
            "geoDungeonFallback",
            "geoTerritoryFallback",
            "ambiguousWikiCandidate",
            "wikiLabelCollision",
        )
    )
