# Godot Voxel Prototype Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the first Godot 4 prototype for an original voxel sandbox chemistry game with Minecraft-like real-scene experience, 118-element data coverage, and Chenchen companion guidance.

**Architecture:** The prototype is data-driven: `data/elements.json` stores all 118 elements, `ElementDatabase` loads and queries it, `VoxelWorld` creates a small playable block island, `PlayerController` supports movement/mining/placing, and `GameHUD` renders mission, element observation, quickbar, and periodic-map overlay. The first scene is intentionally small so the core game loop is playable before expanding content.

**Tech Stack:** Godot 4 GDScript, JSON data, Python `unittest` for repository-level data and file validation, Git.

---

### Task 1: Validate Element Data Contract

**Files:**
- Create: `tests/test_elements_data.py`
- Create: `data/elements.json`

- [ ] **Step 1: Write failing tests**

Create `tests/test_elements_data.py` with tests that require 118 elements, atomic numbers 1-118, unique symbols, starter elements, category/safety fields, and required Godot files.

- [ ] **Step 2: Run tests and confirm RED**

Run:

```powershell
& 'C:\Users\hanlj\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe' -m unittest tests.test_elements_data
```

Expected: failure because `data/elements.json` and Godot project files do not exist yet.

- [ ] **Step 3: Add element data**

Create `data/elements.json` with exactly 118 element objects using real symbols and atomic numbers. Include category, period, group, safety, and starter depth fields.

- [ ] **Step 4: Re-run tests**

Expected: element-data tests pass; Godot file tests still fail until Task 2.

### Task 2: Create Godot Project Shell

**Files:**
- Create: `project.godot`
- Create: `scenes/main.tscn`
- Create: `scripts/main.gd`
- Create: `scripts/element_database.gd`
- Create: `scripts/voxel_world.gd`
- Create: `scripts/player_controller.gd`
- Create: `scripts/game_hud.gd`

- [ ] **Step 1: Create Godot project and scene files**

Add `project.godot` pointing to `res://scenes/main.tscn`. Add a root `Node3D` scene with `scripts/main.gd`.

- [ ] **Step 2: Add ElementDatabase**

Implement JSON loading and helpers for symbols, starter elements, and all-elements list.

- [ ] **Step 3: Add VoxelWorld**

Generate a compact voxel island with element blocks for H, O, C, Fe, Cu, Na, Cl and regular terrain blocks.

- [ ] **Step 4: Add PlayerController**

Support keyboard movement, mouse look, mining selected block, placing current quickbar element, and touch-friendly method hooks.

- [ ] **Step 5: Add GameHUD**

Render mission text, Chenchen hint, current element observation, quickbar, progress count, and 118-element map overlay.

- [ ] **Step 6: Run tests**

Expected: all Python repository validation tests pass.

### Task 3: Commit Prototype

**Files:**
- Modify: repository Git state

- [ ] **Step 1: Inspect status**

Run:

```powershell
& 'C:\Users\hanlj\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\git\cmd\git.exe' status --short
```

- [ ] **Step 2: Commit**

Commit with:

```powershell
& 'C:\Users\hanlj\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\git\cmd\git.exe' add data scenes scripts tests project.godot docs
& 'C:\Users\hanlj\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\git\cmd\git.exe' commit -m 'feat: add godot voxel chemistry prototype'
```
