extends RefCounted
## An optional long crossing above a jumpable street lane.

const WALL_X := -380.0
const GRAPPLE := preload("res://global/player/grapple.gd")
const DECK_START := GRAPPLE.DECK_START
const DECK_END := GRAPPLE.DECK_END
const DECK_Y := GRAPPLE.DECK_Y
const GOLD := Color("ffbe51")
const CYAN := Color("3ef4f2")
const DARK := Color("0d192e")
const STEEL := Color("3b4061")

var game: Node2D
var next_district := 0

func _init(owner_game: Node2D) -> void:
	game = owner_game

func setpiece(at_x: float, offset: float) -> Dictionary:
	var district := int((at_x - 100.0) / game.director.LENGTH)
	if district < next_district or offset < 1650 or offset > 3299: return {}
	next_district = district + 1
	add_anchor(at_x + 530.0)
	return {"name": "SKY CROSSING", "length": 1360.0}

func add_anchor(at_x: float, drill: bool = false) -> void:
	game.grapple.anchors.append({"x": at_x, "y": 185.0, "used": false, "scored": false,
		"drill": drill, "wallrun": false})
	if drill:
		game.gaps.append(Vector2(at_x - 145, at_x + DECK_START))
	else:
		game.gaps.append(Vector2(at_x - 75, at_x + 75))

func retire() -> void:
	var anchors: Array = game.grapple.anchors
	if game.level.active:
		# A boss offers its hook again and again. The course's own ones stay until the next try.
		if game.district_course.in_boss():
			for at in range(anchors.size() - 1, -1, -1):
				if anchors[at].x + DECK_END < game.x - 1200: anchors.remove_at(at)
		return
	while not anchors.is_empty() and anchors[0].x + DECK_END < game.x - 1200:
		anchors.pop_front()

func reward_exit(previous_x: float) -> void:
	# A long crossing replaces several ordinary hazards. Keep the low lane viable.
	if game.level.active or game.y > game.FLOOR: return
	for point in game.grapple.anchors:
		var end_x: float = point.x + DECK_END
		if previous_x <= end_x and game.x > end_x and game.clean_start_x <= point.x - 530:
			game.reward_flow(2)

func append_decks(platforms: Array[Rect2]) -> void:
	for point in game.grapple.anchors:
		if point.get("ring", false): continue  # Only something to pull on. Its owner draws it.
		if not point.drill:
			platforms.append(Rect2(point.x + WALL_X, DECK_Y, 80, 16))
		platforms.append(Rect2(point.x + DECK_START, DECK_Y, DECK_END - DECK_START, 16))

func draw(camera: float) -> void:
	for point in game.grapple.anchors:
		if point.get("ring", false): continue
		var px: float = point.x - camera
		if px < -540 or px > 1830: continue
		var attached: bool = game.grapple.active and is_same(point, game.grapple.anchor)
		var ready: bool = attached and game.grapple.can_release
		# A good release stays lit until it has landed, or has not.
		var timed: bool = point.get("let_go", "") == "timed" and (game.x < point.x + DECK_END or point.scored)
		var tint := CYAN if ready or timed or point.scored else GOLD
		if point.used and not attached and not timed and not point.scored: tint = Color("8494af")
		if game.controls.contrast: tint = Color.WHITE
		if not point.drill:
			game.draw_line(Vector2(px + WALL_X, DECK_Y), Vector2(px + WALL_X, game.FLOOR), Color("ff4fa3"), 4)
			game.markers.climb(Vector2(px + WALL_X, game.FLOOR - 48))
		draw_anchor(Vector2(px, point.y), tint, attached)
		draw_clutch(Vector2(px, point.y), point, attached, tint)
		var left := Vector2(px + DECK_START, DECK_Y)
		game.draw_line(left, left + Vector2(DECK_END - DECK_START, 0), tint, 4)
		if not point.used or attached or timed:
			# Where to come down, for somebody who came down next to it.
			if not game.cues.known("deck"):
				for i in 3: game.markers.chevron(left + Vector2(70 + i * 85, -14), Vector2.DOWN, tint)
		for i in 3:
			var tip := left + Vector2(24 + i * 18, 8)
			game.draw_polyline(PackedVector2Array([tip + Vector2(-6, -4), tip, tip + Vector2(-6, 4)]), tint, 3)

func draw_anchor(pivot: Vector2, tint: Color, attached: bool) -> void:
	# Suspended pulley with a striped industrial housing.
	for side in [-1, 1]:
		# It hangs from something far above, so the cables run out of the picture.
		var top := pivot + Vector2(side * 58, -110) * maxf(1, (pivot.y + 8) / 110)
		game.draw_line(top, pivot, DARK, 8)
		game.draw_line(top, pivot, STEEL, 4)
	game.draw_rect(Rect2(pivot - Vector2(40, 35), Vector2(80, 17)), DARK)
	for i in 7:
		var p := pivot + Vector2(-34 + 10 * i, -22)
		game.draw_line(p, p + Vector2(6, -9), tint, 4)
	game.draw_circle(pivot, 25, Color(tint, 0.18))
	game.draw_circle(pivot, 20, DARK)
	game.draw_arc(pivot, 16, 0, TAU, 12, tint, 4)
	game.draw_circle(pivot, 7, Color.WHITE if attached else tint)

