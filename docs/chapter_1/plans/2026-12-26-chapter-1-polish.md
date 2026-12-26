# Chapter 1 Polish Implementation Plan

> **For agentic workers** — REQUIRED SUB-SKILL — Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Work independently. This document proposes changes for review. It does not authorize implementation, commits or release.

**Goal** — Make a first-time player feel clever when they beat a Governor, attached to the person they just played, and ready to make Switch’s last decision without the developer in the room.

**Architecture** — Keep the hand-built routes, district-owned bosses and separate post-boss objectives. Put corrections in the smallest owning script, derive visual cues from the same state that judges the input, and keep experimental rules local to one fight. Check the shared movement and presentation code against both Story and Run.

**Tech stack** — Godot 4.7.2, GDScript, GL Compatibility, 1280 × 720 reference canvas, Python art generators, PowerShell test runner.

**Spec** — [Current story and continuity](../../global/breakline-story.md) · [Project overview](../../../README.md) · [Printable playtest sheet](2026-12-26-chapter-1-playtest.md). The design recommendations below are my judgment for this beta. The thresholds are proposed decision aids, not measured player outcomes.

**Progress** — Passes A to D are built and the checks of pass E that need no people are done. The parts that need real players are open. See [the results so far](2026-12-26-chapter-1-results.md).

## Global constraints

- Chapter 1 has seven districts. Keep auto-forward movement. The player's attention belongs on threats, targets, timing and the story.
- Keep parrying for Chapter 2. Keep Dispatch’s playable identity and Malachi Reeve reveal there too. Preserve Chapter 1’s six character entrances and Dispatch’s presence over radio.
- Preserve keyboard, mouse, controller, remapping, slide toggle, reduced motion, high contrast, flash and shake settings. A required signal must survive muted audio.
- Keep existing saves, best ranks, unlocks and Run behavior compatible. No new required input, permanent tutorial overlay or blanket speed increase in this pass.
- Retain the current courier proportions and distinct complex portraits. Make source-art changes reproducible. Preserve attribution. Music selection and composition stay with the creator.
- Keep all work, test profiles, captures and logs inside the project. Invoke Godot only through `py scripts/run-godot.py` or the project test runner. Preserve existing edits and playtest artifacts.

## Review focus

1. A player attaches to the hook, mistimes release and never receives help again. Check attachment, release and landing separately in **03**.
2. A remapped toggle-slide player reads a hold prompt or carries a latch across a transition. Check **01**, **05**, **07** and **08**.
3. A phase-two retry skips the only explanation of prediction. Check **08** with a direct checkpoint start.
4. A beautifully staged portrait becomes illegible at running speed or under the largest HUD. Check **04** and **09** in motion.
5. A quit between victory, story and rank either skips the payoff or charges an unexpected retry. Check **11**, including the finale’s different order.

---

## My call on the beta

**Spend the first week on what the player can understand in a single attempt.** GANTRY already has the bones of the signature fight you described. The player pulls on a structure Tether built. Make them feel the exact instant their action strains that structure. The bigger creative opportunity is WARDEN. A player should describe that fight as disobeying a command, while CRUCIBLE should feel like dismantling an industrial machine under pressure.

The biggest pacing risk is the repetition of *when* things happen. Five approaches last almost exactly 95 seconds in a clean run. Each individual route can be good and still leave a player expecting the next boss at the same moment. Start with one change in the middle of the chapter. Keep a familiar opening and let the finale run long if people are invested.

**What I would defend in a cut meeting** — the cake and forgotten joke, Hush allowing Cinder to sit nearby, the bridge names, the Archive’s quieter memory test, and the fact that the final meaningful input is to let go. These moments make the cast feel like people. Give them enough room to land before spending time on another attack pattern.

### What the current build tells us

One deterministic headless run used `tests/story_bot.gd` and each district bot at 60 simulation steps per second. It advanced past dialogue screens, disabled persistence, sound and motion effects, and counted running frames by gameplay state. Boss time includes scripted transitions. Figures are rounded independently. This measures structure, never first-time difficulty or real reading speed.

| District | Approach | Governor / H.E.X.A | Objective | Door | Total, approx. |
|---|---:|---:|---:|---:|---:|
| Lowline | 95.4 s | 52.7 s | 43.4 s | — | 3m 12s |
| Span | 90.4 s | 51.8 s | 36.8 s | — | 2m 59s |
| Signal Ward | 95.4 s | 69.7 s | 32.3 s | — | 3m 17s |
| Foundry | 95.4 s | 57.9 s | 38.1 s | — | 3m 11s |
| Archive | 95.4 s | 60.3 s | 58.9 s | — | 3m 35s |
| Skybridge | 95.4 s | 75.9 s | 30.7 s | — | 3m 22s |
| Blackout | 93.5 s | 187.4 s | 33.2 s | 13.9 s | 5m 28s |

About **25m 04s** of active play. Approaches account for 11m 01s, bosses about 9m 16s, objectives about 4m 33s and the door about 14s. Blackout’s boss alone takes a little longer than the entire Span. A minute saved on confusing retries there is worth more to me than another minute of new content.

The existing story playthrough log separately records seven clears and 49/49 pickups. Neither source says how long a buyer will play. The timing probe completed with exit code 0 and a Godot root-certificate-store error in this environment. It was an exploratory measurement, not a clean regression-suite result.

**How to repeat the measurement** — In a temporary project-local diagnostic or the story test harness, classify each pre-step running frame as door for Blackout’s `door/again/out` modes, otherwise objective when `last != null`, boss when `in_boss()`, otherwise approach. Advance the matching bot once. After each step, track changes to `radio.message`, its initial remaining time, and frames while running with positive remaining time and a visible HUD. Divide frame counts by 60. Record the build and compare the same route. A rendered capture is still necessary to judge overlap, fades and reading.

