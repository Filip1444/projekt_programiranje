# Operation campaign implementation

Implemented `rooftop-pursuit/campaign.gd` and `rooftop-pursuit/tests/operation.gd`.

- Three finite local-coordinate districts, upper-platform relay with swept collection, extraction failure or frozen upgrade intermission, then clear Warden arena.
- Separate fresh run seed plus deterministic district seeds; checkpoint snapshots preserve build, cumulative score/time/damage and retry count. Explicit map checkpoint starts forfeit full-run eligibility. Retries restore the prior-stage snapshot and add a persistent retry penalty.
- Two uninstalled upgrades per district; dodge excluded. Final boss-bound pool contains only uninstalled Phase Extender, Core Breaker and Phase Reserve. Boss setup grants one Phase charge, or two with Phase Reserve. Uses a separate choice RNG and the first existing generated route.
- Bronze/silver/gold, full-run time, Warden wins and mastery unlock; duplicate callbacks and fatal armor trades cannot award another victory. Paused updates freeze objectives/time; saves occur at transitions/results only.

Validation: first test invocation failed because the campaign module did not exist. Latest `py scripts/run-godot.py --headless --path rooftop-pursuit --script tests/operation.gd` passed with **0 failures**, covering seed stability/freshness, collection, missing relay, locks, upgrade/build restore, score restore, retries, boss setup, medals, fatal trade, idempotence and checkpoint eligibility. These module tests use a host double; root owns runner integration and actual-renderer validation.

Integration notes: root must suppress ordinary director updates during operation; call setup_stage after reset; restore prior difficulty on leave; prevent ordinary records/ghost contamination; provide cumulative previous player centre to update; dispatch campaign.fail before extraction on fatal frames. Campaign boss_victory calls save_best then save_progress. Checkpoint serialization must preserve base_seed and score extras. Root integrates Core Breaker damage and the two new upgrade descriptions. Focused offer/charge tests failed first (four failures), then passed after implementation; current module suite has 32 checks. Human tuning remains necessary.

