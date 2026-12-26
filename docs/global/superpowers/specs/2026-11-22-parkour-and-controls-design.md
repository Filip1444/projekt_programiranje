# Interactive parkour and custom controls

Status: proposed for user approval. This expands the two features selected by the user; details below are implementation proposals.

## Intent

Give the districts new movement decisions and make the whole game playable with a keyboard, mouse or controller. Preserve the original Signal runner and existing progression.

## Approaches

Recommended: extend the existing deterministic runner simulation with three authored obstacle patterns and centralize controls using Godot input actions. This fits current seeded routes, retry behavior and automated traversal tests.

Alternative: introduce physics bodies and joints for cranes and collapsing geometry. This offers freer motion but requires a movement/collision rewrite and makes exact route retries harder to guarantee. It is outside this proposal.

The user has selected the features but has not yet selected an implementation approach or approved these details.

## Interactive parkour

- Billboard passages: illuminated, clearly marked low-clearance structures in Signal Ward. Hold slide through them; standing causes the usual obstacle penalty. Use the existing slide collision height and preserve its clearance margin.
- Collapsing rooftop panels: cracked, amber-marked sections in the Foundry. A panel starts a visible countdown on first grounded contact, then loses support. Timing must allow a runner at ordinary speed to cross; jumping is another safe response. A slowdown makes lingering dangerous. Phase does not restore lost floor support.
- Moving crane platforms: suspended platforms on optional upper Skybridge routes, with a safe lower route. Platforms move vertically within tested landing/jump limits, support and carry grounded runners, and allow jumping off. Use approach-triggered motion so arrival timing remains learnable after a slowdown.
- Blackout mixes the three patterns. Endless Pursuit and Combat use seeded district-specific patterns after an introductory stretch. Add one suitable set piece to each of the first three operation stages, preserving objective access and extraction; keep the Warden arena clear.
- Keep previews/warnings readable, reserve landing and recovery space, and prevent combat warnings from forcing contradictory responses. Pause stops timers and movement. Same-route retries reset motion, triggers, collapses and rewards exactly. Retire old objects to bound memory.
- Extend Practice with one drill per mechanic, using the actual simulation and specific failure hints. Reward clean completion once per obstacle with style/Flow; no farming through repeated contact.
- Compose visuals from existing pixel-art platform/prop textures with crisp geometric supports, warning lights and cracks. No new external assets are needed. Reduced Motion removes cosmetic motion while retaining actual moving geometry and essential warning indicators.

## Controls and controller support

- Add a Controls page under Settings. Remap gameplay actions independently for keyboard/mouse and controller: jump, slide, fire, reload/retry, Phase, pause and return to menu. Preserve current defaults, including secondary jump/slide/Phase keys and mouse fire.
- Default controller layout: south/A jump; east/B or D-pad down slide; right trigger fire; west/X reload/retry; north/Y Phase; Start pause. Main menu is available through pause. D-pad/left stick navigates menus; south/A confirms and east/B backs out.
- Keep auto-running movement. Handle joypad buttons and trigger axes, including deadzones and edge detection. Held inputs support slide, wall-run assist and firing; button presses support jumps and commands.
- Binding capture shows the action and device being edited. Escape/B cancels; reserve a reliable cancel path. Reject ambiguous duplicates with a clear explanation. Provide Restore Defaults. Only consume the capture input for rebinding, never for gameplay or menu activation.
- Save bindings and vibration level with existing settings, validating malformed or disconnected-device data and retaining defaults where necessary. Device-specific mappings work across standard Godot-supported controllers.
- Automatically switch gameplay hints and Controls labels to the last active input device. Ignore stick drift. Use generic button names with familiar Xbox-style aliases where useful; unplugging a controller leaves keyboard/mouse usable.
- Add vibration settings Off/Low/Medium/High. Brief feedback for hits, Phase activation and important landings; stop on pause, menu transitions and disconnect. Hardware without vibration remains usable.
- Retain menu focus, pause origin and existing keyboard navigation. New pages freeze gameplay and ability timers exactly like Settings.

## Verification

Automate real-simulation tests for crossing, failed responses, carrying/jumping from moving platforms, collapse timing, pause/reset, seeded replay, scoring and bounded cleanup. Extend generation and operation playthrough coverage for the new patterns. Exercise keyboard and synthetic joypad events, analog triggers, held inputs, binding capture/cancel/conflicts/defaults, disk settings round trips, device prompts and disconnect handling. Capture gameplay and Controls screens and inspect readability. Run the full project suite using `scripts/test-game.ps1` through the existing workspace Godot wrapper.

Physical controller vibration and device ergonomics need human hardware testing; automated checks can verify requests and settings behavior.

## Constraints and builder decisions

All writes, screenshots, settings and temporary files remain inside this project. Run Godot only through `py scripts/run-godot.py`. Do not change the external Godot profile. Preserve existing uncommitted runner-removal changes.

The builder chooses exact dimensions, timer values, placements, point rewards, module structure, widget layout and controller deadzone after simulation checks. These choices must preserve the behaviors above. No new weapons, daily challenges or persistent ghosts are included.
