# Replayability UI and progression report

Implemented in `rooftop-pursuit/menu.gd`, `progression.gd`, and `tests/replay_progression.gd`.

- District choices show two deterministic upgrade actions with names, descriptions and the current build. Keyboard navigation follows the existing text-control style. The choice screen has no settings action; gameplay freezing is provided by the runner/director state.
- Pause and results retain the fresh-route actions (`NEW ATTEMPT` / `RUN AGAIN`) and add `RETRY THIS ROUTE`. Results show the recent break reason, best clean section converted from world pixels to metres, next milestone, route seed and wrapped build text. Settings sits in the left action column so build text has room.
- Home shows the next personal goal and selected Pursuit identity, and explains Combat's shooting/three-armor identity. Difficulty selection gives each Pursuit mode a short explanation.
- The original four style indices and 0/1/3/6 challenge requirements remain unchanged. Four new colors unlock through `upper`, `flow20`, `dodge10`, and `combat30`. Requirements remain visible under each color, including locked options. Selection and rendering use the same `is_style_unlocked` predicate.
- `record_mastery` accepts known IDs once. Mastery and best-build dictionaries persist alongside old profile keys. Build records snapshot the upgrade array, retain the score/seed/upgrades per mode, and replace only on a greater score. Temporary upgrades remain director-owned and reset on retry/new runs.
- `break_combo` accepts an optional reason without breaking existing call sites.

## Verification

Godot 4.7.2 commands used the project's console executable with `--headless --path rooftop-pursuit --script`:

- `tests/replay_progression.gd`: 26 checks, **0 failures**. Includes actual disk serialization/load, old profiles, duplicate mastery after reload, complete build metadata, independent Combat records, real keyboard upgrade selection and retry, frozen movement/timers, reset builds and reproducible offers. Follow-up regressions prove the same route seed cannot award permanent challenge credit again, including after disk restore; a distinct seed still awards fresh credit and repeated completed challenges remain DONE in the UI.
- `tests/menu_navigation.gd`: **0 failures**. Existing focus order, settings focus preservation, equipped-color focus and locked-color skipping remain intact.
- `tests/progression.gd`: **0 failures**. Existing scoring/challenge/cosmetic save roundtrip and movement checks remain intact.

An initial sandbox run could not write Godot's user profile/log location; the required escalated engine rerun passed. The first integrated keyboard test exposed a typed-array assignment in the director, reported to and fixed by the runner owner. The next full replay progression run passed.

Follow-up fixes persist rewarded challenge keys as `seed:id`, retaining legacy challenge totals with an empty key dictionary for old profiles. The new farming regression initially failed, then passed after the persistence fix. Profile Settings moved beside Back in the left column to clear the final cosmetic requirement.

## Remaining integration review

Root is running the full suite and rendered screenshot review, including profile, four-upgrade results and upgrade transition layout. No difficulty equivalence is claimed; demanding-but-learnable tuning still needs human playtesting.
