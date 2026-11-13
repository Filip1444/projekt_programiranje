# Ansimuz runner replacement verification

Replaced all three added CraftPix models with unmodified Luis Zuno / Ansimuz character PNGs from public CC0 uploads: Warped City 2 gunner, Warped Caves explorer and Cyberpunk Detective. Kept the original Warped City runner, fictional character profiles and existing saved selection IDs.

Rendering trims transparent margins and matches the original courier's visible standing/slide heights while retaining source aspect ratios and nearest sampling. Native crouches and weapons replace the previous squashed poses and attached pistol. Source animation gaps and fallback frame choices are documented in assets/vendor/ansimuz-runners/ATTRIBUTION.md.

Updated current Credits, README, asset documentation and workspace art preference. The importer retains original licenses and verifies every referenced frame; its manifest records all source URLs, archive hashes and exact pose mappings. No downloaded pixels were repainted and no purchases were needed.

Verification:

- All 25 suites passed in the complete regression run, without runtime/script errors. Summary: artifacts/ansimuz-full-suite.log.
- Character tests validated all models/poses and real drawing paths; roster tests preserved selection, invalid-save fallback, pause and keyboard behavior.
- Four complete operation simulations passed with no damage.
- Rendered and visually inspected the roster and all three armed gameplay views in artifacts/overhaul-roster.png and artifacts/overhaul-armed-{biker,punk,cyborg}.png. The replacement art matches the original's scale and slimmer silhouette.
- git diff --check completed without whitespace errors. All downloads, imports, logs, screenshots and runtime data stayed inside the project.
