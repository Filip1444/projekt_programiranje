# Breakline runners

Original characters for Breakline, drawn for this project. Vesper is the runner in every mode, and story mode stars all six.

In this city people are identified by their faces, so runners never show one. Every face carries the same broken line of light: the Breakline.

| Runner | Role | Idea |
|---|---|---|
| Vesper | The Carrier (lead) | Carries the packet in plain view on the back hip |
| Tether | The Rigger | Built the crossings that runners swing on |
| Hush | The Phased | Went through a scanner and never fully came back |
| Cinder | The Furnace Hand | Foundry worker replaced by machines |
| Parity | The Defector | Warden unit built to stop couriers, repaired by one |
| Switch | The Lamplighter | The seventh Governor, who lit the lamps and voted no: a street lamp over the shoulder, a lantern, and light where their tile was |

Two contacts speak over the radio. **Dispatch** is an archivist whose visor scrolls records, with one row always blank. **Switch** is only ever a glitch in the signal: they help as "???" first, give a name in chapter 4, and are seen in person only in Blackout, where the game draws their clean sheet torn and glitched (`runner_art.gd`, `glitch()`).

## Files

- `districts/lowline.png`: the first district with all its props. Rebuild with `py SPRITES-suggestions/source/lowline.py`.
- `bosses/trace.gif`, `bosses/trace.png`: TRACE, the first boss. Rebuild with `py SPRITES-suggestions/source/trace.py`.
- `source/life.py`: people, aircraft, falling landmarks and smoke for the backdrops, the market flood, and the arch on Skybridge's carriers.
- `source/supports.py`: what hanging obstacles hang from in each district, the rails over Foundry's wheels and Skybridge's cells, and the market at the end of the Lowline.
- `contacts/`: portraits of everyone who talks, one row each for calm, angry, sad, surprised and panicked, four 48x48 frames per row. `moods.png` shows them all. Rebuild with `py SPRITES-suggestions/source/moods.py`.

- `lineup.png`, `running.gif`: the whole roster.
- `<runner>/moves.gif`: every move, playing.
- `<runner>/sheet.png`: all frames, one move per row, 112x88 cells, facing right.
- `<runner>/standing.png`: the standing pose alone.
- `animations.json`: row, frame count, speed and looping for each move, and where the feet sit in a cell.
- `source/`: the drawings and the rig. Rebuild everything with `py SPRITES-suggestions/source/build.py`.

Draw frames at 1:1. A standing runner is about 67 px tall, close to the game's current 65 px.
