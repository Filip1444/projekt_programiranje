# Breakline runners

Original characters for Breakline, drawn for this project. They are the approved redesign of 2026-12-26, animated for the game.

In this city people are identified by their faces, so runners never show one. Every face carries the same broken line of light: the Breakline.

| Runner | Role | Idea |
|---|---|---|
| Vesper | The Carrier (lead) | Pale hooded coat, a red scarf that never settles, the packet in plain view |
| Tether | The Rigger | Built the crossings that runners swing on: hard hat, mirrored visor, a spool on the back |
| Hush | The Phased | Went through a scanner and never fully came back: a pointed hood with nothing in it, and a wide night-coloured cloak that leaves in blocks |
| Cinder | The Furnace Hand | Foundry worker replaced by machines: plated hood, long braid, burning coat tails |
| Parity | The Defector | Warden unit built to stop couriers, repaired by one: broken porcelain mended with gold |
| Switch | The Lamplighter | The seventh Governor, who lit the lamps and voted no: a street lamp for a head, a midnight coat torn at the thigh, and the lamplighter's pole |

Two contacts speak over the radio. **Dispatch** is an archivist in a buckled teal coat whose visor scrolls records, with one row always blank. Dispatch has every move too, but the whole figure is seen only once, as a dark shape at the end of Blackout. **Switch** is only ever a glitch in the signal: they help as "???" first, give a name in chapter 4, and are seen in person only in Blackout, where the game draws their clean sheet torn and glitched (`runner_art.gd`, `glitch()`).

## Files

`global/` holds the characters and the shared drawing tools. `chapter_1/`, `chapter_2/` and `chapter_3/` hold what belongs to one chapter. Run every script from the project root.

- `global/logo-concepts/`: the three logo proposals. The second one is in the game.

- `global/districts/city.png`: the endless Run's street, with its roof, deck and obstacles. Rebuild with `py SPRITES-suggestions/global/source/city.py`.
- `chapter_1/districts/lowline.png`: the first district with all its props. Rebuild with `py SPRITES-suggestions/chapter_1/source/lowline.py`.
- `chapter_1/bosses/trace.gif`, `chapter_1/bosses/trace.png`: TRACE, the first boss. Rebuild with `py SPRITES-suggestions/chapter_1/source/trace.py`.
- `global/source/life.py`: people, aircraft, falling landmarks and smoke for the backdrops, the market flood, and the arch on Skybridge's carriers.
- `chapter_1/source/supports.py`: what hanging obstacles hang from in each district, the rails over Foundry's wheels and Skybridge's cells, and the market at the end of the Lowline.
- `global/contacts/`: portraits of everyone who talks, one row each for calm, angry, sad, surprised and panicked, four 48x48 frames per row. Each is the approved figure seen from close by (`global/source/closeups.py`), with their district behind them (`global/source/busts.py`). `switch.png` is the static the radio shows, `switch_seen.png` is Switch in person. `moods.png` shows them all. Rebuild with `py SPRITES-suggestions/global/source/moods.py`, about half a minute.
- `global/bigart/`: a big picture of each of the seven, 96x120 pixels shown at 12 times the size, and `everyone.png` with all of them, in the looks from before the redesign. Not used by the game. Rebuild with `py SPRITES-suggestions/global/source/bigart.py`.
- `global/bigart/switch-concepts/`: three proposals for a new Switch, for choosing between. Rebuild with `py SPRITES-suggestions/global/source/switch_concepts.py`. A, the Lamp, was chosen on 2026-12-26.
- `global/bigart/crew-concepts/`: three new looks each for Vesper, Tether, Hush, Cinder, Parity and Dispatch, the first round. 1 was chosen for Vesper, Tether, Hush and Cinder, 3 for Parity. Replaced by `global/bigart/crew/`. Rebuild with `py SPRITES-suggestions/global/source/concepts.py`.
- `global/bigart/crew/`: the chosen looks remade in far more detail, with Dispatch in a buckled coat and combat boots and Switch as the Lamp, and `everyone.png` with all seven. Approved on 2026-12-26: the game's sprites and speaking icons are made after these. Each figure is sculpted in 3D and printed as flat pixels: `sculpt.py` does the drawing, `wardrobe.py` holds the clothes, `crew_<name>.py` is one character. Rebuild with `py SPRITES-suggestions/global/source/crew.py [name]`; needs numpy, scipy, numba and Pillow.
- `chapter_1/introductions/`: the six runners, each in a place of their own. The game shows these the first time somebody is met in a cutscene. Dispatch's is kept for Chapter 2, in `chapter_2/introductions/dispatch.png`. `global/source/places.py` builds the places out of boxes and pillars and prints them in 64 colours; `chapter_1/source/introduce.py` puts the figures in, with their shadow and reflection, and writes the game's layers to `rooftop-pursuit/chapter_1/assets/intros/`, with what each entrance needs: a white shape, Tether's swing, Switch's street with its lamps coming on. Rebuild with `py SPRITES-suggestions/chapter_1/source/introduce.py`.
- `chapter_2/introductions/malachi.png`: the splash of Malachi Reeve for Chapter 2, drawn on 2026-12-26 and waiting for approval: a suit, a cape of records, a visor with a level line, filing drawers for shoulder pads. Not in the game, because nobody learns this name in Chapter 1. `malachi_figure.png` and `malachi_place.png` are the same picture in two layers. Rebuild with `py SPRITES-suggestions/chapter_2/source/malachi.py`; the figure is in `chapter_2/source/crew_malachi.py`.

- `global/lineup.png`, `global/running.gif`: the whole roster.
- `global/<runner>/moves.gif`: every move, playing.
- `global/<runner>/sheet.png`: all frames, one move per row, 96x104 cells, facing right, feet at (50, 98).
- `global/<runner>/standing.png`: the standing pose alone.
- `global/animations.json`: row, frame count, speed and looping for each move, where the feet sit in a cell and where the hand holds the rope. The run is 12 frames at 27 a second. `rooftop-pursuit/global/runner_art.gd` has the same numbers; change both.
- `global/source/`: the drawings. `doll.py` is the jointed figure with its moves and the simulated cloth, `outfits.py` dresses it as each of the seven, `rig.py` keeps the timing of the older poses. `runners.py` holds the runners from before the redesign and is no longer used.
- Rebuild every sheet, here and in the game, with `py SPRITES-suggestions/global/source/build.py [name ...]` (about a minute), then `lineup.png`, `running.gif` and `animations.json` with `build.py overview`. To look at a few frames while drawing: `py SPRITES-suggestions/global/source/try_out.py vesper 4 6 run`, which writes `artifacts/story/sculpt/look.png`.

Draw frames at 1:1. A standing runner is about 67 px tall, close to the game's 65 px collision height.
