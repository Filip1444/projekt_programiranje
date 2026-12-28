# Ansimuz replacement runners

Artist: **Luis Zuno / Ansimuz**. Each source is a public **CC0** upload by the artist on OpenGameArt.

- Rift: Warped City 2 gunner — https://opengameart.org/content/warped-city-2
- Nova: Warped Caves explorer — https://opengameart.org/content/warped-caves-pixel-art-pack
- Ion: Cyberpunk Detective, Sideview Sci-Fi Patreon Collection — https://opengameart.org/content/sideview-sci-fi-patreon-collection

Unmodified PNGs and original `public-license.txt` files are preserved in each model directory. Downloaded archives are retained under `tools/asset-downloads/`; `manifest.json` records source URLs, hashes, selected files and animation mappings. Importer: `scripts/import-ansimuz-runners.py`.

The game trims transparent margins with atlas regions, preserves the native aspect ratio and draws at the original courier's 65-pixel standing height / 28-pixel slide height. Native weapons and crouch poses replace the previous attached gun and squashed running frames. Source pixels remain unchanged.

The detective pack contains walking, gun-walking, crouching, shooting, punching and death frames but no dedicated jump or climb animation. Jump/climb use a bent-leg walking pose, and idle/hurt use a standing frame. The City 2 gunner uses jump frames during climb/kick; the Caves explorer has a native wall-cling pose. These visual mappings do not affect collision or movement physics.

Rift, Nova and Ion are fictional game profiles, including the previously assigned identities and pronouns. Those identities are not metadata provided by the source artist. Legacy internal IDs `biker`, `punk`, `cyborg` remain to preserve saved selections.
