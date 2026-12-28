extends RefCounted
## What H.E.X.A has taken from its Governors besides their claws and beams: TRACE's lock, the
## load GANTRY swings, WARDEN's long beam and the castings CRUCIBLE throws. All of it is made
## of its own plates. blackout.gd deals them out by chance.

const FRAGMENTS := preload("res://c1/hexa/fragments.gd")
const TRACE_SHEET := preload("res://c1/assets/bosses/trace.png")
const TRACE_CELL := Vector2(224, 144)
## TRACE looks for the runner this long. Where the feet are at the end is where the claw goes.
const LOCK := 1.0
const LOCK_LOW := 0.7
## Somebody caught in the air has to come down and get under it.
const LOCK_HIGH := 0.95
const OFF_GROUND := 24.0
## WARDEN's beam stays.
const HOLD := 1.0
## The swinging load: where it hangs from on the screen, how long the chain is, how far and how fast it goes.
const PIVOT := Vector2(400, -80)
const CHAIN := 566.0
const WIDE := 1.2
const PASS := 1.32
const COMES := 0.7
const LOAD := Vector2(96, 48)
## Pulled up this far, only somebody sliding gets under it.
const PULLED := 43.0
## The castings: how far ahead they come down, how long they fall.
const RAIN_AHEAD := 700.0
const FALL := 0.6
const RAIN_STEP := [400.0, 470.0]
const SHOCK := 0.6

## Weak: the district owns this, and two that hold each other are never let go.
var owner_ref: WeakRef
var level: RefCounted:
	get: return owner_ref.get_ref()
var game: Node2D
## The lane of each pass of the load, in order.
var passes: Array = []
var hit_at := -1
## Castings still in the air: {x, skin, at}.
var rain: Array[Dictionary] = []
var down: Array[Dictionary] = []
## Where the feet were when TRACE's lock closed.
var locked := Vector2.ZERO

func _init(owner_level: RefCounted) -> void:
	owner_ref = weakref(owner_level)
	game = owner_level.game

func clear() -> void:
	passes.clear()
	rain.clear()
	down.clear()
	hit_at = -1
	locked = Vector2.ZERO

func start(kind: String) -> void:
	clear()
	match kind:
		"lock": game.play_sound("riser")
		"swing":
			for k in (3 if level.second else 2): passes.append("high" if k > 0 and level.dice.randf() < 0.4 else "low")
			game.play_sound("drone_down")
		"rain":
			var lanes: Array = level.deal("rain", [["low", "high"], ["high", "low"], ["low", "low"], ["high", "high"]])
			var x: float = game.x + RAIN_AHEAD
			for k in lanes.size():
				var low: bool = lanes[k] == "low"
				rain.append({"x": x, "skin": level.deal("casting" + lanes[k], ["rubble", "deadcar"] if low else ["cables", "shutter"]), "low": low, "at": 0.35 + k * 0.5})
				x += level.dice.randf_range(RAIN_STEP[0], RAIN_STEP[1])
			game.play_sound("phase")
	level.set_mode(kind)

func update(body: Rect2) -> void:
	match level.mode:
		"lock":
			if level.mode_time < LOCK: return
			var high: bool = game.y < game.FLOOR - OFF_GROUND
			locked = Vector2(game.x, game.y)
			game.play_sound("click")
			level.warn("high" if high else "low", LOCK_HIGH if high else LOCK_LOW)
		"swing":
			var at := swung()
			if at < passes.size() and hit_at != at and body.intersects(load_rect()):
				hit_at = at
				level.hurt("SWEPT OFF BY A LOAD")
			if level.mode_time >= COMES + passes.size() * PASS: level.rest()
		"rain":
			for one in rain:
				if one.has("landed") or level.mode_time < one.at + FALL: continue
				one["landed"] = true
				var made: Dictionary = level.add_obstacle(one.x, one.skin)
				made["quiet"] = true
				down.append(made)
				game.play_sound("land")
				if game.motion_enabled: game.shake = maxf(game.shake, 5)
			if not rain.is_empty() and down.size() == rain.size() and game.x > rain[-1].x + 120: level.rest()