### How I’d spend the time

Effort is a rough solo estimate including local testing. Art iteration, tester availability and unresolved defects can change it. Work in order within a pass. Stop when the exit condition holds.

| Pass | Time allowance | Work | Condition to move on |
|---|---|---|---|
| A · Correct the obvious problems | 1–2 days | Baseline, 01, 08’s prediction message, 11’s save smoke test | Instructions match actual controls, critical teaching survives restart, progress is safe |
| B · Make the opening sell the game | 2–4 days | 02, 03 feedback version, first blind sessions | A new player understands TRACE and can explain why a bolt came out |
| C · Give the middle its own rhythm | 3–5 days | 04–07, 10. Pick the most repeated problem first | Players can distinguish the two gun fights and remember a story beat from each half |
| D · Protect the ending and presentation | 2–4 days | Rest of 08, 09, 11 | A complete playthrough works with audio muted and alternate controls. The ending gets understood |
| E · Decide and freeze | 1–2 days plus sessions | 12 and a fresh retest | No unresolved blockers. Write down what moves to Chapter 2 |

**If you only have five working days** — use one on controls and prediction, one on the first 90 seconds and TRACE, one on GANTRY feedback, one on watching people play, and one fixing the most repeated failure and checking saves. Cut the alternate damage model, WARDEN bonus, extra art and route edits first. Never spend the last day starting a redesign.

### File map and execution rules

The files have since been sorted into `global/` and `chapter_1/`; the names are the same. Paths below start in [the Godot project](../../../rooftop-pursuit/) unless marked as repository paths. A listed file is a place to inspect. Edit only the files needed for the chosen change.

| Responsibility | Existing owners | Regression coverage |
|---|---|---|
| Movement and input | `runner.gd`, `runner_body.gd`, `controls.gd`, `parkour.gd`, `grapple.gd`, `gunplay.gd` | `tests/parkour.gd`, `tests/grapple.gd`, `tests/gunplay.gd`, `tests/combat_balance.gd` |
| Learning, HUD, presentation | `move_cues.gd`, `district.gd`, `route_markers.gd`, `run_hud.gd`, `run_view.gd`, `combat_fx.gd` | `tests/hud.gd`, `tests/ui_motion.gd`, `tests/window.gd` |
| Encounters and aftermath | `districts/<id>.gd`, `objectives/<id>.gd`, `objectives/third.gd`, `set_pieces.gd` | Matching `tests/<id>.gd`, `tests/bots/<id>.gd`, `tests/objectives.gd`, `tests/set_pieces.gd` |
| Story and continuity | `story.gd`, `mission_radio.gd`, `level_run.gd`, `cutscene.gd`, `cutscene_scripts.gd`, `introduction.gd`, `chapter_end.gd` | `tests/radio.gd`, `tests/story_playthrough.gd`, `tests/cutscenes.gd` |
| Records and navigation | `rank.gd`, `save_store.gd`, `story_screens.gd`, `menu.gd`, `menu_action.gd` | `tests/rank.gd`, `tests/story_progress.gd`, `tests/save_store.gd`, `tests/menu_navigation.gd` |

For behavior changes, add the smallest reproducing check to the named suite, run it against the current build and record the failure first. Make the smallest change and rerun. For visual judgments, capture the same action before and after with identical settings. If the check already passes and people understand the interaction, close the item without adding anything. Review each pass independently. Never weaken a bot assertion to accommodate a regression.

---

## 01 · Make the game tell the truth about controls

**Priority** — Fix first. **Owners** — `objectives/foundry.gd::hint()`, `district.gd::hint()` and `slide_words()`, `move_cues.gd`, `controls.gd`. **Suites** — `objectives,hud,menu_navigation,foundry`.

- [x] Reproduce the confirmed mismatch. Enable toggle slide, approach a low wheel in BLEED THE FURNACE and pause before it passes. The current line always says “Hold”. Repeat with an alternate binding and a controller.
- [x] Add cases in `tests/objectives.gd` for a low wheel in sight under both input modes. Check the fully resolved district hint. Verify that high, standing and out-of-range hints remain unchanged.
- [x] Branch on `game.controls.toggle_slide` inside the low-wheel case. Proposed copy is “Low wheel. Tap {slide}, then {fire}.” or “Low wheel. Hold {slide}, then {fire}.” Keep substitution in `district.gd`. When already sliding, prefer “Low wheel. Shoot with {fire}.” so toggle players do not stand up by following instructions.
- [x] Audit every story instruction with a physical verb. Compare the controls screen, pause hint, action icon and actual binding for jump, slide, grapple, fire and Hush’s ability. Check both device directions after switching input during pause.
- [x] Test a long key name, mouse binding and controller trigger with the largest HUD. If a line clips, shorten the sentence first. Keep the action and key together.
- [x] Pause during a jump, active grapple, slide and reload. Resume after focus loss and controller disconnect. Verify the existing resume hold gives control back without a simulated shot, unexpected jump or detached cable.

**Done when** — Every device can act on its current instruction once, without translating a default key or reversing a toggle. Document any remaining contradiction with the district and state where it appears.

## 02 · Lowline / Vesper / TRACE — make the first minute teach itself

**Priority** — Core. **Owners** — `districts/lowline.gd`, `objectives/lowline.gd`, `move_cues.gd`, `runner_body.gd`, `district.gd`. **Suites** — `lowline,hud,parkour,set_pieces,objectives`.

