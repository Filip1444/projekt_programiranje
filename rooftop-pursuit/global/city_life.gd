extends RefCounted
## The city behind the run: people on the roofs, aircraft, traffic, and landmarks that
## come down as the runner passes. Only scenery: nothing here can be touched.
## Drawn between the backdrop layers. Sheets: SPRITES-suggestions/global/source/life.py.

const FOLK := preload("res://global/assets/effects/life/folk.png")
const AIR := preload("res://global/assets/effects/life/air.png")
const FALLS := preload("res://global/assets/effects/life/falls.png")
const BLAST := preload("res://global/assets/effects/life/blast.png")
const PLUME := preload("res://global/assets/effects/life/plume.png")
const FOLK_CELL := Vector2(14, 18)
const AIR_CELL := Vector2(84, 34)
const FALL_CELL := Vector2(180, 120)
const FALL_FOOT := Vector2(65, 104)
const BLAST_CELL := Vector2(44, 44)
const PLUME_CELL := Vector2(48, 90)
const NEAR := 0.32
## Pixels run in a second, so falls can follow the runner's position.
const PACE := 360.0
const FALL_TIME := 1.5
enum {SHUTTLE, HAULER, ROTOR, AIRSHIP}
enum {TANK, CRANE, SCREEN, CHIMNEY, MAST, DRAWERS}
enum {WALKER, UMBRELLA, PORTER, GUARD, NOBODY, WAVING}

