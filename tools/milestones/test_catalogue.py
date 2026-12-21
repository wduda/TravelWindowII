"""Regression checks for saved milestone IDs and catalogue regeneration."""

import tempfile
import unittest
from pathlib import Path

from build_catalogue import (
    LANGUAGES,
    confirmation_status,
    localized,
    read_existing_catalogue,
    validate_map,
)
from build_inventory import resolve_marker_ids


class CatalogueTest(unittest.TestCase):
    def test_map_requires_distinct_overviews_and_literal_grid_positions(self):
        for invalid in (
            "{{MapType.NONE, 40, 50}}",
            "{{MapType.ROHAN, 41, 50}}",
            "{{MapType.ROHAN, 40, 750}}",
            "{{MapType.ROHAN, 40, 50}, {MapType.ROHAN, 90, 100}}",
            "{{MapType.ROHAN, x(), 50}}",
        ):
            with self.subTest(value=invalid), self.assertRaises(ValueError):
                validate_map(invalid, 17)

    def test_reviewed_marker_alias_keeps_the_existing_destination(self):
        ledger = {"101": "old-stone", "201": "other-stone"}
        numeric_ids = {"old-stone": 17, "other-stone": 18}
        markers = [{"markerId": "102"}, {"markerId": "201"}]
        with self.assertRaisesRegex(ValueError, "Review unfamiliar marker IDs"):
            resolve_marker_ids(markers, ledger, {}, numeric_ids, set())
        aliases = {"102": 17}
        resolved = resolve_marker_ids(markers, ledger, aliases, numeric_ids, set())
        self.assertEqual(numeric_ids[resolved["102"]], 17)
        self.assertNotIn("102", ledger)
        with self.assertRaisesRegex(ValueError, "Two active markers"):
            resolve_marker_ids(
                markers + [{"markerId": "101"}], ledger, aliases, numeric_ids, set()
            )
        with self.assertRaisesRegex(ValueError, "conflicts with the identity ledger"):
            resolve_marker_ids(markers, ledger, {"201": 17}, numeric_ids, set())
        new = markers + [{"markerId": "301"}]
        resolved = resolve_marker_ids(new, ledger, aliases, numeric_ids, {"301"})
        self.assertEqual(numeric_ids[resolved["102"]], 17)
        self.assertNotIn(resolved["301"], numeric_ids)
        self.assertEqual(
            resolve_marker_ids(new, ledger, aliases, numeric_ids, set()), resolved
        )

    def test_catalogue_reads_reviewed_names_as_data(self):
        self.assertEqual(confirmation_status("wikiCandidate"), "confirmed")
        self.assertEqual(confirmation_status("ambiguousWikiCandidate"), "unconfirmed")
        names = {language: "Thorin's Hall" for language in LANGUAGES}
        names["FR"] = 'Palais de Thorïn "La Grande Salle"'
        positions = "{{MapType.RHOVANION, 240, 710}, {MapType.ROHAN, 525, 130}}"
        text = f"""\
MilestoneData = {{
    records = {{
        {{
            id = 17,
            nameStatus = "observedInNativeTooltip",
            indoors = true,
            names = {localized(names)},
        }},
        {{
            id = 18,
            nameStatus = "geoAreaFallback",
            map = {positions},
            names = {localized(names)},
        }},
    }}
}}
"""
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "MilestoneData.lua"
            path.write_text(text, encoding="utf-8")
            self.assertEqual(
                read_existing_catalogue(path),
                {
                    17: {
                        "names": names,
                        "nameStatus": "confirmed",
                        "displayOnly": False,
                        "indoors": True,
                    },
                    18: {
                        "names": names,
                        "nameStatus": "unconfirmed",
                        "displayOnly": True,
                        "indoors": False,
                        "map": positions,
                    },
                },
            )


if __name__ == "__main__":
    unittest.main()