- [ ] Record the opening without skipping. At 345 px/s, 430 px of cue distance is roughly 1.25 seconds. The radio at x=130 competes with the stall at 700, laundry at 1300 and gap at 1900. Watch whether eyes go to the line or to the obstacle. Log the first missed input and whether the player remembers what a parcel over a door means.
- [ ] If the line repeatedly costs a hit, keep the first obstacle in place and try splitting the information. Let the parcel and waiting recipient convey the connection, then land the spoken detail in the first verified quiet interval. Check Mabel’s line at 6350 before moving anything later.
- [x] At the awning around 3500 and wall around 5400, show the next contact surface, then remove the mark after a clean interaction. On a retry, restore help for the thing the player failed. Avoid keeping five icons above Vesper.
- [x] For TRACE’s first charge, visually connect the boss, Vesper and the breakable sign. Try a short pre-impact shudder in that sign. When Vesper ducks, let TRACE visibly crumple it and lose a plate on contact. Do the same cause-and-effect check for jumping the wire and using the awning at the tower.
- [x] Preserve the camera reversal that puts Vesper near screen x=820 for the chase. Review a capture at the transition. Make sure a player looking at the usual x=340 position can reacquire her before the first warning. Test reduced motion separately.
- [x] Verify QUICK FEET’s claim of less than half the recovery time. Compare an identical ordinary stumble and an identical district hit with and without the perk. The district has its own 0.24 s stumble path. If Story gains no advantage there, narrow the copy to the cases where it works or deliberately give the perk a Story effect after testing. Avoid changing universal recovery to make the description true.
- [ ] In OUTRUN THE SWEEP, watch one missed and one successful awning. The pursuing light should visibly gain or lose ground immediately. Check that the market shutter reads as safety before it closes.

**Done when** — After the first successful crash a fresh player can explain what they did to TRACE. A later miss prompts a different attempt. Keep the five plates and current warning length unless observation shows a specific failure.

## 03 · Span / Tether / GANTRY — make this the signature encounter

**Priority** — Core feedback pass, optional rule change. **Owners** — `districts/span.gd::offer_hook()`, `update_boss()` and `_pull_bolt()`, `grapple.gd::release()` and `after_move()`, `move_cues.gd`, `objectives/span.gd`. **Suites** — `span,grapple,objectives,blackout,expansion_movement,endless_modes`.

**My recommendation** — Make the grapple unmistakably Tether’s specialty in Story. Give their cable a recognizable winch housing, a consistent sound and a distinctive braced pulling pose. Use the same visual language when Switch takes Tether’s form. Keep the existing binding, Tether’s extra reach and shared Run traversal. The player already has the motor skill you want. Let that skill hurt a boss.

**Current contract** — The cable catches within reach, a manual release becomes valid at 0.55 radians, automatic release at 1.28 radians fails the timing check, and the landing must reach the raised deck between 165 and 475 px beyond the hook at y=420. The hook’s `scored` flag drives the bolt removal. The first-time action cue currently treats attachment as learned. It is possible to learn how to grab and still have no idea how to score.

### A · Ship candidate using the existing rules

- [ ] Record one clean swing and four intentional failures at a traversal anchor and GANTRY’s hook. Include a controller-trigger release. Test a pause at the first valid frame.
- [x] Distinguish “knows the grapple button” from “completed a scored swing” in the cue logic. Keep the grab prompt suppressed while attached. On the next safe offer after an unsuccessful swing, repeat only the missed instruction. Prefer existing completion state over adding a saved tutorial flag.
- [x] Use the first safe anchor as a lesson. On attach, tauten the line. On the first `can_release` frame, align the existing RELEASE cue with a closing notch on the winch and a single click. On a correct release, let the targeted bolt twist and stretch its seam. On landing, snap the seam, drop one armor segment and settle the machinery.
- [x] Preview the landing deck with a thin matching edge while the hook is live. Once airborne, leave the deck readable and remove the release instruction. Keep particles behind the runner. Reduced motion should communicate all three states through distinct shapes.
- [x] Stage the four bolts as one escalation. First, frame the target clearly. Second, let the player handle the existing rivet. Third, show one side of the jib sagging. Fourth, show exactly which remaining connection is holding it together. Keep the authored attack timings during this comparison.
- [x] Tie the success back to the people who built the bridge. Keep Tether’s recognition of the bolts and the welds and knots in the aftermath. In TIE DOWN THE SPAN, make the five clean landings visibly secure successive parts of the bridge. Reuse the established landing cue.

| What happened | What to show on that attempt | What to teach next time | Armor change in A |
|---|---|---|---:|
| Missed the hook | Hook goes by untouched | Hold the bound grapple input near it | 0 |
| Released early | Cable falls slack before the notch | Wait for RELEASE | 0 |
| Held through automatic release | Clutch slips, notch passes | Let go when the notch closes | 0 |
| Timed release, missed deck | Bolt strains then settles, deck edge stays visible | Land on the marked deck | 0 |
| Timed release, clean landing | Bolt comes free, machine recoils | Retire the extra help | 1 |

- [x] Extend `tests/grapple.gd` and `tests/span.gd` for the five rows, one frame either side of valid release, repeated landing updates, retried offers and the fourth bolt. Verify one armor decrement per hook, no false success on auto-release and no leftover cue on restart.
- [ ] Watch three fresh attempts before tuning. Ask “What actually pulled the bolt out?” If the same misconception occurs independently twice, review the recording before moving the window. If players give the right answer but consistently miss by a few frames, compare release timing across keyboard and trigger first.

### B · Optional experiment if the landing requirement still feels arbitrary

