# Warden and Operation overhaul

User intent: distinct pre-boss stages with parkour/shooting objectives, a unique animated Warden with a true second phase, removal of the Ctrl dodge, and additional selectable player models. The user explicitly chose mixed parkour and shooting.

Keep existing Godot movement, the six-round reloadable gun, checkpoint progression and saves. Separate authored courses, boss combat, and character rendering into modules. Increasing random obstacle density alone would retain repetitive objectives; replacing core movement would disrupt working parkour. Use authored encounters and route choices instead.

Signal Ward: rooftop uplinks and branching routes. Foundry: machinery hazards and shootable power units. Skybridge: bridge keys and guarded sentries. Each needs a distinct objective and a real-physics playthrough. Retry reproduces geometry and clears objectives/combat state. All approach stages use the armed runner.

Warden: downloaded licensed mech sprites, two health phases separated by a shielded transformation, high cannon fire, floor shockwaves, ceiling pulses and slam attacks. Each attack has a warning and a movement escape. Show startup, locomotion, firing, hit, transition and death feedback. Retain fatal-trade and victory guards. Remove Ctrl dodge; keep post-hit grace and stored Phase.

Roster: original plus three distinct downloaded cyberpunk models, male/female/intersex fictional profiles. Character identity is game fiction rather than a claim about source art. Selection affects visuals only, is keyboard accessible and persists. Render animated previews, retain sources/licenses, and credit downloads in Settings.

All edits, downloads, caches and runtime data stay inside this project. Godot runs only through scripts/run-godot.py. Preserve endless and practice. Validate pause/retry, save compatibility, complete playthroughs and rendered 1280x720 screens.
