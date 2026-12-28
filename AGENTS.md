# Workspace boundary

The user explicitly requires that every file edit stay inside this project directory, even when unrestricted/full filesystem access is available. The project was renamed to `C:/Users/PC/Desktop/breakline`; do not edit files outside that directory. This includes generated artifacts, logs, saves, caches and temporary task files. Reading external tools, skills and dependencies is allowed.

Run Godot through `py DEBUG/scripts/run-godot.py ...` so its APPDATA, LOCALAPPDATA, TEMP and TMP paths stay under `DEBUG/artifacts/runtime` inside this project. Do not invoke the engine directly during agent work. The test runner already uses this wrapper:

`powershell -NoProfile -ExecutionPolicy Bypass -File DEBUG/scripts/test-game.ps1`

Only what the game needs to run goes in `NECESSARY` (things not in the game yet: `NECESSARY/WIP`). Tests, screenshots, docs, drawing scripts, downloads and temporary files go in `DEBUG`.

Keep task docs, screenshots and reports inside this project. Do not change the user's external Godot profile or save data.

# Asset direction

The user permits sourcing assets online instead of crafting them. Prefer assets that fit the pixelated futuristic/cyberpunk theme, and retain source and license attribution for anything integrated.

For playable characters, prefer Luis Zuno / Ansimuz's Warped-series art and match the original Warped City courier's proportions. The user rejected the stockier CraftPix replacements as visually inconsistent.
