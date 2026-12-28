# Warden module handoff

Implemented `rooftop-pursuit/warden.gd` and module suite `rooftop-pursuit/tests/warden.gd` against the Blackout Operation interface.

- 18 HP, three health bands. Phase changes immediately restore shields and start a new complete warning so rapid fire cannot skip a health phase.
- Core Breaker (`warden_core`) upgrades exposed-core hits from one to two damage. Hits clamp at the 12/6 HP phase boundaries before restoring shields, and shielded shots remain consumed without damage. A missing director retains standard one-damage behavior.
- 1.15-second fixed-height telegraphs; phase one high three-shot burst, phase two low sweep, phase three alternating high/low cycles. High shots allow slide or jump; low shots require jump. After firing, 0.8-second settling delay then 2.7-second vulnerable window.
- Player shots are already moved by gunplay. Warden reconstructs their previous position from 1250 px/s and `dt`, accounting for boss horizontal movement, consumes shield/core hits, and removes spent shots. Hostile projectiles use swept rectangles and call existing `game.take_hit` for armor/invulnerability. Phase crossings consume projectiles to prevent an expiry hit.
- Newly spawned projectiles only travel for elapsed time after emission, preserving warning time under long updates. The module itself freezes unless the game is running.
- Final core damage deactivates the boss, resolves that frame's hostile sweeps, then clears hostile shots and calls `game.campaign.boss_victory()` once. The callback sees final armor so campaign's fatal-trade guard precedes a win. No persistence belongs to this module.
- Enlarged existing drone artwork with authored armor plates, core and shield arc. HUD shows HP, phase, action and locked-lane countdown.
- Reduced Motion uses a static drone pose and steady visible warning-lane opacity; attack timing and telegraph visibility remain unchanged.
- Boss HUD sits below the runner HUD: title baseline 128, health bar top 138, action baseline 175. Root renderer inspection identified the original title being obscured by the main HUD.

## Verification

Ran `py scripts/run-godot.py --headless --path rooftop-pursuit --script tests/warden.gd` with exit 0, 25 passing checks and zero failures/errors. Suite uses a minimal Node2D arena, actual gunplay armor behavior, a real director for Core Breaker coverage, and a victory sink; runner/campaign integration and actual renderer review remain root-owned.

Fatal-trade regression was observed red (both death ordering and no-retry checks failed), then green after deferring victory callback until hostile sweeps resolve. Fixture has one armor, one boss HP, exposed core, and both player/hostile sweeps crossing during the same update. Callback observes zero armor and awards no win.

Observed red tests before implementation (missing boss module), before fixing excessive projectile travel on a long emission frame, and before adding phase shielding to prevent sustained fire from skipping attack phases.

Checks cover shield absorption, single core damage, shot consumption, phase gate, pause, standing high-burst hit/invulnerability, long-frame warning, locked height, Phase immunity/expiry, hostile sweep, low attack selection, jump escape, slide vulnerability, final alternation, exactly-once victory and reset.

## Integration requirements and limits

Call `start()` after creating an obstacle/gap-free arena, suppress ordinary drone spawning/targets, and grant combat blaster/three armor. Update gunplay first and Warden afterward only during running simulation. Call `reset()` when leaving the encounter. `game.campaign` must be installed before the first possible killing hit. Full existing suite and visual capture are not claimed by this isolated module handoff; root coordinates those checks. Difficulty still needs human playtesting.
