# Breakline Expansion Implementation Plan

> **For agentic workers:** Work through the slices in order. Verify each through the workspace Godot wrapper.

**Goal:** Build the sixteen selected features into the existing runner.

**Architecture:** Keep movement deterministic and reuse the existing campaign, menu, practice, progression and rendering systems. Keep new input, route objects and challenge rules in focused modules.

**Tech stack:** Godot and GDScript.

**Spec:** The selected feature list and the existing parkour and controls design.

- [x] Controls, accessibility and jump feel. Check input edges, older saves and full-height reachability.
- [x] Interactive parkour, route forks and authored sequences. Verify clean traversals, seeded resets and bounded object lifetime.
- [x] Opening mission, environmental combat, new enemy roles and second operation. Exercise each mode through its actual menus and objectives.
- [x] Flow variety, sprite presentation, district atmosphere and adaptive audio. Review the rendered HUD and test audio mix changes.
- [x] Contracts and daily challenge. Verify separate records, failed attempts, and repeat visits.
- [x] Run the Godot regression suites and inspect captures of the new player flows.

The 29 suites passed across the general and operation runs. The final focused run covered the courier pursuit, ammunition contract, controls, combat, practice, and both operations. Physical controller vibration still needs a hardware check.
