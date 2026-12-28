extends RefCounted
## Stops a scene for a moment to introduce somebody: the big picture of them, in
## a place of their own, and their name. cutscene.gd holds the line until it is over.
## The pictures come from DEBUG/art/c1/source/introduce.py. One of their
## pixels is four on the screen, and everything here keeps to that grid.

const PIXELS := preload("res://global/ui/pixel_text.gd")
const ART := preload("res://global/player/runner_art.gd")
const RADIO := preload("res://global/story/mission_radio.gd")
## Dispatch is left out on purpose. Chapter 2 will show who he is.
const ROLES := {"vesper": "THE CARRIER", "tether": "THE RIGGER", "hush": "THE PHASED", "cinder": "THE FURNACE HAND", "parity": "THE DEFECTOR", "switch": "THE LAMPLIGHTER"}
## Loose things in the air: how many, their two colours, their way in art pixels a second, their size.
const AIR := {
	"vesper": [26, "ffb070", "ff7a66", Vector2(-46, 7), Vector2(2, 1)],
	"tether": [20, "ffd06a", "ff9a3c", Vector2(-5, 62), Vector2(1, 2)],
	"hush": [34, "7a66d8", "a896f0", Vector2(-20, -9), Vector2(2, 2)],
	"cinder": [44, "ffb03a", "ff5a1e", Vector2(-9, -36), Vector2(1, 1)],
	"parity": [90, "7fc4c0", "3f7f80", Vector2(-74, 330), Vector2(1, 5)],
	"switch": [24, "ffd27a", "ff8fc8", Vector2(5, -8), Vector2(1, 1)]
}
const DOT := 4.0
## How far the pictures reach past the left edge, so that they can drift.
const SPARE := 20
const COVERED := 0.16
const OPEN := 0.42
## Everybody comes in their own way (see "Entrances"). When it starts, and when they stand there.
const COMES := 0.3
const ENTER := {"vesper": 0.86, "tether": 1.92, "hush": 1.5, "cinder": 1.3, "parity": 1.16, "switch": 1.5}
## From there on it is the same for all: the name, what they do, a while to look, and away.
const DROP := 0.12
const NAME_AFTER := 0.1
const ROLE_AFTER := 0.43
const LANDED_AFTER := 0.8
const LEAVE_AFTER := 3.6
## Sounds on the way in, and jolts: [seconds, how hard].
const SOUNDS := {
	"vesper": [[0.3, "jump"], [0.52, "land"]],
	"tether": [[0.36, "riser"], [0.8, "land"], [0.94, "land"], [1.09, "thud"], [1.22, "land"], [1.34, "land"], [1.43, "thud"], [1.5, "slash"], [1.82, "ricochet"]],
	"hush": [[0.4, "phase"]],
	"cinder": [[0.36, "drone_down"]],
	"parity": [[0.62, "boom"]],
	"switch": [[0.43, "pickup"], [0.6, "pickup"], [0.77, "pickup"], [0.94, "pickup"], [1.11, "pickup"], [1.28, "pickup"], [1.5, "phase"]]
}
const JOLTS := {"tether": [[0.8, 3.0], [1.09, 5.0], [1.43, 4.0], [1.82, 8.0]], "cinder": [[0.36, 8.0]], "parity": [[0.62, 6.0], [0.92, 9.0]]}
## The floor they stand on, and their feet, in art pixels.
const GROUND := 166.0
const FEET := [85.0, 168.0]
## Tether is put together from the pictures in tether_parts.png (parts() in introduce.py), 6 to a row: a truss in
## his shape, his shadow, his ten parts from the boots up, then his chain in pieces, and the hook.
const PART := Vector2(360, 180)
const LIMBS := 2
const CHAIN := 12
const HOOK := 26
## For each part: when it locks on, where it comes from, and the middle of the seam that sparks.
const FITS := [
	[0.80, Vector2(-120, 0), Vector2(68, 142)], [0.86, Vector2(150, 0), Vector2(133, 146)], [0.94, Vector2(-130, 40), Vector2(80, 118)],
	[1.00, Vector2(140, 50), Vector2(108, 118)], [1.09, Vector2(0, -190), Vector2(97, 104)], [1.15, Vector2(-140, -20), Vector2(78, 88)],
	[1.22, Vector2(160, -30), Vector2(110, 86)], [1.28, Vector2(-120, -90), Vector2(84, 74)], [1.34, Vector2(-90, -140), Vector2(69, 57)], [1.43, Vector2(0, -150), Vector2(98, 74)]]
