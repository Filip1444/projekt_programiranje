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

`global/art/` holds the characters and the shared drawing tools. `c1/art/`, `c2/art/` and `c3/art/` hold what belongs to one chapter. Run every script from the project root.

- `global/art/logo-concepts/`: the three logo proposals. The second one is in the game.

- `global/art/districts/city.png`: the endless Run's street, with its roof, deck and obstacles. Rebuild with `py global/art/source/city.py`.
- `global/art/map/city_map.png`: the map of Lychnus, the city, redrawn and approved on 2026-12-27. Seven districts grown together with crooked borders, each with its own kind of streets, and a ravine instead of a river that cuts off Blackout; roughly a hexagon in outline. The packet's route is drawn on it. 480x270 pixels shown at 4 times the size (`*_native.png` is 1:1), `city_map_clean.png` has no words or route. Not used by the game. Rebuild with `py global/art/source/city_map.py`, about ten seconds.
- `c1/art/districts/lowline.png`: the first district with all its props. Rebuild with `py c1/art/source/lowline.py`.
- `c1/art/bosses/trace.gif`, `c1/art/bosses/trace.png`: TRACE, the first boss. Rebuild with `py c1/art/source/trace.py`.
- `global/art/source/life.py`: people, aircraft, falling landmarks and smoke for the backdrops, the market flood, and the arch on Skybridge's carriers.
- `c1/art/source/supports.py`: what hanging obstacles hang from in each district, the rails over Foundry's wheels and Skybridge's cells, and the market at the end of the Lowline.
- `global/art/contacts/`: portraits of everyone who talks, one row each for calm, angry, sad, surprised and panicked, four 48x48 frames per row. Each is the approved figure seen from close by (`global/art/source/closeups.py`), with their district behind them (`global/art/source/busts.py`). `switch.png` is the static the radio shows, `switch_seen.png` is Switch in person. `moods.png` shows them all. Rebuild with `py global/art/source/moods.py`, about half a minute.
- `global/art/bigart/`: a big picture of each of the seven, 96x120 pixels shown at 12 times the size, and `everyone.png` with all of them, in the looks from before the redesign. Not used by the game. Rebuild with `py global/art/source/bigart.py`.
- `global/art/bigart/switch-concepts/`: three proposals for a new Switch, for choosing between. Rebuild with `py global/art/source/switch_concepts.py`. A, the Lamp, was chosen on 2026-12-26.
- `global/art/bigart/crew-concepts/`: three new looks each for Vesper, Tether, Hush, Cinder, Parity and Dispatch, the first round. 1 was chosen for Vesper, Tether, Hush and Cinder, 3 for Parity. Replaced by `global/art/bigart/crew/`. Rebuild with `py global/art/source/concepts.py`.
- `global/art/bigart/crew/`: the chosen looks remade in far more detail, with Dispatch in a buckled coat and combat boots and Switch as the Lamp, and `everyone.png` with all seven. Approved on 2026-12-26: the game's sprites and speaking icons are made after these. Each figure is sculpted in 3D and printed as flat pixels: `sculpt.py` does the drawing, `wardrobe.py` holds the clothes, `crew_<name>.py` is one character. Rebuild with `py global/art/source/crew.py [name]`; needs numpy, scipy, numba and Pillow.
- `c1/art/introductions/`: the six runners, each in a place of their own. The game shows these the first time somebody is met in a cutscene. Dispatch's is kept for Chapter 2, in `c2/art/introductions/dispatch.png`. `global/art/source/places.py` builds the places out of boxes and pillars and prints them in 64 colours; `c1/art/source/introduce.py` puts the figures in, with their shadow and reflection, and writes the game's layers to `c1/assets/intros/`, with what each entrance needs: a white shape, the parts Tether is put together from, Switch's street with its lamps coming on. Rebuild with `py c1/art/source/introduce.py`.
- `c2/art/introductions/malachi.png`: the splash of Malachi Reeve for Chapter 2, drawn on 2026-12-26 and waiting for approval: a suit, a cape of records, a visor with a level line, filing drawers for shoulder pads. Not in the game, because nobody learns this name in Chapter 1. `malachi_figure.png` and `malachi_place.png` are the same picture in two layers. Rebuild with `py c2/art/source/malachi.py`; the figure is in `c2/art/source/crew_malachi.py`.

- `global/art/lineup.png`, `global/art/running.gif`: the whole roster.
- `global/art/<runner>/moves.gif`: every move, playing.
- `global/art/<runner>/sheet.png`: all frames, one move per row, 96x104 cells, facing right, feet at (50, 98).
- `global/art/<runner>/standing.png`: the standing pose alone.
- `global/art/animations.json`: row, frame count, speed and looping for each move, where the feet sit in a cell and where the hand holds the rope. The run is 10 frames at 22.5 a second (`RUN` in `doll.py`); `CARRY_RUN` and `GUN_TIPS` in the game follow it. `global/runner_art.gd` has the same numbers; change both.
- `global/art/source/`: the drawings. `doll.py` is the jointed figure with its moves and the simulated cloth, `outfits.py` dresses it as each of the seven, `rig.py` keeps the timing of the older poses. `runners.py` holds the runners from before the redesign and is no longer used.
- `global/art/crew/`: the five who built the Span with Tether (Oren, Ines, Hollis, Greta, Pip), in the same format, drawn by `workers.py`; see `global/docs/crew.md`. How everybody goes down (the move `defeat`) is in `falls.py`. `build.py crew` rebuilds the five, `build.py <name> move=defeat` one row without touching the others.
- Rebuild every sheet, here and in the game, with `py global/art/source/build.py [name ...]` (about a minute), then `lineup.png`, `running.gif` and `animations.json` with `build.py overview`. To look at a few frames while drawing: `py global/art/source/try_out.py vesper 4 6 run`, which writes `artifacts/story/sculpt/look.png`.

Draw frames at 1:1. A standing runner is about 67 px tall, close to the game's 65 px collision height.
