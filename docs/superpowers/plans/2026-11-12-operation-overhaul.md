# Operation Overhaul Implementation Plan

**Goal:** Varied armed stages, a distinct two-phase Warden, and selectable cyberpunk runners.

**Spec:** docs/superpowers/specs/2026-11-12-operation-overhaul.md

**Architecture:** Separate owners implement character rendering/metadata, authored operation courses and Warden combat. Parent integrates menu/persistence, removes Ctrl dodge and verifies the combined result.

- [x] Test and remove Ctrl ability while retaining gun/reload and post-hit grace.
- [x] Download licensed character sheets, implement model animation/metadata, select/save UI and safe legacy fallback.
- [x] Download unique mech art; implement two-phase attacks, transformation, animation feedback and guarded delayed victory.
- [x] Author differentiated approach stages with hazards, route choices and separate objectives; retain checkpoint/retry safeguards.
- [x] Integrate armed operation and controls; update obsolete expectations and add real physics completion tests.
- [x] Run regression suites serially through workspace wrapper; render and inspect roster, stages and boss; document sources and results.

Review focus: no Ctrl immunity remains; model selection preserves physics and paused runs; final boss hits cannot override fatal trades; mandatory objectives remain reachable without Phase; retry clears transient state.
