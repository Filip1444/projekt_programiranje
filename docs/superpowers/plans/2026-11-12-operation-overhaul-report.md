# Operation overhaul verification

Implemented the requested campaign, Warden and player-roster changes. Ctrl dodge is removed; the six-round reloadable gun, normal movement and post-hit grace remain.

The three authored stages now have separate objectives: three dual-route uplinks, three destructible power units linked to machinery, and two high-route keys plus two sentries. Added destructible barricades, timed lasers/crushers, route choices and sparse drone encounters. Course and drone projectile collisions resolve in travel order, including shots spanning multiple targets in a long frame. Retry and profile compatibility remain covered.

Warden MK-IV uses licensed downloaded mech art. Its 32 HP encounter has exactly two phases, a shielded half-health transformation, high cannon bursts, ground shockwaves, ceiling pulses and reactor slams. Animation feedback covers entry, walking, charge, recoil, venting, hit, transformation and reactor shutdown. The killing frame resolves hostile damage before a guarded delayed victory.

Added original Signal plus Rift, Nova and Ion, with distinct downloaded models, animated previews, shared gameplay stats and saved selection. The male/female/intersex profiles are fictional Breakline identities rather than claims made by the asset artist. Existing sprite guns are attached to Biker/Punk armed poses; source pixels are unchanged. New asset sources/licenses are retained under assets/vendor and credited in Settings.

## Results

- All 25 default suites passed across the full regression run and the follow-up run after fixing profile keyboard navigation. Logs are in artifacts/*-test.log. The full run initially found the added profile model button preceding Back in the focus order; button creation order was corrected and menu_navigation plus all remaining suites passed.
- Four real full-operation playthroughs completed all new stage objectives and both boss phases without damage.
- The unupgraded Warden playthrough completed in 65.5 seconds with all three armor segments, including transformation and shutdown.
- Character tests cover visible source frames, every gameplay draw path, valid/invalid selection, legacy fallback, save roundtrip, pause and return navigation.
- Rendered 14 captures under artifacts/overhaul-*.png. Visual inspection found and corrected the mech's negative-width positioning and a home model-button overlap. Final captures show the centered mech, clear roster cards and readable objective/controls UI.
- All engine runs used scripts/run-godot.py; all generated files and runtime data stayed inside the project. No external user profile or save data was modified.

## Main files

`operation_course.gd`, `campaign.gd`, `warden.gd`, `warden_art.gd`, `character_roster.gd`, `character_preview.gd`, `cyber_art.gd`, `menu.gd`, `progression.gd`, `gunplay.gd`, `runner.gd` and associated tests. `scripts/test-game.ps1` includes the new suites.