const FLIGHT := 0.17
## The truss grows between these two, the chain runs between those, and then the hook snaps on.
const TRUSS := [0.36, 0.72]
const RUNS := [1.47, 1.74]
const SNAPS := 1.82
const HOOK_AT := Vector2(188, 52)
## Hush is put together from squares this large, beginning at the light in the hood.
const PIECE := 3
const HOOD := Vector2(116, 49)
const NIGHT := Color("06060f")
const NAME_SIZE := 160
const BASELINE := 588.0
const RIGHT := 1232.0

var game: Node2D
## Who is being introduced, and the seconds until it starts.
var who := ""
var before := 0.0
var since := 0.0
var rung := 0
var place: Texture2D
var figure: Texture2D
## Whatever else their entrance needs: a white shape, loose parts or a street of lamps.
var shape: Texture2D
var parts: Texture2D
var lamps: Texture2D
## For every row of Tether's truss, where it begins and ends.
var edges: Array[Vector2] = []
## Hush's squares: where they belong, and when they get there (0 to 1).
var pieces: Array[Vector2] = []
var arrivals: Array[float] = []

func _init(owner_game: Node2D) -> void: game = owner_game

func wait_for(id: String, seconds: float) -> void:
	who = id
	before = seconds
	since = 0
	rung = 0
	place = _picture("_place")
	figure = _picture("")
	shape = _picture("_shape")
	parts = _picture("_parts")
	lamps = _picture("_lamps")
	if who == "hush" and pieces.is_empty(): _cut()
	if who == "tether" and edges.is_empty(): _measure()

func _picture(part: String) -> Texture2D:
	var path := "res://c1/assets/intros/%s%s.png" % [who, part]
	return load(path) if ResourceLoader.exists(path) else null

func clear() -> void:
	who = ""
	for part in ["place", "figure", "shape", "parts", "lamps"]: set(part, null)

func busy() -> bool: return not who.is_empty()
func showing() -> bool: return busy() and before <= 0
func still() -> bool: return not game.motion_enabled
func colour() -> Color: return RADIO.CHANNELS[who].color if RADIO.CHANNELS.has(who) else ART.COLORS[who]
func title() -> String: return RADIO.CHANNELS[who].name if RADIO.CHANNELS.has(who) else ART.NAMES[who]

func enter() -> float: return ENTER[who]
func name_at() -> float: return enter() + NAME_AFTER
func landed() -> float: return enter() + LANDED_AFTER
func leave_at() -> float: return enter() + LEAVE_AFTER

func sounds() -> Array:
	var all: Array = [[0.0, "slash"]] + SOUNDS[who]
	if who != "hush": all.append([name_at() + DROP, "slam"])
	return all

func update(dt: float) -> void:
	if before > 0:
		before -= dt
		return
	since += dt
	var cues := sounds()
	while rung < cues.size() and since >= cues[rung][0]:
		# After a press only the last one is heard, not all that were skipped.
		if (not still() and since < cues[rung][0] + 0.1) or rung == cues.size() - 1: game.play_sound(cues[rung][1])
		rung += 1
	if since >= leave_at() + (0.0 if still() else OPEN): clear()

## Each press takes one step: start, everything in its place, leave, gone.
func press() -> bool:
	if not busy(): return false
	if before > 0: before = 0
	elif since < landed() and not still(): since = landed()
	elif since < leave_at() and not still(): since = leave_at()
	else: clear()
	return true