- [ ] Change only GANTRY’s offered hook. On the **first valid manual release**, remove one bolt immediately. The landing remains the traversal payoff. A miss cannot restore a bolt already shown as broken. Keep automatic and early releases invalid.
- [ ] If needed, add a transient per-anchor field `accurate_release`, set only inside `grapple.gd::release()` for an accurate, manual release. Have Span consume it once using an offer-local `bolt_pulled` guard. Separate damage from starting the next attack. Never award again on `hook.scored`.
- [ ] Hold progression until Tether reaches safe footing or the existing recovery path completes. Test the final release above the deck, a missed deck, a restart in flight and repeated physics frames. Confirm no airborne cut to the objective and no stalled phase.
- [ ] Preserve the clean-deck requirement in TIE DOWN THE SPAN, Blackout and Run. Give the objective an explicit landing brief if B survives. Test whether a player who learned B now struggles with the objective.
- [ ] Compare different fresh players on A and B. Prefer A on a tie. Keep B only if people explain the interaction more reliably, feel in control of the damage and still understand the next five swings. Remove the losing branch before the beta ships.

## 04 · Signal Ward / Hush / REGISTRAR — trust motion, test the edge cases

**Priority** — Core visual check. **Owners** — `districts/signal_ward.gd`, `objectives/signal_ward.gd`, `runner_art.gd`, `run_view.gd`. **Suites** — `signal_ward,characters,hud,ui_motion,objectives`.

- [ ] Test the current redesign in motion first. Record a bright block, a dark façade, an active Entanglement, a landing and a sequence with multiple recorded copies. Watch at normal speed and small window size. Hush’s stable screen position against moving scenery is a real aid. The hard case is identifying her feet and posture among copies.
- [ ] Ask a player to point out a moment they lost Hush, then watch the preceding second. If jumps become hard to judge, try a short ground contact mark or a local reduction in background brightness behind the lower body. If copies cause confusion, change their edge pattern or trailing frames. Avoid a permanent glowing outline unless the smaller treatments fail.
- [x] REGISTRAR records real poses. Let the scan visibly take a sample, then let the first copy repeat a recognizable pose. Review the 0.9 s scan and 1.15 s copy cadence together. Give the original and the copy different silhouettes at the moment of overlap, even in grayscale.
- [x] Show the difference between ability ready, active and recharging in the existing indicator. Verify a player who activates early can tell when to try again. Check the longer active window against the normal one and the objective’s shorter wait separately.
- [x] WALK THEM OUT should feel like finding people. Let each rescued silhouette resolve briefly into a person and move clear of the next trail. Test the start recharge, the seven-second wait cap, airborne rescues and the eighteenth rescue. Make sure a missed person never looks like a hit on Hush.
- [ ] Protect the handoff. Keep the space after Hush’s accusation and the packet on the ground. Check that Cinder picking it up alone reads as a consequence. Avoid explaining away the conflict immediately.

**Done when** — A player identifies the real Hush through a full copy sequence, knows when they can phase again and can explain why the handoff felt different. If the current visuals pass, keep them.

## 05 · Foundry / Cinder / CRUCIBLE — build pressure through the machinery

**Priority** — Core first armed district. **Owners** — `districts/foundry.gd`, `objectives/foundry.gd`, `gunplay.gd`, `combat_fx.gd`, `run_hud.gd`. **Suites** — `foundry,gunplay,combat,hud,objectives`.

- [ ] Watch the first six shots. Check that the player understands empty-magazine auto-reload, can see the 1.5 s recovery and recognizes when a shot is ready again. Test holding fire, repeated taps and arriving at a target with one round left.
- [x] Give a valid target a consistent mechanical detail, such as a small exposed fastening, shared by early targets, coolant tanks and wheels. Show an armored impact as a short ricochet. A damaging hit leaves a lasting mark. Keep both legible with sparks and shake disabled.
- [x] Strengthen the machine’s sequence. Tank one vents through one pipe. Tank two bends the casing. Tank three exposes the fire. Use three small physical cracks or shutters to show the three hits in each of the two core stages. During a closed period preserve the damage already dealt.
- [x] Test zero, one, two and three hits in a 2.5 s opening. Force a reload just as it opens. The next opening must preserve partial progress. Check that one projectile cannot count against a tank and core together and that held fire cannot skip a stage transition.
- [x] In BLEED THE FURNACE, connect each of the ten wheel hits to the pressure gauge. The current hit vents 12, a miss adds 8, a bump adds 5 and the rise changes after four successes. Show a downward kick on a vent and an upward kick on a miss. Keep the gauge in one location. Avoid another bar.
- [ ] Check the first low wheel in both slide modes after **01**. Record a pressure failure and ask what caused it. If people understand the cause but cannot recover after one mistake, test one gentler pressure step before moving multiple wheels.
- [ ] Let Cinder’s noisy presentation give way to a quiet handoff. Keep effects clear of her expression in the aftermath. The audience should remember her reaction to Hush as well as the furnace.

**Done when** — Players describe shooting out the cooling system, can identify an empty gun without pausing, and know how to bring pressure back down. Leave the six-round magazine and firing cadence alone unless a specific required sequence proves unfair.

## 06 · Archive / Vesper / REDACTOR — give the player a change of rhythm

**Priority** — Core readability, conditional route edit. **Owners** — `districts/archive.gd`, `objectives/archive.gd`, `redaction.gd`, `story.gd`. **Suites** — `archive,objectives,radio,story_progress,cutscenes`.

