# BREAKLINE — Story mode preparation

Status: implemented on 2026-12-25. This is the original proposal, kept for reference. The chapters have since been replaced by the seven districts of the [story concept](storyconcept.md); the first version differed from this proposal in three ways:

- Five original runners share the story, one per chapter, with Vesper returning for chapters 5 and 7. Signal does not appear.
- Each runner has a fixed ability, so there are no upgrade choices or saved builds between chapters.
- Chapters, dialogue and radio calls live in `rooftop-pursuit/global/story_chapters.gd`, with progress in `story.gd`. The [draft chapter manifest](story-chapters.json) is kept for reference and is not loaded.

## Existing foundations

| Component | Available gameplay and integration point |
|---|---|
| `courier_opening.gd` | First Delivery introduces Signal to a packet delivery for Dispatch. Its five objectives teach gap timing, sliding, wall running, Phase and the Trace drone pursuit. Completion currently produces a practice result. |
| `operation_course.gd` | Three authored districts provide the uplink, power-unit, bridge-key and sentry objectives used in Blackout Operation. Geometry and hazard state are rebuilt for each stage. |
| `campaign.gd` | Manages operation entry, checkpoint seeds, upgrade choices, retries, extraction and boss victories. Blackout checkpoints are stored under `progress.operation.checkpoints`. |
| `warden.gd` | The existing Warden MK-IV boss fight has two attack phases, coolant openings and a victory sequence. |
| `freightline.gd` | Freightline Rush contains an armored transport approach, boarding and a separate boss encounter. Switch supplies radio instructions. |
| `mission_radio.gd` | Dispatch and Switch have portraits, accent colors, timed in-run messages and a debrief flag. Messages advance with gameplay, and the menu can present the final reply on results. |
| `cyber_art.gd` | Signal is the sole playable character. Existing action-specific artwork supports the same movement across story and arcade play. |
| `run_hud.gd` and `route_markers.gd` | The compact status strip presents relevant run metrics and training instructions. Visual marks identify climbable walls, targets and finish points. |
| `runner.gd` | Owns the movement simulation, resets, menu transitions, damage and save dispatch. `start_practice()`, `start_operation()` and `begin_operation_stage()` are the current finite-mission entry points. |
| `progression.gd` | Restores and saves profile, operation records, checkpoints, skill rewards and daily history through ConfigFile. The game's local save file is `user://progress.cfg`. |

The grappling hook introduces a further movement skill for a future authored chapter. Its practice route can inform the timing and geometry of the story route.

## Proposed narrative and chapter progression

Signal carries a packet for an underground courier network. The delivery exposes an opportunity to disrupt the city's security network. Dispatch guides the rooftop relay work, and Switch supplies intelligence about the security transport. The final chapter resolves the operation at the Warden installation.

| Chapter | Playable objective | Proposed story beat |
|---|---|---|
| 1 — First Delivery | Reuse the opening's five movement objectives and final pursuit. | The packet reaches Dispatch's relay. The courier is offered a larger mission. |
| 2 — Sky Crossing | Author a short rooftop route with a telegraphed grapple lesson, a generous practice swing and a timed release across a second crossing. | Dispatch provides a route over a blocked sector. |
| 3 — Signal Ward | Link three uplinks and extract. Introduce armed combat before the first mandatory shooting objective. | The courier accesses the district's control network. |
| 4 — The Foundry | Destroy the three power units, navigate the machinery and extract. | The courier weakens security infrastructure. |
| 5 — Freightline Rush | Board the transport, exploit the engine's openings and defeat it. | Switch coordinates interception of a security shipment. The recovered intelligence points to Skybridge. |
| 6 — Skybridge | Collect two high-route bridge keys, destroy two sentries and extract. | The courier opens access to the Warden installation. |
| 7 — Warden | Defeat both phases of the existing boss and reach the debrief. | Dispatch confirms the network disruption, giving the playable story a clear ending. |

