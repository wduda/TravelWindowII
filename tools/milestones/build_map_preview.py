"""Build the standalone Map View review from the current Lua catalogue and layout."""

import argparse
import base64
import json
from pathlib import Path
import struct

from map_test_environment import ROOT, map_environment


PREVIEW = ROOT / "data/milestone-research/map-preview"
TEMPLATE = Path(__file__).with_name("map_preview.html")


def artwork_url(path):
    if not path.is_file():
        raise ValueError(f"Missing overview artwork: {path}")
    image = path.read_bytes()
    if not image.startswith(b"\x89PNG\r\n\x1a\n") or image[16:24] != struct.pack(">II", 1024, 768):
        raise ValueError(f"Expected a 1024 x 768 PNG: {path}")
    return "data:image/png;base64," + base64.b64encode(image).decode("ascii")


def collect_maps(areas):
    lua = map_environment()
    g = lua.globals()
    g.openMap(True)
    names = {value: key.title() for key, value in g.MapType.items()}
    maps = {}
    for region in g.map.regions.values():
        g.map.SwitchRegion(g.map, region)
        maps[names[region]] = {
            "points": [],
            "reg": {},
            "hot": [
                [hotspot.left, hotspot.top, hotspot.width, hotspot.height]
                for hotspot in g.map.regionHotspots.values()
            ],
        }

    # Show the union across classes and races, even when skills share a frame.
    for group in ("hunter", "warden", "mariner", "rep", "racials"):
        dictionary = g.TravelInfo[group]
        for skill in dictionary.skills.values():
            if not skill.map:
                continue
            source = group.title()
            if group in ("rep", "racials"):
                source = skill.tag or dictionary.tag
            for location in skill.map.values():
                name = names.get(location[1])
                if name in maps:
                    position = (location[2], location[3])
                    maps[name]["reg"].setdefault(position, []).append({
                        "destination": skill.listLabel,
                        "name": skill.name,
                        "source": source,
                    })

    for record in g.MilestoneData.records.values():
        if not record.map:
            continue
        copies = [names[location[1]] for location in record.map.values()]
        for location in record.map.values():
            maps[names[location[1]]]["points"].append({
                "id": record.id,
                "label": record.names.EN,
                "x": location[2],
                "y": location[3],
                "world": record.worldRegion,
                "area": areas.get(str(record.id)) or g.MilestoneData.territories[record.territoryId].EN,
                "maps": copies,
            })

    for overview in maps.values():
        overview["reg"] = [
            {"x": x, "y": y, "skills": skills}
            for (x, y), skills in sorted(overview["reg"].items())
        ]
        overview["points"].sort(key=lambda point: point["label"].casefold())
    return maps


def build_preview(artwork, output):
    # Optional local labels give finer detail than the catalogue's territories.
    labels = artwork / "areas.json"
    areas = json.loads(labels.read_text(encoding="utf-8")) if labels.exists() else {}
    maps = collect_maps(areas)
    for name, overview in maps.items():
        overview["img"] = artwork_url(artwork / f"{name}.png")

    template = TEMPLATE.read_text(encoding="utf-8")
    payload = json.dumps(maps).replace("<", r"\u003c")
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(template.replace("/* MAP_DATA */", payload), encoding="utf-8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--artwork", type=Path, default=PREVIEW / "artwork")
    args = parser.parse_args()
    output = PREVIEW / "Milestone-maps.html"
    try:
        build_preview(args.artwork, output)
    except ValueError as error:
        parser.error(str(error))
    print(output)