- [ ] Vesper is returning. Use the freight movement and lamps as a recognition beat. Watch for a long stretch that repeats Lowline’s introductory skills without a new choice. If two people identify the same stretch, replace one repeated obstacle pair with a quiet view of the records or a freight transition. Keep the checkpoint and pickup reachable.
- [x] For REDACTOR, preserve the silent visual memory challenge. Show the first two-item pattern with unmistakable order, then inspect each three-item pattern. Keep a stable spatial reference during blackout. A miss should reveal the missed position briefly before that pattern repeats. Never solve the next pattern for the player.
- [x] Verify all four plates, a wrong input on the last item, a correct retry, pause during blackout and reduced flash. Ensure required information exists in shape or position even if all color and audio cues are removed.
- [ ] During THE BLACK FILE, test the 1.7 s name exposure with people who do not know the cast. Check upper letter by jump and lower by staying down. If the first choice repeatedly causes confusion, lengthen only the first demonstration or keep the two input icons beside their options until the first answer.
- [ ] Run the minimum three-name path and the full seven-name path. Read Oren, Mabel, Ines, Tomas, Edith, Toby and Naomi back against their earlier appearances. Check any partial completion between those endpoints. Make the shorter route feel complete and preserve the extra meaning of collecting all seven.
- [ ] Review Dispatch’s admission without the next chapter’s context. The player should understand what he did and why it matters to this crew. Keep his full identity, backstory expansion and playable entrance for Chapter 2. Check the cracked-case line at the exit against the next transition.

**Done when** — A fresh player explains the difference between remembering an attack and restoring a name. They can finish the chapter without the optional file and recognize the people behind it on replay.

## 07 · Skybridge / Parity / WARDEN — make disobedience the weapon

**Priority** — Highest-value creative polish after GANTRY. **Owners** — `districts/skybridge.gd::update_boss()`, `_next()` and `_hit_core()`, `objectives/skybridge.gd`, `cutscene_scripts.gd`. **Suites** — `skybridge,gunplay,objectives,cutscenes`.

The risk here is a player summarizing two fights as “dodge until a door opens, then hold fire.” CRUCIBLE gets heat, valves and pressure. WARDEN gets authority, forced movement and refusal. Its existing COME HOME attack is the best place to spend the animation budget.

- [ ] Protect the reunion before combat. Hold on Hush’s invitation to sit, Parity’s literal reply to the joke and Switch’s promised slice. Check Tether’s unfinished thought and the freeze at ordinary reading speed. Avoid extra lines between the setup and the interruption.
- [x] Establish Parity’s plating on the first absorbed hit. Use a short visible shell break and remove the intact-shell mark. Verify the player can distinguish that from spending a strike, especially with effects muted.
- [x] Use gate locks to establish the light and shape seen in the ribs. During the first three plates, let the shield visibly deteriorate. At three remaining, give the falling shield its own clean silhouette and avoid new instructions covering the change.
- [x] For COME HOME, show a line pulling from Parity toward WARDEN during the existing one-second warning. During the one-second pull, bracing low should make that line strain and snap back into the lock. A failed resist should visibly drag the armor forward. Tie this to the actual high-lane collision test. Respect toggle slide and reduced motion.
- [x] First build this as visual feedback only. Keep four core hits, partial progress, the 2.4 s opening and all six plates. Test crouching before the warning, during it, halfway through the pull and through the whole pull. An absorbed hit must never masquerade as a perfect resist.
- [ ] **Optional if the fights still blur together** — try awarding one core hit on the next opening for an uninterrupted clean resist. Cap it at one per opening and keep at least one shot necessary. Clear it on death, restart and phase exit. Compare with the visuals-only version. Discard if it encourages holding slide throughout the fight or obscures the shooting rule. No new parry input or narrow perfect window.
- [x] In BRING THEM HOME, watch a lock break, a follower join, movement copy through a jump and a stumble losing the last follower. Ensure six rescued people are countable, the last loss is clear and a recovery is possible. Keep followers from masking the next target.

**Done when** — Without offering boss names, ask the player to describe the two gun fights and what Parity did when ordered home. If they describe different actions, leave the bonus mechanic out.

## 08 · Blackout / Switch / H.E.X.A — make the longest fight understandable and the ending quiet

**Priority** — Prediction timing first, then full ending review. **Owners** — `districts/blackout.gd`, `hexa_show.gd`, `objectives/blackout.gd`, `mission_radio.gd`, `story.gd`, `chapter_end.gd`. **Suites** — `blackout,radio,story_playthrough,story_progress,objectives,cutscenes`.

### 08a · Repair the prediction lesson

The timing pass observed 81 message spans. Six had over 0.10 s less HUD-eligible time than their initial timer. HUD eligibility is an upper bound on readable time. Some interruptions are desirable.

| Moment | Eligible / assigned | Editorial call |
|---|---:|---|
| Lowline, TRACE knows Vesper | 5.37 / 5.65 s | Inspect the camera handoff. Leave it if readable |
| Archive, case cracked and glowing | 4.18 / 5.00 s | Check whether the player catches the light before the cut |
| Switch explains the last move | 3.00 / 4.50 s | First change to test. The next phase line replaces it |
| H.E.X.A explains unanimity | 4.70 / 4.85 s | Preserve the key word and vote sequence |
| Switch still says no | 4.28 / 4.50 s | Check the last word survives the transition |
| Vesper says there is room | 1.88 / 4.50 s | Keep the interruption if Switch’s reply is understood |

- [x] In `tests/blackout.gd` trace the sixth side breaking, `_update_change()`, the rising body, the second checkpoint and the first `_guess()`. Record message text, visibility and remaining time at each boundary. Repeat starting directly at the second checkpoint.
- [x] Move the existing Switch line out of the `done = 6` collision with “Six sides were never the point.” Find a quiet, HUD-visible stretch ahead of the first prediction after the phase speech. Aim for the existing 4.5 s budget. Trigger from the same phase-two round path used by a retry and remove the old trigger.
- [x] If that interval cannot fit, use the shorter “It predicts your last move. Change it.” and the existing contextual pause hint. Show a small ghost of the remembered jump or slide when the prediction starts. Do not cover the current threat or give away every answer.
- [x] Verify one explanation per relevant attempt, no stale line crossing into the vote, no trigger on a later objective restart and no long global queue. A missed prediction should leave a player able to say what they repeated.
- [x] Test both last moves, the fallback when the answer history is empty, the 1.4 s warning, a failed guess followed by recovery, and the final two consecutive surprises. On the final pair, show one broken piece staying cracked after the first success. Clear that progress visibly on failure.

