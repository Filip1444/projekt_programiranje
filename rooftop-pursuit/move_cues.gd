extends RefCounted
## The grapple's timing cue, for the other moves: a bar fills on the way in, then
## the box lights up for exactly as long as pressing jump would work.

const LEAD_IN := 420.0
const DARK := Color("0d192e")
## Where a full jump works, measured from the edge or the wall. tests/set_pieces.gd checks these.
const GAP := Vector2(-100, 0)
const WALL := Vector2(-116, -18)

var game: Node2D

func _init(owner_game: Node2D) -> void: game = owner_game

## Every timed move the player may need help with: [from x, to x, words, key].
func windows() -> Array:
	var level = game.district_course
	var found: Array = level.pieces.cues()
	if game.entangle_ready():
		for obstacle in game.obstacles:
			if obstacle.get("sealed", false): found.append([obstacle.x - 560, obstacle.x - 30, "", "phase"])
	if not level.teaching_jump(): return found
	for route in game.routes: found.append([route.start + 90 + WALL.x, route.start + 90 + WALL.y, "HOLD"])
	for gap in game.gaps:
		if gap.y - gap.x <= 200: found.append([gap.x + GAP.x, gap.x + GAP.y, "HOLD"])
	return found

## The window coming up next, or [].
func next() -> Array:
	var best := []
	for window in windows():
		if game.x < window[0] - LEAD_IN or game.x > window[1]: continue
		if best.is_empty() or window[0] < best[0]: best = window
	# One thing at a time: whatever stands in between comes first.
	if not best.is_empty():
		for obstacle in game.obstacles:
			if obstacle.x + 60 > game.x and obstacle.x < best[1]: return []
	return best

func ready(window: Array) -> bool: return not window.is_empty() and game.x >= window[0] and game.x <= window[1]

func draw() -> void:
	if game.state != "running" or not game.grounded or game.grapple.active: return
	var window := next()
	if window.is_empty(): return
	var now := ready(window)
	var tint: Color = Color.WHITE if game.controls.contrast else (Color("3ef4f2") if now else Color("ffbe51"))
	var words := ("%s  %s" % [window[2], game.controls.caption("jump" if window.size() < 4 else window[3])]).strip_edges()
	if not now: words = "WAIT"
	var size := roundi(19 * game.controls.hud_size)
	var width: float = game.font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 30
	var pos := Vector2(game.view_x - width / 2, minf(game.y, game.FLOOR) - 150)
	game.draw_rect(Rect2(pos, Vector2(width, 34)), tint if now else DARK)
	game.draw_rect(Rect2(pos, Vector2(width, 34)), tint, false, 2)
	game.text_at(words, pos + Vector2(15, 24), size, DARK if now else tint)
	var part: float = (window[1] - game.x) / (window[1] - window[0]) if now else 1 - (window[0] - game.x) / LEAD_IN
	game.draw_rect(Rect2(pos + Vector2(0, 37), Vector2(width, 5)), DARK)
	game.draw_rect(Rect2(pos + Vector2(0, 37), Vector2(width * clampf(part, 0, 1), 5)), tint)
