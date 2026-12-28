# Combat encounter implementation report

Owned files: `rooftop-pursuit/gunplay.gd`, `rooftop-pursuit/tests/encounters.gd`.

## Behavior

- Seeded encounters choose paired scouts, shield drones or heavies. Encounter randomness is independent of `course_random`, lazily seeded from `course_seed` after reset. Reset clears targets, projectiles, damage, score counters, attack staggering and the encounter seed state.
- Scouts arrive 165 pixels apart. All drones receive at least 0.8 seconds of charging warning; heavies receive 1.4 seconds and move more slowly. Each drone fires once. A shared 0.55 second interval prevents simultaneous projectiles from paired enemies.
- Shields absorb shots while closed and expose their weak window throughout charging. Piercing still respects closed shields. Heavies require three hits. Existing manually supplied target/shot dictionaries receive compatible defaults and target IDs.
- Recovery phases slow spawns; pressure phases accelerate them. Phase names are normalized because the director returns uppercase labels. Long-run pacing accelerates only up to a 1.35 cap.
- High locked shots defer when a gap begins within 850 pixels ahead or ends within 120 pixels behind. Deferred shields stay exposed. This conservatively avoids demanding sliding while a gap requires jumping; actual challenge balance still needs human playtesting.
- Enemy and hostile projectile counts are capped at six. Existing offscreen retirement, player shot lifetime, explosion lifetime and firing cooldown remain active.
- Base kill score is 200, airborne/sliding kills gain 100, charging kills gain 100, and the Interrupt upgrade adds another 150. These points pass through the existing Flow multiplier. Feedback identifies the movement kill and interrupt.
- Piercing resolves targets in horizontal travel order, remembers per-projectile target IDs and damages a heavy only once per shot. Closed shields stop further travel even if another enemy was inserted earlier in the target array.
- Existing enemy character art is retained with pink scout outriggers, cyan shield arcs, amber heavy armor, archetype labels, heavy hit points and an exposed shield label.

## Verification

New tests were written and run first; shields, heavy durability and warning, slide rewards, archetype selection and gap safety failed against the old implementation. Closed shield behavior with piercing also received a separate observed RED run before the correction.

Final focused commands, all passing without script/runtime errors:

```powershell
.\tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path rooftop-pursuit --script tests/encounters.gd
.\tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path rooftop-pursuit --script tests/gunplay.gd
.\tools\godot\Godot_v4.7.2-stable_win64_console.exe --path rooftop-pursuit --script tests/encounters.gd -- --capture
```

The focused encounter suite covers closed/exposed shields, three-hit heavies, slower heavy warning, movement/interrupt score, independent deterministic seeds, all archetypes and pairs, gap deferral, stagger timing, bounded entities, piercing shield interaction, one hit per penetrating shot, and two-target piercing with upgrade rewards. The original gunplay suite passes, including manually constructed dictionaries, damage, Phase, obstacle dodging, sustained combat and simultaneous fatal-frame scoring.

Full `scripts/test-game.ps1` was attempted: gunplay, progression and combat passed; the runner then stopped during smoke on a typed `Array[String]` assignment error in the concurrently modified director. Root was notified and subsequently reported that director issue fixed; root owns the final integration run.

A final original gunplay rerun subsequently encountered a transient parse error in concurrently edited `runner.gd:597` (`Expected statement, found Indent`) before the suite could start; that waiting test process was interrupted. Root was notified to rerun focused suites after runner edits settle. The earlier original gunplay run passed all 19 checks; the most recent completed encounter render passed all 18 checks.

Rendered `artifacts/encounters.png` and inspected it. All three archetypes are visibly distinct and labeled, the exposed shield is clear, and the existing visual style is preserved.

## Remaining concerns

No known focused-suite failures. The conservative gap suppression can make some gap-heavy stretches quieter; human playtesting should assess encounter density, shield timing, and heavy challenge at full movement speed. Difficulty equivalence to the user's references remains a playtest target rather than a verified claim.
