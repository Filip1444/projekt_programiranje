extends "res://global/story/third.gd"
## The erased are only there while Hush is in two states at once. Each Entanglement shows a trail of them.

const FOLK := preload("res://global/assets/effects/life/folk.png")
const CELL := Vector2(14, 18)
const WAIT := 7.0
## They stand there for a moment, whole, and then walk out behind Hush.
const STAND := 0.2
const LEAVING := 170.0
const FADE := 1.1
const REACH := 26.0
## 0 on the roof, 1 up at the top of a jump.
const TRAILS := [[0, 0, 1, 0, 0], [0, 1, 0, 0, 1], [0, 0, 0, 1, 0], [1, 0, 0, 1, 0]]
const FIRST := 190.0
const APART := 118.0
const VIOLET := Color("d58bff")
## {x, up, kind, found (seconds since, or -1)}
var people: Array[Dictionary] = []
var bursts := 0
var was := false

func configure() -> void:
	name = "WALK THEM OUT"
	brief = "Press {phase} to see the erased. Run and jump through them."
	done_words = "Nobody is left in this row."
	goal = 18
	rows = [
		[1650, [[0, "kiosk"], [560, "scangate"], [1100, "barrier"]]],
		[1700, [[0, "lightbar"], [560, "kiosk"], [1120, "screen"]]],
		[1750, [[0, "barrier"], [600, "pad"], [1230, "scangate"]]]
	]

func begin() -> void: game.entangle_wait = 0

func step(dt: float, body: Rect2) -> void:
	game.entangle_wait = minf(game.entangle_wait, WAIT)
	var now: bool = game.entangled_time > 0
	if now and not was and not over: _appear()
	was = now
	for one in people:
		if one.found >= 0: one.found += dt
		elif now and absf(one.x - game.x) < 24 and body.grow(REACH).has_point(spot(one)):
			one.found = 0.0
			game.burst(spot(one), 8, VIOLET)
			one_more()
	people = people.filter(func(one: Dictionary) -> bool: return one.x > game.x - 700 and (one.found >= 0 or now))

## Whoever is still standing there comes along with the last one.
func _complete() -> void:
	super()
	for one in people:
		if one.found < 0: one.found = 0.0

## The erased have shown themselves.
func met() -> bool: return bursts > 0

func entangle_rest() -> float: return WAIT

func _appear() -> void:
	var trail: Array = TRAILS[bursts % TRAILS.size()]
	bursts += 1
	for k in trail.size(): people.append({"x": game.x + FIRST + k * APART, "up": trail[k] == 1, "kind": (bursts + k * 2) % 6, "found": -1.0})

func spot(one: Dictionary) -> Vector2: return Vector2(one.x, game.FLOOR - (128 if one.up else 34))

func hint() -> String:
	if game.entangled_time > 0: return "There they are. Jump for the ones above you."
	if game.entangle_ready(): return "Press {phase} to see them."
	return "They are still here. Wait for Entanglement."

func draw_behind(camera: float) -> void:
	for one in people:
		var at := spot(one) - Vector2(camera, 0)
		var gone: float = maxf(0, one.found)
		var fade := clampf((FADE - gone) / 0.5, 0, 1) if one.found >= 0 else clampf(game.entangled_time / 0.3, 0, 1)
		at.x -= maxf(0, gone - STAND) * LEAVING
		# Passed by without being found: they were there, and nothing hit them.
		if one.found < 0 and one.x < game.x - 30: fade *= 0.3
		var color := tint(Color(Color("fff0c8") if one.found >= 0 else VIOLET, 0.95 * fade))
		var frame := int(time() * 6 + one.x) % 4 if one.found >= 0 else 4 + int(time() * 2 + one.x) % 2
		for ring in 3: game.draw_circle(at, 26 + ring * 12, Color(color, 0.08 * fade))
		var size := CELL * 4
		# Bright copies underneath, because the sheet itself is dark.
		for side in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2)]: game.draw_texture_rect_region(FOLK, Rect2((at - size / 2 + side).round(), size), Rect2(Vector2(frame, one.kind) * CELL, CELL), Color(color.r * 5, color.g * 5, color.b * 5, 0.5 * fade))
		game.draw_texture_rect_region(FOLK, Rect2((at - size / 2).round(), size), Rect2(Vector2(frame, one.kind) * CELL, CELL), Color(color.r * 2.4, color.g * 2.4, color.b * 2.4, fade))
		if one.up and one.found < 0: game.markers.chevron(at + Vector2(0, 50), Vector2.UP, VIOLET)