# --- The load ---------------------------------------------------------------

## Which pass it is on, counted from the turning point before it.
func swung() -> int: return maxi(0, floori((level.mode_time - COMES) / PASS))
func angle() -> float:
	var t: float = (level.mode_time - COMES) / PASS
	return WIDE * cos(maxf(0, t) * PI)
## How far the chain is pulled up. It moves only out at the ends, where everybody can see it.
func pulled() -> float:
	if passes.is_empty(): return 0.0
	var t: float = maxf(0, (level.mode_time - COMES) / PASS)
	var k := mini(int(t), passes.size() - 1)
	var before: float = PULLED if k > 0 and passes[k - 1] == "high" else 0.0
	return lerpf(before, PULLED if passes[k] == "high" else 0.0, clampf((t - k) / 0.18, 0, 1))
func load_at() -> Vector2:
	var come := clampf(level.mode_time / COMES, 0, 1)
	var turn := angle()
	return PIVOT + Vector2(sin(turn), cos(turn)) * (CHAIN - pulled()) + Vector2(260 * (1 - come), -200 * (1 - come))
func load_rect() -> Rect2: return Rect2(load_at() - LOAD / 2 + Vector2(game.x - game.view_x, 0), LOAD).grow(-5)

# --- Drawing ----------------------------------------------------------------

func _phase(speed: float, own: int) -> float: return game.clock * speed + own * 0.17 if game.motion_enabled else own * 0.17

func draw(camera: float) -> void:
	match level.mode:
		"lock": _draw_lock(Vector2(game.view_x, game.y), clampf(level.mode_time / LOCK, 0, 1))
		"swing": _draw_load()
		"rain": _draw_rain(camera)
		"lure", "shock": _draw_hound(camera)
	if level.mode == "warn" and locked != Vector2.ZERO: _draw_lock(Vector2(game.view_x, locked.y), 1.0)

## Four corners that close around the runner, and then stay where they are.
func _draw_lock(foot: Vector2, closed: float) -> void:
	var color: Color = level.danger(0.95)
	var half := Vector2(30, 38) + Vector2(64, 48) * (1 - closed)
	var middle := foot - Vector2(0, 34)
	for side in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var corner: Vector2 = (middle + half * side).round()
		game.draw_rect(Rect2(minf(corner.x, corner.x - side.x * 18), corner.y - 2, 18, 4), color)
		game.draw_rect(Rect2(corner.x - 2, minf(corner.y, corner.y - side.y * 18), 4, 18), color)
	if closed >= 1: game.draw_rect(Rect2(foot.x - 60, foot.y - 1, 120, 3), color)

## The long beam. It bursts out of one point, widens to the lane and leaves the screen on the other side.
const BEAM := [[1.0, "95194b", 0.9], [0.84, "ff3566", 1.0], [0.60, "ff86a0", 1.0], [0.36, "ffe9ec", 1.0]]
const BEAM_STEP := 4.0
const MOUTH := 104.0

