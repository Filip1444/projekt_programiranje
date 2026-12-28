# Building the remaining districts

Instructions for whoever builds one district. Read **Part 1** and **your own district** in Part 2, nothing else in this file. Story background is in `storyconcept.md`; you should not need it.

Finished example: `NECESSARY/c1/districts/lowline.gd` (level and boss), `DEBUG/tests/c1/lowline.gd`, `DEBUG/tests/c1/bots/lowline.gd`. Base class: `NECESSARY/global/story/district.gd`.

Paths start at the top of the repository. A bare name such as `story.gd` is in one of the folders of `NECESSARY/global/`. In code, `res://` is `NECESSARY/`.

# Part 1: rules for every district

## Keep it cheap

- Read only: Part 1, your brief, `district.gd`, `NECESSARY/c1/districts/lowline.gd`, `DEBUG/tests/c1/lowline.gd`, `DEBUG/tests/c1/bots/lowline.gd`, and `DEBUG/art/global/source/artkit.py`. For drawing style, skim one or two functions of `DEBUG/art/c1/source/lowline.py`; for boss animation, skim `DEBUG/art/c1/source/trace.py`. Do not explore the rest of the game.
- Write each file once, whole. Then fix with small edits.
- Look at images through **one contact sheet** at a time, not file by file. Two or three rounds of looking are enough.
- Filter command output (`| grep -E "FAIL|ERROR|at:|retry|RESULT|bot with"`). Never print a whole log.
- Work in this order: art, course, boss, bot and test, screenshots, fixes.

## Your files

`<id>` is your district's id. Create only these:

| File | What |
|---|---|
| `NECESSARY/c1/districts/<id>.gd` | The district: `extends "res://global/district.gd"` |
| `DEBUG/tests/c1/<id>.gd` | `extends "res://global/tests/district_test.gd"` |
| `DEBUG/tests/c1/bots/<id>.gd` | `static func steer(game, level, input)` for the boss and anything unusual |
| `DEBUG/art/c1/source/<id>.py` | Draws the backdrops, roof and props: `from artkit import *` |
| `DEBUG/art/c1/source/<boss>.py` | Draws the boss sheet |
| `NECESSARY/c1/assets/districts/<id>/*.png`, `NECESSARY/c1/assets/bosses/<boss>.png` | Written by those scripts |

**Do not edit any other file**, including `district.gd`, `story_chapters.gd`, docs and other tests. Others are working at the same time. If the base class cannot do something, override it in your district. If it has a bug, work around it and say so in your report. Do not commit. Stay inside this project folder. Do not run the full test suite.

## Commands (from the project root)

```
py -B DEBUG/art/c1/source/<id>.py
py DEBUG/scripts/run-godot.py --headless --import            # after new or changed PNGs
timeout 150 py DEBUG/scripts/run-godot.py --headless --script DEBUG/tests/c1/<id>.gd
timeout 60 py DEBUG/scripts/run-godot.py --script DEBUG/tests/c1/<id>.gd -- --shots
```

`--shots` writes one contact sheet, `DEBUG/artifacts/districts/<id>.png`. Always use `timeout`: a script error can make the engine loop forever. In `.gd` files, `:=` fails on values read from `game` or from dictionaries, so write the type: `var at: float = game.x`.

## Numbers that matter

- The runner moves right at 345 px/s by itself. `game.FLOOR` is 520 on screen; `game.y` is the feet. The runner is drawn at screen x 340.
- A full jump covers 272 px and rises 136. A bounce from a pad rises 286 and covers about 410.
- The runner stands 65 high, slides 25 high, and is 26 wide. Whatever is slid under starts `HEAD_ROOM` (48) above the roof, because a sliding runner is drawn taller than its 25 px body.
- Four sections: start `[100, 11000, 22000, 33000]`, where the last is the boss. Section 1 teaches, 2 combines, 3 is hardest. A clean run should take 130 to 230 seconds in total.
- Leave at least 380 px between ordinary obstacles, 450 after a gap, 620 after a pad. Keep the first 500 px of every section empty.

## Course entries: `[x, kind, value]`, in order of x

