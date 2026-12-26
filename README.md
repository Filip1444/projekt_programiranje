# BREAKLINE — Rooftop Pursuit

An original Godot rooftop parkour game inspired by chase games such as Vector, set in a neon cyberpunk city. It does not use Vector artwork, branding or audio.

Double-click **Play.cmd** to play or **Edit.cmd** to open the project in Godot. The portable engine is in `tools/godot`; the editable project is `rooftop-pursuit/project.godot`.

After cloning from GitHub, download Godot **4.7.2 for Windows** from the official Godot releases and extract its standard and console executables into `tools/godot/`. The launchers and test wrapper expect `Godot_v4.7.2-stable_win64.exe` and `Godot_v4.7.2-stable_win64_console.exe`. The engine, generated imports, local saves, and test artifacts are excluded from Git. You can also import `rooftop-pursuit/project.godot` in an installed compatible Godot editor. Running the scripts requires Python; the test runner also requires PowerShell. For Linux, see [docs/LINUX.md](docs/global/LINUX.md).

To make a build for playtesters, put the official 4.7.2 export templates and `SHA512-SUMS.txt` in `tools/godot/` and run `py scripts/export-playtest.py`. The zip for Windows ends up in `artifacts/playtest/`. The build name shown in the main menu is `config/version` in `project.godot`.

## Folders

The game (`rooftop-pursuit/`), the drawings (`SPRITES-suggestions/`) and the documents (`docs/`) are each sorted the same way:

| Folder | What is in it |
|---|---|
| `global/` | What every chapter uses: movement, menus, saves, the endless Run, the characters, sounds and downloaded packs |
| `chapter_1/` | The seven districts, their bosses, objectives, scenes and introductions |
| `chapter_2/` | Story drafts and the first pictures. Nothing in the game yet |
| `chapter_3/` | Empty so far |

Each of them keeps its own `assets/` and `tests/` in the game, and its own `source/` with the drawing scripts. Older reports in `docs/global/superpowers/` and the Chapter 1 plans name files as they were called at the time, before this sorting.

## Modes

**Story** follows one packet across seven districts, each with its own look, boss and collectables, carried by runners who never show their faces: Vesper, Tether, Hush, Cinder and Parity, and Switch in the last one. Each runner brings a different ability. Each district also has its own set piece, such as a flooding roof, a collapsing bridge or a train changing tracks (`set_pieces.gd`). Bosses explain a move only the first few times, and again after it hits you. Each chapter opens and closes with an animated cutscene staged in the district itself (`cutscene.gd` plays `cutscene_scripts.gd`). The first time somebody is met, the scene stops for a big picture of them in a place of their own (`introduction.gd`). Everybody comes into it differently, and Dispatch does not get one yet. Finished chapters can be replayed, checkpoints and chapters are saved, and the story never changes your records in Run. Each district is one file in `rooftop-pursuit/chapter_1/districts/`; the story is in [the story concept](docs/chapter_1/storyconcept.md).

Every finished district gets a **rank** from D to S, or a gold **P** for a perfect run: everything collected, no stumbles and no retries. Those three things are graded one by one and added up. Going on from a checkpoint costs a retry, also after quitting; restarting the district begins a clean attempt. The best rank stays next to the district in the story menu, even when the story is started over. The limits are at the top of `rank.gd`.

**Run** is an endless chase over generated rooftops. Pick a runner and a difficulty:

- **Easy:** more breathing room and lighter mistake penalties, without gunfire.
- **Normal:** closer pursuit and less room for mistakes, without gunfire.
- **Hunted:** the closest pursuit plus real projectiles. A dashed aim warning precedes every shot. **High shot:** slide or jump. **Low shot:** jump; sliding will not work. Aim is locked before firing.

**Runners.** Vesper is available from the start. Tether, Hush, Cinder and Parity each join when you beat their story chapter (2, 3, 4 and 6). Starting the story over keeps them. In Run all runners move the same; the choice changes the look and the trail color. Switch is not playable outside the story. `roster.gd` holds these rules.

## Controls