# --- Drawing ---------------------------------------------------------------

func draw() -> void:
	if not showing(): return
	var at := landed() + 0.6 if still() else since
	var leaving := maxf(0, at - leave_at()) if not still() else 0.0
	if at >= COVERED and leaving < COVERED: _draw_card(at)
	if still(): return
	if at < OPEN: _draw_wipe(at)
	elif leaving > 0: _draw_wipe(leaving)

func _snap(at: Vector2) -> Vector2: return (at / DOT).round() * DOT
## A rectangle in art pixels.
func _dab(x: float, y: float, wide: float, high: float, tint: Color) -> void: game.draw_rect(Rect2(Vector2(roundf(x), roundf(y)) * DOT, Vector2(wide, high) * DOT), tint)
func _whole(picture: Texture2D, left: float, tint: Color = Color.WHITE) -> void: game.draw_texture_rect(picture, Rect2(Vector2(roundf(left), 0) * DOT, Vector2(picture.get_size()) * DOT), false, tint)
## The same number for the same things, 0 to 1.
func _luck(i: int, own: int = 0) -> float: return posmod(hash(i * 7919 + own * 104729), 10007) / 10007.0

func _draw_card(at: float) -> void:
	var tone := colour()
	var jolt := Vector2.ZERO
	if game.controls.use_shake and not still():
		for hit in JOLTS.get(who, []) + ([] if who == "hush" else [[name_at() + DROP, 11.0]]):
			var age: float = at - hit[0]
			if age >= 0 and age < 0.28: jolt = _snap(Vector2(sin(at * 110), cos(at * 91)) * hit[1] * (1 - age / 0.28))
	game.draw_set_transform(jolt)
	game.draw_rect(Rect2(-20, -20, 1320, 760), NIGHT)
	_draw_place(at, roundf(7 - at * 2.0) - SPARE)
	_draw_air(at, 0)
	var left := roundf(7 - at * 2.8) - SPARE
	if at < enter(): call("_enter_" + who, at - COMES, left)
	else: _draw_figure(left, at)
	_draw_loose(at, left)
	_draw_air(at, 1)
	if at >= name_at(): _draw_name(at, tone)
	game.draw_set_transform(Vector2.ZERO)

func _draw_place(at: float, left: float) -> void:
	if at < enter() and who == "switch":
		var lit := clampi(int((at - 0.43) / 0.17) + 1, 0, 6) if at >= 0.43 else 0
		if lit < 6:
			game.draw_texture_rect_region(lamps, Rect2(Vector2(left, 0) * DOT, Vector2(360, 180) * DOT), Rect2(0, lit * 180, 360, 180))
			return
	_whole(place, left, _storm(at) if who == "parity" else Color.WHITE)

# --- Entrances -------------------------------------------------------------

## Vesper runs in, too fast, and brakes.
func _enter_vesper(age: float, left: float) -> void:
	if age < 0: return
	for i in 16:
		var gone := age * 5200 - i * 90
		if age < 0.34: _dab((gone - 500) / DOT, 30 + _luck(i) * 130, 50 + _luck(i, 1) * 60, 1 + i % 2, Color(Color("ff7a66") if i % 3 else Color("fff0d8"), 0.7))
	var x := lerpf(-300, 26, minf(1, age / 0.2)) if age < 0.2 else 26.0 * pow(1 - (age - 0.2) / (ENTER.vesper - COMES - 0.2), 2)
	for echo in [[0.07, 0.22], [0.045, 0.4], [0.02, 0.62]]:
		var then := maxf(0, age - echo[0])
		var behind := lerpf(-300, 26, minf(1, then / 0.2))
		if then < 0.2: _whole(shape, left + behind, Color(Color("d8334a"), echo[1]))
	_whole(figure, left + x)

