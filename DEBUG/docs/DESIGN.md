# Rooftop pursuit — first playable prototype

**Current build:** endless-only Easy, Normal and Hunted difficulties. Levels and EMP have been removed. Hunted fires telegraphed, dodgeable high/low projectiles. Rare Phase cells store one five-second obstacle/projectile intangibility charge; falling and capture stay dangerous. Older sections below document the prototype's earlier iterations.

The current build also includes Flow scoring and separate score records, run challenges with persistent trail-color unlocks, profile UI, varied upper-route heights, landing rolls, wall kicks, near-miss feedback and a looping credited soundtrack.

An original Godot 2D parkour runner inspired by Vector's rooftop chase premise. This first build is for trying the movement and pursuit loop before expanding the game.

## Proposed approach

Use Godot 4.7.2, GDScript, and procedural 2D visuals. A side view, black silhouette runner, layered city skyline, and warm sky make the action readable without external assets.

A finite course is easier to tune and finish than a procedural endless runner; an endless mode can follow once movement feels right. Each new run now generates a fresh finite layout. Detailed skeletal animations would take longer, so the first build uses articulated procedural silhouettes.

## First playable

- Automatic forward running with Space / W / Up to jump and S / Down to slide.
- Rooftop gaps, low obstacles to jump, and overhead obstacles to slide beneath.
- Buffered jumps and a brief grace period at roof edges.
- A visible pursuing character follows the course. Mistakes slow the player and reduce the lead; clean running gradually restores it.
- Capture and falling end the run; R restarts. Escape pauses.
- A finish point, distance indicator, chase pressure display, and control hints.
- A self-contained Godot project and a launcher using the downloaded engine.

## Scope

Desktop keyboard prototype; original title, shapes, and animations. No commercial game assets, mobile controls, upgrades, or elaborate menus in this first version.

## Validation

Import the project in Godot, check scripts headlessly, exercise movement, collisions, slide clearance, pursuit, death, restart, and finish with a deterministic smoke test, and capture an in-engine frame for visual inspection.

Platform, visual treatment, course length, and movement constants are proposed implementation choices that can be revised after playing.

## Randomized routes update

