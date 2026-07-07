# Design

## Visual Direction

Element Block World uses a bright original voxel sandbox style with a playful claymorphism HUD. The world should feel like a real 3D block space, while the interface stays readable, touch friendly, and clearly separate from Minecraft's protected visual identity.

## Design System

Source of truth: `design-system/element-block-world-godot/MASTER.md`

Core tokens:

- Primary: `#4F46E5`
- Accent: `#EA580C`
- Surface: `#F8FAFF`
- Soft surface: `#EEF2FF`
- Text: `#1E1B4B`
- Border: `#C7D2FE`
- Reward: `#FACC15`

## HUD Structure

The first playable screen uses these layers:

1. 3D voxel world: starter island, metal slope, salt lake, air highland, workshop, safety lab.
2. Mission layer: Chenchen task prompt, previous step, next step, reset, level select.
3. Observation layer: current element symbol, name, atomic number, category, period, group, safety hint.
4. Action layer: touch movement, auto approach, mine, place, quickbar, center reticle.
5. Progress layer: 118 element progress chip and periodic table map overlay.

## Interaction Rules

- Every primary control should be at least `56` px tall in the Godot prototype.
- Mouse must remain visible so HUD buttons stay clickable.
- Center reticle shows what the camera is trying to observe.
- Touch players can use direction buttons, auto approach, and guided mining fallback.
- Level select is a test and learning aid, not a final world map replacement.
- The 118 element map always reads from `data/elements.json` and shows all elements.

## Learning Feedback

The learning loop is observe, collect, compare, explain. Chenchen gives clues and encouragement, but does not directly reveal quiz answers. When an element is mined, the HUD gives positive feedback and the periodic table map highlights that element.