func _measure() -> void:
	var image := parts.get_image()
	if image.is_compressed(): image.decompress()
	for y in int(PART.y):
		var ends := Vector2(INF, -INF)
		for x in int(PART.x):
			if image.get_pixel(x, y).a > 0: ends = Vector2(minf(ends.x, x), maxf(ends.y, x))
		edges.append(ends if ends.x < INF else Vector2(98, 98))

func _part(n: int, left: float, by: Vector2 = Vector2.ZERO, tint: Color = Color.WHITE) -> void:
	game.draw_texture_rect_region(parts, Rect2((Vector2(left, 0) + by).round() * DOT, PART * DOT), Rect2(Vector2(n % 6, n / 6) * PART, PART), tint)

## Hot metal that jumps off where something was joined.
func _sparks(own: int, spot: Vector2, age: float, count: int) -> void:
	if age < 0 or age > 0.32: return
	for i in count:
		var way := Vector2.from_angle(_luck(i, own) * TAU) * (40 + 120 * _luck(i, own + 50)) * age
		_dab(spot.x + way.x, spot.y + way.y + 260 * age * age, 2 if age < 0.08 else 1, 2 if age < 0.08 else 1, Color("fff6d0") if age < 0.1 else Color("ffb03a") if age < 0.2 else Color("e0641e"))

## Tether is built like a bridge: a truss is welded up from the floor, his parts lock onto it from
## the boots up, his chain runs through both hands, and the hook snaps on.
func _enter_tether(age: float, left: float) -> void:
	var at := age + COMES
	if at < TRUSS[0]: return
	var grown := clampf((at - TRUSS[0]) / (TRUSS[1] - TRUSS[0]), 0, 1)
	var top := roundf(lerpf(GROUND, 34, grown))
	game.draw_texture_rect_region(parts, Rect2(Vector2(left, top) * DOT, Vector2(PART.x, PART.y - top) * DOT), Rect2(0, top, PART.x, PART.y - top))
	if grown < 1:
		# Two welders' lights run along the edge that is growing.
		for n in 2:
			var x: float = left + edges[int(top)][n] + sin(at * 60 + n * 2) * 3
			_dab(x - 2, top - 1, 5, 2, Color("ffb03a"))
			_dab(x - 1, top - 1, 3, 2, Color("fff6d0"))
			for i in 7: _dab(x + (_luck(i, int(at * 30) + n) - 0.5) * 26, top + _luck(i, int(at * 30) + n + 90) * 16 - 4, 1, 1, Color("ffd06a") if i % 2 else Color("ff8a22"))
	if at >= FITS[1][0]: _part(1, left)
	for n in FITS.size():
		var fit: Array = FITS[n]
		var early: float = fit[0] - at
		if early > FLIGHT: continue
		if early > 0:
			var way := early / FLIGHT
			for echo in [[0.42, 0.25], [0.2, 0.5]]: _part(LIMBS + n, left, fit[1] * minf(1, way + echo[0] * way), Color(0.6, 0.75, 1, echo[1]))
			_part(LIMBS + n, left, fit[1] * way)
		else:
			# It glows for a moment where it was joined.
			var heat: float = ceilf(clampf(1 + early / 0.12, 0, 1) * 3) / 3 * game.controls.flash_strength
			_part(LIMBS + n, left, Vector2.ZERO, Color.WHITE.lerp(Color(2.6, 2.2, 1.6), heat))
	var links := HOOK - CHAIN
	for n in links:
		var there: float = lerpf(RUNS[0], RUNS[1], n / float(links))
		if at >= there: _part(CHAIN + n, left, Vector2.ZERO, Color(1.9, 1.7, 1.3) if at < there + 0.05 else Color.WHITE)
	if at >= RUNS[1]:
		var way := clampf((SNAPS - at) / (SNAPS - RUNS[1]), 0, 1)
		_part(HOOK, left, Vector2(110, -40) * way, Color.WHITE.lerp(Color(2.4, 2.1, 1.6), game.controls.flash_strength * clampf(1 - (at - SNAPS) / 0.1, 0, 1)) if way <= 0 else Color.WHITE)

