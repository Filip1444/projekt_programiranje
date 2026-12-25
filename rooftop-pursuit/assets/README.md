# Downloaded asset library

The current cyberpunk build uses Ansimuz's **Warped City** artwork (`vendor/warped-city/`) for the runner, security drone, parallax skyline, roof tiles and obstacle props. It also uses the included **sci_fi_platformer02** soundtrack by **Pascal Belisle / thetoadz**, with attribution on Settings → Credits as required by the included music license. The Rajdhani fonts (`vendor/rajdhani/`) use SIL OFL 1.1. Original license files are preserved. `cyber_art.gd` composes the art, `runner.gd` handles movement and audio, and `progression.gd` handles Flow, challenges and cosmetic colors. See `vendor/warped-city/SOURCE.md` for provenance and music permission.

Seven original Kenney packs remain in `vendor/` as the earlier asset library. The game retains Kenney's footsteps/impacts, interface clicks, and short result jingles. The earlier cartoon characters and environment images are no longer used. In-game attribution appears only at **Settings → Credits**.

| Pack | Intended use | Source |
| --- | --- | --- |
| Platformer Pack Industrial | Metal platforms, industrial obstacles, props | https://kenney.nl/assets/platformer-pack-industrial |
| Platformer Art Buildings | Building facades, rooftop and city details | https://kenney.nl/assets/platformer-art-buildings |
| Platformer Characters | Character poses and separate limbs for player/chaser animation | https://kenney.nl/assets/platformer-characters |
| Background Elements | Sky and background decoration | https://kenney.nl/assets/background-elements |
| Impact Sounds | Concrete footsteps, landings, collision sounds | https://kenney.nl/assets/impact-sounds |
| UI Audio | Start, pause and menu feedback | https://kenney.nl/assets/ui-audio |
| Music Jingles | Short win/lose cues; not a continuous soundtrack | https://kenney.nl/assets/music-jingles |

All packs are by Kenney and include their original CC0 license files. See each pack's `License.txt` (or `license.txt`). `vendor/manifest.json` records original source pages, archive SHA256 hashes, extracted file counts, and sizes. Original archives are kept outside the Godot resource directory at `tools/asset-downloads/`.

Character poses and limbs provide a starting point, rather than a finished set of fluid parkour animations. We can animate the separate limbs or build additional sprite frames to cover running, jumping, sliding, stumbling, and capture. Environment packs are modular and can be tinted to retain the current silhouette/city style.

To fetch the same selection again, run `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/download-assets.ps1` from the workspace root. This uses the site's official current download-button flow and checks that every extracted pack contains a license.

# Archived runners and Warden

Signal, the original Warped City courier, is the sole playable runner. Nova previously used Ansimuz's CC0 Warped Caves explorer sprites and a rooftop race unlock. Nova, Rift and Ion are archived characters. `vendor/ansimuz-runners/` keeps the source links, licenses and hashes. `scripts/import-ansimuz-runners.py` is the archival import utility.

The unused CraftPix pack and its original attribution remain under `vendor/cyberpunk-characters/` for provenance; the game no longer loads those models.

The Warden uses **Mech Unit and Explosion by Luis Zuno / Ansimuz**, from the **Sideview Sci-Fi Patreon Collection**, **CC0**. Source: https://opengameart.org/content/sideview-sci-fi-patreon-collection. Frames and the original license are in `vendor/warden-mech/`. Runtime presentation mirrors the mech, scales with nearest sampling and adds combat animation/lighting.

