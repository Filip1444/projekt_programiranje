# Operation progression implementation report

Implemented in `rooftop-pursuit/progression.gd` with focused behavior tests in `rooftop-pursuit/tests/operation_progression.gd`.

- Fresh and legacy profiles receive operation defaults: unlocked stage 0, empty medals/checkpoints, zero wins and best time.
- Saves store a deep copy under ConfigFile section `operation`, key `progress`. Restore replaces previous state and merges missing operation/checkpoint fields with defaults, constructing independent nested dictionaries and build arrays.
- Restore validates dictionary types, stage bounds, medal booleans, checkpoint field types, nonnegative counts, and finite nonnegative times. Malformed fields fall back safely; unknown checkpoint stages are ignored.
- Appended `WARDEN BLUE` at style index 8, unlocked through idempotent `record_mastery("warden")`. Original eight style positions and requirements remain unchanged.
- Campaign owns awarding medals/results and writing checkpoints; this module only persists that state. No menu or runner changes made in this scope.

## Verification

Test first: `py scripts/run-godot.py --headless --path rooftop-pursuit --script tests/operation_progression.gd` failed with `FAIL: fresh profiles expose persistent operation progress` before implementation (exit 1).

After implementation the same command passed all 16 checks with `OPERATION PROGRESSION RESULT: 0 failures` (exit 0). Checks cover legacy migration, Warden lock/unlock/idempotence, disk roundtrip, separate restored nested objects, missing nested fields, corrupt values, and non-dictionary saves. Roundtrip artifact is `artifacts/operation-progression-roundtrip.cfg`.

An existing-suite runner invocation passed gunplay, progression (0 failures), combat (0 failures), and smoke (0 failures). It was stopped on the root agent's request to avoid duplicating its full-suite run. Full-suite and integrated operation verification remain owned by the root agent.

All Godot invocations used the workspace runtime wrapper; runtime files remain under this project.

## Campaign checkpoint interface follow-up

Campaign snapshots also carry `base_seed` and cumulative `score`. Restore preserves both; missing or malformed base seeds fall back to the checkpoint stage seed for legacy compatibility, while invalid/nonfinite/negative scores become zero. Build handling remains string filtering without coupling persistence to the director's upgrade catalog.

Extended the real disk-roundtrip fixture with base seed 12345 and score 4820.5, and malformed-field/default fixtures with the new fields. Before the change, the focused suite failed three assertions (disk roundtrip and both checkpoint-default checks). After implementation the wrapper command again passed all 16 checks, exit 0. No full-suite rerun was started.

## Pending upgrade intermission persistence

Checkpoint restore now also preserves `pending_offers` as an independent `Array[String]`, filtering malformed entries and defaulting missing/non-array fields to an empty array. This supports campaign resumption before an intermission upgrade is selected.

The disk-roundtrip fixture includes two pending offers; the isolation test mutates only one restored copy. Additional coverage checks missing fields, malformed array types and mixed string/non-string entries. The focused wrapper command first failed five assertions before implementation, then passed all 17 checks with zero failures (exit 0). No full-suite rerun was started.