Chapter 2 needs new authored terrain. Start with the grapple drill's proven launch window and deck dimensions. Provide a forgiving lower route or a short retry point, and avoid placing a required key near the swing until landing is reliable. Chapters 3–7 adapt existing courses, combat encounters and boss arenas. Keep story dialogue brief during movement and place major revelations in intermission screens. The proposed narrative uses the existing characters and adds no confirmed lore until approved.

## Player experience

- Add a **Story** entry to the home menu with **Continue**, **New Story**, and **Chapter Select**. New players begin at First Delivery. The chapter screen identifies the current objective and the next available chapter.
- A new story starts from chapter one and unlocks each successive chapter after its objectives and extraction are complete. Confirm before resetting existing story progress.
- Continue resumes the last chapter entry checkpoint or a saved intermission. Completed chapters can be replayed with the checkpoint kit from their first entry. Preserve the active story's Continue target and checkpoint snapshots during replay.
- Show one concise briefing and a debrief per chapter. The player can advance the debrief with keyboard, mouse or controller.
- Retry restores the stored chapter layout, build and fresh health, ammunition, Phase and grapple state. Failure keeps prior chapter completion.
- Respect the existing remappable controls, accessibility options and pause behavior. Use visual route cues and concise contextual instructions with active binding captions, and retain the clear timed-release cue for the grapple lesson.
- Preserve the independent First Delivery, Practice, Endless, Daily and Operation Map entry points. Signal carries the story throughout all seven chapters.

## Technical approach

### 1. Chapter data and controller

Create `story.gd` as a RefCounted controller and `story_chapters.gd` as chapter metadata. Use the seven stable chapter IDs in the declared order. Each chapter declares the title, objective text, setup type, optional operation stage, fixed or derived seed, briefing, debrief and next chapter ID. Keep transient encounter state in the existing course controllers.

Add these controller entry points.

- `begin_new() -> void` creates the story at the first chapter.
- `start_chapter(id: String) -> bool` validates chapter access and loads its checkpoint before calling shared runner setup.
- `retry() -> void` reconstructs the active chapter from its entry checkpoint.
- `complete_chapter() -> bool` records a successful objective completion once and displays the debrief.
- `continue_story() -> void` launches the unlocked next chapter or returns to the completed story menu.
- `leave() -> void` clears the temporary story context.

Track the story as an explicit run context alongside the current mode controllers. Story completion must be called only after the actual objective and survival conditions are satisfied. Guard against duplicate victory calls and repeated rewards after a retry.

### 2. Integrate with existing missions

- Extract reusable First Delivery setup and success handling from the practice-specific result branch in `courier_opening.gd`. The tutorial can still use its existing step counter and pursuit behavior.
- Build Sky Crossing from `sky_crossings.gd` and the real grappling hook simulation. Keep story anchors in authored geometry and reset them through the shared run reset.
- Reuse `operation_course.gd` for Ward, Foundry and Skybridge. Route chapter extraction to the story intermission. Map the existing Warden and transport victories through a shared completion outcome.
- Before enabling Story, decouple operation checkpoint reads and writes in `campaign.gd` from the standalone operation profile. Its current `start()`, `update()`, `choose_upgrade()`, `retry()`, `boss_victory()` and `transport_victory()` methods update that profile directly. Introduce a story-specific checkpoint and result adapter at these points. Use the existing operation paths as regression coverage.
- Store the temporary upgrade kit at each chapter boundary. Reuse the movement upgrade choices after Ward and Foundry and the boss-specific choice before Warden. Keep pending choices deterministic and save the selected build before launching the next chapter.
- Route story failures, pause actions and results through the story controller in `runner.gd`. Update `show_menu()`, `restart_run()`, `end_run()`, `current_record_id()`, `save_best()` and other mode entry points to handle story context. A completed story chapter is recorded in story progress. Arcade medals, daily times, standalone operation wins and contracts retain their own eligibility rules.

### 3. Persistence and migration

Add `[story]` to the existing ConfigFile and implement story-specific restore/save helpers in `progression.gd`. Proposed saved fields:

