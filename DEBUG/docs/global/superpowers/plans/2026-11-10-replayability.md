# Replayability Implementation Plan

> Use executing-plans for root integration and dispatching-parallel-agents for independent owned files.

**Goal:** Implement all six user-selected mode improvements with demanding, fair difficulty.
**Architecture:** Run director controls seeded districts and capped upgrades. Terrain, encounters, and choice RNG streams stay independent. Existing runner integrates rewards, retries, feedback and HUD; independent workers handle Combat and menu/progression.
**Tech Stack:** Godot 4, GDScript, existing assets.
**Spec:** docs/superpowers/specs/2026-11-10-replayability-design.md

## Global constraints
Preserve movement physics, saves, mode records, menu presentation, fair warnings and reduced motion. Temporary upgrades reset. Same-seed terrain is stable regardless of combat/choice actions.

## Review focus
District menus must freeze projectiles and Phase. Fatal frames must not open upgrades. Terrain recovery must not contain impossible jump/slide combinations. Retry preserves mode/difficulty/seed with fresh runtime state. Save metadata must describe the actual winning build.

## Tasks
- [x] Root: implement/test director, district terrain, route rewards, fair difficulty/attack rhythms, retries and HUD.
- [x] Combat: implement/test scouts, shields, heavies, movement/interrupt bonuses, independent encounter RNG, and upgrade effects in gunplay.gd.
- [x] UI/progression: implement/test upgrade choice screen, retry/results feedback, mastery cosmetics and saved best build metadata.
- [x] Integrate: adapt long-run driver tests to handle district choices; run all suites and actual-renderer captures.
- [x] Independent review, fix material findings, document controls and tuning limits.

## Ledger
Work in supplied project (no Git repository). User explicitly requested implementation of all proposed improvements; no additional design approval round. Concurrent work limited to disjoint owned files with the shared interface in the spec.

Completion: all thirteen suites passed with no script/runtime errors after final review fixes. Includes 100 clean seeded lower-route traversals, long upper-route traversal/mastery, finite Hunted sweep/recovery checks, 27 Combat encounter checks, 26 progression/save/keyboard checks, four useful upgrade selections and exact seed retry checks. Rendered and inspected home, difficulty, district choice/gameplay, Combat archetypes, full-build results, and mastery/profile record display.

Review fixes: restricted dodge upgrades to armed modes; implemented actual Combat dodge rewards; suppressed deferred rearward shots and required genuine approach for passage scores; corrected high/low instructions; fixed paragraph wrapping; persisted seed/challenge reward keys to prevent retry farming. Scoped re-review confirmed final rearward-shot defect resolved.

Ruling: add Acrobat (+100 vault/wall-kick style) and Skyline Specialist (+150 clean upper completion) to movement upgrade pool, keeping two meaningful choices available for all four slots. Edge Runner is offered only in Hunted/Combat. Same movement physics retained; Normal/Hunted pressure and dense sequence timing tightened within traversed physical bounds. Commercial-game difficulty equivalence remains a human playtest target.