## Where every square of Hush belongs. The light in the hood is there first.
func _cut() -> void:
	arrivals.clear()
	var image := figure.get_image()
	if image == null or image.is_compressed(): return
	for y in range(0, image.get_height(), PIECE):
		for x in range(0, image.get_width(), PIECE):
			var some := false
			for i in PIECE * PIECE:
				var spot := Vector2i(x + i % PIECE, y + i / PIECE)
				if spot.x < image.get_width() and spot.y < image.get_height() and image.get_pixelv(spot).a > 0: some = true
			if not some: continue
			pieces.append(Vector2(x, y))
			var far := Vector2(x, y).distance_to(HOOD)
			arrivals.append(0.0 if far < 9 else clampf(0.16 + far / 150 * 0.62 + _luck(pieces.size()) * 0.2, 0, 1))

func _enter_hush(age: float, left: float) -> void:
	if age < 0: return
	var whole: float = ENTER.hush - COMES
	for i in pieces.size():
		var there := arrivals[i] * whole
		var spot := pieces[i]
		if age >= there: game.draw_texture_rect_region(figure, Rect2((Vector2(left, 0) + spot) * DOT, Vector2(PIECE, PIECE) * DOT), Rect2(spot, Vector2(PIECE, PIECE)))
		elif age > there - 0.34 and i % 3 != 1:
			# On its way, out of nowhere, against the wind.
			var way := (there - age) / 0.34
			var from := Vector2(-26 - 70 * _luck(i, 2), (_luck(i, 3) - 0.6) * 74) * way * way
			_dab(left + spot.x + from.x, spot.y + from.y, 2 if i % 2 else 1, 2 if i % 2 else 1, Color(Color("a896f0") if i % 5 == 0 else Color("5a48b0"), 1 - way * 0.6))

## Cinder is white-hot first, and cools down.
func _enter_cinder(age: float, left: float) -> void:
	if age < 0.1: return
	var grown := clampf((age - 0.1) / 0.36, 0, 1)
	if grown >= 1:
		_whole(figure, left)
		var heat := 1 - clampf((age - 0.46) / (ENTER.cinder - COMES - 0.46), 0, 1)
		_whole(shape, left, Color(Color("ffe48a") if heat > 0.75 else Color("ff8a22") if heat > 0.4 else Color("a82a12"), ceilf(heat * 5) / 5 * 0.95))
		return
	# Out of the floor, with a ragged edge that burns.
	for x in range(20, 210, 3):
		var top := clampf(176 - 160 * grown - _luck(x + int(age * 20) * 211) * 26, 0, 180)
		game.draw_texture_rect_region(shape, Rect2(Vector2(left + x, roundf(top)) * DOT, Vector2(3, 180 - roundf(top)) * DOT), Rect2(x, roundf(top), 3, 180 - roundf(top)), Color("fff0b0"))

## How much there is to see in the storm. Two strikes, a dark moment between them.
func _storm(at: float) -> Color:
	var strong: float = game.controls.flash_strength
	if at < 0.62: return Color(0.24, 0.3, 0.36)
	if at < 0.70: return Color.WHITE.lerp(Color(1.5, 1.7, 1.7), strong)
	if at < 0.92: return Color(0.24, 0.3, 0.36).lerp(Color.WHITE, 0.75 * (1 - strong))
	return Color.WHITE.lerp(Color(1.7, 1.8, 1.8), strong * clampf(1 - (at - 0.92) / 0.24, 0, 1))

func _enter_parity(age: float, left: float) -> void:
	var at := age + COMES
	if at < 0.62: return
	if at < 0.70: _bolt(3, left + 150, GROUND, 2)
	if at < 0.70: _whole(shape, left, Color("050a0e"))
	elif at < 0.92: _whole(figure, left, Color(0.16, 0.22, 0.28))
	else:
		if at < 1.0: _bolt(8, left + 100, 40, 3)
		_whole(figure, left)
		_whole(shape, left, Color(0.9, 1, 1, ceilf(clampf(1 - (at - 0.92) / 0.2, 0, 1) * 4) / 4 * game.controls.flash_strength))

