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
            "scripts/level_catalog.gd",
            "scripts/voxel_world.gd",
            "scripts/player_controller.gd",
            "scripts/game_hud.gd",
            "tools/validate_playability.gd",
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

    def test_main_scene_does_not_depend_on_unregistered_custom_type_annotations(self):
        scripts = [
            ROOT / "scripts" / "main.gd",
            ROOT / "scripts" / "player_controller.gd",
            ROOT / "scripts" / "game_hud.gd",
            ROOT / "scripts" / "voxel_world.gd",
        ]
        forbidden_annotations = [
            ": ElementDatabase",
            ": VoxelWorld",
            ": PlayerController",
            ": GameHUD",
        ]
        combined = "\n".join(path.read_text(encoding="utf-8") for path in scripts)
        for annotation in forbidden_annotations:
            with self.subTest(annotation=annotation):
                self.assertNotIn(annotation, combined)

    def test_hud_uses_ui_ux_pro_max_design_tokens(self):
        hud_source = (ROOT / "scripts" / "game_hud.gd").read_text(encoding="utf-8")
        required_tokens = [
            "COLOR_PRIMARY",
            "COLOR_SURFACE",
            "COLOR_ACCENT",
            "MIN_TOUCH_TARGET",
            "_make_panel",
            "_make_button",
            "_build_quickbar",
            "_build_periodic_map_grid",
            "Claymorphism",
            "UI UX Pro Max",
        ]
        for token in required_tokens:
            with self.subTest(token=token):
                self.assertIn(token, hud_source)

    def test_hud_includes_touch_navigation_and_test_controls(self):
        hud_source = (ROOT / "scripts" / "game_hud.gd").read_text(encoding="utf-8")
        player_source = (ROOT / "scripts" / "player_controller.gd").read_text(encoding="utf-8")
        hud_tokens = [
            "选择关卡",
            "自动靠近",
            "_build_touch_controls",
            "touch_pad_root",
            "_make_hold_button",
            "button_down",
            "button_up",
        ]
        player_tokens = [
            "set_touch_move_vector",
            "auto_approach_button_pressed",
            "auto_walk_remaining",
        ]
        for token in hud_tokens:
            with self.subTest(token=token):
                self.assertIn(token, hud_source)
        for token in player_tokens:
            with self.subTest(token=token):
                self.assertIn(token, player_source)

    def test_player_keeps_hud_clicks_available(self):
        player_source = (ROOT / "scripts" / "player_controller.gd").read_text(encoding="utf-8")
        self.assertIn("MOUSE_MODE_VISIBLE", player_source)
        self.assertNotIn("MOUSE_MODE_CAPTURED", player_source)

    def test_level_select_aims_camera_for_touch_play(self):
        hud_source = (ROOT / "scripts" / "game_hud.gd").read_text(encoding="utf-8")
        player_source = (ROOT / "scripts" / "player_controller.gd").read_text(encoding="utf-8")
        for token in ["look_at", "move_to_region"]:
            with self.subTest(token=token):
                self.assertIn(token, hud_source + player_source)

    def test_mining_only_collects_element_blocks(self):
        world_source = (ROOT / "scripts" / "voxel_world.gd").read_text(encoding="utf-8")
        self.assertIn('not collider.has_meta("element_symbol")', world_source)
        self.assertIn("return {}", world_source)

    def test_touch_mining_has_guided_target_fallback(self):
        hud_source = (ROOT / "scripts" / "game_hud.gd").read_text(encoding="utf-8")
        player_source = (ROOT / "scripts" / "player_controller.gd").read_text(encoding="utf-8")
        world_source = (ROOT / "scripts" / "voxel_world.gd").read_text(encoding="utf-8")
        for token in ["guided_target_symbol", "target_symbol", "mine_element_by_symbol"]:
            with self.subTest(token=token):
                self.assertIn(token, hud_source + player_source + world_source)

    def test_hud_includes_center_reticle_for_aiming(self):
        hud_source = (ROOT / "scripts" / "game_hud.gd").read_text(encoding="utf-8")
        for token in ["_build_center_reticle", "center_reticle"]:
            with self.subTest(token=token):
                self.assertIn(token, hud_source)

    def test_world_uses_image2_style_rendering_features(self):
        world_source = (ROOT / "scripts" / "voxel_world.gd").read_text(encoding="utf-8")
        player_source = (ROOT / "scripts" / "player_controller.gd").read_text(encoding="utf-8")
        combined = world_source + "\n" + player_source
        required_tokens = [
            "TONE_MAPPER_ACES",
            "glow_enabled",
            "fog_enabled",
            "_make_material",
            "_create_water_surface",
            "_create_scenic_props",
            "_create_block_glow",
            "_create_collect_particles",
            "camera.fov",
        ]
        for token in required_tokens:
            with self.subTest(token=token):
                self.assertIn(token, combined)

    def test_element_blocks_have_richer_feedback_materials(self):
        world_source = (ROOT / "scripts" / "voxel_world.gd").read_text(encoding="utf-8")
        required_tokens = [
            "_create_element_aura",
            "_create_label_backplate",
            "emission_enabled",
            "ParticleProcessMaterial",
        ]
        for token in required_tokens:
            with self.subTest(token=token):
                self.assertIn(token, world_source)

    def test_hud_uses_polished_panel_components(self):
        hud_source = (ROOT / "scripts" / "game_hud.gd").read_text(encoding="utf-8")
        required_tokens = [
            "COLOR_PANEL_HEADER",
            "COLOR_PANEL_SHADOW",
            "_make_header_label",
            "_apply_panel_style",
            "_make_status_pill",
        ]
        for token in required_tokens:
            with self.subTest(token=token):
                self.assertIn(token, hud_source)

    def test_all_level_playability_assets_exist(self):
        world_source = (ROOT / "scripts" / "voxel_world.gd").read_text(encoding="utf-8")
        validator_source = (ROOT / "tools" / "validate_playability.gd").read_text(encoding="utf-8")
        required_world_tokens = [
            "has_element_block",
            "count_element_blocks",
            "get_element_block_position",
        ]
        required_validator_tokens = [
            "extends SceneTree",
            "LevelCatalogScript",
            "mine_element_by_symbol",
            "observation_only",
        ]
        for token in required_world_tokens:
            with self.subTest(token=token):
                self.assertIn(token, world_source)
        for token in required_validator_tokens:
            with self.subTest(token=token):
                self.assertIn(token, validator_source)

    def test_level_catalog_covers_every_current_level(self):
        catalog_source = (ROOT / "scripts" / "level_catalog.gd").read_text(encoding="utf-8")
        hud_source = (ROOT / "scripts" / "game_hud.gd").read_text(encoding="utf-8")
        required_tokens = [
            "starter_island",
            "metal_slope",
            "salt_lake",
            "air_highland",
            "safety_lab",
            '"target_symbol": "H"',
            '"target_symbol": "Fe"',
            '"target_symbol": "Na"',
            '"observation_only": true',
            "all_levels",
        ]
        for token in required_tokens:
            with self.subTest(token=token):
                self.assertIn(token, catalog_source)
        self.assertIn("LevelCatalogScript", hud_source)
        self.assertNotIn("var levels := [", hud_source)

    def test_element_labels_are_attached_to_block_faces(self):
        world_source = (ROOT / "scripts" / "voxel_world.gd").read_text(encoding="utf-8")
        required_tokens = [
            "_create_face_label",
            "FaceLabel3D",
            "FaceLabelPlate",
            "BILLBOARD_DISABLED",
            "scale = Vector3(-1, 1, 1)",
            "pixel_size",
        ]
        for token in required_tokens:
            with self.subTest(token=token):
                self.assertIn(token, world_source)

    def test_world_adds_image2_v2_scene_density(self):
        world_source = (ROOT / "scripts" / "voxel_world.gd").read_text(encoding="utf-8")
        required_tokens = [
            "_create_path_tiles",
            "_create_water_rim",
            "_create_element_gateway",
            "_create_lab_console",
            "adjustment_enabled",
            "adjustment_saturation",
            "ElementGuideConsole",
        ]
        for token in required_tokens:
            with self.subTest(token=token):
                self.assertIn(token, world_source)


if __name__ == "__main__":
    unittest.main()
