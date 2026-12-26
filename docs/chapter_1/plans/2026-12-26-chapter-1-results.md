# Chapter 1 polish: results so far

Passes A to E of [the plan](2026-12-26-chapter-1-polish.md), 26 December 2026. Everything here was checked by automated tests, bots and screenshots. **No real player has tried it yet**, so nothing below says that people understand it. That is what [the playtest sheet](2026-12-26-chapter-1-playtest.md) is for.

| Part | Decision | What was found and done | What would reverse it |
|---|---|---|---|
| 01 Control hints | Change | The low wheel said "Hold" with toggle slide on. Hints now follow the setting, say nothing about tapping when the runner is already down, and no longer name a RELEASE cue the game never shows | A player follows a pause hint and it fails |
| 01 Pausing in the middle of a move | Keep | Every combination handed control back untouched. Unplugging a controller drops a latched slide on purpose | A slide or cable lost on resume |
| 02 Opening | Change | The next awning is marked until it is used once, and again after one is run past. The wall already had its own mark | Players still run past the awning |
| 02 TRACE | Change | It stays stuck in what it hit, the thing buckles, and a plate falls off each time | Players cannot say what hurt TRACE |
| 02 Camera turn | Keep | The camera has settled before the first warning | Players lose sight of Vesper |
| 02 QUICK FEET | Change the text | It only shortens stumbles over obstacles. Boss hits cost everybody 0.24 s | |
| 02 Sweep light | Keep | It moves within 0.3 s, both ways | |
| 03 GANTRY, version A | Change | Jaws on the hook close and click when it is time. One bolt on the boom strains on a good release and leaves on a clean landing. The boom sags further each time. The next hook explains only the part that went wrong | "What pulled the bolt out?" gets the same wrong answer twice |
| 03 GANTRY, version B | Defer | Not built. Version A has to be watched first | The landing still feels arbitrary |
| 08a Prediction lesson | Change | It was readable for 1.8 s, and 0.17 s after a retry. Now 4.5 s both ways, with a red ghost of the remembered move | Players cannot say what they repeated |
| 08a Expected jumps | Change (new find) | With good timing, a jump could go over the beam that expected it and count as a surprise. That beam is now three times as tall, on the screen as well | The taller beam reads as unavoidable |
| 04 Hush and the copies | Change | At the moment of overlap Hush and a copy had the same outline. Copies are now printed in lines with gaps, so they differ in grey too, and only the real Hush leaves a mark on the roof | Players still lose Hush |
| 04 The scan | Change | The box over Hush was an empty square. It now holds the pose that was taken, and the pose flies to the lens | |
| 04 Entanglement bar | Change | Ready and in use were both a mint bar. Now: framed and full, two halves shrinking, or grey. A short sound when it is back | Players still press too early and cannot say why |
| 04 WALK THEM OUT | Change | People found stand whole for a moment and walk out behind Hush, away from the next ones. Someone missed only fades | |
| 05 CRUCIBLE | Change | It looked the same after one tank and after two. Now a pipe bursts, then the casing bends, then the fire shows. Three locks hold the door; a lock shot off stays off while the door is shut | Players do not see why it is still standing |
| 05 Gun | Change | Shots at iron glance off with their own sound, and a full magazine is shown and heard | |
| 05 One mark for all targets | Keep | Walls, tanks, wheels and the fire already share one target mark. A second one would compete with it | Players ask what can be shot |
| 05 BLEED THE FURNACE | Change | The gauge shows for half a second what was just added or taken off | |
| 06 REDACTOR | Change | After a miss the sheet comes back, all in ink, with the wrong place torn. It never says what was there | Players repeat the same mistake three times |
| 06 THE BLACK FILE, freight | Keep | Nothing wrong in pictures or tests. Changing 1.7 s or the route needs people who are confused by it | Two people name the same boring stretch |
| 07 Parity's shell | Change | The first absorbed hit had no picture at all. A white case around the strikes now bursts, with its own sound | It is taken for a lost strike |
| 07 WARDEN's shield | Change | It wears down over the first two plates and falls with the third | |
| 07 COME HOME | Change, looks only | A line pulls from Parity to WARDEN. It breaks only if nobody was caught in the lane. Anyone caught is dragged closer, also when the shell takes the hit | Players do not know what they refused |
| 07 Bonus for a clean resist | Defer | Not built. The two gun fights now look different, and that has to be tried first | Players still describe them as the same fight |
| 08b Changing form | Keep, one fix | Every change leaves 0.7 s of quiet and a 0.9 s warning. Nobody can inherit a rope or a switched-on slide any more | Hits right after a change |
| 08c The door | Keep | Held or latched slide, jumps and a buffered jump cannot trap Switch | Players think the game froze |
| 09 Character art | Keep | All six match in the entrance, the portrait and on the roof, on dark and on bright. No feet leave the ground and no loop jumps | A tester matches one wrongly |
| 10 Difficulty and pacing | Keep | No faster attacks and no new route. Both need observed players. The last hit on a lock no longer plays two sounds | See the playtest sheet |
| 11 Controller only | Keep | Story, scene, pause, settings, retry and Continue all work without a keyboard. Now a test | |
| 11 Performance | Keep | See below | A frame above 33 ms during input |
| 11 Saves | Keep | The whole recovery table passes without a change to the game. The checks stay in `tests/story_progress.gd` | Any lost progress |
| 11 Rank explanation | Defer | Only worth adding if testers think speed counts | Testers ask how to get a P |

## Codex review