Generate a complete 945-metre route at reset, retaining the current finish and physics. Shuffle groups of crates, barriers, and gaps to keep each route varied. Randomize event spacing, gap widths, and skyline shapes. Use 135–180 px gaps (below the runner's roughly 270 px jump range) and at least 360 px between the end of one hazard and the start of the next. Keep a safe opening and a clear finish. Roofs remain at the same height in this version.

Generating the whole short route at once keeps geometry stable through a run and avoids streaming complexity. An endless version would instead extend and retire chunks during play. Check regeneration through the actual restart input and complete 100 generated routes using the real physics without obstacle hits.

## Menu, modes, and asset integration

The game opens on a mouse/keyboard main menu with Levels and Infinite options. Levels offers three open routes of 450, 700, and 945 metres, each randomized on every attempt; winning offers the next level. Infinite generates hazards at least 3,500 px ahead and retires terrain more than 1,200 px behind the player. Both modes use the existing movement and pursuit rules.

Pause and results screens provide resume, retry, level selection, and main-menu actions where appropriate. The local progress file records completed levels, Infinite best distance, and the sound toggle. Outgoing runs are recorded before restart, mode switches, return to menu, and normal scene exit.

Kenney CC0 images replace procedural characters, rooftops, obstacles, clouds, sun, and skyline facades. The player and soldier chaser use stock animated poses. Footsteps, jumps, landings, collisions, menu clicks, and result cues use downloaded audio. Transparent character frames are cropped with atlas regions and aligned to the existing collision shapes. This remains a prototype with stock poses, flat roof heights, and randomized level layouts.

## Cyberpunk visual update

The current visual layer uses Ansimuz's Warped City artwork: a runner with run/idle/jump/crouch animations, a security drone pursuer, neon parallax skyline, industrial tiles, and props. UI uses Rajdhani fonts, dark angular panels, cyan action buttons, and magenta focus/hazard accents. Stock crouch art is scaled to the existing slide collision height. Movement and generation rules are unchanged.

Main, selection, pause, and results screens expose Settings. Settings contains sound and a scrollable Credits page with authors and license/source information. Escape returns Credits → Settings → originating screen, preserving paused gameplay. Attribution is removed from the main menu and HUD. Boot splash display is disabled and the project has a custom window icon.

## Parkour routes, EMP, and interaction update

Generation reserves 1,250 px parkour sections. The lower lane contains a crate and a jumpable gap. The optional upper lane is 124 px above the roof, with a separate 135 px gap, two EMP cells, and room to return safely to the lower lane. New runs reset all route/ability state; Infinite retires old routes and pickups along with its other hazards.

Jumping close to a crate starts a vault, and holding jump while airborne at a marked entry wall gives a brief wall-run assist. Upper routes are optional and avoid lower-lane hazards. EMP collection holds up to two charges. E or Shift freezes the drone at its current world position for two seconds; firing during an active pulse is rejected without consuming a spare charge. Afterward, the drone catches up gradually rather than teleporting. EMP does not protect against falling.

HUD provides route/action indicators, EMP charges, a reboot countdown, pickup and movement notices, and an activation pulse. Menus have spring entrances, responsive focus/hover/press states, an animated runner preview and subtle backdrop motion, level completion cards, and result stats. A persisted reduced-motion setting disables decorative movement and shake. Existing Settings/Credits and splash behavior are retained.

## Endless difficulty and Phase redesign

All gameplay is now endless, with Easy/Normal/Hunted selection and separate records. Difficulty changes starting/cruising lead, pressure, hit penalties, and recovery rewards while preserving the tested movement and jump distances. The drone closes quickly to its cruising distance, then maintains pressure. Clean obstacles and gaps reward flow.

Hunted alternates high and low shots. Each has a 0.9-second aim warning; the height locks when the warning starts. Horizontal non-homing projectiles use swept collision against the current standing/sliding body. High shots can be slid under or jumped; low shots require jumping. Hits cost lead and briefly slow the player.

If a low shot would reach the player alongside an overhead barrier, it is replaced by a high shot, so the game does not demand jumping and sliding at the same time.

EMP is fully replaced by Phase: rare high-route cells, one stored charge, E/Shift activation, five seconds of passing through obstacles and projectiles without freezing pursuit. It does not bypass falling or capture. Obstacles already intersected during Phase stay exempt after expiry to prevent an unfair materialization hit. The first spawn opportunity is after 4,200–6,000 px; later opportunities are 9,500–13,500 px apart, subject to route availability. Menus, HUD, settings and results use the new mode/ability terminology. The level and EMP APIs, win state, finish lines, and completion UI are removed.

## Flow, movement polish and progression

Clean actions earn style points and refresh a six-second Flow timer. Every four chained actions increase the multiplier, capped at x5; damage breaks Flow without removing banked points. Basic distance points remain unmultiplied. Score records are persisted independently for each difficulty alongside distance records.

Every run assigns distance/clean-clear challenges plus a rotating movement or dodge objective. Completed challenges award permanent cosmetic progress once. Three extra trail/spark colors unlock at 1, 3 and 6 completions; the profile lets players equip them, inspect goal progress, and return to their originating menu or paused run. Save/load tests cover unlock count, selected color and score records.

Later raised routes vary between 104, 114 and 124 px, preserving safe jump distances. Holding slide on a hard landing from a raised route triggers a roll; tapping jump again during a wall-run assist kicks upward. Landing squash, colored sparks/trails and near-miss bonuses strengthen feedback. Existing difficulty, combat, rare Phase, reduced-motion and fair-generation behavior remain tested.

Pascal Belisle / thetoadz's included sci_fi_platformer02 soundtrack loops in-game with quieter menu volume. Master Audio and Music have explicit controls. Credits contain the required author/track attribution and original license references.
# Combat mode — November 9

The new **Combat / Arm Up** entry starts an endless rooftop run without the Trace pursuer or capture condition. Existing pursuit difficulties stay intact. Hold F or left click for a forward blaster with unlimited ammunition and a 0.18-second firing interval. Warped City run-and-shoot frames, projectiles, drone animations, and explosions supply the visuals.

Incoming drones spawn ahead, lock a standing-height aim line, then fire after 0.8 seconds. Sliding remains a viable escape beneath overhead barriers. They can also cause contact damage. Player shots use swept collision and destroy a drone in one hit, earning 200 base style points and contributing to Flow. Encounters gradually accelerate, capped at 1.5 times the initial rate. Offscreen entities are retired.

Three armor segments replace lead. Obstacles, projectiles, and drone collisions cost one segment; 1.1 seconds of immunity prevents stacked damage. Phase protects from these threats; falling remains lethal. End-of-frame death finalization includes simultaneous kills before saving records and rendering results. Combat has its own score/distance records, HUD kill counter, and a six-drone run challenge. Pause, restart, profile, Settings, and return-to-menu follow existing behavior.

Validation: new gunplay suite alongside eight prior suites; actual-renderer screenshots in artifacts/combat-*.png. No new downloaded assets or licenses were needed.