## roofs: [from, to, y] in the near layer's own pixels.
## air: [kind, y, speed, parallax, size, start]. A negative speed flies left.
## roads: [y, parallax, speed, spacing]. falls: [where the runner is, landmark].
const PLACES := {
	"lowline": {"folk": [WALKER, PORTER, WAVING, UMBRELLA, WAVING], "tint": Color("c98aa0"), "far": Color("7a4664"), "light": Color("ffd08a"),
		"roofs": [[4, 84, 142], [97, 149, 160], [156, 250, 128], [260, 320, 158], [332, 416, 138], [428, 470, 164], [488, 572, 132], [580, 636, 156]],
		"air": [[AIRSHIP, 118, 16, 0.04, 2.0, 700], [SHUTTLE, 176, -74, 0.07, 1.0, 200], [HAULER, 206, 46, 0.08, 1.0, 900], [ROTOR, 150, 58, 0.1, 1.0, 1300]],
		"roads": [[252, 0.08, 62, 74]], "falls": [[8800, TANK], [14900, SCREEN], [23600, TANK], [28300, MAST]]},
	"span": {"folk": [GUARD], "tint": Color("7ea0c4"), "far": Color("3f6288"), "light": Color("ffd27a"),
		"roofs": [[24, 100, 112], [214, 310, 122], [386, 442, 119], [550, 630, 112]],
		"air": [[HAULER, 122, 34, 0.05, 2.0, 300], [SHUTTLE, 190, -66, 0.07, 1.0, 900], [ROTOR, 160, 52, 0.1, 1.0, 1500]],
		"roads": [[236, 0.06, 70, 58]], "falls": [[8400, CRANE], [18000, MAST], [27000, CRANE], [31500, CRANE]]},
	"signal_ward": {"folk": [NOBODY], "tint": Color("b7add6"), "far": Color("6d6592"), "light": Color("ffffff"), "queue": true,
		"roofs": [[4, 124, 158], [132, 252, 146], [260, 380, 158], [388, 508, 146], [516, 636, 152]],
		"air": [[ROTOR, 132, 40, 0.05, 1.0, 400], [ROTOR, 156, -40, 0.07, 1.0, 1100], [AIRSHIP, 100, 12, 0.03, 2.0, 1500]],
		"roads": [[222, 0.05, 48, 96]], "falls": [[9000, SCREEN], [16700, SCREEN], [27300, SCREEN]]},
	"foundry": {"folk": [GUARD, PORTER], "tint": Color("a2664a"), "far": Color("5a3026"), "light": Color("ff9a3c"),
		"roofs": [[4, 82, 146], [162, 248, 138], [340, 424, 142], [510, 586, 140]],
		"air": [[HAULER, 128, 40, 0.06, 2.0, 100], [HAULER, 180, -32, 0.08, 1.0, 800], [HAULER, 214, 44, 0.09, 1.0, 1400]],
		"roads": [[262, 0.1, 54, 66]], "falls": [[8000, CHIMNEY], [15200, CHIMNEY], [26400, CHIMNEY], [31200, CHIMNEY]]},
	"archive": {"folk": [PORTER, GUARD, PORTER], "tint": Color("6fae92"), "far": Color("2c6650"), "light": Color("c9ffe0"),
		"roofs": [[4, 100, 128], [108, 158, 150], [166, 246, 112], [254, 322, 144], [330, 432, 122], [440, 484, 152], [492, 576, 116], [584, 636, 142]],
		"air": [[SHUTTLE, 122, 60, 0.05, 1.0, 300], [HAULER, 154, -38, 0.07, 1.0, 1000], [ROTOR, 190, 50, 0.09, 1.0, 1500]],
		"roads": [[208, 0.07, 80, 52]], "falls": [[9900, DRAWERS], [16700, DRAWERS], [24200, DRAWERS], [30500, DRAWERS]]},
	"skybridge": {"folk": [GUARD, GUARD, NOBODY], "tint": Color("8fb0b2"), "far": Color("41616a"), "light": Color("ff7a96"),
		"roofs": [[16, 76, 134], [97, 316, 146], [336, 396, 134], [417, 636, 146]],
		"air": [[ROTOR, 128, 76, 0.06, 2.0, 200], [HAULER, 172, -48, 0.08, 1.0, 900], [ROTOR, 200, 60, 0.1, 1.0, 1500], [SHUTTLE, 146, -90, 0.06, 1.0, 500]],
		"roads": [[270, 0.1, 86, 60]], "falls": [[9500, MAST], [15500, SCREEN], [23500, MAST], [29500, MAST]]},
	# Nobody is out until the lights are.
	"blackout": {"folk": [WALKER, WAVING, UMBRELLA, WAVING, PORTER], "tint": Color("b98f7c"), "far": Color("5b5478"), "light": Color("ffd76a"), "lit": true,
		"roofs": [[4, 86, 140], [94, 148, 158], [156, 250, 126], [258, 322, 156], [330, 420, 136], [428, 474, 162], [482, 572, 130], [580, 636, 154]],
		"air": [], "roads": [[246, 0.07, 66, 60]], "falls": [[9400, TANK], [18200, SCREEN], [27100, TANK]]},
	# Run, over the street in SPRITES-suggestions/global/source/city.py.
	"run": {"folk": [WALKER, GUARD, WAVING], "tint": Color("8d90c8"), "far": Color("565a96"), "light": Color("8ef0ff"), "wide": 1920.0,
		"roofs": [[502, 588, 126], [230, 304, 140], [866, 932, 70]],
		"air": [[AIRSHIP, 116, 14, 0.04, 2.0, 900], [SHUTTLE, 168, -78, 0.07, 1.0, 200], [HAULER, 204, 44, 0.08, 1.0, 700], [ROTOR, 144, 60, 0.1, 1.0, 1300]],
		"roads": [[284, 0.1, 72, 70], [302, 0.13, -58, 88]], "falls": []}
}

var game: Node2D
var place: Dictionary
var wide := 1280.0
var scale := 2.0
var top := 0.0

func _init(owner_game: Node2D, id: String) -> void:
	game = owner_game
	place = PLACES[id]
	wide = place.get("wide", 1280.0)
	scale = place.get("scale", 2.0)
	top = place.get("top", 0.0)

func clock() -> float:
	if not game.motion_enabled: return 0.0
	if game.state == "story_scene": return game.story.stage.scenery
	return game.clock if game.state not in game.STATE.CITY_MENUS else game.ambience

## How far across the screen there is light. Everywhere, except in Blackout.
func lit_to() -> float: return game.district_course.lit_to() if place.has("lit") else 1.0e6

## In front of the far layer.
func draw_far(camera: float, tint: Color = Color.WHITE) -> void:
	if game.controls.contrast: return
	var time := clock()
	for road in place.roads: _road(road, camera, time, tint)
	for craft in place.air: _craft(craft, camera, time, tint)

