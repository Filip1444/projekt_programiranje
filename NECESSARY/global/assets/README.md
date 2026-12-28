# Downloaded asset library

Paths here start in `NECESSARY/global/assets/`, unless they begin with `c1/`, which means `NECESSARY/c1/assets/`. Of the downloaded packs, `vendor/` here has only the files the game loads, with their licenses. The complete packs, used or not, are in `DEBUG/vendor/`.

The endless city (`districts/city/`: skyline, roof, decks and obstacles) is original, drawn by `DEBUG/art/global/source/city.py`. From Ansimuz's **Warped City** (`vendor/warped-city/`, CC0 artwork) the game still loads the shot, shot-hit and explosion frames and two sounds. It also uses the included **sci_fi_platformer02** soundtrack by **Pascal Belisle / thetoadz**, with attribution on Settings → Credits as required by the included music license. The Rajdhani fonts (`vendor/rajdhani/`) use SIL OFL 1.1. Original license files are preserved. `cyber_art.gd` composes the art, `runner.gd` handles movement and audio, and `progression.gd` handles style points and Flow. See `vendor/warped-city/SOURCE.md` for provenance and music permission.

Seven original Kenney packs remain in `DEBUG/vendor/` as the earlier asset library. The game retains Kenney's footsteps/impacts, interface clicks, and short result jingles. The earlier cartoon characters and environment images are no longer used. In-game attribution appears only at **Settings → Credits**.

| Pack | Intended use | Source |
| --- | --- | --- |
| Platformer Pack Industrial | Metal platforms, industrial obstacles, props | https://kenney.nl/assets/platformer-pack-industrial |
| Platformer Art Buildings | Building facades, rooftop and city details | https://kenney.nl/assets/platformer-art-buildings |
| Platformer Characters | Character poses and separate limbs for player/chaser animation | https://kenney.nl/assets/platformer-characters |
| Background Elements | Sky and background decoration | https://kenney.nl/assets/background-elements |
| Impact Sounds | Concrete footsteps, landings, collision sounds | https://kenney.nl/assets/impact-sounds |
| UI Audio | Start, pause and menu feedback | https://kenney.nl/assets/ui-audio |
| Music Jingles | Short win/lose cues; not a continuous soundtrack | https://kenney.nl/assets/music-jingles |

All packs are by Kenney and include their original CC0 license files. See each pack's `License.txt` (or `license.txt`). `DEBUG/vendor/manifest.json` records original source pages, archive SHA256 hashes, extracted file counts, and sizes. Original archives are kept on the original computer at `DEBUG/tools/asset-downloads/`.

Character poses and limbs provide a starting point, rather than a finished set of fluid parkour animations. We can animate the separate limbs or build additional sprite frames to cover running, jumping, sliding, stumbling, and capture. Environment packs are modular and can be tinted to retain the current silhouette/city style.

To fetch the same selection again, run `powershell.exe -NoProfile -ExecutionPolicy Bypass -File DEBUG/scripts/download-assets.ps1` from the workspace root. This uses the site's official current download-button flow and checks that every extracted pack contains a license.

# Archived runners and Warden

The game uses six original runners made for this project: Vesper, Tether, Hush, Cinder, Parity and Switch (`characters/runners/`). They are sculpted in 3D and printed as pixels by `DEBUG/art/global/source/build.py`, which also rebuilds the sheets. `dispatch.png` is there as well: the game shows it once, as a dark shape at the end of Blackout. In Run the player picks among the five they have unlocked (`roster.gd`). Signal, the original Warped City courier, is retired and no longer loaded; the source pack remains under `DEBUG/vendor/warped-city/`. Nova previously used Ansimuz's CC0 Warped Caves explorer sprites and a rooftop race unlock. Nova, Rift and Ion are archived characters. `DEBUG/vendor/ansimuz-runners/` keeps the source links, licenses and hashes. `DEBUG/scripts/import-ansimuz-runners.py` is the archival import utility.

The unused CraftPix pack and its original attribution remain under `DEBUG/vendor/cyberpunk-characters/` for provenance; the game no longer loads those models.

The seven story districts (`c1/districts/`), their bosses (`c1/bosses/`), all drones (`drones/`) and the smoke, the packet and the four H.E.X.A sounds (`effects/`) are original too, each drawn by its own script in the `art/source/` folders.

Dispatch and Switch are also original (`characters/contacts/`, drawn by `DEBUG/art/global/source/`: `closeups.py` takes each head and shoulders from the same sculpture, `contacts.py` draws Switch's static, and `moods.py` writes one sheet per speaker, a row per mood with four 48x48 frames, plus `marks.png`). Switch appears only as signal noise, and as "???" until chapter 4 names them. The earlier Warped portraits remain in `DEBUG/vendor/warped-portraits/` for reference and are not loaded.

The pictures that introduce the six runners (`c1/intros/`) are original as well: `<name>_place.png` is the place and `<name>.png` the figure, both 360x180 and shown at four times the size by `introduction.gd`. `_shape`, `_swing` and `_lamps` are for their entrances. They are made by `DEBUG/art/c1/source/introduce.py`.

The operation Warden, retired together with its mode, used **Mech Unit and Explosion by Luis Zuno / Ansimuz**, from the **Sideview Sci-Fi Patreon Collection**, **CC0**. Source: https://opengameart.org/content/sideview-sci-fi-patreon-collection. Frames and the original license stay in `DEBUG/vendor/warden-mech/` for reference and are not loaded.

The background life (`effects/life/`), the flood in `c1/districts/lowline/` (`swell`, `wash`, `foam`, `bore`, `spray`, `loose`) and `c1/districts/skybridge/arch.png` are original, drawn by `DEBUG/art/global/source/life.py`.

`gantry`, `overhead`, `column` and the `market_*` pictures in `c1/districts/` are original, drawn by `DEBUG/art/c1/source/supports.py`.
