# Three Mastery Features Implementation Plan

**Goal:** Implement personal route ghosts, collectible signal trails and targeted practice drills.
**Architecture:** Small independent ghost/trail modules; root integrates with existing physics, lifecycle and menus, plus a practice module. All engine execution uses project-local runtime paths.
**Spec:** docs/superpowers/specs/2026-11-10-three-mastery-features.md
**Constraints:** No file edits outside project. Preserve movement, seeded terrain, settings navigation, old records and difficulty. Practice cannot award permanent progression or ranked scores.

- [x] Ghost worker: bounded keyed recording/playback with drawing and focused tests.
- [x] Trail worker: seeded groups, swept collection, group scoring and bounded retirement/tests.
- [x] Root: practice drill generation, success/failure feedback, ordinary mode isolation and lifecycle/menu/HUD integration.
- [x] Run all tests via local-runtime harness; render and inspect new features.
- [x] Independent review and fix material issues; document session-only ghosts and controls.

## Ledger
User delegated feature selection and implementation. Selected three features complementary to existing mastery/variety systems. Project has no Git repo; work in supplied directory. Parallel workers own disjoint new files; root owns integration. All test commands must use scripts/run-godot.py.

Completion: all sixteen suites passed with no runtime/script errors through the confined runtime wrapper. Added ghost17, signal19 and practice12 checks including actual movement for all three drills, real reachable collectible arcs, bounded long-run memory and practice/record isolation. Rendered and inspected selection, practice gameplay/results, ghost with signals, Settings and ordinary run results. Independent review found a fatal-frame trail/challenge ordering issue; reproduced RED, moved signal collection before challenge evaluation, verified GREEN and received scoped review confirmation. AGENTS.md preserves the user's workspace boundary for future work.