func _road(road: Array, camera: float, time: float, tint: Color) -> void:
	var y: float = road[0]
	var edge := minf(1280, lit_to())
	if edge <= 0: return
	var rail: Color = place.far * tint
	game.draw_rect(Rect2(0, y + 6, edge, 5), Color(rail.darkened(0.35), 0.85))
	game.draw_rect(Rect2(0, y + 6, edge, 1), Color(rail, 0.9))
	var step := 190.0
	var post := -fposmod(camera * road[1], step)
	while post < edge:
		game.draw_rect(Rect2(roundf(post), y + 11, 8, 120), Color(rail.darkened(0.5), 0.8))
		post += step
	var length: float = ceilf(1360.0 / road[3]) * road[3]
	for lane in 2:
		var way := 1.0 if lane == 0 else -1.0
		for i in int(length / road[3]):
			var x := roundf(fposmod(i * road[3] + posmod(i * 37 + lane * 19, 31) + time * road[2] * way * (1.0 - lane * 0.25) - camera * road[1], length) - 40)
			if x > edge: continue
			var car: float = y + 1 + lane * 2
			game.draw_rect(Rect2(x, car, 10, 4), rail.darkened(0.55))
			game.draw_rect(Rect2(x + (8 if way > 0 else 0), car + 1, 3, 2), Color(place.light, 0.95))
			game.draw_rect(Rect2(x + (0 if way > 0 else 8), car + 1, 2, 2), Color("ff4f5e", 0.8))
			game.draw_rect(Rect2(x + (11 if way > 0 else -9), car + 1, 9, 2), Color(place.light, 0.18))

func _craft(craft: Array, camera: float, time: float, tint: Color) -> void:
	var size: Vector2 = AIR_CELL * craft[4]
	var x := roundf(fposmod(craft[5] + time * craft[2] - camera * craft[3], 2000.0) - 360)
	var y := roundf(craft[1] + sin(time * 0.6 + craft[5]) * 4)
	var right: bool = craft[2] > 0
	var color: Color = place.far.lerp(place.light, 0.12) * tint
	var middle := Vector2(x + size.x / 2, y + size.y / 2)
	if craft[0] == ROTOR:
		# Looking for somebody on the roofs.
		var aim := sin(time * 0.7 + craft[5]) * 70
		game.draw_colored_polygon(PackedVector2Array([middle + Vector2(-3, 8), middle + Vector2(3, 8), middle + Vector2(aim + 26, 128), middle + Vector2(aim - 26, 128)]), Color(place.light, 0.09))
	var frame := posmod(int(time * (14 if craft[0] == ROTOR else 3)), 2)
	game.draw_texture_rect_region(AIR, Rect2(x, y, size.x * (1 if right else -1), size.y), Rect2(Vector2(frame, craft[0]) * AIR_CELL, AIR_CELL), color)
	if fposmod(time + craft[5] * 0.01, 1.3) < 0.18:
		game.draw_rect(Rect2(middle + Vector2(-2, -size.y * 0.32), Vector2(4, 3)), Color("ff5a6e"))

## Behind the near layer, so that whatever falls goes down behind the roofs.
func draw_middle(camera: float, tint: Color = Color.WHITE) -> void:
	if game.controls.contrast or game.state not in ["running", "paused", "story_result"]: return
	for fall in place.falls: _fall(fall, camera, tint)

## The roof nearest to the right spot on the screen when the runner gets to `at`.
func stand(at: float) -> Vector2:
	var want := (at - 340) * NEAR + 860
	var best := Vector2(INF, 0)
	for copy in [-1, 0, 1]:
		for roof in place.roofs:
			var x: float = (floorf(want / wide) + copy) * wide + (roof[0] + roof[1]) / 2.0 * scale
			if absf(x - want) < absf(best.x - want): best = Vector2(x, top + roof[2] * scale)
	return best

