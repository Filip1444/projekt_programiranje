# Mastery and varied runs

User authorization: implement all six proposed improvements, combining skill mastery and varied builds; target demanding but learnable difficulty, slightly gentler than the user's Celeste/Silksong reference. Difficulty equivalence is a playtest target, not a verifiable numerical claim.

## Approach
Use the current Godot runner and movement. Add a run director for district rhythm and temporary upgrades, richer Combat encounters, explicit branch rewards, repeatable route seeds, and actionable progression/results. This combines authored movement patterns with seeded remixing. Purely faster random hazards would erode fairness; permanent power grinding would undermine comparable mastery scores.

## Binding requirements
- Preserve jump physics, coyote time, input buffering, Phase, reduced motion, save compatibility, existing menu style, and distinct Easy/Normal/Hunted/Combat records.
- Districts are 12,000 world pixels (1,200 m), with recovery, technical and pressure stretches. Names, skyline tint, HUD, and soundtrack pitch mark transitions. Difficulty escalates to a cap; readable warnings always retain reaction time.
- Lower routes remain viable; upper routes require extra movement, pay a clean completion bonus, and telegraph rewards ahead. Lower-route completion restores some pursuit lead. Difficulty influences obstacle spacing/gap widths inside tested physical bounds.
- Combat includes scouts (paired), shield drones (vulnerable while charging), and heavies (durable, slower warning). Distinct silhouettes/tints and clear labels. Movement kills and interrupts earn bonuses; no mandatory jump into a beam or simultaneous unavoidable attacks.
- Every district transition pauses the run for two deterministic temporary upgrade choices. Pursuit choices affect Flow, recovery, Phase, and dodge scoring; Combat also gets piercing and interrupt bonuses. Choices freeze all gameplay timers, have caps, reset every run, and are visible in HUD/results. Save the build alongside a score record.
- Keep New Route / R as fresh generation, add Retry This Route for exact seed/mode/difficulty. Terrain, encounters and upgrade offers use independent seeded RNGs so shooting or choosing upgrades cannot alter the retry's terrain.
- Results identify the most recent combo-breaking action, best clean distance section, next personal distance milestone, route seed and build. Show a personal best distance marker during play. Expand cosmetics with movement achievements, preserving old challenge unlocks.
- Never award permanent progress twice for the same challenge or mastery achievement within the saved profile. Do not save temporary upgrades as permanent player power.

## Interfaces / ownership
Root owns runner.gd, run_director.gd and integration tests. Combat worker owns gunplay.gd and tests/encounters.gd. UI/progression worker owns menu.gd, progression.gd, tests/replay_progression.gd.

`game.director`: `reset(seed:int)`, `update(dt:float)`, `has_upgrade(id:String)->bool`, `choose_upgrade(id:String)->bool`, `district_index:int`, `district_name()->String`, `phase_name(at_x:float=-1)->String`, `tint()->Color`, `offers:Array[String]`, `upgrades:Array[String]`, `upgrade_name(id:String)->String`, `upgrade_description(id:String)->String`, `build_text()->String`. State `upgrade_select` freezes gameplay; selection returns to running. `game.retry_route()` reuses seed, mode and difficulty. `game.run_best_distance:float` snapshots best in metres at run start. `game.last_break_reason:String`, `game.best_clean_distance:float`, `game.next_milestone()->int`. `game.save_best()` records build metadata through `progress.record_build(mode_id,score,seed,upgrades)` before updating best_scores.

Upgrade IDs: `flow` (Flow window +2s), `recovery` (+5 lead per clean clear), `phase` (Phase lasts +1s), `dodge` (+100 near-miss score / wider reward window only), `piercing` (shots penetrate targets), `interrupt` (+150 charging kill bonus). Unique choices, at most 4 installed; after cap district transitions announce and continue. Choice pools share movement upgrades, combat adds weapon upgrades. Run director invokes `game.menu.refresh()` on enter/exit.

Implementation refinement: `vault` rewards vaults/wall kicks with +100 base style and `route` rewards clean upper completions with +150. These keep two useful uninstalled options available through the fourth selection. `dodge` is restricted to Hunted/Combat, where projectiles exist. Combat passage rewards require a real clean crossing and exclude Phase overlaps. Profile displays saved record builds and route seeds.

Progression interfaces: retain existing methods; add `record_build(mode_id:String, score:int, seed:int, upgrades:Array)->void`, `best_builds:Dictionary`, and `record_mastery(id:String)->bool` plus `mastery:Dictionary`; `break_combo(reason:String="")` may retain reason for results. Root calls achievement IDs `upper`, `flow20`, `dodge10`, `combat30`.

## Validation
Existing suites plus tests for deterministic retries despite combat RNG consumption, district transitions and frozen timers, viable authored terrain, rewards/upgrade effects and reset, all enemy defenses and movement kill bonuses, persistent achievement/build round trips, actual keyboard choice/retry actions. Render main selection, transition offers, districts, Combat enemies, profile and results for visual inspection. Report difficulty as initially tuned, requiring human playtesting.
