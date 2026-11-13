# Signal trails implementation

Owned files: `rooftop-pursuit/signal_trails.gd`, `rooftop-pursuit/tests/signal_trails.gd`, and this report. Root owns runner/HUD integration.

The module derives three-mark groups from ordinary gap jump arcs and from each upper platform. Branch gaps deliberately use the upper groups, because their ground arc intersects the raised platforms. Jump positions use the actual runner constants and an attainable takeoff 40 units before the gap. Generation never reads or advances course RNG. Stable geometry IDs prevent duplicate spawning, expire 1500 units behind the runner, and cannot regenerate from stale geometry behind the player. Generation is limited to a 6000-unit horizon.

Collection clips the moving player body's four bounds against each mark, including the true 65/25-unit standing/sliding heights and changing stance. Caller supplies previous actual body centre. Token rewards directly add 25 score, show SIGNAL +25 feedback, and optionally emit gold particles. Group completion awards exactly one 150-point Flow action, announces the streak, and counts completion once. Missed groups reset only trail streak. Practice and nonrunning states are guarded. Reduced motion disables mark bobbing and pickup particles while preserving static marks and score feedback.

Validation used only `py scripts/run-godot.py --headless --path rooftop-pursuit --script tests/signal_trails.gd`. Initial test failed specifically because module was absent; individual pickup feedback then had its own observed red/green cycle. Latest run exited 0 with 19 PASS checks, covering real game physics across a gap, real generated terrain density/retry determinism, terrain RNG preservation, direct score versus Flow, duplicate rewards, swept airborne/sliding collection, miss behavior, pause/practice isolation, 250 advancing geometry chunks, and stale retired geometry.

No engine invocation bypassed the workspace wrapper. No persistent saves, external assets, dependency installation, or edits outside the assigned files were made. Renderer capture remains root validation scope.