## from: where it comes out. tip: how far to the left it has got. strength: 1 in full, 0 gone.
func draw_beam(from: Vector2, middle: float, half: float, tip: float, strength: float) -> void:
	if strength <= 0: return
	var clock: float = game.clock if game.motion_enabled else 0.0
	var ending := tip > 0
	# The further it has to bend, the longer it takes.
	var mouth := MOUTH + absf(middle - from.y)
	for layer in BEAM:
		var x := from.x
		while x > maxf(tip, -8):
			var away := from.x - x
			# Narrow in the palm, and rounded where it has only just got to.
			var wide := lerpf(0.34, 1.0, smoothstep(0.0, 1.0, away / mouth))
			if ending: wide *= sqrt(clampf((x - tip) / 40.0, 0.1, 1))
			var wave := 1.0 + 0.07 * sin(away * 0.045 + clock * 34) if game.motion_enabled else 1.0
			var tall := maxf(2, roundf(half * layer[0] * wide * strength * minf(1, wave) / 2) * 2)
			var y := roundf(lerpf(from.y, middle, smoothstep(0.0, 1.0, away / mouth)) / 2) * 2
			game.draw_rect(Rect2(x - BEAM_STEP, y - tall, BEAM_STEP, tall * 2), Color(Color(layer[1]), layer[2]))
			x -= BEAM_STEP
	if game.controls.contrast: game.draw_rect(Rect2(maxf(0, tip), middle - half, from.x - mouth - maxf(0, tip), half * 2), Color.WHITE, false, 3)
	if game.motion_enabled:
		# What is in it runs outwards.
		for i in 16:
			var x := from.x - 40 - fposmod(i * 97.0 + clock * 1500, 1000.0)
			var y := middle + (((i * 5) % 9) - 4) * half * 0.19 * strength
			if x > tip + 20 and x < from.x - mouth - 40: game.draw_rect(Rect2(roundf(x), roundf(y), 34 + i % 3 * 16, 2), Color("ff3566") if i % 9 < 3 else Color.WHITE)
		for i in 12:
			var x := from.x - 60 - fposmod(i * 131.0 + clock * 900, 900.0)
			if x > tip + 20 and x < from.x - mouth: game.draw_rect(Rect2(roundf(x), roundf(middle + (half + 4 + (i * 7 + int(clock * 20)) % 9) * (1 if i % 2 else -1) * strength), 6, 2), Color("ff86a0"))
	draw_mouth(from, strength)

## The light it comes out of: six-sided plates of light, one in the other.
func draw_mouth(at: Vector2, strength: float) -> void:
	var beat: float = 1.0 + 0.1 * sin(game.clock * 30) if game.motion_enabled else 1.0
	for plate in [[36.0, "ff3566", 0.35], [28.0, "ff3566", 0.9], [21.0, "ff86a0", 1.0], [13.0, "ffffff", 1.0]]: _hexagon(at, plate[0] * strength * beat, Color(Color(plate[1]), plate[2]))

## Filled, in rows of two pixels.
func _hexagon(at: Vector2, radius: float, tint: Color) -> void:
	var r := int(radius / 2) * 2
	for y in range(-r, r, 2):
		var wide := roundf(minf(r * 0.866, (r - absf(y + 1)) * 1.732) / 2) * 2
		if wide > 0: game.draw_rect(Rect2(roundf(at.x) - wide, roundf(at.y) + y, wide * 2, 2), tint)

## Before it: light is drawn into the same point, more and more of it.
func draw_charge(at: Vector2, charge: float) -> void:
	if charge <= 0: return
	if game.motion_enabled:
		for i in 14:
			var part := fposmod(game.clock * 1.7 + i * 0.0714 * 5, 1.0)
			var spot := at + Vector2.from_angle(i * 2.4) * lerpf(96, 14, part * part)
			var size := 6.0 if i % 3 == 0 else 4.0
			game.draw_rect(Rect2((spot / 2).round() * 2 - Vector2(size, size) / 2, Vector2(size, size)), Color(Color("ff86a0") if i % 2 else Color.WHITE, charge * part))
	draw_mouth(at, 0.72 * charge)

func _draw_load() -> void:
	var at := load_at()
	var up := PIVOT - at
	for link in range(1, 13):
		var pos := at + up * link / 13.0
		if pos.y > -20: FRAGMENTS.hold(game, pos, link, 0.0, Color(0.75, 0.7, 0.85), 0.7)
	if game.controls.contrast: game.draw_rect(Rect2(at - LOAD / 2, LOAD).grow(4), Color.WHITE)
	for k in 3: FRAGMENTS.hold(game, at + Vector2(-30 + k * 30, 0), k + 1, 0.0, Color.WHITE, 1.4)
	game.draw_rect(Rect2(at + Vector2(-LOAD.x / 2, LOAD.y / 2 - 5), Vector2(LOAD.x, 4)), level.danger(0.9))

