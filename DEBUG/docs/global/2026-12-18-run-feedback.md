# Run feedback — 2026-12-18

Work performed today; this entry does not reconstruct earlier activity.

The existing game already offers several operations and endless variants. Considered adding another mode, expanding upgrades, or improving repeat attempts. Chose repeat-attempt feedback to give the existing content clearer goals without increasing movement or combat complexity.

Implemented a gameplay timer for Daily Runs, interpolated cumulative splits at 300, 600 and 900 metres, and a saved fastest completed time with its matching splits. Results compare against the PB present at launch. Failed and slower attempts preserve it. Legacy profiles default to no time; malformed saved splits are ignored. Score medals remain separate.

Route Ghost now reports metres ahead/behind, level pace, disabled state and the end of playback. This remains session-only and uses the existing non-colliding trajectory.

Validation: all 31 suites in scripts/test-game.ps1 passed, including new checks for multi-gate crossings, pause timing, retries, failed/slower finishes, save restoration, legacy/malformed fields and ghost pace. Captured and inspected artifacts/daily-pace-results.png using tests/pace_screens.gd. Removed gameplay HUD bleed-through on Daily results after visual inspection.

Limitations: split crossings interpolate between physics samples; timing precision is limited by the simulation. Ghosts still use best distance rather than fastest finish. No human playtest or packaged-build validation was performed.