| Kind | Meaning |
|---|---|
| any skin in `low_skins` | 48x53 obstacle, jumped |
| any skin in `high_skins` | 94 wide overhead obstacle, slid under |
| `"gap", width` | Hole in the roof. 160 to 180. Up to 280 right after a pad (`pad x + 160`) |
| `"pad"` | Bounce surface, 150 wide |
| `"tower"` | Too tall to jump. Must be at `pad x + 237` |
| `"climb"` | Wall and two upper platforms, 1100 px long. Contains its own low obstacle and gap; put nothing else on the ground there |
| `"door", height` | A collectable. Height 0 on the roof, 124 on a climb (`climb x + 300` or `+ 730`), 300 above a pad (`pad x + 272`). Exactly **seven** per district (the Span has six: five of Tether's crew and himself) |
| `"snare"` | Falls in front of the runner, then is a low obstacle |
| `"sealed"` | High and low obstacle together: needs Entanglement, so only in Hush's stretches. Leave at least 5000 px between two (2 s + 12 s of rest) |
| `"flood"`, `"collapse"`, `"scan"`, `"lift"`, `"junction"`, `"convoy"` | Set pieces. A lift is an open platform on chains that goes the way its arrows point as soon as somebody stands on it. The walls on the split tracks of `"junction"` are the Archive's own rolling cabinets (`wall_low.png`, `wall_high.png`). Values are listed at the top of `set_pieces.gd`. The course tables below predate them; the district files are current |
| `"anchor"` | Grapple swing. Makes its own gap from -145 to +165 and a landing deck to +475. Leave 300 px clear before and 750 after |
| `"drone"`, `"heavy"` | Shootable enemy on the roof, 1 or 3 hits. Only when `armed = true` |

Override `place(item)` for your own kinds, `update_extra` and `draw_extra` for your own mechanics.

## The third objective

Beating the boss calls `win()`, which starts `NECESSARY/c1/objectives/<id>.gd` (base: `NECESSARY/global/story/third.gd`) instead of ending the district. Only `objective_done()` clears it. An objective sets `name`, `brief`, `goal` and `rows`; rows are laid ahead of the runner and repeat until the goal is reached, so nothing missed is lost. Its checkpoint is `LAST` (7). Radio lines use `{"last": count, "clock": seconds}`. Bot: `DEBUG/tests/c1/bots/third.gd`. Checks and screenshots: `DEBUG/tests/c1/objectives.gd`.

If finished districts change meaning again, raise `VERSION` in `story.gd`; older saves then start the story over and keep their runners.

## The city behind the run

`city_life.gd` has one entry per district in `PLACES`: roofs people walk on (measured in `near.png`), who they are, aircraft, roads and the landmarks that fall. A new district needs an entry with its id. Prompts must be right for whoever follows them at once; `DEBUG/tests/global/set_pieces.gd` (`honest()`) checks every course.

## What the base class gives you

- Three stumbles per attempt at a district, checkpoints, collectables, HUD, falls and retries. Nothing in a district gives a stumble back: no section, no boss hit. A retry starts with three again.
- `hurt(words)` for every hit you cause. `break_armor(at)` for every hit on the boss. `win()` when the boss is finished; `set_mode(name)` and `mode_time` for boss states. While `mode == "down"` the runner cannot be hurt.
- `lane_rect("high" or "low")` and `draw_lane(...)`: the standard attack. High is slid under, low is jumped. **Warn for at least 0.85 s**, then be dangerous for about 0.25 s.
- `drop_snare(game.x + SNARE_AHEAD)`, `add_obstacle(x, skin)`, `add_tower(x)`, `pads.append(x)` work during the boss too. `obstacle.hit` tells you whether the runner touched it.
- `game.announce(words, 3)`, `game.play_sound("drone_down" | "phase" | "land" | "jump" | "pickup" | "hit")`, `game.burst(world_position, count, color)`, `game.markers.target(screen_position)`.
- Armed districts (`armed = true`): shots are handled for you. Override `shot_at(sweep: Rect2) -> bool` to let shots hit your boss.
- Respect `game.motion_enabled` (no decorative movement when false) and `game.controls.contrast` (danger in white).

## Boss rules

- Every attack has one clear, visible answer. Never ask for a jump and a slide at the same moment.
- The boss must be readable without text: show the warning, then the attack.
- It gets harder with each lost piece of armor (closer attacks, a second attack type), never unfair.
- Beating it takes 50 to 80 seconds. Failing a chance costs time or a stumble, and the chance comes round again.
- End with `mode = "down"` for about three seconds (falling apart, `win()` afterwards).

## Art

Original pixel art, as refined as the Lowline's. Light from the upper right. Same exact sizes:

- `far.png` (opaque), `mid.png`, `near.png`: 640x270, tile sideways, drawn at 2x over screen y 0 to 540. Low contrast. **Keep screen y 330 to 520 dark and calm in `near`**: the runner plays there.
- `roof.png` 96x200, tiles sideways, bright walkable edge in rows 0 and 1.
- Low skins 48x53, standing on the bottom row. High skins 94x166: the bottom 88 rows are the solid part, above it what it hangs from. Props are drawn 1:1 with crisp silhouettes and must fill their box.
- Hanging obstacles are drawn on the district's `gantry.png` (150x216), whose feet need roof from 28 px before the obstacle to 28 px after it. Rebuild with `DEBUG/art/c1/source/supports.py`.
- `view()` in a district moves the runner on the screen (340 px by default, 820 against TRACE). Draw with `game.view_x`, never with a fixed 340, in anything that can be seen there.
- Pad 150x64 with its surface at row 12. Tower 70x230. `door.png` and `door_lit.png` 64x96. `parcel.png` about 20x16: your collectable's icon.
- Set `pad_sprite`, `tower_sprite` or `snare_skin` to `""` if you don't use them.
- Pink-red is danger and The H.E.X.A. The H.E.X.A's mark is a hexagon inside a hexagon. Cyan belongs to the runners. Each district needs its own colour mood, given in the brief.
- **No people, faces, eyes, or readable text.**
- Boss: a sheet with one animation per row, saved with `boss_sheet(...)`. Around 200 to 320 px wide, much bigger than the 67 px runner. Use the shaded `Sprite` class in `forge.py` the way `trace.py` does. Each boss shows one hexagonal light instead of a face. A boss **ahead** of the runner faces left; one **behind** faces right.

## Story data

`const CHAPTER := {...}` as in `lowline.gd`, using the brief's words exactly. You may shorten a line if the test says it is too wide. Radio lines (`calls`) have at most two rows of about 36 characters, split with `\n`. Spread them out: about one per 2,500 px, none within the first 100 px of a boss attack. Copy every key of the Lowline's chapter; `collected` is the label on the closing scene, for example `"NAMES FOUND"`. `boss` needs `"faces_left": true` when the sheet faces left. A scene line can end with a mood (`["vesper", "Oh no", "panicked"]`) and a call can have `"mood": "angry"`: angry, sad, surprised or panicked. How everyone talks is listed at the top of `story_chapters.gd`. Speakers: runner ids, `dispatch`, `unknown` (shown as ???), `switch`, or your `boss.id`.

Useful `perks`: `cable` (longer grapple), `plating` (first hit absorbed).

A call starts at a place (`"x"`), at a boss state (`"done"`, `"left"`) or in the third objective (`"last"`). Three more keys keep a line true: `"door": x` waits until the pickup at that x is taken, `"least"` and `"most"` limit how many pickups were found in this run, and `"when"` asks a method of the third objective (`"met"` in Signal Ward: the first erased person is visible).

## Done means

1. `DEBUG/tests/c1/<id>.gd` ends with `0 failures`. It already checks art sizes, text, all four checkpoints and full runs with 0, 66 and 133 ms of lag. Add 5 to 10 checks of your own in `rules()`: every boss attack against the right and wrong answer, armor breaking, armor not breaking, and the ending.
2. You looked at the contact sheet and it looks as good as the Lowline's.
3. Your report, at most 150 words: result line, clean-run time, anything odd in the base class, anything you were not happy with.

---

# Part 2: the districts

## The Span (id `span`, slot 1)

**Runner** `tether`. **Boss** GANTRY, id `gantry`. **Perks** `["cable"]`, kit `[]`. Unarmed. Title `THE SPAN`. Edge: `LONG CABLE  /  The hook catches anchors from further away.`

**Look:** early night above a sea of clouds, half-built bridges, tower cranes, scaffolding, empty concrete frames that will never be homes. Steel blue and slate with safety-yellow. A thin orange line of the last dusk far below. The "roof" is a bridge deck on girders.
**Skins:** low `girders`, `barrel`, `winch`; high `hookblock`, `netting`, `beam`. Pad `tarp`. No tower. Snare `rivet` (a falling steel block).
**Collectable:** `NAMES`, "NAME FOUND": six welded nameplates, five of Tether's crew and his own. The icon is a nameplate, not a bolt: the bolts belong to GANTRY. The `door` art is a girder post with a dark plate, lit warm when found.
**Sections:** THE UNFINISHED DECK (one anchor early, over a short warning hint), THE CREW'S LINE (three anchors), NO GROUND (two pairs of anchors, narrow decks, snares).

**GANTRY:** a huge walking crane, ahead of the runner on the right (centre about screen x 960), facing left: a cab with the hexagon light, a long boom, four legs, a hook. Sheet rows: walk 6, slam 4 (hook comes down), sweep 4 (boom swings low overhead), stagger 4, fall 2.
**Fight, armor 4:** two or three attacks (hook sweep = high lane, leg stomp = low lane, dropped rivet = snare). Then it swings its boom over the runner: an anchor appears about 700 px ahead **without a gap** (append to `game.grapple.anchors` like `sky_crossings.add_anchor` with `drill: true`, but skip the gap). Swinging on it and letting go when the ring lights up pulls a bolt: break armor when that anchor's `scored` becomes true. The four bolts sit on a plate on the boom; the next one strains after a good release, and the boom sags lower with each one gone. If the runner passes it, GANTRY attacks again and offers it again. Mark the anchor with `game.markers.target`.
**The swing (last attack of every approach):** GANTRY hauls a whole concrete flat up on its cable and swings it along the roof. A low pass is jumped, a high pass is slid under, and the last approach has four of them. Then the flat comes home into GANTRY's own cab, and its hook hangs free: that is the chance at the bolt. See `begin_swing()` in `span.gd`.
**Two bars (since changed):** the amber one is the four bolts, pulled by the grapple; the steel one is the cab, three hits from GANTRY's own flat. Both have to be empty. The flat only comes home into the cab if it never touched Tether; otherwise it falls short and comes again on the next approach. When one bar is empty its attack stops and the other goes on at its hardest. The order comes by chance, with two to four passes, some held back, and feints (a pale line, no tremor). The Counterweight comes on the second or third approach, and a timed release also costs one piece of the cab.
**Counterweight (second or third approach, once):** GANTRY hangs a steel wall and a round maintenance ring on one cable over two pulleys. The ring goes up, so the wall comes down, too tall to jump. Grabbing the ring lifts the wall. A timed release drops it on GANTRY's own boom behind Tether: the rest of the approach is skipped and the bolt hook comes early. That costs GANTRY no armor. After a missed ring or an early release the foot of the wall breaks away and there is a gap to slide through. The ring has no pit and no deck (`"ring": true` on the anchor).

**Before**
- tether: Handover's clean. Nobody followed you in, Vesper. Go home.
- dispatch: Tether, the Span is sealed. No roofs, no stairs. City records say nobody ever worked on that site.
- tether: I know what the records say. Six of us built it. Homes for four thousand people.
- dispatch: And the other five?
- tether: They went to Signal Ward for a permit. I was late that day.
- dispatch: ...I'm sorry.
- tether: Don't be. They left their anchors up. I'm going to use every one.

**Calls:** tether "First anchor's friendly. Hold on,\nthen let go when it swings up." / tether "That's Oren's weld. Ugly as sin.\nIt'll outlive all of us." / dispatch "The records list this as finished.\nPeople are paying rent on it." / tether "Two in a row. Ines hung these.\nShe never missed either." / dispatch "Every lamp on that crane just blinked.\nThat wasn't me." / tether "It's moving. That's GANTRY. It was\nbuilt to help us." / (boss, after 2 armor, use `done`) tether "The bolts, Dispatch. I know where\nevery bolt is. I put them there."
**After**
- gantry: STRUCTURE... COMPLETE... NO WORKERS... ON FILE...
- tether: Six workers. Write it down.
- dispatch: That's two Governors in one night. The H.E.X.A will be counting.
- tether: Good. What does it do with people, Dispatch? After the permit office?
- hush: It copies the face. Then it removes the original.
- tether: How long have you been standing there?
- hush: Part of me? Six years. Give me the packet. I know the way in.

**Third objective, RAISE THE DECK** (`NECESSARY/c1/objectives/span.gd`): GANTRY took the supports with it, and six sections of the deck hang low on their cables. Holding the grapple key 760 px or less before the hole puts Tether's winch on the next one: it comes up while the key is held and sinks when it is not. Let go while it is level (from 22 px above to 16 below: the clamps turn cyan and a click is heard) and it locks and is the road. Held too long, the cable slips off the wheel. Not level when he gets there: he falls, one stumble, and another section comes. The winch gets faster with every section; there are obstacles to clear with the cable on, two short sections in a row, and loads that ride up and then stand in the way.

## Signal Ward (id `signal_ward`, slot 2)

**Runner** `hush`. **Boss** REGISTRAR, id `registrar`. **Perks** `[]`, kit `[]`. Unarmed. Title `SIGNAL WARD`. Edge: `ENTANGLEMENT  /  Here and not here: for 2 seconds, nothing touches Hush.`

**Look:** night, but too bright. Clean white and pale violet towers, glass, perfectly even lamps, huge blank portrait screens (an empty oval, no features). Cold lilac, white and grey, with pink scan lines. It should feel silent and watched. Backdrops must still stay darker than the runner.
**Skins:** low `kiosk`, `barrier`, `camera`; high `scangate`, `screen`, `lightbar`. Pad `canopy`. Tower `mast`. No snares.
**Collectable:** `NAMES`, "NAME RECOVERED": archive terminals. Dark when waiting, violet glow when read.
**Mechanic for the runs, "sweepers":** a vertical scan beam that crosses the screen from right to left at walking pace. Standing and running in it is a hit; Entanglement passes through it, and so does sliding, because it stops 34 px above the roof. Warn at the screen edge.
**Sections:** THE QUIET STREETS, NUMBERED ROWS (sealed gates, cells, sweepers), THE COPY ROOM (sweepers with gaps between them).

**REGISTRAR:** a tall slender machine ahead of the runner, hovering on the right (centre about screen x 960), facing left: a ring of scanner arms around a blank white oval plate with the hexagon light in the middle, long thin stamping arms. Sheet rows: hover 6, scan 4, stamp 4, glitch 4, down 2.
**Fight, armor 4:** it **copies your moves**. "SCANNING" for 0.9 s with a visible flash at the end. If you were in the air at the flash, the copy comes at you in the air: stay low. If you were sliding, it comes sliding: jump it. If you were running, it comes running: jump it. The copy is Hush's own sprite (`game.runner_art.SHEETS["hush"]`, `region("run"/"slide"/"jump", frame)`) tinted pink and moving left. Two or three copies, then a cell appears, then the **deep scan**: it fills the whole screen after a long warning. Being in Phase at that moment feeds it a blank row: break armor. Otherwise it is a hit, and the round repeats. Later rounds send two copies in a row, well spaced.
**The record (end of round two and the last round, by chance of the third; replaced Identity Theft):** a tall gate with two or three pages, each showing a pose. Whoever is in the pose of the lit page at the flash fills it, and the picture comes back as a copy. A wrong pose is stamped void and asked again. From armor 2 on the order is shuffled and one page is torn out and replaced. When every page is full the gate waits for a name and comes closer: Entanglement goes through and breaks armor, running into it costs one stumble and the round comes again. See `RECORD` in `signal_ward.gd`.
**Harder:** carbon paper (one pose, then its opposite), copies in either order, scan lines that stall, three kinds of deep scan. Sealed gates are scanner portals with a violet field and three bolts: Entanglement passes behind the bolts.

**Before**
- dispatch: Hush. I need you to tell me what that ward does. Exactly.
- hush: You sit. It copies your face. It asks your name, very politely.
- hush: Then it takes you off every list. Job. Door. Bank. Your friends' phones.
- hush: You can live like that, behind a door. Until one of its gates asks your name, and you have none. Then it takes the rest.
- dispatch: And you?
- hush: The power failed halfway. The city lost my face. I kept the rest. Mostly.
- dispatch: Its archive will have a row for everybody it took. Find it.
- hush: I am in there somewhere. It will be strange to meet me.

**Calls:** hush "Walk softly. The beams look at\neverything taller than a cat." / hush "Oren. Ines. Tether's crew.\nHe will want these." / unknown "...cameras on the next roof are\nlooking the other way. Go." / dispatch "Who was that? That's not my channel.\nThat's nobody's channel." / hush "Forty thousand blank rows.\nI found mine. It is number nine." / dispatch "Every deletion is signed. By m—\nby The H.E.X.A. Every single one." (a lie, and he nearly gives himself away: in the Archive he admits he signed some) / (boss) hush "It copies whatever I do.\nSo I will do nothing at all."
**After**
- registrar: NAME... PLEASE... NAME... PLEASE...
- hush: Number nine. You had it the whole time.
- dispatch: Forty thousand people, Hush. In six years.
- hush: The numbers match the label on the packet, Dispatch.
- dispatch: ...Yes. They do.
- hush: You knew. We will talk about that. Who was the voice?
- dispatch: I don't know. I truly don't. But whatever a ward deletes, the Foundry burns the backups. Tonight's batch is already on the belt.
- cinder: Then hand it here. I used to stoke that furnace.

## The Foundry (id `foundry`, slot 3)

**Runner** `cinder`. **Boss** CRUCIBLE, id `crucible`. Perks `[]`, kit `[]`. **`armed = true`.** Title `THE FOUNDRY`. Edge: `FORGE ROUNDS  /  One shot breaks drones and barricades.` (add drones with 1 hit only).

**Look:** black iron, brick chimneys, rivers of molten metal glowing far below, sparks and smoke, conveyor belts carrying small boxes. Deep brown-black and rust with orange light from **below**. The roof is a grated gantry with a glow through it.
**Skins:** low `ingots`, `valve`, `crate`; high `crusher`, `pipe`, `hoist`. Pad `bellows`. Tower `chimney`. Snare `slag` (a glowing lump).
**Collectable:** `RECORDS`, "RECORDS SAVED": drives pulled off the belt. The `door` is a furnace hatch, burning when waiting, shut and dark when saved.
**Mechanic for the runs, "barricades":** a wall of scrap 70 wide and too tall to jump that must be shot (one hit). Hitting it is a stumble and it then breaks. Add your own kind and use `shot_at`.
**Sections:** THE LOADING BELTS, THE CRUSHER LINE, OVER THE FIRE (gaps with glow, slag, drones).

**CRUCIBLE:** a walking furnace ahead of the runner on the right (centre about screen x 950), facing left: a round iron belly with a hexagonal furnace door as its light, chimneys on its back, two heavy ladle arms. Sheet rows: stoke 6, pour 4 (low lane fire), vent 4 (high lane steam), cracked 4, down 2, then stoke, pour and vent again for one tank lost, two tanks lost and the fire showing.
**Fight, armor 5:** attacks are fire along the floor (low lane), steam at head height (high lane) and slag (snare). Between attacks it hangs out a **coolant tank**: a target at head height about 450 px ahead for 2.5 s. Shoot it to break armor; three tanks, each better guarded (more attacks before it). With 2 armor left the belly cracks: the core opens for 2.5 s after every pair of attacks and each piece needs three hits. Missed chances come round again.
**Heat and jaws (since changed):** in the first stage two windows in the belly fill with fire, one for each casting. The last tank takes the furnace door with it: the belly tears open around a bare heart, the windows go, and six jaws unfold and clench over it. That is the second stage, and nothing is drawn on top of it: the jaws strain when it is too hot, spread when the heart can be shot, and every hit tears one off for good. Three hits for each of the last two pieces of armor, so the sixth leaves none. Fire and steam also come in pairs, castings in twos, and some raised arms are feints.
**Castings (replaced the timed tanks):** CRUCIBLE pours a slab into the mold in its hand and sets it down in the runner's way, or hangs a plate on chains. While a casting glows (1 to 1.2 s), a round splashes it back and heats the furnace; once it has set it is iron, and is jumped or slid under. The plate hangs too high for a shot from the roof: it takes a jump. Its own attacks warm it as well, so a round that ran its course is never wasted. Too hot, it has to hang out a coolant tank, or open its cracked belly in the last two rounds.
**Backdraft (before the third tank, instead of slag):** CRUCIBLE breathes in for 2.2 s and then stands open in front of the gun for 0.85 s. A round through it sends the blast back inside and the tank comes at once, which still needs its own hit. A round that lands while the valve is swinging in, still shut, jams it. Untouched or jammed, the scrap comes back as a low wave to jump. Holding the trigger the whole time works about one time in four.

**Before**
- cinder: Eleven years I fed that fire. They told us it was scrap. Old drives, dead hardware.
- dispatch: It was people's records.
- cinder: I worked that out the week they replaced us with machines. Machines don't read the labels.
- dispatch: Can it be put out?
- cinder: It's got a Governor for a stove now. CRUCIBLE. It'll take some persuading.
- cinder: Hold the packet? No. I'll put it down where I can see it.

**Calls:** cinder "Slide under the crushers. They only\never look down when they're angry." / cinder "Scrap walls! Give 'em one round each!\nThese arms hate distance, so get CLOSE!" / cinder "That belt's tonight's batch. Grab what\nyou can reach." / unknown "...slowed the next crusher down.\nDon't thank me. Don't stop." / cinder "Somebody just saved my life, Dispatch.\nWas that you?" / dispatch "No. The same voice as in the ward.\nIt keeps helping us." / (boss) cinder "Three tanks keep it cool.\nLet's see it sweat." / (boss, 2 armor left) cinder "Belly's cracked. When it opens,\ngive it everything."
**After**
- crucible: FUEL... FUEL... FU...
- cinder: It's out. First dark night this district's ever had.
- dispatch: Cinder, where's the packet?
- cinder: On the belt behind me. I needed both hands. It was ten seconds.
- unknown: Ten was enough. A drone has it. It's on an armored freight, heading for the Archive.
- dispatch: You again. Get off this channel.
- unknown: I turned the cameras. I slowed the crusher. And I have to tell you something you won't like.
- switch: My name's Switch. You're not killing Governors. You're breaking their bodies. The rest goes home to The H.E.X.A.
- cinder: Say that again.
- switch: Four down. Four sixths of it is awake in one place now. You've been putting it back together.

## The Archive (id `archive`, slot 4)

**Runner** `vesper` (Dispatch guides by radio). **Boss** REDACTOR, id `redactor`. **Perks** `["quick"]`, kit `[]`. Unarmed. Title `THE ARCHIVE`. Edge: `DISPATCH REMEMBERS  /  Safe routes light up a moment before you need them.`

**Look:** deep night. Section 1 runs along the **roof of a moving freight train** (draw the roof as train cars; moving lights in `draw_extra` when motion is on). Sections 2 and 3 are the inside of an endless archive: shelves and drawers into darkness, paper drifting down, green reading lamps, with missing drawers like missing teeth. Deep green-black, old paper cream, brass. One backdrop set is enough if it works as "archive towers seen from the train" too.
**Skins:** low `boxes`, `trolley`, `lamp`; high `shelf`, `signal`, `tube`. Pad `papers` (a sprung stack). Tower `cabinet`. Snare `stamp` (a falling black stamp).
**Collectable:** `FILES`, "FILE SAVED": a drawer, closed when waiting, open with a warm light when saved.
(Since changed: `redaction.gd` drops a stamped case folder over each obstacle instead of a bar, the arrow stands above it, and the fight itself gives no arrows, labels or hints.) **Mechanic, "redaction":** a solid black bar covers a strip of the level about 500 px wide, including obstacles in it. The covered obstacles are first shown clearly for at least 1.2 s, then the bar drops. **Dispatch's memory** draws a faint cream arrow (up or down) over each covered obstacle just before the runner reaches it. With `game.controls.contrast` on, the bar is see-through.
**Sections:** THE FREIGHT (at the end the packet is won back: announce "PACKET RECOVERED"), THE STACKS, THE MISSING ROWS (redaction).

**REDACTOR:** ahead of the runner, hanging from a rail on the right (centre about screen x 960), facing left: a printing-press body, a huge black roller, long scissor arms, paper streaming from it, the hexagon light behind a slot. Sheet rows: hang 6, roll 4, cut 4 (scissors, high lane), jam 4, down 2.
**Fight, armor 4:** scissor cut (high lane), roller along the floor (low lane), stamp (snare). Then the **redaction round**: it shows a row of 2 low or high obstacles ahead (3 in later rounds, 420 px apart), waits, then blacks them out. Clear them all without a hit and the roller jams on its own paper: break armor. A hit repeats the round with the same row.
**The paper feed (second ability):** he comes down on the roof and prints a strip with bars to jump or slide under, and folds in the paper. Landing on a fold shoots a wad back into his rollers: they choke and armor breaks. Whoever misses every fold gets the filed row instead. Attacks come by chance, with feints and chains; rows hold two to four things, and two of them can change places in plain sight before they are inked over.
**The Black File** gets harder name after name: one letter gone at first, four at the end, two to choose from, then three, more alike and faster. See `STEPS` in `NECESSARY/c1/objectives/archive.gd`.

**Before**
- switch: The freight doesn't stop until the Archive. I can give you one green light, Vesper. Jump when I say.
- vesper: I can't see you. You're just static.
- switch: Good. Then neither can it.
- dispatch: Vesper... I worked there. Eleven floors down. I know every shelf.
- vesper: You never said.
- dispatch: I signed some of them. The deletions. They came across my desk and I signed them, and then one day I read one.
- dispatch: The packet is the last copy. I took it and I ran. Now I'm going to talk you back in.

**Calls:** switch "Green light. Couplings are loose, so\nmind the gaps between the cars." / vesper "Got the packet. The case is cracked.\nThere's light coming out." / dispatch "Don't... no. Look. You should have\nhad the choice from the start." / vesper "Faces. Thousands of them.\nDispatch, there are children in here." / dispatch "Left at the green lamps. I ate lunch\nthere for nine years." / switch "Governors vote. Six yes, one no.\nAsk me how I know. Actually, don't." / dispatch "REDACTOR. It blacks out what it can't\nanswer. I'll remember for you." / (boss, 2 armor left) dispatch "Low, then high, then low.\nIt always files in the same order."
**After**
- redactor: THIS LINE HAS BEEN... THIS LINE HAS BEEN...
- vesper: It's open. The packet's open. What am I looking at?
- dispatch: A voters' roll. Every person it erased still has a vote. That's why it erased them.
- switch: Give them their names back and the city can outvote The H.E.X.A. It counts in one place now, all of it. So it can be shut in there, too.
- dispatch: Where are you, Switch? Really?
- switch: There's one door. I'm on the wrong side of it.
- parity: Halt. Courier detected near Skybridge.
- vesper: Parity. It's me.
- parity: I know. That was a joke. I am told I should practise them.

## Skybridge (id `skybridge`, slot 5)

**Runner** `parity`. **Boss** WARDEN, id `warden_mk5`, name `WARDEN`. **Perks** `["plating"]`, kit `[]`. **`armed = true`.** Title `SKYBRIDGE`. Edge: `SHELL PLATING  /  The first hit is absorbed.`

**Look:** a storm. One immense fortified bridge, rain, searchlights, rows of closed gates, warning lamps, lightning far away behind black clouds, and at the end of it a district with no lights at all. Cold teal-grey and black with white searchlights and pink warning lamps. Rain in `draw_extra` when motion is on (thin, faint).
**Skins:** low `block`, `spikes`, `crate`; high `gate`, `searchlight`, `pylon`. Pad `spring` (a gate mechanism Parity opens). Tower `turret`. Snare `mine`.
**Collectable:** `COURIERS`, "NAME SPOKEN": memorial lamps Parity placed for couriers they stopped. Dark, then lit teal.
**Mechanic, "gates":** steel gates that close from above as you approach: slide under if low, or shoot the pink lock on the gate post early to raise it. Shooting is optional, sliding always works.
**Sections:** THE OUTER GATE, TWO HUNDRED AND TWELVE (collectables close together), THE LAST KILOMETRE (mines, drones, one `heavy`).

**WARDEN:** a new original design, not the old mech: a towering jailer ahead of the runner on the right (centre about screen x 950), facing left. Riot-shield shoulders, a barred ribcage with the hexagon light locked inside, a cannon arm and a ram arm. Parity is its small sibling: share the shell shapes and gold cracks appear as it breaks. Sheet rows: stand 6, cannon 4 (high lane), ram 4 (low lane shockwave), open 4 (ribcage open), kneel 2, then the first four rows again with the shield worn once and twice.
**Fight, armor 6, two phases of three:** two attacks, then the ribcage opens for 2.4 s: four hits break one piece. In phase 2 it drops its shield, attacks in threes, adds mines, and before each opening gives an order, `COME HOME`: a pink pull beam at the high lane for 1 s that must be slid under. Shots at a closed ribcage bounce off with a spark.
**The cell (last attack of armor 6, 5, 4 and 1):** WARDEN drops a cell around Parity and drags it along on a chain while its toothed rear wall closes in. The lit lock on the door is at the height of a slide, a standing shot or a jump. The last lock sends the door into WARDEN, and the ribcage stays open 0.9 s longer. Too late costs one stumble, the cell lifts and the ribcage opens as usual. See `CELLS` in `skybridge.gd`.
**Shield throw (replaced the Arrest Warrant):** WARDEN throws its shield low or high; a warning at the left edge shows where it comes back from behind. A shot at the light on it knocks it into WARDEN, and the next opening lasts longer. From the fourth piece of armor on it throws two halves.
**The opening punishes:** six bars around the open core light up one after another. Whoever does not break the core in time (3.5 to 3.85 s) gets two or three shockwaves, low, then high, then low again, one stumble at most, and the core heals. Rounds come by chance, with pairs, feints (grey dashes, no pink lane) and mines.

**Before**
- parity: I was built on this bridge. I stopped two hundred and twelve couriers here. I kept their names, because no one else would.
- vesper: And then one of them patched you up with gold solder.
- parity: You used too much. I have not removed it.
- dispatch: Beyond that bridge there's nothing on any map. Six years ago a whole district went dark.
- switch: It has a name. Blackout. That's where you need to take it.
- parity: Then I will walk home first, and open the gates from the inside.

**Calls:** parity "I placed these lamps. One for each.\nI had a great deal of time." / parity "The drones are calling me a fault.\nThey are correct. I am enjoying it." / switch "Every gate you shoot, I can hold open.\nFor a second. Maybe two." / dispatch "Parity, The H.E.X.A's voice just changed.\nIt sounds nearly awake." / parity "Two hundred and twelve. That was the\nlast lamp. Thank you for waiting." / parity "WARDEN is ahead. It taught me to\nstand still. I was a poor student." / (boss, 3 armor left) parity "It is asking me to come home.\nI am home. It is the visitor."
**After**
- warden_mk5: UNIT... RETURN... UNIT... WHY...
- parity: Two hundred and twelve names. It did not understand the answer.
- warden_mk5: SEAT SEVEN... YOU ARE... STILL LOCKED...
- vesper: Who's it talking to?
- switch: Me. There were seven Governors. Six voted to erase people. I voted no.
- dispatch: You're a Governor.
- switch: I'm what's left of one. They locked me in Blackout and cast my vote for me. I'm sorry. I should have said.
- vesper: You voted no. That's good enough.
- switch: Vesper, that was the sixth. It's whole now. Get off the bridge. Get off the bridge! (all five fall where they stand)
- dispatch: Vesper? Vesper, get up. Somebody get up. Please. I can't hear any of you, I can't h— (cut off)

## Blackout (id `blackout`, slot 6)

**Runner** `switch`. **Boss** The H.E.X.A, id `hexa`. Perks `[]`, kit `[]`. Title `BLACKOUT`. Edge: `ALL OF US  /  Switch changes into whoever is needed.` This is the finale: give it the most care. Read the other five boss sheets in `NECESSARY/c1/assets/bosses/` (look at them together, once).

**Look:** a dead district in total darkness, shapes barely visible: near-black indigo. Light comes only from what the runner has passed: street lamps come on **behind** the runner in warm gold, and stay on. The dark is painted, never laid over the runner. The whole district should be lit when looking back. No pink until The H.E.X.A.
**Skins:** low `rubble`, `deadcar` (its top quarter), `fusebox`; high `cables`, `deadsign`, `shutter`. Pad `mattress`. Tower `substation`. Snare `shard` (a hexagon tile).
**Collectable:** `LIGHTS`, "LIGHTS ON": building fuse doors, dark then lit gold.
**Changing shape:** override `runner()` to return the current runner id. A change happens at marked x positions: flash, `phase` sound, `game.announce("TETHER", 3)`, and set `game.combat_mode` (true for `cinder` and `parity`). The game already draws static fringes for Switch. Each stretch uses that runner's strength: vesper running and pads, tether anchors, hush sealed gates, cinder and parity drones. Since the perk list is fixed per chapter, keep it to what their moves need.
**Sections:** ONE VOICE (vesper, tether), TWO, THREE, FOUR (hush, cinder, parity), ALL OF US (a change every 1,500 to 2,000 px).

**The H.E.X.A:** ahead of the runner on the right, filling the screen from y 90 to 520 (centre about screen x 960): a shifting heap of hexagonal tiles and streaming numbers-like dashes, with one blank pale mask in the middle and six sides, each carrying a piece of a beaten boss: TRACE's claws, GANTRY's boom, REGISTRAR's ring, CRUCIBLE's furnace door, REDACTOR's roller, WARDEN's bars. Sheet about 360x400 per cell. Rows: drift 6, attack 4, open 4 (mask splits around a core), break 4, collapse 4.
**Fight, armor 9:**
(Since added: before each round of the second form The H.E.X.A rebuilds past districts with their set pieces, see `RECALLS` and `PLACES` in `NECESSARY/c1/districts/blackout.gd`. A place comes in as six-sided pieces that turn over one ring after the other, starting where The H.E.X.A is, and leaves the same way.)
(The loose tiles are `NECESSARY/c1/hexa/fragments.gd`: plates that tumble, alone or together as one rolling wave, `pour()`. They have no legs. The second form puts itself together from them, core first, in the twenty frames of `hexa_build.png`.)

(Since built, the fight has two phases: the six sides are armor 12 to 7, then `_change()` and the second form with armor 6 to 1. The five runners take five of those. The last one belongs to Switch: two attacks, the vote, and the dive in `NECESSARY/c1/hexa/hexa_show.gd` that takes it. See `NECESSARY/c1/districts/blackout.gd`.)

(Since built, the end: in "down" the five step out of Switch one after the other (`SPLIT`), then the relay. At the door Switch holds the swarm with a wall until Vesper is out and the door is shut, is buried, and is gone with it. All of that is drawn in `NECESSARY/c1/hexa/last_stand.gd`, on the clock of the mode "out". Nothing shows Switch getting away.)

(Since added: The H.E.X.A borrows more of the others' moves, see `NECESSARY/c1/hexa/hexa_moves.gd`: TRACE's lock, GANTRY's swinging load, castings from CRUCIBLE and WARDEN's long beam. Which attacks come is left to chance (`ROUNDS`, `SECOND_ROUNDS`), and from the third side on a raised claw can be a feint. TRACE's side now sends a hound on a leash of plates after the runner. Lured into the substation, it sends the charge back up the leash. Tests fix the chances with `fixed_dice`.)

1. **Six sides (armor 9 to 4).** One round per boss, in order. Switch becomes the right runner, and The H.E.X.A attacks like that boss with a short version of its idea: TRACE (claws from behind, then lure tiles into a tower), GANTRY (grapple anchor without a gap), REGISTRAR (deep scan, use Entanglement), CRUCIBLE (shoot the tank), REDACTOR (two covered obstacles, runner vesper), WARDEN (ribcage opens, shoot). Each round: two attacks, one chance, one piece of armor. 10 to 14 seconds each.
2. **The prediction (armor 3 to 1).** The H.E.X.A counts the player's answers over the last few seconds. Two lanes light up ahead, high and low, both answerable. It marks the answer it **expects** (the one used most recently) in pink with "PREDICTED": that lane's attack is real; the other is safe. So whatever you did last time is wrong this time. Show it clearly with a 1.4 s warning. Three correct surprises, one armor each.
3. **The vote (armor 0).** The H.E.X.A cannot attack. The runner is vesper. For about 8 s the screens behind light up in gold one after another; announce each district by name; The H.E.X.A collapses. Then:
4. **The door.** Runner is `switch` alone. The H.E.X.A's tiles roll along the ground in one wave from the left behind the runner, and a bright doorway stands about 1,400 px ahead with the six silhouettes going through it. Any jump or slide counts as running. Hint: `You don't have to run.` If the player gives **no input for 2.5 s**, `pace()` eases to 0, Switch stops and turns the light out: the door closes, the tiles freeze, silence for 2 s, `win()`. If Switch reaches the door, the moment starts again with the tiles closer (never a failure, no stumbles). Cancel a slide latch when the scene starts.

**Before**
- vesper: ...where is everybody? I can't feel my hands.
- hush: You do not have hands. We are inside it. I have been here before, a little.
- cinder: I can hear all of you. Not on the radio. In my head.
- parity: It took six minds and expects them to fade separately.
- switch: It always makes the same mistake. Hold on to me.
- tether: Hold on to what? You're static.
- switch: So are you. Six people and one lost vote. It's a heap of six that never agreed to be one. We could.
- vesper: Then let's run.

**Calls** (all speakers are inside Switch): switch "Lamps come on behind us. I used to do\nthat for everyone, every night." / tether "My turn. Feet off the ground.\nTrust the cable." / hush "I am only half here.\nIt has never been so useful." / cinder "Oh, I like having two good arms." / parity "Two hundred and thirteen.\nI am adding you, Switch." / dispatch "I'm here too. I don't know the way.\nI never thought I'd say that." / vesper "Listen to us. That's one voice." / (boss) hexa "We are not cruel. We are the average\nof everything you have ever done." / (boss, 3 armor left) switch "It knows what you did last.\nSo don't do it again." / (boss, 0 armor) hexa "The vote must be unanimous." / (0 armor, a few seconds later, by calling `game.radio.receive("switch", ...)` yourself) switch "Then you've lost. I still say no."
**After** (on Skybridge, where they fell)
- vesper: Switch? (then nobody says anything for a while)
- tether: I'm here. Cinder's here. Hush is... yeah. All of her.
- parity: Five here. One on the radio. I count six.
- dispatch: Nothing is moving in there. Not one tile. And the door only locks from the inside.
- dispatch: They were in there for six years. They were free for one night.
- cinder: Look up. All of you, look up.
- tether: Oren. Ines. Forty metres tall. All of them. There must be thousands.
- hush: Number nine has a name. I had forgotten how it sounded.
- dispatch: There's one row left, Vesper. It's yours. Tell me what to write.
- vesper: Write Switch.
- vesper: I've got a delivery to make.
