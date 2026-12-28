# Blackout Operation implementation plan

**Goal:** deliver all five selected larger-goal features, culminating in Warden boss.
**Spec:** docs/superpowers/specs/2026-11-10-blackout-operation.md
**Architecture:** independent campaign state machine, boss combat module and persistent progression changes; root integrates lifecycle, menus and HUD. Existing runner physics retained.
**Constraints:** writes confined to renamed breakline workspace; use run-godot.py; no parent Git mutation; existing modes and saves remain compatible.

- [x] Campaign: route relays, finite extraction, saved checkpoints, build choice transitions and medals, with tests.
- [x] Boss: phase attacks, shield/weak point, swept hits, armor, pause and victory tests.
- [x] Progression: operation save data and Warden cosmetic, legacy compatibility tests.
- [x] Root: operation map/intermissions/results, runner lifecycle/state integration, isolated records and checkpoint retries.
- [x] Verify: all suites, integrated boss/relay/mode-exit tests and actual-renderer screens.
- [x] Review: independent integration review, fix material issues and document controls/goals.

## Ledger
User delegated ideas and implementation. GitHub repository/push is a conditional fallback; do not publish if implementation is completed here. No local project .git; parent repository unrelated. Renamed workspace boundary updated in AGENTS.md.

Completion: all 21 suites passed without runtime/script errors. New coverage includes 37 campaign checks, 25 boss checks, 17 persistence checks, 21 runner integration checks and four complete real-physics operation/boss playthroughs (all zero damage). Actual-renderer captures of map, relay, checkpoint choice, boss shield/core/final phase, victory and ninth cosmetic inspected. Every edit/runtime artifact confined to breakline via the wrapper.

Review fixes: relay moved from initial jump apex to reachable platform exit (+370); pending choices persist and resume before stage launch; retried runs excluded from clean time/score records; fatal boss trades resolve hostile hits before awarding victory; Warden label positioned below existing HUD. Independent scoped re-review confirmed persistence/ranking/fatal-trade fixes.

Refinement: the final build choice offers Phase Extender (if uninstalled), Core Breaker or Phase Reserve, each with an actual boss effect. Boss starts with one Phase charge, or two for Phase Reserve; Core Breaker deals two exposed-core damage with enforced phase boundaries. All five requested features completed locally, so the conditional GitHub fallback was not used.