## How far apart the jaws are. Nothing but a good moment, or a good release, shuts them.
func jaws(point: Dictionary, attached: bool) -> float:
	if attached:
		if game.grapple.can_release: return 0.0
		return maxf(6, roundf(13.0 * (1.0 - inverse_lerp(-0.65, GRAPPLE.RELEASE_ANGLE, game.grapple.angle))) * 2)
	if point.scored or point.get("let_go", "") == "timed": return 0.0
	return 40.0 if point.get("let_go", "") == "late" else 26.0

## Two jaws on the hook. They close as the rope swings, and meet when it is time to let go.
## A rope that lets go by itself leaves them wide open.
func draw_clutch(pivot: Vector2, point: Dictionary, attached: bool, tint: Color) -> void:
	var gap := jaws(point, attached)
	if not attached and not point.used: return
	for side in [-1, 1]:
		var at := pivot + Vector2(side * (24 + gap), 0)
		var out := 0.0 if side > 0 else -10.0
		game.draw_rect(Rect2(at.x + out - 2, at.y - 16, 14, 32), DARK)
		game.draw_rect(Rect2(at.x + out, at.y - 14, 10, 28), tint)
		game.draw_rect(Rect2(at.x + (-4 if side > 0 else 0), at.y - 4, 4, 8), tint)
	if attached or point.scored or not point.has("let_go"): return
	var age: float = game.clock - point.let_go_at
	if age > 0.7: return
	match point.let_go:
		"early":
			# The rope goes slack.
			var drop := clampf(age / 0.25, 0, 1) if game.motion_enabled else 1.0
			var line := PackedVector2Array()
			for i in 7: line.append((pivot + Vector2(sin(i * 1.4) * 12 * drop - i * 9 * (1 - drop), 12 + i * lerpf(22, 14, drop))).round())
			game.draw_polyline(line, DARK, 7)
			game.draw_polyline(line, tint, 3)
		"late":
			# The end of it whips out of the open jaws.
			var up := clampf(age / 0.3, 0, 1) if game.motion_enabled else 0.4
			for i in 3: game.draw_rect(Rect2((pivot + Vector2(28 + i * 16 + up * 30, 26 + i * 12 - up * 20)).round(), Vector2(12, 4)), tint)

func draw_cable(camera: float) -> void:
	var pivot := Vector2(game.grapple.anchor.x - camera, game.grapple.anchor.y)
	var grip: Vector2 = Vector2(game.x - camera, game.y) + game.runner_art.SWING_HANDS[game.runner_art.pose(game, "", 0.0)[1]]
	var tint := CYAN if game.grapple.can_release else GOLD
	if game.controls.contrast: tint = Color.WHITE
	# The ring fills while you hold on. When it lights up, let go before it empties.
	var part := remap(game.grapple.angle, -0.65, GRAPPLE.RELEASE_ANGLE, 0.0, 1.0)
	if game.grapple.can_release:
		part = remap(game.grapple.angle, GRAPPLE.RELEASE_ANGLE, GRAPPLE.AUTO_RELEASE_ANGLE, 1.0, 0.0)
		game.draw_circle(grip, 34, Color(tint, 0.3))
	game.draw_arc(grip, 40, 0, TAU, 40, Color(DARK, 0.85), 12)
	game.draw_arc(grip, 40, -PI / 2, -PI / 2 + TAU * clampf(part, 0, 1), 40, tint, 7)
	game.draw_line(pivot, grip, DARK, 7)
	game.draw_line(pivot, grip, tint, 3)
	game.draw_circle(pivot, 5, Color.WHITE)
	game.draw_circle(grip, 6, tint)
	if game.runner_id() == "tether": _draw_winch(grip, tint)

## Only Tether carries one: a drum on the belt, and a second line up to the hand.
func _draw_winch(grip: Vector2, tint: Color) -> void:
	var drum := Vector2(game.view_x - 12, game.y - 34).round()
	game.draw_line(drum + Vector2(8, 0), grip, DARK, 5)
	game.draw_line(drum + Vector2(8, 0), grip, tint, 2)
	draw_drum(drum)

func draw_drum(drum: Vector2) -> void:
	game.draw_rect(Rect2(drum - Vector2(10, 8), Vector2(20, 16)), DARK)
	game.draw_rect(Rect2(drum - Vector2(8, 6), Vector2(16, 12)), GOLD)
	var turn := int(game.clock * 16) % 4 if game.motion_enabled else 0
	for i in 2: game.draw_rect(Rect2(drum + Vector2(-8 + (i * 8 + turn * 2) % 16, -6), Vector2(4, 12)), DARK)
