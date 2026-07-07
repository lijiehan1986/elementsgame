# Level Playability, Face Labels, And Image2 V2 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Verify every current Godot learning level remains playable before further visual upgrades, attach element symbols to block faces, and then push the runtime scene closer to the IMAGE2 reference.

**Architecture:** Move level definitions into a small `LevelCatalog` script so both HUD and tests use the same source. Add a Godot runtime validator for level targets and mining fallback. Keep visual upgrades inside `VoxelWorld`, with labels rendered as face-attached 3D panels instead of floating billboards.

**Tech Stack:** Godot 4.7 GDScript, Python unittest, existing voxel prototype.

---

### Task 1: All-Level Playability Gate

**Files:**
- Create: `scripts/level_catalog.gd`
- Create: `tools/validate_playability.gd`
- Modify: `scripts/game_hud.gd`
- Modify: `scripts/voxel_world.gd`
- Modify: `tests/test_elements_data.py`

- [x] **Step 1: Add failing tests for level catalog and runtime validator**

Require `scripts/level_catalog.gd`, `tools/validate_playability.gd`, five level ids, target symbols, and world helper methods for validating element blocks.

- [x] **Step 2: Run focused tests and confirm failure**

Run `python -m unittest tests.test_elements_data.GodotProjectTests.test_all_level_playability_assets_exist tests.test_elements_data.GodotProjectTests.test_level_catalog_covers_every_current_level`.

- [x] **Step 3: Implement level catalog, HUD wiring, and validation helpers**

Move level data out of `_build_level_select_panel`, use the catalog to build buttons, and add `has_element_block`, `count_element_blocks`, and `get_element_block_position`.

- [x] **Step 4: Run playability validation before more rendering work**

Run Python tests, Godot headless load, and `tools/validate_playability.gd`.

### Task 2: Face-Attached Element Labels

**Files:**
- Modify: `scripts/voxel_world.gd`
- Modify: `tests/test_elements_data.py`

- [x] **Step 1: Add failing tests for face labels**

Require `_create_face_label`, `FaceLabel3D`, `FaceLabelPlate`, `BILLBOARD_DISABLED`, and `pixel_size`.

- [x] **Step 2: Implement element face labels**

For `block_type == "element"`, render a front-face plate and text directly on the cube face. Keep non-element workshop labels separate.

- [x] **Step 3: Verify visually after all-level gate passes**

Open the visible Godot window and inspect starter/metal/salt labels.

### Task 3: Image2 V2 Runtime Visual Upgrade

**Files:**
- Modify: `scripts/voxel_world.gd`
- Modify: `DESIGN.md`
- Modify: `docs/visual-upgrade-v1.md`

- [x] **Step 1: Add targeted visual tokens**

Require richer block-world assets such as path tiles, water rim, hero portal, and foreground props.

- [x] **Step 2: Add scene density without breaking gameplay**

Add non-colliding visual props that avoid blocking player movement and avoid covering target element blocks.

- [x] **Step 3: Final verification and commit**

Run all checks, run visible all-level smoke test, then commit.
