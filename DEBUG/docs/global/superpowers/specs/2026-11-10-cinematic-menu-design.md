# Cinematic menu redesign

## Intent
Make BREAKLINE's menus feel like a cohesive game interface, with clear action hierarchy and text-led controls instead of rectangular button tiles.

## Approaches
- **Cinematic navigation — selected by the user:** city backdrop, left-aligned action list, custom slash markers and underlines, runner art and records on the right. Prioritizes readability and atmosphere.
- **Street-tech navigation — considered:** irregular painted strips and rough lettering. More expressive, but busier and less suited to the requested clarity.

## Design
- Keep the existing Godot implementation, logo, Rajdhani typography, city artwork, and runner sprites.
- Replace the enclosing main-menu box with a full-screen city composition and a dark left-to-right readability gradient. Hide gameplay HUD clutter behind menu backgrounds.
- Place the logo at the upper left. Stack Run, Quick Run, Combat, Challenges + Style, and Settings in a consistent navigation area. Distinguish primary actions through type size and spacing.
- Give controls transparent backgrounds, custom angled selection marks, fine underlines, and cyan/white selection feedback. Keep generous invisible click targets and visible keyboard focus.
- Use the right side for a larger runner composition and neatly grouped pursuit/combat records. Keep descriptive copy concise.
- Carry the same palette, margins, typography, separators, and text controls through difficulty selection, Settings, Credits, profile, pause, and results. Use a stronger dim overlay while paused so the run remains recognizable.
- Retain all current actions, mode behavior, saved records, settings, credits, and return paths. Explicit keyboard focus order follows reading order; initial focus goes to the primary action or selected difficulty.
- Use restrained entrance/selection motion; respect Reduced Motion. Keep shared visual helpers and screen-specific builders in the menu code so future edits are straightforward.

## Validation
Run the existing UI/navigation and game regression suites. Capture actual-renderer images of main, difficulty, settings, profile, pause, and results screens; inspect alignment, text fit, hierarchy, and focused states at the existing scalable 1280×720 viewport.

## Scope
Presentation and menu organization only. No new gameplay, external dependencies, or downloaded artwork. Exact decorative composition and spacing are implementation choices.