| Field | Type and purpose |
|---|---|
| `version` | Integer schema version, initially 1. |
| `completed` | Dictionary of known chapter IDs mapped to true. |
| `current_chapter` | String ID of the Continue target. |
| `intermission` | Boolean identifying a pending debrief or upgrade choice. |
| `checkpoints` | Dictionary keyed by chapter ID, containing a positive seed, validated upgrade IDs and deterministic pending offers when applicable. |

Use the chapter table to derive unlock state. Maintain a contiguous completed prefix, and validate seeds, IDs, field types and upgrade lists before loading. Missing story data initializes chapter one. Invalid or unknown fields fall back to the earliest valid unlocked checkpoint while retaining valid profile data. Use the existing ConfigFile save flow and the `persist_records` guard for tests.

Save when a chapter starts, succeeds, or an upgrade is chosen. Persist the intermission before presenting its UI. Exiting a mission mid-run resumes its entry checkpoint. Keep the saved difficulty preference separate from temporary story combat difficulty. During a completed chapter replay, use its entry checkpoint as a temporary copy and return to Chapter Select after completion.

### 4. Menus and dialogue

- Add story screens and navigation branches in `menu.gd`, including keyboard and controller focus handling. Provide clear lock reasons for future chapters and return paths from Settings, Pause and Results.
- Reuse `mission_radio.gd` portraits and drawing. Add chapter-specific trigger IDs to avoid repeated or overlapping messages. Enqueue important calls at fixed objective milestones and reset trigger state on chapter retry.
- Keep debrief text visible until manually advanced. Allow the radio timer to freeze with the rest of the simulation during pause and intermissions. Check message length against the 1280 × 720 game layout with increased HUD text size.

## Implementation sequence

1. Establish story metadata and versioned save/restore with unit tests.
2. Wire Story navigation, Continue, Retry and completion through First Delivery. Verify a restart can resume the saved chapter.
3. Implement and playtest Sky Crossing as an authored route with the real grappling hook.
4. Add the operation result/checkpoint adapter and connect Ward, Foundry, Freightline, Skybridge and Warden in order.
5. Add radio briefings, debriefs, end-of-story screen and chapter replay.
6. Run targeted tests, full regression tests and an actual-renderer review of the Story menu, briefings, grapple chapter, intermissions and ending.

Suggested first milestone is a working First Delivery → Sky Crossing progression and persistent Continue state. This establishes the controller and movement integration before adapting all five combat chapters.

## Acceptance tests

Proposed new suites are `tests/story_progress.gd`, `tests/story_integration.gd` and `tests/story_playthrough.gd`. Add them to `scripts/test-game.ps1` when story mode is implemented.

- A legacy save without `[story]` retains all existing profile fields and starts at First Delivery.
- A real ConfigFile round trip restores unlocked chapters, seed, build and any pending intermission. Malformed IDs and checkpoint entries recover safely.
- A locked chapter cannot launch. Success advances one chapter exactly once, and failure or a fatal final frame leaves the next chapter locked.
- Continue, early menu exit, Retry and chapter replay rebuild the intended route with clean encounter, health and grapple state. Replaying a completed chapter preserves the main story's current chapter, progress and stored checkpoints.
- Finishing a chapter or replaying one never overwrites standalone operation checkpoints, performance records or contracts. Switching to an arcade mode clears story runtime state.
- A clean simulation can complete the grapple lesson and each existing combat objective with the movement controls. A lower route and failed swing permit clear recovery.
- Radio event timing follows the simulation, and debrief dialogue remains on the result screen. A retry or new mode clears the old radio state.
- Every chapter and action is accessible using keyboard and controller, including navigation from pause, Settings and intermission.
- The final Warden success creates a completed story with all chapters accessible, and Continue presents the ending or completed chapter menu.

Use the existing wrapper to invoke Godot and contain runtime data within the workspace.

```powershell
py scripts/run-godot.py --headless --path rooftop-pursuit --script tests/story_progress.gd
py scripts/run-godot.py --headless --path rooftop-pursuit --script tests/story_integration.gd
py scripts/run-godot.py --headless --path rooftop-pursuit --script tests/story_playthrough.gd
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test-game.ps1
```

The three individual story commands become applicable when those proposed test scripts exist.
