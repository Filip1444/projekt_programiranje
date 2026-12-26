extends RefCounted
## Named groups of runner states, so screens are classified in one place.

const ACTIVE := ["running", "ready"]
## A run in progress whose distance and score still need saving on exit.
const LIVE_RUN := ["running", "paused", "upgrade_select"]
## Screens that show the drifting city behind the menu.
const CITY_MENUS := ["menu", "difficulty_select", "settings", "credits", "story_menu", "story_scene", "story_reset", "story_end", "story_rank", "black_file"]
## Screens that hide the course entirely.
const FULL_MENUS := CITY_MENUS + ["controls", "accessibility"]
## Screens that keep the course visible but replace the HUD.
const OVERLAYS := ["paused", "dead", "upgrade_select", "story_result"]
## Screens left with a single Back action.
const SUBMENUS := ["settings", "credits", "controls", "accessibility"]
