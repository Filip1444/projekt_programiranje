# Personal route ghost implementation report

Implemented `rooftop-pursuit/run_ghost.gd` and focused `tests/route_ghost.gd`.

- Exact seed/mode key selects session-only best-distance attempt; root should include difficulty in the mode ID.
- Reset finalizes using the old key and captured metadata, including when player x/clock have already reset.
- Position interpolation uses run clock; discrete recorded slide/airborne pose controls the tinted art sprite.
- Reduced motion chooses animation frame zero, retaining a visible gameplay reference.
- Paused/menu/practice samples are excluded. Ghost queries and display do not mutate physics, terrain, collisions, or scores.
- Eight recent route records maximum; each trajectory stays at or below 3600 samples. Initial 0.1-second retained spacing increases through adaptive thinning for long attempts, preserving start/end coverage. Latest frame metadata remains captured between retained samples.
- `enabled` controls display; recording remains available when hidden. No persistence/disk writes.

## Validation

Test-first RED: required wrapper exited 1 with `FAIL: personal route ghost module exists` before implementation.

GREEN command:

`py scripts/run-godot.py --headless --path rooftop-pursuit --script tests/route_ghost.gd`

Exit 0; `ROUTE GHOST RESULT: 0 failures` (17 focused checks with root practice integration). Covers interpolation, actual poses, lifetime, pause exclusion, best-distance selection, key separation, reset ordering, 50,000 captures, complete long-route replay, eight-key eviction, and movement/score isolation. Practice exclusion and transition preservation both pass against the integrated real game. Additional regression RED caught loss of a captured ordinary run when practice became active before reset; finish now commits only existing captured metadata, while capture still excludes practice. High-frequency capture and final frames between sample intervals are covered.

Only this allowed engine command was invoked. Root owns suite-wide regression and actual-renderer capture.

