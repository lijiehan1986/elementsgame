# Godot Visual Upgrade V1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Upgrade the playable Godot prototype so the main exploration scene visually moves toward the IMAGE2 main HUD direction while preserving the current learning loop.

**Architecture:** Keep the existing Godot script structure. `VoxelWorld` owns 3D rendering, materials, lights, scenic props, water, and particle feedback. `GameHUD` owns denser claymorphism panels and visible feedback. Tests lock the rendering tokens and interaction requirements so the prototype remains executable.

**Tech Stack:** Godot 4.7 GDScript, Python unittest validation, existing JSON element data.

---

### Task 1: Rendering And Materials Baseline

**Files:**
- Modify: `tests/test_elements_data.py`
- Modify: `scripts/voxel_world.gd`
- Modify: `scripts/player_controller.gd`
- Modify: `project.godot`

- [x] **Step 1: Add failing tests for visual rendering tokens**

Add assertions that require the world script to contain `TONE_MAPPER_ACES`, `glow_enabled`, `fog_enabled`, `_make_material`, `_create_water_surface`, `_create_scenic_props`, `_create_block_glow`, `_create_collect_particles`, and `camera.fov`.

- [x] **Step 2: Run the focused tests**

Run: `python -m unittest tests.test_elements_data.GodotProjectTests.test_world_uses_image2_style_rendering_features`

Expected: FAIL because the rendering functions do not exist yet.

- [x] **Step 3: Implement the rendering baseline**

In `VoxelWorld`, replace the flat lighting with a richer environment: sky material, ACES tone mapping, glow, fog, SSAO, sun shadows, fill light, water surface, scenic block props, and material helper functions. In `PlayerController`, set a more cinematic but still playable camera FOV.

- [x] **Step 4: Verify tests and Godot parse**

Run:

```powershell
python -m unittest tests.test_elements_data
Godot_v4.7-stable_win64_console.exe --path . --headless --quit-after 1
```

Expected: tests pass and Godot exits with code 0.

### Task 2: Element Feedback And Scene Density

**Files:**
- Modify: `tests/test_elements_data.py`
- Modify: `scripts/voxel_world.gd`

- [x] **Step 1: Add failing tests for element feedback**

Require `_create_element_aura`, `_create_label_backplate`, `emission_enabled`, and `ParticleProcessMaterial`.

- [x] **Step 2: Implement element auras and collection particles**

Element blocks should get a subtle additive glow shell, readable label backplate, category-colored emission, and particle feedback when collected by raycast or guided target fallback.

- [x] **Step 3: Verify collection still works**

Run unit tests and Godot headless. Then use the visible game window to select the metal slope, mine Fe, and confirm the progress changes to `1/118`.

### Task 3: HUD Visual Polish

**Files:**
- Modify: `tests/test_elements_data.py`
- Modify: `scripts/game_hud.gd`

- [x] **Step 1: Add failing tests for richer HUD tokens**

Require `COLOR_PANEL_HEADER`, `COLOR_PANEL_SHADOW`, `_make_header_label`, `_apply_panel_style`, and `_make_status_pill`.

- [x] **Step 2: Implement HUD polish**

Add header-strip styling, stronger panel borders, consistent button shadows, pill labels for mission/progress, and clearer text hierarchy while preserving the same controls and touch targets.

- [x] **Step 3: Verify HUD still opens map and level select**

Run tests, Godot headless, and visible window clicks for `选择关卡` and `118元素地图`.

### Task 4: Documentation And Commit

**Files:**
- Modify: `README.md`
- Modify: `DESIGN.md`

- [x] **Step 1: Document visual upgrade scope**

Describe the new rendering baseline, scene props, element auras, particles, and remaining gap to full IMAGE2 parity.

- [x] **Step 2: Final verification**

Run all tests and Godot headless. Relaunch the visible game window and capture/inspect the main scene.

- [ ] **Step 3: Commit**

Commit with message: `feat: upgrade godot visual baseline`
