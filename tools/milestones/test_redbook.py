"""Regression checks for source parsing, identity association and name evidence."""

import tempfile
import unittest
from pathlib import Path

from redbook import associate, read_export, use_candidate

EXPORT = """\
-- table: milestones
-- language: en
-- records: 2
-- exportedAt: 2026-01-01T00:00:00Z
Milestones = {
  { rbId = "RB1", gameId = "70000001", placeName = "A landmark", placeDist = 0.26, placeConf = "medium", language = "en", area = "First area", territory = "Test territory", region = "Test region", latitude = 1.234, longitude = -2.345, indoors = false, layer = 1 },
  { rbId = "RB2", gameId = "70000001", placeConf = "none", language = "en", area = "Second area", territory = "Test territory", region = "Test region", latitude = 3.456, longitude = -4.567, indoors = true, layer = 0 },
}
"""

INVENTORY = [
    {
        "id": "outdoor",
        "marker": {"templateDid": str(0x70000001)},
        "position": {"latitude": 1.2345, "longitude": -2.3454},
        "zone": {"name": "First area"},
    },
    {
        "id": "indoor",
        "marker": {"templateDid": str(0x70000001)},
        "position": {"latitude": 3.456, "longitude": -4.567},
        "zone": {"name": "Second area"},
    },
]


def parse_export(text, language="en"):
    with tempfile.TemporaryDirectory() as folder:
        path = Path(folder) / "export.lua"
        path.write_bytes(text.encode("utf-8"))
        return read_export(path, language=language)


class RedBookTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rows, _ = parse_export(EXPORT)

    def test_complete_existing_identity_association(self):
        matched = associate(self.rows, INVENTORY)
        self.assertEqual(set(matched), {"outdoor", "indoor"})
        with self.assertRaises(ValueError):
            associate(self.rows[:1], INVENTORY)

    def test_full_export_counts_camp_sites_but_only_matches_milestones(self):
        mixed = EXPORT.replace("-- records: 2", "-- records: 3")
        mixed = mixed.replace("rbId =", 'kind = "milestone", rbId =')
        mixed = mixed.replace("layer = 1 },", "layer = 1, comments = {  } },")
        mixed = mixed.replace(
            "Milestones = {",
            'Milestones = {\n  { kind = "camp site", language = "en", comments = {  } },',
        )
        rows, source = parse_export(mixed)
        self.assertEqual(source["records"], 3)
        self.assertEqual(source["campSitesExcluded"], 1)
        self.assertEqual(set(associate(rows, INVENTORY)), {"outdoor", "indoor"})
        with self.assertRaises(ValueError):
            parse_export(mixed.replace("-- records: 3", "-- records: 2"))
        with self.assertRaises(ValueError):
            parse_export(mixed.replace("camp site", "unknown"))
        with self.assertRaises(ValueError):
            parse_export(mixed.replace("comments = {  }", "comments = { f() }"))

    def test_world_resolves_coincident_phases_across_languages(self):
        inventory = [
            dict(
                INVENTORY[0],
                id=str(world),
                position=dict(INVENTORY[0]["position"], worldRegion=world),
            )
            for world in (3, 4)
        ]
        export = EXPORT.replace(
            "latitude = 3.456, longitude = -4.567",
            "latitude = 1.234, longitude = -2.345",
        )
        export = export.replace('area = "First area"', 'regionNo = 4, area = "Stadt"')
        export = export.replace('area = "Second area"', 'regionNo = 3, area = "Stadt"')
        export = export.replace("language: en", "language: de").replace(
            'language = "en"', 'language = "de"'
        )
        with self.assertRaises(ValueError):
            parse_export(export)
        rows, _ = parse_export(export, "de")
        matched = associate(rows, inventory)
        self.assertIs(matched["4"], rows[0])
        self.assertIs(matched["3"], rows[1])
        with self.assertRaises(ValueError):
            associate([dict(rows[0], regionNo=1), rows[1]], inventory)
        with self.assertRaises(ValueError):
            parse_export(export.replace("regionNo = 4", "regionNo = true"), "de")

    def test_coincident_phases_require_area_context(self):
        row = dict(self.rows[0], latitude=1.0, longitude=2.0)
        inventory = [
            {
                "id": area,
                "marker": {"templateDid": str(int(row["gameId"], 16))},
                "position": {"latitude": 1.0, "longitude": 2.0},
                "zone": {"name": area},
            }
            for area in ("Original area", "Later phase")
        ]
        rows = [dict(row, area=record["id"]) for record in inventory]
        matched = associate(rows, inventory)
        self.assertEqual(matched["Original area"]["area"], "Original area")
        self.assertEqual(matched["Later phase"]["area"], "Later phase")
        with self.assertRaises(ValueError):
            associate([dict(rows[0], area="Unresolved area"), rows[1]], inventory)
        with self.assertRaises(ValueError):
            associate([rows[0], rows[0]], inventory)

    def test_template_and_position_are_both_required(self):
        misplaced = dict(self.rows[0], gameId="00000001")
        with self.assertRaises(ValueError):
            associate([misplaced, self.rows[1]], INVENTORY)
        misplaced = dict(self.rows[0], latitude=self.rows[0]["latitude"] + 1)
        with self.assertRaises(ValueError):
            associate([misplaced, self.rows[1]], INVENTORY)

    def test_nearest_landmarks_preserve_stronger_name_evidence(self):
        row = self.rows[0]
        self.assertTrue(use_candidate("geoAreaFallback", row))
        self.assertTrue(use_candidate("wikiLabelCollision", row))
        self.assertFalse(use_candidate("reportedSuccessfulUse", row))
        self.assertFalse(use_candidate("wikiCandidate", row))
        self.assertFalse(use_candidate("geoAreaFallback", dict(row, placeConf="low")))
        self.assertFalse(use_candidate("geoAreaFallback", dict(row, indoors=True)))

    def test_export_is_read_as_data_and_count_is_checked(self):
        windows_rows, _ = parse_export(EXPORT.replace("\n", "\r\n"))
        self.assertEqual(windows_rows, self.rows)
        self.assertTrue(all("rbId" not in row for row in windows_rows))
        with self.assertRaises(ValueError):
            parse_export(EXPORT.replace("-- records: 2", "-- records: 1"))
        with self.assertRaises(ValueError):
            parse_export(
                EXPORT.replace(
                    'placeName = "A landmark"', "placeName = os.execute('invalid')"
                )
            )


if __name__ == "__main__":
    unittest.main(verbosity=2)
