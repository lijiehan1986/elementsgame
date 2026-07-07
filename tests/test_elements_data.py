import json
from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[1]


class ElementDataTests(unittest.TestCase):
    def setUp(self):
        self.data_path = ROOT / "data" / "elements.json"
        with self.data_path.open("r", encoding="utf-8") as handle:
            self.elements = json.load(handle)

    def test_contains_all_118_elements(self):
        self.assertEqual(len(self.elements), 118)

    def test_atomic_numbers_are_complete_and_unique(self):
        atomic_numbers = [element["atomic_number"] for element in self.elements]
        self.assertEqual(sorted(atomic_numbers), list(range(1, 119)))

    def test_symbols_are_unique(self):
        symbols = [element["symbol"] for element in self.elements]
        self.assertEqual(len(symbols), len(set(symbols)))

    def test_starter_elements_exist_for_first_scene(self):
        symbols = {element["symbol"] for element in self.elements}
        for symbol in ["H", "O", "C", "Fe", "Cu", "Na", "Cl"]:
            self.assertIn(symbol, symbols)

    def test_each_element_has_gameplay_fields(self):
        required = {
            "atomic_number",
            "symbol",
            "name_zh",
            "name_en",
            "category",
            "period",
            "group",
            "safety",
            "starter_depth",
        }
        for element in self.elements:
            with self.subTest(symbol=element.get("symbol")):
                self.assertTrue(required.issubset(element.keys()))
                self.assertIsInstance(element["category"], str)
                self.assertIsInstance(element["safety"], str)


class GodotProjectTests(unittest.TestCase):
    def test_required_project_files_exist(self):
        required_paths = [
            "project.godot",
            "scenes/main.tscn",
            "scripts/main.gd",
            "scripts/element_database.gd",
            "scripts/voxel_world.gd",
            "scripts/player_controller.gd",
            "scripts/game_hud.gd",
        ]
        for relative_path in required_paths:
            with self.subTest(path=relative_path):
                self.assertTrue((ROOT / relative_path).exists())

    def test_source_mentions_real_scene_interactions(self):
        source_paths = [
            ROOT / "scripts" / "voxel_world.gd",
            ROOT / "scripts" / "player_controller.gd",
            ROOT / "scripts" / "game_hud.gd",
        ]
        combined = "\n".join(path.read_text(encoding="utf-8") for path in source_paths)
        for keyword in ["mine_block", "place_block", "element_observation", "periodic_map", "宸宸"]:
            with self.subTest(keyword=keyword):
                self.assertIn(keyword, combined)


if __name__ == "__main__":
    unittest.main()