func _draw_rain(camera: float) -> void:
	for one in rain:
		var x: float = one.x - camera
		var texture: Texture2D = level.sprites[one.skin]
		var home := Vector2(x, game.FLOOR - (53 if one.low else 200))
		var t := clampf((level.mode_time - one.at) / FALL, 0, 1)
		if not one.has("landed"):
			# From the heap, in an arc, turning over.
			var from: Vector2 = level.at + Vector2(-40, -90)
			var pos := from.lerp(home + Vector2(texture.get_width() / 2.0, 26), t) - Vector2(0, sin(t * PI) * 120)
			game.draw_rect(Rect2(x - 4, game.FLOOR - 3, texture.get_width() + 8, 4), level.danger(0.9))
			if t > 0:
				for k in 4: FRAGMENTS.tumble(game, pos + Vector2(k % 2 * 26 - 13, k / 2 * 24 - 12), k, _phase(1.6, k), Color.WHITE, 0.9)

## It sends its first side after the runner, on a leash of its own plates.
func hound() -> Vector2:
	var close := clampf(1.0 - (level.trap.x - game.x) / level.TOWER_AHEAD, 0, 1)
	var x: float = lerpf(-90, 208, minf(1, close * 2.2)) if level.mode == "lure" else level.trap.x - game.x + game.view_x - 40
	return Vector2(x, game.FLOOR - 62)
func side_place() -> Vector2: return level.at + Vector2(-118, 33)

func _draw_hound(camera: float) -> void:
	var at := hound()
	var gone: float = clampf(level.mode_time / SHOCK, 0, 1) if level.mode == "shock" else 0.0
	var to := side_place()
	var links := 16
	for k in range(1, links):
		var t := k / float(links)
		var pos := (at + Vector2(-20, -40)).lerp(to, t) - Vector2(0, sin(t * PI) * 150)
		if game.motion_enabled: pos.y += sin(game.clock * 7 + k) * 4
		# The charge runs back along the leash to where it came from.
		var lit: bool = level.mode == "shock" and absf(t - gone) < 0.09
		FRAGMENTS.hold(game, pos, k, 0.0, Color(2.6, 2.4, 1.6) if lit else Color.WHITE, 0.75 if lit else 0.55)
		if lit: game.draw_rect(Rect2((pos - Vector2(9, 2)).round(), Vector2(18, 4)), level.PALE)
	var row := 0
	var frame := int(game.clock * 14) % 6 if game.motion_enabled else 0
	if level.mode == "shock":
		row = 3
		frame = mini(3, int(gone * 4))
	var tint := Color(0.62, 0.42, 0.85) if level.mode == "lure" or (game.motion_enabled and int(gone * 10) % 2) else Color(2.2, 2.0, 1.4)
	game.draw_texture_rect_region(TRACE_SHEET, Rect2((at - TRACE_CELL / 2).round(), TRACE_CELL), Rect2(Vector2(frame, row) * TRACE_CELL, TRACE_CELL), tint)
	if level.mode == "lure":
		# Loose plates skip after it, one behind the other.
		for k in 5: FRAGMENTS.tumble(game, Vector2(at.x - 60 - k * 34, game.FLOOR - 14 - absf(sin(game.clock * 9 - k * 0.8)) * 16 * float(game.motion_enabled)), k, _phase(1.6, 0) - k * 0.12)
		if level.trap.x > game.x: game.markers.target(Vector2(level.trap.x - camera + level.TOWER.x / 2, game.FLOOR - level.TOWER.y - 26))