## Lightning in short straight pieces, from the top of the picture down to a point.
func _bolt(own: int, x: float, low: float, wide: float) -> void:
	var y := 0.0
	var here := x + 34
	var i := own * 100
	while y < low:
		var tall := minf(3 + roundf(_luck(i) * 7), low - y)
		var next := lerpf(here, x, clampf((y + tall) / low, 0, 1)) + roundf((_luck(i, 1) - 0.5) * 16)
		for row in int(tall):
			var spot := lerpf(here, next, row / tall)
			_dab(spot - 2, y + row, wide + 4, 1, Color("6ab8bc", 0.45))
			_dab(spot, y + row, wide, 1, Color("f4fffb"))
		here = next
		y += tall
		i += 1

## Every lamp that comes on shows a little more of Switch. Their own is the last.
func _enter_switch(age: float, left: float) -> void:
	var lit := clampi(int((age + COMES - 0.43) / 0.17) + 1, 0, 6) if age + COMES >= 0.43 else 0
	var light: float = [0.03, 0.05, 0.09, 0.14, 0.2, 0.28, 0.4][lit]
	_whole(figure, left, Color(light, light * 0.9, light * 1.15))

## What flies off them when they arrive.
func _draw_loose(at: float, left: float) -> void:
	if still(): return
	if who == "tether":
		for n in FITS.size(): _sparks(n, Vector2(left, 0) + FITS[n][2], at - FITS[n][0], 12)
		_sparks(20, Vector2(left, 0) + HOOK_AT, at - SNAPS, 26)
	if who == "vesper":
		var age: float = at - 0.52
		if age < 0 or age > 0.55: return
		for i in 26:
			var foot: float = FEET[i % 2]
			var way := 20 + _luck(i) * 90
			var spot := Vector2(left + foot + way * age * (1.6 - age), GROUND - (20 + _luck(i, 1) * 50) * age * (1.2 - age * 1.6))
			var big := roundf(4 * (1 - age / 0.55) * (0.5 + _luck(i, 2)))
			if big > 0: _dab(spot.x, spot.y - big, big, big, Color("b2687a"))
	if who == "cinder":
		for i in 340:
			var age: float = at - 0.34 - pow(_luck(i), 1.6) * 0.7
			var life := 0.45 + _luck(i, 1) * 0.75
			if age < 0 or age > life: continue
			var turn := lerpf(-2.6, -0.54, _luck(i, 2))
			var speed := 90 + _luck(i, 3) * 290
			var spot := Vector2(left + 112 + (_luck(i, 4) - 0.5) * 90 + cos(turn) * speed * age, GROUND + sin(turn) * speed * age + 170 * age * age)
			if spot.y < GROUND + 8: _dab(spot.x, spot.y, 2 if age < life * 0.5 else 1, (3 if i % 3 == 0 else 2) if age < life * 0.5 else 1, Color("fff0b0") if age < life * 0.3 else Color("ffb03a") if age < life * 0.65 else Color("e04a18"))
	if who == "switch":
		var glow := 1 - (at - ENTER.switch) / 0.3
		if glow > 0 and glow <= 1: game.draw_rect(Rect2(-20, -20, 1320, 760), Color(Color("ffd27a"), ceilf(glow * 4) / 4 * 0.4 * game.controls.flash_strength))

# --- What they have in common ----------------------------------------------

func _draw_figure(left: float, at: float) -> void:
	# Switch does not hold together all the time.
	if who != "switch" or still() or int(at * 12) % 17 > 1:
		_whole(figure, left)
		return
	var row := 0
	while row < figure.get_height():
		var tall := mini(5 + posmod(hash(row * 31 + int(at * 12)), 16), figure.get_height() - row)
		var off := posmod(hash(row * 7 + int(at * 12) * 131), 9) - 4
		game.draw_texture_rect_region(figure, Rect2(Vector2(left + off, row) * DOT, Vector2(figure.get_width(), tall) * DOT), Rect2(0, row, figure.get_width(), tall))
		row += tall