### 08b · Avoid exhausting the player before the choice

- [x] Watch the first six sides as a recap of learned abilities. Check the first actionable frame after each form change. The incoming silhouette, target and needed input should agree. Prioritize a clear handoff over another transformation effect.
- [x] Die once just before phase two and once just after it. Continue from the menu at the second checkpoint. Verify correct shape, clean attack state, strikes, pickup tally, explanation and rank cost. Check that long reveal footage is not forced again after the checkpoint.
- [ ] Record elapsed time to regain control and to reach the failed interaction on the next attempt. If multiple players spend longer redoing mastered attacks than learning the missed one, trim one repeated lead-in first. Consider another checkpoint only after a retest shows the same problem.
- [ ] At the vote, check that the unanimity rule arrives before Switch’s refusal. Let the individual voices resolve. The player should understand why a single “no” matters from the scene itself.
- [x] In ONE LAST RELAY verify Vesper → Tether → Hush → Cinder → Parity → Switch. Check the hook, sealed shutter, drones and final transfer separately. No form should inherit an invalid firing state, hanging grapple, stale ability prompt or latched slide.

### 08c · Protect the door

- [x] Run through with hands off, then with repeated jumps, held slide, toggle slide, a buffered jump and a pause near the threshold. Existing stillness lasts 2.5 s followed by a 0.8 s easing interval. Confirm the moment loops safely, repeated dialogue stays suppressed and an input carried across the handoff does not trap the player.
- [ ] Watch two complete loops without explaining the solution. If people think the game froze, make the first trace of stillness perceptible earlier through settling scenery or relaxed posture. After repeated loops, reuse “You don’t have to run.” Keep a direct button instruction out of the first encounter.
- [ ] Distinguish understanding from accidental success. After the scene, ask “What did you do at the door?” and “What did Switch decide?” If the player answered the first question but missed the second, adjust staging or line timing before changing the mechanic.
- [ ] Leave breathing room around “Write Switch.” Check the 212/213 lamp connection, row nine receiving a name, saved cake and rooftop payoff. Let the lamp answer twice without having the crew explain it. No achievement, score burst or new character teaser over the first emotional beat. Verify after-scene → chapter completion → rooftop → rank → menu, including a fast reader and a player who never skips.

**Done when** — A new player understands the prediction rule after a retry, understands the vote, finishes the door without coaching and can distinguish Switch choosing to stay from simply being left behind.

---

## 09 · Character art, introductions and readability

**Priority** — Capture first. Redraw only demonstrated problems. **Owners** — `introduction.gd`, `runner_art.gd`, `portraits.gd`, `cutscene.gd`, `cutscene_scripts.gd`, `assets/effects/packet.png`. Repository art sources under `SPRITES-suggestions/source/` include `crew_*.py`, `introduce.py`, `outfits.py` and `places.py`. **Suites** — `characters,roster_ui,cutscenes,ui_motion,window`.

**My art direction** — Keep the complex versions expressive and detailed. Give each runner two or three identifying features that survive the reduction to gameplay size. My test is whether somebody can match a moving runner to a portrait without reading the label. A small sprite should never have to carry every buckle.

| Character | Preserve in the introduction | Compare across running, portrait and scene art | First correction if it fails |
|---|---|---|---|
| Vesper | Braking arrival, courier posture | Visor, bag side, ordinary parcel versus sealed packet | Establish which load is shown before changing the cyan square or gold hex motif |
| Tether | Swing into a planted stance | Cable attachment, housing, hand that actually takes the load | Move the contact point or first taut frame to agree with the swing |
| Hush | Assembly from fragments | Hood, negative space, feet during phase and copies | Reduce local interference behind her before brightening the whole sprite |
| Cinder | Embers and confident arrival | Braid overlapping the arm, weapon silhouette, arm continuity | Separate braid from elbow for the few frames where it reads as a third limb |
| Parity | Electrical entrance and weight | Shoulder width, shell silhouette and light before/after a hit | Restore a readable armor edge when lightning clears |
| Switch | Lamps and a small figure among them | Staff tip at maximum travel, hand contact, transformation return | Adjust framing only on the offending keyframes. Keep the final lamp readable |
| Dispatch | Radio presence and restraint | Portrait mood and knowledge before and after the Archive | Remove any accidental Chapter 1 entrance trigger. Retain the source art |

- [x] Build a project-local contact sheet from the **current** build. For each of six entrances compare first readable pose, peak movement, settled pose, dialogue portrait, ordinary run, jump apex and slide. Inspect at native size, then zoom for pixel edges. Older captures are leads for review only.
- [x] Compare the opening and end of each animated loop for one-pixel jumps, weapon hand flips, floating feet, inconsistent outlines and dropped shadows. Review hair, braid and cable against the brightest and darkest backdrops actually used.
- [ ] Run every intro once normally, once skipped immediately, once with reduced motion and once after resume. Check name, expression, crop, handoff back to dialogue and any sound surviving the skip. Verify six entrances total, each at its intended first appearance.
- [ ] Verify the prop chain from the two loads in Lowline through the ground handoff and cracked case to the relay. Mark intentional different objects in the review notes. Match shape, seal, damage and glow only when the object and story state are the same.
- [ ] Compare normal HUD, largest HUD and high contrast at 1280 × 720, a smaller supported window and a wider display. Check boss art, pause tips, lower text rows, action labels, portrait nameplates and safe margins. Look at gameplay at full speed before making a screenshot-only correction.
- [ ] For any chosen correction, identify the generator and its output first. Regenerate only the affected art where supported, inspect the changed-file list and preserve credits. Compare all uses of a shared sheet before accepting it.