After passes A and B: seven findings, all real, all fixed: hidden clicks on the title bar during a run, Story help leaking into Run, the toggle-slide hint in mid-air, a test that could not fail, F11 while loading, jaws that looked shut a few frames early, and a white box left behind by broken signs in high contrast. Fixing the test is what uncovered the expected-jump problem.

After passes C and D: seven more, all real, all fixed. Pieces of Parity's shell could hang around the runner in endless Run. After two different mistakes on hooks both were explained instead of the latest. The pause hint trusted a slide that a lost controller had already ended. The expected-jump test used only short jumps, so it could not catch the old fault; now it does, checked by putting the old beam back. F11 during loading was not saved. REDACTOR's torn sheet came back after every attack. The window test read the ordinary saved settings.

## Performance

Intel i3-10100F, GTX 1650, full screen 1920 x 1080, development run, vertical sync off. The reference is 16.7 ms a frame.

| Moment | Median | Worst |
|---|---|---|
| First entrance, Vesper / Parity | 1.3 ms | 6.4 / 6.1 ms |
| REGISTRAR with copies | 1.2 ms | 4.1 ms |
| Foundry drones / CRUCIBLE | 1.6 / 1.2 ms | 3.6 / 3.3 ms |
| WARDEN / its shield falling | 1.2 ms | 3.9 / 2.4 ms |
| The H.E.X.A, six forms / changing | 1.3 / 1.5 ms | 2.6 / 4.7 ms |

Ten retries of the same late fight in four districts: no growth in nodes, objects, memory or particles. A retry itself takes under 1 ms, and the player can move at once. Not measured: a weaker computer and the exported build.

## Still open in passes C and D

- Everything that asks what a player noticed, remembered or felt. That is most of the open boxes in the plan.
- Sounds were checked by when and how often they play, not by ear. Somebody has to listen to `ready`, `ricochet` and `shell` in the normal mix.
- Real controller triggers, unplugging a controller, and Alt-Tab during a fight.
- Of the seven names, Mabel, Oren and Ines are heard of before the Archive. Edith, Tomas, Toby and Naomi are only met in the file itself.

## Still open in passes A and B

- Watching real people: the first 90 seconds, TRACE and three attempts at GANTRY. Whether Dispatch's first line pulls the eyes away from the first obstacle can only be seen there.
- A swing with a real controller trigger, and a comparison of its timing with the keyboard.
- Whether the market shutter in OUTRUN THE SWEEP reads as safety before it closes.

## Next

The blind sessions with [the playtest sheet](2026-12-26-chapter-1-playtest.md). They need a new build first: the zip in `artifacts/playtest` is older than all of this. The plan keeps packaging for a separate go-ahead.

## Pass E: final retest and freeze

**Chapter 1 is frozen as a candidate for the blind sessions.** It is not finished by the plan's own measure, because five of the seven gates still need people.

### Final retest

- All 41 suites pass on the final files.
- Two complete runs by the bot, from New Story to the last rank, with nothing retried: one without a picture, one drawn in a window with reduced motion, high contrast, the largest HUD and toggle slide switched on. The bot sends slides straight to the runner, so that last setting was only on, not really used. Both gave the same times.
- 49 of 49 collected, the six intended entrances and no seventh, the whole ending. Malachi's name is nowhere in the game's code.
- 90,364 drawn frames: median 1.2 ms, one frame of 23.7 ms in the WARDEN fight, none over 33 ms.
- New test: motion, flash, shake, contrast, HUD size and toggle slide survive three retries and a new start.

| | Before the polish | Now |
|---|---|---|
| Approaches | 11m 01s | 11m 01s |
| Bosses | 9m 16s | 9m 18s |
| Objectives | 4m 33s | 4m 33s |
| Door | 14 s | 14 s |
| Whole chapter | 25m 04s | 25m 06s |

The only difference is The H.E.X.A: 189.8 s instead of 187.4 s, because the prediction lesson now gets time to be read.

### Exit gates

| Gate | State | Why |
|---|---|---|
| Reliability | Holds on tested paths | No crash, lost progress, dead end or unavoidable hit by bots and tests. Not tried on another computer or as an exported build |
| Opening | Open | Needs about five new players |
| Fair challenge | Open | Needs players who fail and say why |
| Character identity | Open, looks checked | The art matches everywhere. Whether people recognise anybody is unknown |
| Finale | Open, door checked | The door cannot trap anyone. Whether the vote and the choice are understood is unknown |
| Replay and access | Holds on tested paths | Menus with a controller, remapping, saves, ranks and Run are tested. A real controller is not |
| Editorial finish | Open | The two complete runs were a bot's, not a person's |

### What the freeze means

Until the first sessions, only faults that break one of these gates are fixed. The frozen game is the `rooftop-pursuit` folder as it was on 26 December 2026: 3240 files, SHA-256 `b8d260b53a2ed24b6c2714207229d4d3cb0e519da28394b37fbf94f1c7a110aa`. It is not committed. Later that day its files were sorted into `global/` and `chapter_1/`. The game itself did not change, but the folder no longer has this hash.

**Waiting for what players do:** GANTRY version B, a clean-resist bonus at WARDEN, faster or reordered attacks, a different Archive route, a pressure release in the Foundry, a longer first name in THE BLACK FILE, a shorter retry, an explanation under the rank.

**Moved to Chapter 2 or later:** parrying, Dispatch in person and playable, playing as Switch outside the story, more bosses, difficulty choices in the story, new ways to progress.