## Half of them pass behind the figure, half in front.
func _draw_air(at: float, half: int) -> void:
	var air: Array = AIR[who]
	for i in range(half, air[0], 2):
		var near := 0.7 + (i * 37 % 10) * 0.07
		var way: Vector2 = Vector2(i * 97.3, i * 61.7) + air[3] * at * near
		if who not in ["parity", "tether"]: way += Vector2(sin(at * 1.7 + i), cos(at * 1.3 + i * 2)) * 4
		var spot := Vector2(fposmod(way.x, 330), fposmod(way.y, 190) - 6).round() * DOT
		game.draw_rect(Rect2(spot, air[4] * DOT), Color(Color(air[1] if i % 3 else air[2]), 0.9 if half else 0.5))

func _draw_name(at: float, tone: Color) -> void:
	var words := title()
	var left := RIGHT - PIXELS.width(words, NAME_SIZE)
	var age := at - name_at()
	# Hush does not slam doors. The name is simply there.
	var quiet := who == "hush"
	# A dark slab under it, cut at a slant.
	var grown := clampf(age / DROP, 0, 1)
	for row in 44:
		var y := BASELINE - 136 + row * DOT
		var x := _snap(Vector2(lerpf(1300, left - 16 - row * 1.5, grown), 0)).x
		game.draw_rect(Rect2(x, y, 1300 - x, DOT), Color(NIGHT, 1.0 if game.controls.contrast else 0.86))
		game.draw_rect(Rect2(x - 12, y, 8, DOT), tone)
	var real := NAME_SIZE
	if age < DROP and not quiet: real += 20 * roundi((1 - grown) * 7)
	var pen := Vector2(roundf(RIGHT - PIXELS.width(words, real) + (real - NAME_SIZE) * 0.8), BASELINE - 20 + (real - NAME_SIZE) * 0.35)
	var torn := 0.0 if still() else 0.75 if quiet and age < 0.3 else 0.3 if age < 0.45 else 0.10 if who == "switch" else 0.0
	PIXELS.draw(game, pen, words, real, Color(Color("fff6ec"), clampf(age / DROP, 0.35, 1)), tone.darkened(0.45), 2 if age >= DROP else 0, at, torn, 7)
	var typing := at - enter() - ROLE_AFTER
	if typing < 0: return
	var role: String = ROLES[who]
	var shown := role.length() if still() else mini(role.length(), int(typing * 60) + 1)
	PIXELS.draw(game, Vector2(roundf(RIGHT - PIXELS.width(role, 40)), BASELINE + 26), role.left(shown), 40, tone, NIGHT, 1, 0, 0)

## A slanted dark sheet runs across from the left: first over everything, then off again.
func _draw_wipe(at: float) -> void:
	var tone := colour()
	var front := lerpf(-420, 1700, minf(1, at / COVERED))
	var back := lerpf(-420, 1700, clampf((at - COVERED) / (OPEN - COVERED), 0, 1))
	for row in 90:
		var lean := roundf((90 - row) * 1.0) * DOT
		var a := _snap(Vector2(maxf(-40, back - 420 + lean), 0)).x
		var b := _snap(Vector2(minf(1300, front - 420 + lean), 0)).x
		if b > a: game.draw_rect(Rect2(a, row * 8, b - a, 8), NIGHT)
		for edge in [[back - 420 + lean, 24.0, tone], [back - 440 + lean, 8.0, tone.lightened(0.6)], [front - 420 + lean, 12.0, tone]]:
			if edge[0] > -60 and edge[0] < 1290: game.draw_rect(Rect2(_snap(Vector2(edge[0], 0)).x, row * 8, edge[1], 8), edge[2])