**Done when** — A tester can match the six moving characters to the six portraits, the active character remains findable and no essential action or face is clipped. Aesthetic preferences without a visible consequence can wait.

## 10 · Difficulty, impact, sound and pacing across the chapter

**Priority** — Observe before tuning. **Owners** — `district.gd`, `runner_body.gd`, `gunplay.gd`, `combat_fx.gd`, `city_audio.gd`, `run_hud.gd` and the specific district under review. **Suites** — `combat_balance,combat,gunplay,parkour,hud,ui_motion` plus the affected district.

### Harder without overwhelming the player

- [ ] Keep the current baseline for the first comparison. Story speed is 345 px/s, with a 0.14 s jump buffer, 0.10 s grace and three strikes per section. A broken boss plate can give a strike back. Record whether players notice that recovery before changing the allowance.
- [ ] Classify each repeated mistake from the sheet. **Unseen** means move or simplify the cue. **Misunderstood** means show the cause and consequence. **Understood but mistimed** means inspect frames and input. **Executed consistently and bored** makes that sequence a candidate for more pressure.
- [ ] When increasing intensity, change one local phrase of attacks. Keep its tell consistent, then vary the order of two already-learned actions or shorten an empty recovery by 0.10–0.15 s. At 60 Hz that removes six to nine frames. Start with a late GANTRY or WARDEN sequence. Keep the first teaching opportunity intact.
- [ ] Compare the final two commands of the old and new sequence. Check that the player can physically exit a slide, land a jump, release a trigger or finish a reload by the next demand. Run the existing 0, 4 and 8 frame delay trials. They simulate parts of jumping and ducking. Test triggers and analog device behavior by hand.
- [ ] Give higher-skill players a reason to do it cleanly through existing P ranks, seven pickups and precise execution. If they can brute-force a fight, inspect the specific bypass first. More HP increases repetition and does little for a player who already understands the answer.
- [ ] If the middle sags, compare the Archive experiment in **06** with the untouched route. A second option is a short Foundry pressure release before the boss. Choose one. Keep it only if people recall the district more distinctly and miss no additional critical dialogue.

### Make impact readable without turning everything up

| Event | Visual priority | Audio role | Reduced-effects fallback |
|---|---|---|---|
| Incoming danger | Shape and direction in the threat lane | Short warning distinguishable from ordinary ambience | Fixed outline and pose |
| Good timing | Contact point first, consequence second | One click, then the actual impact | Bolt, plate or lock visibly changes state |
| Damage taken | Runner reaction and strike consumed | One hit sound per accepted hit | Clear strike change and recovery pose |
| Shell absorbed hit | Shell breaks, body stays stable | Different texture from injury | Empty shell mark |
| Reload finished | Magazine visibly restored | Short ready cue | Ammo display returns to full |
| Important line | Face and words in a clear region | Reduce competing incidental sounds | Enough unobstructed reading time |

- [ ] Review ten seconds each of a crowded Foundry wave, the WARDEN shield drop and the H.E.X.A transformation. Mute audio first, then play effects alone and finally use the normal mix. Listen for warnings hidden behind rapid fire and for multiple sounds triggered by one event.
- [ ] Preserve independent music and effects settings. If a cue disappears, lower the competing effect locally or stop duplicate playback. Leave soundtrack decisions with the creator. No required information should depend on hearing a cue.
- [ ] Cap decorative bursts where they obscure the next target. Avoid universal hit-stop in an auto-running game. If testing extra impact, start with a local two- or three-frame boss recoil that leaves input, collision and radio time unchanged.
- [ ] Check that shake, flash and reduced-motion choices remain respected across retries and after a relaunch. Record a clip of the most intense combination on the least powerful test machine.

**Decision** — Keep an intensity change if people feel more involved, still identify the cause of a hit and can recover deliberately. Revert it if the same previously understood sequence now produces unexplained hits, dependence on sound or an unavoidable input conflict.

## 11 · Finish the product around the levels

**Priority** — Progress integrity is a blocker. Presentation refinements come after the playable path. **Owners** — `story.gd`, `story_screens.gd`, `rank.gd`, `save_store.gd`, `menu.gd`, `menu_action.gd`, `controls.gd`, `game_state.gd`. **Suites** — `story_progress,save_store,rank,progression,menu_navigation,window,smoke`.

### Menus, retries and rank

- [ ] Start on an empty test profile with only a controller. Find Story, begin, pause, read a useful hint, retry, return to menu and continue. Repeat with keyboard and mouse. Check visible focus after returning from settings and after unplugging a controller.
- [ ] Observe whether people can distinguish retrying a checkpoint, restarting a district and starting the story over. If confused, add one short consequence line to the highlighted choice. State what survives before a destructive confirmation.
- [ ] On the first rank screen, ask how to improve. The three factors are collection, counted hits and retries. Time has no influence. If players assume speed matters, add “Found all seven · No hits · No retries” beside the perfect-rank explanation. Derive the target from the district total where possible.
- [x] Verify a clean seven-item P, one hit, one retry, one missed item and a worse replay after a best result. Check that a checkpoint continue costs the intended retry and a fresh district resets current performance. Show current and best clearly when they differ.
- [ ] Time failure to playable input on three retries. If players repeatedly mash through the same transition, shorten only that retry path. Preserve the first-time story entrance and existing protection on resume.

### Progress and recovery matrix

Use isolated project-local test data with the wrapper. Keep a separate fixture for each destructive case. Never corrupt, replace or reset the developer’s actual profile.

