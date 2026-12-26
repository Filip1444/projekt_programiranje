extends RefCounted

# Shot-hit frames are public-domain Warped City art by Luis Zuno / Ansimuz.
const IMPACT_FRAMES := [
	preload("res://global/assets/vendor/warped-city/warped city files/SPRITES/misc/shot-hit/shot-hit-1.png"),
	preload("res://global/assets/vendor/warped-city/warped city files/SPRITES/misc/shot-hit/shot-hit-2.png"),
	preload("res://global/assets/vendor/warped-city/warped city files/SPRITES/misc/shot-hit/shot-hit-3.png"),
]
const CYAN := Color("78eaff")
const AMBER := Color("ffbe51")
const PINK := Color("ff689b")
const RED := Color("ff827b")
const CUE_DURATION := 0.26

var game: Node2D
var cues: Array[Dictionary] = []

func _init(owner_game: Node2D) -> void: game = owner_game

func add(kind: String, point: Vector2, facing: float = -1.0) -> void:
	if cues.size() >= 24: cues.pop_front()
	cues.append({"kind": kind, "point": point, "time": 0.0, "facing": facing})

func update(dt: float) -> void:
	for cue in cues: cue.time += dt
	cues = cues.filter(func(cue: Dictionary) -> bool: return cue.time < CUE_DURATION)

func shield(point: Vector2, online: bool, radius: float = 31.0) -> void:
	var edge := point - Vector2(radius, 0)
	if online:
		var rail := PackedVector2Array([
			point + Vector2(-radius * 0.35, -radius),
			edge + Vector2(6, -radius * 0.62),
			edge + Vector2(0, -radius * 0.35),
			edge + Vector2(0, radius * 0.35),
			edge + Vector2(6, radius * 0.62),
			point + Vector2(-radius * 0.35, radius),
		])
		game.draw_polyline(rail, Color("24405f"), 8)
		game.draw_polyline(rail, CYAN, 4)
		game.draw_rect(Rect2(edge - Vector2(4, 3), Vector2(8, 6)), Color("e1fbff"))
		return
	var top := edge + Vector2(5, -radius * 0.73)
	var bottom := edge + Vector2(5, radius * 0.73)
	game.draw_line(top, top + Vector2(12, -6), Color("6385a0"), 3)
	game.draw_line(bottom, bottom + Vector2(12, 6), Color("6385a0"), 3)

func windup(kind: String, end_x: float, y: float, remaining: float) -> void:
	var start_x := int(game.view_x)
	var last := int(end_x)
	if last <= start_x: return
	var late := remaining <= 0.22
	var tint := attack_color(kind)
	match kind:
		"sniper":
			game.draw_line(Vector2(start_x, y), Vector2(end_x, y), Color(tint, 0.63), 2)
			for mark in range(start_x + 12, last, 54):
				game.draw_rect(Rect2(mark, y - 5, 2, 10), tint)
		"lane_drone":
			for mark in range(start_x, last - 8, 35):
				game.draw_polyline(PackedVector2Array([Vector2(mark, y + 3), Vector2(mark + 4, y - 2), Vector2(mark + 8, y + 3)]), tint, 2)
		"heavy":
			var spread := clampf(remaining * 5.0, 2.0, 7.0)
			for offset in [-spread, spread]:
				game.draw_line(Vector2(start_x, y + offset), Vector2(end_x, y + offset), Color(tint, 0.66), 2)
		"shield", "shield_support":
			for mark in range(start_x, last - 10, 32):
				game.draw_rect(Rect2(mark, y, 10, 2), Color(tint, 0.62))
		_:
			for mark in range(start_x, last - 9, 20):
				game.draw_rect(Rect2(mark, y, 9, 2), Color(tint, 0.8))
	if late: game.draw_rect(Rect2(end_x - 4, y - 4, 8, 8), tint)

func attack_color(kind: String) -> Color:
	match kind:
		"sniper": return RED
		"lane_drone", "heavy": return AMBER
		"shield", "shield_support": return CYAN
		_: return PINK

func projectile(point: Vector2, kind: String) -> void:
	var tint := attack_color(kind)
	var length := 46.0 if kind == "sniper" else (28.0 if kind == "heavy" else 22.0)
	game.draw_rect(Rect2(point.x - 8, point.y - 3, length, 6), Color(tint, 0.46))
	game.draw_rect(Rect2(point.x - 8, point.y - 2, 17, 4), tint)
	game.draw_rect(Rect2(point.x - 7, point.y - 1, 7, 2), Color("fff5e3"))
	if kind == "lane_drone":
		game.draw_rect(Rect2(point.x + 14, point.y - 1, 9, 2), tint)

func draw(camera: float) -> void:
	for cue in cues:
		var point: Vector2 = (cue.point - Vector2(camera, 0)).round()
		if point.x < -70 or point.x > 1350: continue
		var life: float = cue.time / CUE_DURATION
		var spread := life if game.motion_enabled else 0.25
		if cue.kind == "blocked" or cue.kind == "offline":
			var reach := (25.0 if cue.kind == "offline" else 15.0) * spread
			for step in [-1, 1]:
				var edge := point + Vector2(-reach * 0.33, step * (8.0 + reach))
				game.draw_rect(Rect2(edge, Vector2(11, 3)), Color(CYAN, 1.0 - life * 0.78))
				game.draw_rect(Rect2(edge + Vector2(-3, -3 * step), Vector2(3, 5)), Color(CYAN, 1.0 - life * 0.78))
			if cue.kind == "blocked":
				game.draw_rect(Rect2(point - Vector2(4, 3), Vector2(8, 6)), Color(CYAN, 1.0 - life))
		elif cue.kind == "ricochet":
			# Off the iron and away, up and back: nothing went in.
			for ray in [Vector2(-1, -0.9), Vector2(-1, -0.45)]:
				for bit in 3: game.draw_rect(Rect2((point + ray * (6 + bit * 7 + spread * 26)).round(), Vector2(6, 2)), Color(Color("e4d6c4"), 1.0 - life))
			game.draw_rect(Rect2(point - Vector2(1, 6), Vector2(3, 12)), Color(Color("9a8a80"), 1.0 - life))
		else:
			var frame: Texture2D = IMPACT_FRAMES[mini(2, int(spread * 3))]
			var size := Vector2(36, 36)
			game.draw_texture_rect(frame, Rect2(point - size * 0.5, size), false, Color(1.0, 1.0, 1.0, 0.92 - life * 0.55))
			var sign_x: float = cue.facing
			for step in [-1, 0, 1]:
				var spark := point + Vector2(sign_x * (7.0 + spread * 25.0), step * (5.0 + spread * 12.0))
				game.draw_rect(Rect2(spark, Vector2(6, 2)), Color(AMBER, 1.0 - life))
