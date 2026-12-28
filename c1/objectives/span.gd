extends "res://global/third.gd"
## GANTRY took half the supports down with it: tie the deck to the old anchors.

const FALL := 1.6

func configure() -> void:
	name = "TIE DOWN THE SPAN"
	brief = "Swing across and let go when the ring lights up. Each clean landing ties one cable."
	done_words = "The bridge holds."
	goal = 5
	rows = [
		[2150, [[0, "barrel"], [800, "anchor"], [1620, "netting"]]],
		[2900, [[0, "collapse", 130, [[230, 0], [230, 40], [230, 0]]], [1750, "anchor"], [2480, "winch"]]],
		[2300, [[0, "netting"], [780, "anchor"], [1600, "snare"]]]
	]

func step(dt: float, _body: Rect2) -> void:
	for point in game.grapple.anchors:
		if point.x < from: continue
		if point.scored and not point.has("tied"):
			point["tied"] = 0.0
			one_more()
			if game.motion_enabled: game.shake = 4
		if point.has("tied"): point.tied += dt

func hint() -> String:
	if game.grapple.active: return "Let go when the ring lights up."
	return "Hold {grapple} near the anchor. Let go when the ring lights up."

func draw_back(camera: float) -> void:
	# Loose steel drops out of the sky for as long as the bridge is moving.
	if over or not game.motion_enabled: return
	# Every cable tied steadies it: less and less comes down.
	for i in maxi(0, 7 - count * 7 / goal):
		var x := fposmod(i * 331.0 - camera * (0.35 + i % 3 * 0.1), 1500.0) - 100
		var y := fposmod(clock * (190 + i % 4 * 45) + i * 173, 760.0) - 60
		game.draw_set_transform(Vector2(x, y), clock * (1 + i % 3) + i)
		game.draw_rect(Rect2(-24, -4, 48, 8), Color("25405f"))
		game.draw_rect(Rect2(-24, -4, 48, 2), Color("52789c"))
		game.draw_set_transform(Vector2.ZERO)

func draw_behind(camera: float) -> void:
	for point in game.grapple.anchors:
		if not point.has("tied"): continue
		var top := Vector2(point.x - camera, point.y)
		if top.x < -600 or top.x > 1700: continue
		var out := clampf(point.tied / 0.35, 0, 1)
		var hum: float = sin(point.tied * 60) * 6 * clampf(1 - point.tied, 0, 1) if game.motion_enabled else 0.0
		for foot in [Vector2(-150, game.FLOOR), Vector2(172, 420), Vector2(465, 420)]:
			var to := top.lerp(Vector2(top.x + foot.x, foot.y), out)
			var bend := (top + to) / 2 + Vector2(hum, 0)
			game.draw_polyline(PackedVector2Array([top, bend, to]), Color("0b1220"), 7)
			game.draw_polyline(PackedVector2Array([top, bend, to]), tint(AMBER), 3)
