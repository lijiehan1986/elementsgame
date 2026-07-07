# Element Block World Visuals Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Produce the first IMAGE2 visual design package for a Godot voxel chemistry game covering 118 elements with the Chenchen companion system.

**Architecture:** This is an asset-planning and visual-direction pass, not a playable build. The work creates a written design spec, five raster concept images, and a manifest that maps each image to the future Godot screen or asset system.

**Tech Stack:** Codex desktop, built-in IMAGE2 image generation, UI UX Pro Max design system guidance, Markdown documentation, Windows filesystem.

---

### Task 1: Project Output Structure

**Files:**
- Create: `docs/superpowers/specs/2026-07-07-element-block-world-design.md`
- Create: `docs/superpowers/plans/2026-07-07-element-block-world-visuals.md`
- Create: `outputs/image2-visuals/`
- Create: `outputs/image2-visuals/asset-manifest.md`

- [ ] **Step 1: Create documentation and output folders**

Run:

```powershell
New-Item -ItemType Directory -Force 'docs\superpowers\specs','docs\superpowers\plans','outputs\image2-visuals' | Out-Null
```

Expected: the three directories exist under `C:\Users\hanlj\Documents\化学元素周期表`.

- [ ] **Step 2: Save the approved design spec**

Write `docs/superpowers/specs/2026-07-07-element-block-world-design.md` with the confirmed scope:

```text
Godot voxel chemistry game, 118 elements covered, original Minecraft-inspired block-sandbox interaction language, Chenchen as companion/task/reward/safety/log system, UI UX Pro Max claymorphism HUD, IMAGE2 generated visual assets.
```

Expected: the spec includes gameplay loop, 118-element coverage strategy, Chenchen role, UI screens, IMAGE2 asset strategy, and science-safety boundaries.

### Task 2: Generate IMAGE2 Visuals

**Files:**
- Create: `outputs/image2-visuals/01-main-game-hud.png`
- Create: `outputs/image2-visuals/02-periodic-table-map.png`
- Create: `outputs/image2-visuals/03-element-detail-card.png`
- Create: `outputs/image2-visuals/04-element-workshop.png`
- Create: `outputs/image2-visuals/05-chenchen-reward-mission.png`

- [ ] **Step 1: Generate the main game HUD image**

Prompt must include:

```text
Original voxel sandbox chemistry learning game, Chenchen explorer companion, 3D element biomes, bottom quickbar, mission card, right-side element observation panel, progress badge for 118 elements, no Minecraft logo, no copied Minecraft UI, no copied characters.
```

Expected: image clearly shows gameplay HUD and chemistry learning overlays.

- [ ] **Step 2: Generate the 118 periodic table map image**

Prompt must include:

```text
Full 118-element periodic table map as a game world atlas, category colors, locked and unlocked tiles, Chenchen progress marker, filters for family and period, kid-friendly claymorphism UI, original voxel visual language.
```

Expected: image clearly communicates full 118-element coverage.

- [ ] **Step 3: Generate the element detail card image**

Prompt must include:

```text
Element detail card for Fe iron, symbol, Chinese name placeholder, atomic number, family, period, metal classification, safety level, real science versus teaching approximation labels, voxel iron block preview, evidence hint from Chenchen.
```

Expected: image shows a reusable detail-card pattern for every element.

- [ ] **Step 4: Generate the element workshop image**

Prompt must include:

```text
Element workshop with crafting table, furnace and mechanism bench, examples Na plus Cl to salt crystal block, Fe plus O to rust block, Si materials to glass block, before-after property comparison, no direct answer spoilers.
```

Expected: image shows chemistry through building and crafting actions.

- [ ] **Step 5: Generate the Chenchen reward and mission image**

Prompt must include:

```text
Chenchen companion mission and reward interface, badges, 118-element progress log, safe lab warning for radioactive elements, positive feedback, clues not answers, original voxel explorer character.
```

Expected: image shows Chenchen's task, hint, reward, safety, and log functions.

### Task 3: Persist and Verify Outputs

**Files:**
- Modify: `outputs/image2-visuals/asset-manifest.md`

- [ ] **Step 1: Copy generated images into the workspace**

Run a PowerShell copy command from the newest `C:\Users\hanlj\.codex\generated_images\...` files into `outputs\image2-visuals\`.

Expected: all five `.png` files exist in `outputs/image2-visuals/`.

- [ ] **Step 2: Write the asset manifest**

The manifest must list:

```text
file name, screen purpose, future Godot use, IMAGE2 prompt summary, science/UX notes, and copyright safety note.
```

Expected: the manifest lets a later Godot implementation map each concept image to a scene or UI component.

- [ ] **Step 3: Verify filesystem outputs**

Run:

```powershell
Get-ChildItem 'outputs\image2-visuals' -File
Get-Content 'outputs\image2-visuals\asset-manifest.md'
```

Expected: five PNG files plus one Markdown manifest are present and readable.
