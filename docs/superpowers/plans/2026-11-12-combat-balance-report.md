# Combat balance verification

Implemented six-round magazines, 0.32-second shot spacing, 1.5-second manual/automatic reloads, and a Ctrl dodge with 0.22-second invulnerability and a 1.4-second cooldown. Added ammo/reload/dodge HUD feedback and updated Settings, pause help, README, and the project's asset preference.

The Warden now has 24 HP, 1.6-second openings, two-shot low sweeps, and a final-phase two-lane combination with a fresh warning between lanes. Existing shielded phase transitions and fatal-trade handling remain covered.

All 22 default test suites passed across the full regression run and follow-up run. The first full run exposed a zero-time encounter initialization regression in the new timer guard. Restoring zero-time initialization fixed it; the encounters suite and all remaining suites passed afterward. The new combat_balance suite also passed after this fix, including a real unupgraded boss victory without Phase and a dodge-expiry-frame boss collision. Four full operation playthroughs completed with the revised boss.

Rendered and visually inspected ammo/reload, dodge, Warden crossfire, and Settings captures in artifacts/balance-*.png. Text fits the 1280x720 viewport. No external assets were added for this combat change. All engine execution used scripts/run-godot.py and kept runtime output within artifacts/runtime.