func _fall(fall: Array, camera: float, tint: Color) -> void:
	var foot := stand(fall[0]) - Vector2(camera * NEAR, 0)
	if foot.x < -240 or foot.x > 1420: return
	var since: float = (game.x - fall[0]) / PACE
	var color: Color = place.far * tint
	foot = foot.round()
	if since > 0.25:
		var fade := clampf((since - 0.25) / 1.2, 0, 1)
		var frame := posmod(int(clock() * 5), 4)
		if game.motion_enabled: game.draw_rect(Rect2(foot + Vector2(-20 + frame % 2 * 4, -14), Vector2(34, 16)), Color("ff9a3c", 0.35 * fade))
		game.draw_texture_rect_region(PLUME, Rect2(foot - Vector2(26, 172), PLUME_CELL * 2), Rect2(Vector2(frame, 0) * PLUME_CELL, PLUME_CELL), Color(color.darkened(0.25), 0.8 * fade))
	var part := clampf((since - 0.2) / FALL_TIME, 0, 1)
	if not game.motion_enabled: part = 0.0 if since < 0.2 else 1.0
	if part < 1:
		var turn := part * part
		var frame := mini(7, int(turn * 8))
		var sink := 90.0 * maxf(0, part - 0.72) / 0.28
		game.draw_texture_rect_region(FALLS, Rect2(foot - FALL_FOOT * 2 + Vector2(0, 6 + roundf(sink)), FALL_CELL * 2), Rect2(Vector2(frame, fall[1]) * FALL_CELL, FALL_CELL), color.lightened(0.08))
	if not game.motion_enabled: return
	for burst in [[0.0, Vector2(-4, -6), 2.0], [0.16, Vector2(18, -34), 1.0], [0.2 + FALL_TIME * 0.86, Vector2(86, -8), 2.0]]:
		var age: float = (since - burst[0]) * 11
		if age < 0 or age >= 6: continue
		var size: Vector2 = BLAST_CELL * burst[2]
		game.draw_texture_rect_region(BLAST, Rect2(foot + burst[1] - size / 2, size), Rect2(Vector2(int(age), 0) * BLAST_CELL, BLAST_CELL), Color(1, 0.92, 0.88, 0.9))

## On the near roofs.
func draw_near(camera: float, tint: Color = Color.WHITE) -> void:
	if game.controls.contrast: return
	var time := clock()
	var offset := fposmod(camera * NEAR, wide)
	var edge := lit_to() - 60
	for copy in ceili(1280 / wide) + 1:
		for at in place.roofs.size():
			var roof: Array = place.roofs[at]
			var from: float = copy * wide - offset + roof[0] * scale
			var room: float = (roof[1] - roof[0]) * scale - FOLK_CELL.x * 2
			if from > 1290 or from + room < -30: continue
			var crowd: int = int(room / 34) if place.has("queue") else 1 + int(room / 90.0) - at % 2
			# The low roofs stay in sight under the radio card. In Blackout somebody is on each of them.
			if place.has("lit") and game.state != "story_scene": crowd = maxi(1, crowd)
			for i in crowd:
				var one := _person(time, at * 7 + i, i, crowd, room)
				var x := roundf(from + one.x)
				if x > edge or x < -30: continue
				var kind: int = place.folk[posmod(at * 3 + i, place.folk.size())]
				var alpha := clampf((edge - x) / 160, 0, 1)
				var flip := one.z < 0
				game.draw_texture_rect_region(FOLK, Rect2(x, top + roof[2] * scale - FOLK_CELL.y * 2, FOLK_CELL.x * (-2 if flip else 2), FOLK_CELL.y * 2), Rect2(Vector2(one.y, kind) * FOLK_CELL, FOLK_CELL), Color(place.tint.lerp(Color.WHITE, 0.3) * tint, alpha))

## Place on the roof, frame, and which way they face.
func _person(time: float, own: int, i: int, crowd: int, room: float) -> Vector3:
	if place.has("queue"):
		# One step forward, all together. Then they wait.
		var beat := time / 3.2
		var step := clampf(fposmod(beat, 1.0) * 4, 0, 1)
		var x := fposmod((i + floorf(beat) + step) * room / crowd, room)
		return Vector3(x, posmod(int(time * 8), 4) if step < 1 and time > 0 else 4, 1)
	var pace := 13.0 + posmod(own * 5, 9)
	var part := fposmod(time * pace / (room * 2.4) + posmod(own * 37, 100) / 100.0, 1.0)
	var idle := 4 + posmod(int(time * 2.5 + own), 2)
	var walk := posmod(int(time * 6 + own), 4) if time > 0 else 4
	if part < 0.4: return Vector3(room * part / 0.4, walk, 1)
	if part < 0.5: return Vector3(room, idle, 1 if own % 2 else -1)
	if part < 0.9: return Vector3(room * (0.9 - part) / 0.4, walk, -1)
	return Vector3(0, idle, 1)