| Interrupt here | Check after reopening | Regression to catch |
|---|---|---|
| First traversal checkpoint | Correct district, pickup count, attempt tally | Entire district silently restarted |
| Boss start, Blackout phase two, post-boss objective | Correct checkpoint and full encounter state for that checkpoint | Wrong form, orphaned hazards or boss repeating |
| Ordinary district rank before after-scene | Pending story scene remains available once | Skipped dialogue or double reward |
| During last after-scene, completion card, rooftop, rank | Ending remains reachable and progress stays coherent | Credited completion with no way to see the ending |
| Archive with three versus seven names | Bonus only earned on full condition, retained on later qualifying paths | Optional content required to continue or silently lost |
| Replay an earlier district and exit | Furthest progress and best rank survive | Replay overwrites campaign position |
| START OVER in a disposable profile | Chapter progress resets, earned ranks, unlocks, records and Black File remain | Confirmation promises the wrong scope |
| Invalid primary save with valid backup | Existing recovery path restores usable data | Empty profile overwrites the surviving backup |
| Existing beta profile and fresh profile | Both reach Story and Run with working settings | Older field missing or binding lost |

- [x] Extend the owning tests for each reproduced failure. For save-related fixes, load an older fixture and a new one. Do not change the save format for cosmetic cue state.
- [ ] Run a short Easy, Normal and Hunted session. Check a grapple, gunplay, one retry of the same route, a fresh route, character selection, records and ghost behavior. Story-specific Tether rules must stay in Story. Keep Switch’s current Story-only role.

### Performance and package

- [x] Establish a same-machine baseline at the same window size and graphics settings. Capture the first character entrance, first large particle burst, Hush’s copies, WARDEN shield drop, H.E.X.A form changes and ending. Separate first-use stalls from steady-state cost.
- [ ] For a 60 fps target, use 16.7 ms per frame as the reference. Flag repeatable frames above 33 ms during an input window for investigation. Record hardware, build, window and exact event. Verify a fix in the exported build as well as a development run.
- [ ] Retry the same late fight ten times. Watch for accumulations of nodes, audio, particles, stale silhouettes, input or memory that continues growing after the scene should have settled. Check Alt-Tab, resize, controller reconnect and returning to the title.
- [ ] For a later approved packaging pass, inspect repository files `scripts/export-playtest.py` and `scripts/playtest-readme.txt`. Verify template availability, version labels and existing output names before writing. Preserve prior archives. Smoke-test an extracted build in an isolated project-local environment using the project’s runtime isolation rules. Do not publish from this plan.

## 12 · Verification, human playtests and the point to stop

Run from the repository root. The test runner writes suite logs under `artifacts/`. Preserve any baseline logs needed for comparison before rerunning a suite.

```powershell
# First corrections and final-boss teaching
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test-game.ps1 -Suites objectives,hud,foundry,blackout,radio,story_progress

# Opening and cable changes
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test-game.ps1 -Suites lowline,span,grapple,parkour,expansion_movement,endless_modes

# Middle districts, presentation and continuity
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test-game.ps1 -Suites signal_ward,archive,skybridge,gunplay,characters,cutscenes,ui_motion,window

# Campaign, records and navigation
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test-game.ps1 -Suites story_playthrough,story_progress,rank,save_store,menu_navigation,progression

# Example visual capture for an affected district, in a window
py scripts/run-godot.py --path rooftop-pursuit --windowed --audio-driver Dummy --script chapter_1/tests/span.gd -- --shots

# Full regression before freezing Chapter 1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test-game.ps1
```

- [x] Run the matching suites after each change and the whole set at the end. Require the runner to report success. Investigate engine errors separately from gameplay assertions. Do not suppress a failing log check because a bot reached the finish.
- [x] Compare the clean route with the baseline. Seven districts, all 49 collectibles reachable, six intended entrances, no early Dispatch reveal and a complete ending. Review any large timing difference against the actual changed encounter.
- [ ] Use [the session sheet](2026-12-26-chapter-1-playtest.md) for a first round of about five people. Include unfamiliar players and at least one experienced action player, both keyboard and controller if available. Avoid pitching the solution beforehand. Allow breaks or split sessions. Measure reading, active play and retries separately.
- [ ] Review the first two independent occurrences of the same confusion. Fix the smallest cause, then use fresh people for a second round focused on that interaction. Repeat players are useful for depth and mastery. They cannot provide another blind first impression.
- [ ] Keep an explicit **keep / change / defer** decision for every experiment. Record the observed behavior and one piece of evidence that would reverse the decision. Remove losing variants and temporary diagnostics.

### Suggested exit criteria

These are practical release decisions for a small beta. They do not predict sales or represent population statistics.

| Gate | I would move on when… | If it fails |
|---|---|---|
| Reliability | No reproducible crash, progress loss, hard lock, unreachable required action or unavoidable hit on the tested paths | Fix before more content |
| Opening | Roughly four of five fresh players can beat TRACE and explain a GANTRY bolt without coaching | Revise the first misunderstood action |
| Fair challenge | Players who fail can name a different tactic and execute it on retry. No recurring unexplained damage | Review the failed frames and warning |
| Character identity | Players recognize the six runners in motion and can describe what at least two of them personally risk | Fix the weakest handoff or silhouette |
| Finale | Testers who reach it can explain prediction, the vote and Switch’s choice. No repeated reports of a frozen door | Repair the specific missing connection |
| Replay and access | Alternate controls work, progress survives resume, perfect rank remains reachable, Run is intact | Resolve the regression and rerun its suite |
| Editorial finish | Two fresh complete runs after the final changes produce no new blocking issue. Remaining notes are optional | Log remaining work with a reason for deferral |

**My stopping rule** — Once the gates hold, freeze the chapter. Keep a short backlog for genuine issues discovered by the next beta group. Move parrying, new playable identities, extra bosses, difficulty modes and new progression systems into later design work. The best proof that Chapter 1 is ready is watching someone lose to a Governor, understand why, immediately try their own solution, and then care enough to let the next conversation play.
