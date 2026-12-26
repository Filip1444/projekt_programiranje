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

- `districts/city.png`: the endless Run's street, with its roof, deck and obstacles. Rebuild with `py SPRITES-suggestions/source/city.py`.
- `districts/lowline.png`: the first district with all its props. Rebuild with `py SPRITES-suggestions/source/lowline.py`.
- `bosses/trace.gif`, `bosses/trace.png`: TRACE, the first boss. Rebuild with `py SPRITES-suggestions/source/trace.py`.
- `source/life.py`: people, aircraft, falling landmarks and smoke for the backdrops, the market flood, and the arch on Skybridge's carriers.
- `source/supports.py`: what hanging obstacles hang from in each district, the rails over Foundry's wheels and Skybridge's cells, and the market at the end of the Lowline.
- `contacts/`: portraits of everyone who talks, one row each for calm, angry, sad, surprised and panicked, four 48x48 frames per row. Each is the approved figure seen from close by (`source/closeups.py`), with their district behind them (`source/busts.py`). `switch.png` is the static the radio shows, `switch_seen.png` is Switch in person. `moods.png` shows them all. Rebuild with `py SPRITES-suggestions/source/moods.py`, about half a minute.
- `bigart/`: a big picture of each of the seven, 96x120 pixels shown at 12 times the size, and `everyone.png` with all of them, in the looks from before the redesign. Not used by the game. Rebuild with `py SPRITES-suggestions/source/bigart.py`.
- `bigart/switch-concepts/`: three proposals for a new Switch, for choosing between. Rebuild with `py SPRITES-suggestions/source/switch_concepts.py`. A, the Lamp, was chosen on 2026-12-26.
- `bigart/crew-concepts/`: three new looks each for Vesper, Tether, Hush, Cinder, Parity and Dispatch, the first round. 1 was chosen for Vesper, Tether, Hush and Cinder, 3 for Parity. Replaced by `bigart/crew/`. Rebuild with `py SPRITES-suggestions/source/concepts.py`.
- `bigart/crew/`: the chosen looks remade in far more detail, with Dispatch in a buckled coat and combat boots and Switch as the Lamp, and `everyone.png` with all seven. Approved on 2026-12-26: the game's sprites and speaking icons are made after these. Each figure is sculpted in 3D and printed as flat pixels: `sculpt.py` does the drawing, `wardrobe.py` holds the clothes, `crew_<name>.py` is one character. Rebuild with `py SPRITES-suggestions/source/crew.py [name]`; needs numpy, scipy, numba and Pillow.
- `bigart/introductions/`: the same seven, each in a place of their own. The game shows these the first time somebody is met in a cutscene, except Dispatch, whose picture is kept for Chapter 2. `source/places.py` builds the places out of boxes and pillars and prints them in 64 colours; `source/introduce.py` puts the figures in, with their shadow and reflection, and writes the game's layers to `rooftop-pursuit/assets/intros/`, with what each entrance needs: a white shape, Tether's swing, Switch's street with its lamps coming on. Rebuild with `py SPRITES-suggestions/source/introduce.py`.

- `lineup.png`, `running.gif`: the whole roster.
- `<runner>/moves.gif`: every move, playing.
- `<runner>/sheet.png`: all frames, one move per row, 96x104 cells, facing right, feet at (50, 98).
- `<runner>/standing.png`: the standing pose alone.
- `animations.json`: row, frame count, speed and looping for each move, where the feet sit in a cell and where the hand holds the rope. The run is 12 frames at 27 a second. `rooftop-pursuit/runner_art.gd` has the same numbers; change both.
- `source/`: the drawings. `doll.py` is the jointed figure with its moves and the simulated cloth, `outfits.py` dresses it as each of the seven, `rig.py` keeps the timing of the older poses. `runners.py` holds the runners from before the redesign and is no longer used.
- Rebuild every sheet, here and in the game, with `py SPRITES-suggestions/source/build.py [name ...]` (about a minute), then `lineup.png`, `running.gif` and `animations.json` with `build.py overview`. To look at a few frames while drawing: `py SPRITES-suggestions/source/try_out.py vesper 4 6 run`, which writes `artifacts/story/sculpt/look.png`.

Draw frames at 1:1. A standing runner is about 67 px tall, close to the game's 65 px collision height.