- **Space / W / Up** jumps. Hold for height, tap for a lower arc. Hold **S / Down** to slide.
- Hold jump near a magenta entry wall to wall-run onto a high route. Tap jump again during the wall run to **wall-kick**. A jump close to a low crate vaults it. Hold slide when landing from a raised route to **roll**.
- Hold **Q / right click / LT** near an illuminated anchor to swing, and let go when the circle around the hand lights up. A lower route is always available in Run.
- **E / Shift** uses **Entanglement**, which only Hush has: two seconds of passing through obstacles and shots, then twelve seconds of rest. Gaps and drone capture remain dangerous.
- **F / left click** fires for armed story runners, **R** reloads. Otherwise **R** starts a fresh route.
- The game starts in full screen. **F11** or **Alt + Enter** switches between that and a window, and the choice is remembered. The window has its own title bar (`title_bar.gd`): drag it to move, double-click it for full screen. In full screen the bar comes out in menus when the mouse touches the top edge.
- The program opens on `boot.gd`, which owns the window and shows the loading screen and title (`opening.gd`) while `main.tscn` loads in the background.
- The run pauses by itself when you switch to another window or the controller disconnects.
- **Escape** pauses, **M** returns to the main menu. Menus work with mouse, arrows / Tab and Enter, or a controller.

**Settings → Controls** supports keyboard, mouse and controller remapping. **Accessibility** has separate volumes, HUD text size, hit flash, camera shake, high contrast hazard outlines and hold or toggle slide. **Motion: Reduced** disables decorative movement; warnings and timers stay visible. **Credits** contains authors, source links and licenses.

## How a run works

Runs travel through **Signal Ward, The Foundry, Skybridge and Blackout**, with recovery, technical and pressure stretches. Each 1,200-metre district transition freezes the run for a choice of three upgrades that last until the run ends: Double Jump, Shield, Lifeline, Breaker, Magnet, Overflow, Second Wind, Showoff and, on Hunted, Slow Motion. `run_director.gd` describes them. Shield and Lifeline recharge in every district. District set pieces add billboards, crumbling panels, cranes, three-way forks with a live rail, and sky crossings with a grapple anchor.

The whole run speeds up as you go, and never stops: 8% of the starting speed per district on Easy, 12% on Normal and Hunted. Jumps cover the same distance at any speed, so only your time to react shrinks. Story levels keep a fixed speed.

Mistakes slow you and let the Trace drone gain ground; clean clears restore some lead. Falling or capture ends the run. Clean moves earn **style points**. Chain them within six seconds to build **Flow**, a multiplier up to **x5**; varied moves pay more than repeated ones. Clean upper routes award a completion bonus. **Signal trails** are amber diamonds: each earns points, and a whole group counts as one Flow move.

Distance and score records are separate for each difficulty. **Retry This Route** replays the same seed with the same upgrade offers; **Run Again** or **R** generates a new route. **Route Ghost** shows your best attempt on a route you retry; ghosts last until the game is closed. A world marker shows your best distance.

Progress is saved locally in `progress.cfg`. The previous complete save is kept as `progress.cfg.bak` and is used automatically if the main file is missing or damaged. Records of modes that no longer exist (Combat, Daily Run, operations, challenges and trail colors) are left in the file but not used.

## Development

`scripts/run-godot.py` keeps runtime saves, logs and temporary data inside `artifacts/runtime`. All task file edits must remain within this project; see `AGENTS.md`.

Run **`./scripts/test-game.ps1`** for every test suite. It runs up to four at a time (`-Jobs 1` runs them one by one, `-Suites hud,parkour` picks some), reports every failure at the end, and rejects runtime and script errors even when Godot exits with code zero. A single suite: `py scripts/run-godot.py --headless --path rooftop-pursuit --script global/tests/<name>.gd` (or `chapter_1/tests/<name>.gd`. A bot plays every story chapter from start to finish. `*_screens.gd` and `screens.gd` in those folders capture screenshots in a window. GitHub Actions runs the same suites on pushes to `main` and on pull requests.

## Art and sound

The six runners, the endless city, the districts, bosses, drones and story effects are original, drawn by the `source/` folders in `SPRITES-suggestions/`. The shot and explosion frames, two sounds and the soundtrack (**sci_fi_platformer02 by Pascal Belisle / thetoadz**) come from Ansimuz's Warped City; other sounds are by Kenney and the typeface is Rajdhani. See [the asset library](rooftop-pursuit/global/assets/README.md) for contents, sources and licenses.
