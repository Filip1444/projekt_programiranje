extends RefCounted
## One-off sequences inside a district: the roof itself does something for a few
## seconds. A course entry [x, kind, ...] places one. Kinds and values:
##   flood    to, [[x, low skin], ...]   loose things washed towards the runner
##   collapse gap, [[width, drop], ...]          bridge slabs that fall once touched
##   scan     [[from, to], ...]                  a low ceiling to slide under without standing up
##   lift     gap, [[width, from, to, press], ...]  open lifts that go up or down with whoever is on them
##   junction "up" or "stay"                     two tracks, one of them blocked
##   convoy   gap, [[width, height, drift, bar], ...]  carriers flying over a missing deck
## Everything moves by the runner's position, never by random numbers.

const KINDS := ["flood", "collapse", "scan", "lift", "junction", "convoy"]
const DRIFT := 0.55
const SLAB_HOLD := 0.38
const SLAB_FALL := 900.0
const SCAN_GAP := 48.0
## Where a lift starts to move, and where it arrives, measured along its floor. A press hangs behind that.
const LIFT_STARTS := 15.0
const LIFT_ARRIVES := 0.72
const PRESS_AT := 250.0
const PRESS := Vector2(94, 88)
## The girder all of them hang from.
const LIFT_TOP := 92.0
const LIFT_ENDS := 40.0
const TRACK := 110.0
const TRACK_LENGTH := 660.0
const BLOCK_AT := 430.0
const BLOCK_WIDTH := 40.0
const BLOCK_ABOVE := 170.0
## The file wall across a closed track: 12 px wider than what hits you on either side.
## Three frames of its light, then the one after a hit.
const WALL := 64.0
const WALL_SIDE := 12.0
const WALL_LIGHT := [0, 1, 2, 2, 1]
const BAR := Rect2(130, -136, 60, 88)
const WATER := Color("ffe2bc")
## One frame of the fire under a carrier. Each has two burners.
const BURNER := Vector2(56, 128)
## The arch over a carrier: its picture, and where the part that hits you sits in it.
const ARCH := Vector2(128, 184)
const ARCH_EYE := 34.0
const LOOSE := Vector2(48, 40)
const GO := Color("5cf0a0")

## Weak, because the district owns this and neither would ever be freed otherwise.
var owner: WeakRef
var level: RefCounted:
	get: return owner.get_ref()
var game: Node2D
var list: Array[Dictionary] = []

func _init(owner_level: RefCounted) -> void:
	owner = weakref(owner_level)
	game = owner_level.game

func clear() -> void: list.clear()

func add(item: Array) -> void:
	var from := float(item[0])
	var piece := {"kind": item[1], "from": from, "to": from, "begun": false, "parts": [], "clock": 0.0}
	match item[1]:
		"flood":
			piece.to = float(item[2])
			for thing in item[3]:
				var made: Dictionary = level.add_obstacle(thing[0], thing[1])
				piece.parts.append({"meet": float(thing[0]), "obstacle": made})
			_drift(piece)
		"collapse":
			var at := from
			for slab in item[3]:
				at += item[2]
				piece.parts.append({"x": at, "w": float(slab[0]), "home": game.FLOOR + slab[1], "y": game.FLOOR + slab[1], "age": -1.0})
				at += slab[0]
			piece.to = at + item[2]
			game.gaps.append(Vector2(from, piece.to))
		"scan":
			for part in item[2]: piece.parts.append({"from": float(part[0]), "to": float(part[1]), "hit": false})
			piece.to = piece.parts[-1].to
		"lift":
			var at := from
			for lift in item[3]:
				at += item[2]
				piece.parts.append({"x": at, "w": float(lift[0]), "low": float(lift[1]), "high": float(lift[2]), "y": game.FLOOR - lift[1], "press": lift.size() > 3 and lift[3], "hit": false})
				at += lift[0]
			piece.to = at + item[2]
			game.gaps.append(Vector2(from, piece.to))
		"junction":
			piece.to = from + TRACK_LENGTH
			piece["up"] = item[2] == "up"
			piece["hit"] = false
		"convoy":
			# A carrier drifting by d is under the runner for width / (1 + d).
			var at := from
			for carrier in item[3]:
				at += item[2]
				piece.parts.append({"meet": at, "w": float(carrier[0]), "y": game.FLOOR - carrier[1], "drift": float(carrier[2]), "bar": carrier.size() > 3 and carrier[3], "hit": false})
				at += carrier[0] / (1.0 + carrier[2])
			piece.to = at + item[2]
			game.gaps.append(Vector2(from, piece.to))
	list.append(piece)

func _drift(piece: Dictionary) -> void:
	for part in piece.parts: part.obstacle.x = part.meet + (part.meet - game.x) * DRIFT

func carrier_x(part: Dictionary) -> float: return part.meet + part.drift * (part.meet - game.x)

## The piece the runner is in, or {}.
func current() -> Dictionary:
	for piece in list:
		if game.x >= piece.from and game.x <= piece.to: return piece
	return {}

## How high a lift is for a runner at x: it goes by how far along its floor they are, so it never surprises anybody.
func lift_y(part: Dictionary, x: float) -> float:
	var arrives: float = PRESS_AT - 60 if part.press else part.w * LIFT_ARRIVES
	return game.FLOOR - lerpf(part.low, part.high, smoothstep(LIFT_STARTS, arrives, x - part.x))

## The press over the end of a lift that goes up: slid under, like every other one.
func press_rect(part: Dictionary) -> Rect2: return Rect2(part.x + PRESS_AT, game.FLOOR - part.high - level.HEAD_ROOM - PRESS.y, PRESS.x, PRESS.y)

# --- Rules ---------------------------------------------------------------

## Before the runner moves, so whoever stands on a slab goes down with it.
func before_move(dt: float) -> void:
	for piece in list:
		if piece.kind == "lift":
			for part in piece.parts:
				var on: bool = game.grounded and is_equal_approx(game.y, part.y) and game.x >= part.x and game.x <= part.x + part.w
				var was: float = part.y
				part.y = lift_y(part, game.x)
				# Somebody just above a floor that comes up lands on it instead of ending up under it.
				var met: bool = not game.grounded and game.vy >= 0 and game.y <= was and game.y > part.y and game.x >= part.x and game.x <= part.x + part.w
				if on or met: game.y = part.y
				if on and part.y != was and not part.get("moving", false):
					part["moving"] = true
					game.play_sound("drone_down")
			continue
		if piece.kind != "collapse": continue
		for slab in piece.parts:
			var riding: bool = game.grounded and is_equal_approx(game.y, slab.y) and game.x >= slab.x and game.x <= slab.x + slab.w
			if riding and slab.age < 0:
				slab.age = 0.0
				game.play_sound("land")
			if slab.age < 0: continue
			slab.age += dt
			var fall := maxf(0, slab.age - SLAB_HOLD)
			slab.y = slab.home + SLAB_FALL * fall * fall / 2
			if riding: game.y = slab.y

func platforms() -> Array[Rect2]:
	var found: Array[Rect2] = []
	for piece in list:
		match piece.kind:
			"collapse", "lift":
				for slab in piece.parts: found.append(Rect2(slab.x, slab.y, slab.w, 8))
			"junction": found.append(Rect2(piece.from, game.FLOOR - TRACK, TRACK_LENGTH, 8))
			"convoy":
				for part in piece.parts: found.append(Rect2(carrier_x(part), part.y, part.w, 8))
	return found

func block_rect(piece: Dictionary) -> Rect2:
	if piece.up: return Rect2(piece.from + BLOCK_AT, game.FLOOR - TRACK + 10, BLOCK_WIDTH, TRACK - 10)
	return Rect2(piece.from + BLOCK_AT, game.FLOOR - TRACK - BLOCK_ABOVE, BLOCK_WIDTH, BLOCK_ABOVE)

func bar_rect(part: Dictionary) -> Rect2: return Rect2(carrier_x(part) + BAR.position.x, part.y + BAR.position.y, BAR.size.x, BAR.size.y)
func scan_rect(part: Dictionary) -> Rect2: return Rect2(part.from, -400, part.to - part.from, game.FLOOR - SCAN_GAP + 400)

func update(dt: float, body: Rect2) -> void:
	for piece in list:
		if game.x < piece.from - 900: continue
		piece.clock += dt
		if not piece.begun and game.x >= piece.from - (720 if piece.kind == "flood" and brink(piece) != -INF else 380):
			piece.begun = true
			game.play_sound("drone_down" if piece.kind in ["flood", "collapse"] else "phase")
			if game.motion_enabled and piece.kind in ["flood", "collapse", "junction"]: game.shake = maxf(game.shake, 5)
		match piece.kind:
			"flood":
				_drift(piece)
				if game.motion_enabled and game.grounded and game.x > piece.from and game.x < piece.to and int(piece.clock * 30) % 3 == 0:
					game.particles.append({"pos": Vector2(game.x + 8, game.y - 4), "vel": Vector2(250 + int(piece.clock * 97) % 160, -150 - int(piece.clock * 61) % 120), "life": 0.45, "color": WATER})
			"scan":
				for part in piece.parts:
					if not part.hit and game.entangled_time <= 0 and body.intersects(scan_rect(part)):
						part.hit = true
						level.hurt("STOOD UP IN THE SCAN")
			"lift":
				for part in piece.parts:
					if part.press and not part.hit and game.entangled_time <= 0 and body.intersects(press_rect(part)):
						part.hit = true
						level.hurt("HIT THE PRESS")
			"junction":
				if not piece.hit and game.entangled_time <= 0 and body.intersects(block_rect(piece)):
					piece.hit = true
					level.hurt("THAT TRACK WAS BLOCKED")
			"convoy":
				for part in piece.parts:
					if part.bar and not part.hit and game.entangled_time <= 0 and body.intersects(bar_rect(part)):
						part.hit = true
						level.hurt("HIT THE INSPECTION ARCH")
	list = list.filter(func(piece: Dictionary) -> bool: return piece.to > game.x - 1300)

# --- Where a jump works: [from x, to x] ----------------------------------

func cues(kinds: Array = ["lift", "collapse", "convoy", "scan"]) -> Array:
	var found := []
	for piece in list:
		if piece.kind not in kinds: continue
		match piece.kind:
			"lift":
				for part in piece.parts.slice(0, 2): found.append([part.x + part.w - 105, part.x + part.w])
			"collapse":
				for slab in piece.parts.slice(0, 2): found.append([slab.x + slab.w - 105, slab.x + slab.w])
			"convoy":
				for part in piece.parts.slice(0, 2):
					if part.bar: continue
					var end: float = part.meet + part.w / (1.0 + part.drift)
					found.append([end - 105, end])
			"scan":
				for at in piece.parts.size() - 1:
					var jump := scan_jump(piece.parts[at], piece.parts[at + 1].from)
					if not jump.is_empty(): found.append([jump[0], jump[1]])
	return found

## The same strip as on every roof edge, where a jump works inside a set piece.
func draw_strips(camera: float) -> void:
	var tint: Color = Color.WHITE if game.controls.contrast else game.MINT
	for cue in cues(["scan"]):
		if not game.gaps.any(func(gap: Vector2) -> bool: return gap.x > cue[0] and gap.x < cue[1] + 60): _strip(cue[0] - camera, cue[1] - cue[0], game.FLOOR, tint)

func _strip(from: float, long: float, y: float, tint: Color) -> void:
	if from > -long and from < 1280: game.draw_line(Vector2(from, y - 3), Vector2(from + long, y - 3), tint, 7 if game.controls.contrast else 4)

## The jump between two scans or over a low thing in one: [first x, last x] that work, or [].
## DEBUG/tests/global/set_pieces.gd jumps from all over it.
func scan_jump(part: Dictionary, until_x: float) -> Array:
	var low := INF
	for obstacle in game.obstacles:
		if obstacle.kind == "crate" and obstacle.x > part.to and obstacle.x < until_x: low = minf(low, obstacle.x - 20)
	for gap in game.gaps:
		if gap.x > part.to and gap.x < until_x: low = minf(low, gap.x)
	return [] if low == INF else [part.to + 12, low]

## What to do next in here, true for wherever the runner is right now. "" outside.
func hint() -> String:
	for piece in list:
		if game.x < piece.from - 330 or game.x > piece.to: continue
		match piece.kind:
			"scan":
				for at in piece.parts.size():
					var part: Dictionary = piece.parts[at]
					var next: float = piece.parts[at + 1].from if at + 1 < piece.parts.size() else part.to
					if game.x > next: continue
					var jump := scan_jump(part, next)
					if game.x < part.from - 20: return _first_low(part.from) if not _first_low(part.from).is_empty() else level.slide_words()
					if game.x < part.to + 12: return "Stay down until the light ends." + ("" if jump.is_empty() else " Then hold {jump}.")
					return "Now! Hold {jump}, then slide again." if not jump.is_empty() and game.x <= jump[1] else level.slide_words()
			"flood":
				var ahead := {}
				for obstacle in game.obstacles:
					if obstacle.x + (94 if obstacle.kind == "beam" else 48) > game.x and obstacle.x < game.x + 560 and (ahead.is_empty() or obstacle.x < ahead.x): ahead = obstacle
				for gap in game.gaps:
					if gap.x > game.x and gap.x < game.x + 420 and (ahead.is_empty() or gap.x < ahead.x): return "Hold {jump} to clear the gap."
				if ahead.is_empty(): return "The water brings the market with it."
				return level.slide_words() if ahead.kind == "beam" else "Press {jump} to clear whatever floats."
			"collapse":
				if game.x < piece.parts[-1].x: return "Each deck falls once you land. {jump} to the next one."
			"lift":
				for part in piece.parts:
					if part.press and game.x > part.x - 40 and game.x < part.x + PRESS_AT + PRESS.x + 14: return level.slide_words()
				return "The arrows show which way each lift goes. Hold {jump} from one to the next."
			"convoy":
				for part in piece.parts:
					var left := carrier_x(part)
					if game.x > left + part.w: continue
					if part.bar and game.x > left - 60 and game.x < left + BAR.end.x + 14: return level.slide_words()
					break
				return "Hold {jump} to leap from carrier to carrier."
	return ""

func _first_low(before: float) -> String:
	for obstacle in game.obstacles:
		if obstacle.kind == "crate" and obstacle.x + 48 > game.x and obstacle.x < before: return "Press {jump}, then slide under the light."
	return ""

# --- Drawing -------------------------------------------------------------

func _seen(from: float, to: float, camera: float) -> bool: return to - camera > -340 and from - camera < 1300
func _danger(alpha: float) -> Color: return Color(1, 1, 1, minf(1, alpha * 1.6)) if game.controls.contrast else Color(level.DANGER, alpha)

## With the other props, behind obstacles and the runner.
func draw(camera: float) -> void:
	for piece in list:
		if not _seen(piece.from - 200, piece.to + 300, camera): continue
		match piece.kind:
			"flood": _draw_water(piece, camera)
			"collapse": _draw_slabs(piece, camera)
			"lift": _draw_lifts(piece, camera)
			"junction": _draw_tracks(piece, camera)
			"convoy": _draw_carriers(piece, camera)

## The front of the flood. It comes the other way, passes the runner once, and is gone.
## With a hole in the way it gets there early, so that you see it go over the edge.
const POUR := 560.0
func bore_x(piece: Dictionary) -> float:
	var hole := brink(piece)
	if hole != -INF: return hole + (hole - POUR - game.x) * 1.95
	return piece.from + 940 - (game.x - piece.from + 380) * 1.95

## The far edge of the last hole in the flood's way. All of it goes down there, so the
## roof before the hole stays dry. -INF without one.
func brink(piece: Dictionary) -> float:
	var found := -INF
	for gap in game.gaps:
		if gap.y > piece.from - 10 and gap.y < piece.to - 100: found = maxf(found, gap.y)
	return found

## How high the water stands at a place, 0 to 1: nothing ahead of its front, and it
## runs thin at the far end of the roof.
func _depth(piece: Dictionary, at_x: float) -> float:
	var front := bore_x(piece)
	var hole := brink(piece)
	if at_x < hole: return 0.0
	var near_end := clampf((at_x - front) / 60, 0, 1)
	# Without a hole it thins out on the roof. Into a hole it goes at full height.
	if front < piece.from and hole == -INF: near_end = clampf((at_x - piece.from) / 240, 0, 1)
	return near_end * clampf((piece.to - at_x) / 90, 0, 1)

## The stretches of roof between two places, in screen pixels.
func _roofs(from: float, to: float, camera: float) -> Array:
	var found := []
	var at := maxf(from, camera)
	var end := minf(to, camera + 1280)
	var holes: Array = game.gaps.filter(func(gap: Vector2) -> bool: return gap.y > at and gap.x < end)
	holes.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	for hole in holes:
		if hole.x > at: found.append([at - camera, hole.x - camera])
		at = maxf(at, hole.y)
	if at < end: found.append([at - camera, end - camera])
	return found

## One layer of waves. It runs towards the runner, and sinks where the water is thin.
func _waves(piece: Dictionary, camera: float, id: String, speed: float, sunk: float, tint: Color = Color.WHITE) -> void:
	var texture: Texture2D = level.sprites[id]
	var tall := texture.get_height() / 4.0
	var time: float = piece.clock if game.motion_enabled else 0.0
	var frame := posmod(int(time * 9), 4)
	var hole := brink(piece)
	for roof in _roofs(piece.from, piece.to, camera):
		var x: float = roof[0]
		while x < roof[1]:
			var source := fposmod(roundf(x + camera + time * speed), 256.0)
			var near: bool = hole != -INF and x + camera < hole + PULL
			var wide: float = minf(minf(4.0 if near else 16.0, roof[1] - x), 256.0 - source)
			var high := roundf((tall - sunk) * _depth(piece, x + camera + wide / 2))
			var flat := roundf(high * _drawdown(hole, x + camera + wide / 2)) if near else high
			if high >= 2: game.draw_texture_rect_region(texture, Rect2(x, game.FLOOR + 3 - flat, wide, flat), Rect2(source, frame * tall, wide, high), tint)
			x += wide

func _draw_water(piece: Dictionary, camera: float) -> void:
	var flow: float = roundf(piece.clock * 230) if game.motion_enabled else 0.0
	var time: float = piece.clock if game.motion_enabled else 0.0
	_waves(piece, camera, "swell", 210, 10)
	_draw_loose(piece, camera, time)
	_waves(piece, camera, "wash", 330, 6)
	var front := bore_x(piece)
	var hole := brink(piece)
	if hole == -INF and front > piece.from - 420 and front < piece.from + 1500: _draw_bore(piece, camera, time, front, hole, clampf((front - piece.from + 420) / 300, 0, 1))
	# It finds the edge of the roof and runs down the bricks.
	for strip in range(int(maxf(camera, piece.from) / 8), int(minf(camera + 1280, piece.to) / 8)):
		if posmod(strip * 13, 37) >= 5 or _depth(piece, strip * 8) < 0.2 or not game.has_roof(strip * 8 + 4): continue
		var x := strip * 8 - camera
		var long := 60.0 + posmod(strip * 29, 130)
		# Thin runs that narrow on the way down, with drops sliding along them.
		for run in 6: game.draw_rect(Rect2(x + 1 + posmod(strip * 7 + run / 2, 2), game.FLOOR + 3 + run * long / 6, 4 - run / 2, long / 6 + 1), Color("8f5a68", 0.5 - run * 0.06))
		for bead in 3:
			var down := fposmod(flow * (0.5 + posmod(strip, 3) * 0.12) / long + bead / 3.0, 1.0)
			game.draw_rect(Rect2(x + 1, roundf(game.FLOOR + 3 + down * down * long), 2, 4 + 5 * down), Color("ffc89a", 0.75 * (1 - down * 0.6)))
	if hole > camera - 20 and hole < camera + 1320 and front < hole: _draw_falls(hole, camera, time, (hole - front) / (1.95 * game.SPEED))
	if hole != -INF and front > hole - 620 and front < camera + 1320: _draw_bore(piece, camera, time, front, hole, 1.0)
	_draw_tank(piece, camera, flow)

## The front of the flood. Past the edge of a hole each slice of it is thrown out and falls,
## so the wave rolls over the edge instead of ending there.
func _draw_bore(_piece: Dictionary, camera: float, time: float, front: float, hole: float, part: float) -> void:
	var bore: Texture2D = level.sprites.bore
	var high := roundf(150 * part)
	var cell := posmod(int(time * 10), 4) * 210
	var column := 204
	while column >= 0:
		var at := front - 30 + column
		var pos := Vector2(at - camera, game.FLOOR + 3 - high)
		if hole != -INF and at < hole:
			var t: float = (hole - at) / (1.95 * game.SPEED)
			pos = Vector2(hole - camera - 200 * t, pos.y + 720 * t * t)
		elif hole == -INF and not game.has_roof(at): pos.y = 900
		if pos.y < 720: game.draw_texture_rect_region(bore, Rect2(pos.round(), Vector2(6, high)), Rect2(cell + column, 0, 6, 150))
		column -= 6

## Close to a hole the water speeds up and thins, so the waves flatten before the edge.
const PULL := 150.0
const RIM := 0.3
func _drawdown(hole: float, at_x: float) -> float:
	return 1.0 if hole == -INF else lerpf(RIM, 1.0, smoothstep(0.0, 1.0, clampf((at_x - hole) / PULL, 0, 1)))

## How much stronger the water that left the edge at this time was: each wave of the swell
## goes over as a surge, and the front of the flood as one big one.
func _surge(hole: float, when: float) -> float: return exp(-3.0 * fposmod((hole + when * 210 - 10) / 128.0, 1.0))
func _burst(since: float) -> float: return exp(-since / 0.35) if since >= 0 else 0.0

const DROP := 900.0
const SHEET := 24.0
## A strand of the sheet: 0 runs along the roof, 1 is the surface. Returns how far out it
## is at a height, and how long it has been falling. y -1 when it is not there.
func _strand(hole: float, part: float, y: float, time: float, age: float) -> Vector2:
	var top: float = game.FLOOR + 3
	var fallen := sqrt(maxf(0, 2 * (y - top + SHEET * part) / DROP))
	var burst := _burst(age - fallen)
	var surge := _surge(hole, time - fallen)
	var high := (SHEET - 5 + 9 * surge + 66 * burst) * part
	if y < top - high: return Vector2(0, -1)
	var t := sqrt(2 * (y - top + high) / DROP)
	return Vector2((58 + 34 * surge + 150 * burst) * (0.3 + 0.7 * part) * t, t)

## The whole flood bends over the edge in one sheet and falls into the smoke.
func _draw_falls(hole: float, camera: float, time: float, age: float) -> void:
	var edge := roundf(hole - camera)
	var top: float = game.FLOOR + 3
	var y := top - 96
	while y < 720:
		var outer := _strand(hole, 1.0, y, time, age)
		if outer.y < 0 or outer.y > age:
			y += 3
			continue
		var inner := _strand(hole, 0.0, y, time, age).x if y >= top else -4.0
		var deep := clampf((y - top) / 200, 0, 1)
		# It tears into strands as it falls.
		var ragged: float = sin(y * 0.21 - time * 31) * 2.0 * deep + (posmod(hash(int((outer.y - time) * 26)), 5) - 2) * 2.2 * deep
		var left := roundf(edge - outer.x - ragged)
		var right := roundf(edge - inner)
		var wide := maxf(3, right - left)
		# Its first end is frayed: single strands come before the sheet.
		var solid := clampf((age - outer.y) / 0.16, 0, 1)
		game.draw_rect(Rect2(left, y, wide, 3), Color("4a2549", (0.96 - 0.3 * deep) * solid))
		game.draw_rect(Rect2(left + wide * 0.55, y, wide * 0.45, 3), Color("331a40", (0.9 - 0.3 * deep) * solid))
		for lane in 11:
			var part := (lane + 0.5) / 11.0
			var strand := _strand(hole, part, y, time, age)
			if strand.y < 0 or strand.y > age - posmod(lane * 5, 11) * 0.016: continue
			# The pattern was made at the edge and travels down with the water.
			var made := int(floorf((strand.y - time) * (15 + lane % 3 * 3)))
			var roll := posmod(hash(lane * 131 + made * 17), 10)
			if roll > 4: continue
			var thick := 2 + posmod(roll + lane, 3)
			game.draw_rect(Rect2(roundf(edge - strand.x - ragged * part), y, thick, 3), Color(["a04f50", "e0885a", "6b3350", "ffc48a", "a04f50"][roll], 0.9 - 0.35 * deep))
		game.draw_rect(Rect2(left, y, 5 - 2 * deep, 3), Color("e0885a", (0.95 - 0.3 * deep) * solid))
		game.draw_rect(Rect2(left, y, 3, 3), Color("fff0d8", (0.95 - 0.4 * deep) * solid))
		y += 3
	# The surface leads into it without a seam.
	for step in 20:
		var x := step * 3.0
		var high := roundf((SHEET - 5 + 9 * _surge(hole, time) + 66 * _burst(age)) * (1 - 0.35 * step / 20.0))
		var fade := 1 - step / 20.0
		game.draw_rect(Rect2(edge + x, top - high, 3, high), Color("4a2549", fade))
		game.draw_rect(Rect2(edge + x, top - high, 3, 3), Color("fff0d8" if step % 5 < 3 else "ffc48a", fade))
		if posmod(step + int(time * 30), 7) < 3: game.draw_rect(Rect2(edge + x, top - high * 0.45, 3, 2), Color("e0885a", fade * 0.8))
	# Drops thrown clear of the sheet.
	for i in 34:
		var life := 0.45 + posmod(i * 37, 20) / 50.0
		var t := fposmod(time + i * 0.173, life)
		if t > age: continue
		var push := 60 + posmod(i * 53, 90) + 40 * _surge(hole, time - t) + 170 * _burst(age - t)
		var pos := Vector2(edge - push * t, top - 14 - (30 + posmod(i * 29, 60)) * t + DROP / 2 * t * t)
		var size := 2 + i % 2
		if pos.y < 716: game.draw_rect(Rect2(pos.round(), Vector2(size, size)), Color("fff0d8" if i % 3 else "ffc48a", 0.9))
	# And the mist where it meets the smoke.
	if age > 0.5:
		for i in 9:
			var life := fposmod(time * 0.55 + i / 9.0, 1.0)
			game.draw_circle(Vector2(edge - 44 - posmod(i * 47, 60) + life * 14, 716 - life * 62), 9 + life * 17, Color(1, 0.82, 0.76, 0.17 * sin(life * PI)))

## Rows from the top of the swell picture to its water, at a place on the roof.
var swell_tops: PackedInt32Array = []
func _surface(at_x: float, time: float) -> float:
	if swell_tops.is_empty():
		var image: Image = level.sprites.swell.get_image()
		if image.is_compressed(): image.decompress()
		for column in 256:
			var row := 95
			# From the bottom up, so that flying drops do not count.
			while row > 0 and image.get_pixel(column, row - 1).a > 0.5: row -= 1
			swell_tops.append(row)
	var total := 0
	for step in 5: total += swell_tops[posmod(int(at_x + time * 210) + step * 9 - 18, 256)]
	return roundf(total / 5.0)

## Things out of the market, between the waves. They pass behind the runner and never touch.
func _draw_loose(piece: Dictionary, camera: float, time: float) -> void:
	var count := int((piece.to - piece.from) / 130)
	for i in count:
		var at: float = piece.from + (i + 0.5 + posmod(i * 7, 5) * 0.12) * 130
		at += (at - game.x) * 0.24
		var depth := _depth(piece, at)
		var x := roundf(at - camera)
		var hole := brink(piece)
		# What reaches the hole tips over the edge with the water.
		var past := hole - at if hole != -INF and bore_x(piece) < hole - 60 else -1.0
		var over: bool = past > 0 and past < 130
		if x < -60 or x > 1300 or (not over and (depth < 0.5 or not game.has_roof(at) or not game.has_roof(at + 30))): continue
		var roll := sin(time * 3.1 + i * 1.9)
		var frame := 1 if absf(roll) < 0.4 else (0 if roll < 0 else 2)
		var y: float = game.FLOOR + 3 - (86 * maxf(depth, float(over)) - _surface(at + 24, time)) * _drawdown(hole, at) - 25 + (pow(past / 110.0, 2) * 260 if over else 0.0) + roundf(cos(time * 3.1 + i * 1.9) * 2)
		game.draw_texture_rect_region(level.sprites.loose, Rect2(Vector2(x, y), LOOSE), Rect2(Vector2(frame, posmod(i * 5, 8)) * LOOSE, LOOSE), Color(0.66, 0.56, 0.68))

func _draw_tank(piece: Dictionary, camera: float, flow: float) -> void:
	var px := roundf(piece.to - 26 - camera)
	if px > 1290 or px < -160: return
	game.draw_texture(level.sprites.watertank, Vector2(px, game.FLOOR - 250))
	# It pours out of the split and lands ahead of the legs.
	var from := Vector2(px + 16, game.FLOOR - 140)
	for step in 34:
		var t := step / 34.0
		var next := t + 1 / 34.0
		var at := from + Vector2(-96 * t, 140 * t * t)
		var tall := 140 * (next * next - t * t) + 2
		var wide := 24.0 + 16 * t
		game.draw_rect(Rect2(at.x - wide / 2, at.y, wide, tall), Color("4a2549"))
		for streak in 5:
			if posmod(step * 2 + streak * 3 - int(flow / 14), 6) < 3: game.draw_rect(Rect2(at.x - wide / 2 + streak * wide / 5, at.y, 4, tall), Color("ffc48a" if streak % 2 else "a04f50"))
		game.draw_rect(Rect2(at.x - wide / 2, at.y, 3, tall), Color("fff0d8"))
	_spray(from.x - 150, 2.0, flow / 230)
	_spray(from.x - 100, 1.0, flow / 230 + 0.2)

func _spray(x: float, size: float, time: float, tint: Color = Color.WHITE) -> void:
	game.draw_texture_rect_region(level.sprites.spray, Rect2(roundf(x), game.FLOOR + 2 - 52 * size, 76 * size, 52 * size), Rect2(posmod(int(time * 12), 4) * 76, 0, 76, 52), tint)

## In front of the obstacles: foam round their feet, spray where the water breaks on them,
## and what the runner kicks up.
func _draw_wakes(piece: Dictionary, camera: float) -> void:
	var time: float = piece.clock if game.motion_enabled else 0.0
	_waves(piece, camera, "foam", 460, 6, Color(1, 1, 1, 0.95))
	for part in piece.parts:
		if _depth(piece, part.obstacle.x + 24) > 0.4: _spray(part.obstacle.x - camera - 44, 1.0, time + part.meet)
	if game.grounded and game.y >= game.FLOOR - 1 and _depth(piece, game.x) > 0.3: _spray(game.view_x - 34, 1.0, time * 1.4)

func _draw_slabs(piece: Dictionary, camera: float) -> void:
	var texture: Texture2D = piece.get("roof", level.sprites.roof)
	for slab in piece.parts:
		var px: float = slab.x - camera
		if px > 1290 or px + slab.w < -10 or slab.y > 900: continue
		var holding: bool = slab.age >= 0 and slab.age < SLAB_HOLD
		if holding and game.motion_enabled: px += roundf(sin(game.clock * 70) * 2)
		for hanger in [18.0, slab.w - 22]:
			if slab.age < SLAB_HOLD: game.draw_line(Vector2(px + hanger, slab.y + 8), Vector2(px + hanger + (30 if hanger < 100 else -30), -4), Color("1d3354"), 3)
		var at := 0.0
		while at < slab.w:
			var wide := minf(texture.get_width(), slab.w - at)
			game.draw_texture_rect_region(texture, Rect2(px + at, slab.y, wide, 46), Rect2(0, 0, wide, 46))
			at += wide
		# Bent bars stick out where it tore off.
		for bar in 4:
			game.draw_line(Vector2(px, slab.y + 12 + bar * 9), Vector2(px - 8 - bar % 2 * 7, slab.y + 16 + bar * 9), Color("ffc94a", 0.8), 2)
			game.draw_line(Vector2(px + slab.w, slab.y + 12 + bar * 9), Vector2(px + slab.w + 7 + bar % 2 * 8, slab.y + 18 + bar * 9), Color("ffc94a", 0.8), 2)
		var tint: Color = Color.WHITE if game.controls.contrast else (level.AMBER if slab.age < 0 else level.DANGER)
		game.draw_rect(Rect2(px, slab.y, slab.w, 3), tint)
		game.draw_line(Vector2(px + slab.w - 60, slab.y - 3), Vector2(px + slab.w - 12, slab.y - 3), Color.WHITE if game.controls.contrast else game.MINT, 4)
		if slab.age >= SLAB_HOLD and game.motion_enabled and int(slab.age * 60) % 5 == 0:
			level.spray({"pos": Vector2(slab.x + fposmod(slab.age * 977, slab.w), slab.y + 40), "vel": Vector2(-20, -60), "life": 0.5, "color": Color("9db4d6")})

## Everything about a lift shows where it goes: the arrow, the chains, the wheels and the weight on the other end.
func _draw_lifts(piece: Dictionary, camera: float) -> void:
	var deck: Texture2D = level.sprites.lift
	var chain: Texture2D = level.sprites.lift_chain
	var wheel: Texture2D = level.sprites.lift_wheel
	var weight: Texture2D = level.sprites.lift_weight
	var left := maxf(-10, piece.from - 30 - camera)
	var right := minf(1290, piece.to + 30 - camera)
	for part in [[0, 26, Color("0d0708")], [2, 22, Color("382824")], [2, 3, Color("82634f")], [21, 3, Color("221716")]]: game.draw_rect(Rect2(left, LIFT_TOP - 26 + part[0], right - left, part[1]), part[2])
	for end in [piece.from - 30 - camera, piece.to + 12 - camera]:
		if end > -20 and end < 1290: _girder_post(end)
	for part in piece.parts:
		var px := roundf(part.x - camera)
		if px > 1320 or px + part.w < -40: continue
		var y := roundf(part.y)
		var gone: float = game.FLOOR - y
		# What goes up on one side comes down on the other.
		var hangs := roundf(LIFT_TOP + 150 - gone * 0.9)
		var middle := px + roundf(part.w / 2)
		_hang(chain, middle - 5, LIFT_TOP + 20, hangs, gone, Color(0.6, 0.55, 0.55))
		game.draw_texture(weight, Vector2(middle - 30, hangs), Color(0.6, 0.55, 0.55))
		for side in [px + 24, px + part.w - 24]:
			_hang(chain, side - 5, LIFT_TOP + 20, y + 4, -gone)
			var turn := posmod(int(gone / 7) * (1 if side < middle else -1), 4)
			game.draw_texture_rect_region(wheel, Rect2(side - 28, LIFT_TOP - 20, 56, 56), Rect2(turn * 56, 0, 56, 56))
		if part.press: _draw_press(part, camera)
		if game.controls.contrast: game.draw_rect(Rect2(px - 3, y - 3, part.w + 6, 20), Color.WHITE)
		game.draw_texture_rect_region(deck, Rect2(px, y, LIFT_ENDS, 60), Rect2(0, 0, LIFT_ENDS, 60))
		var at := LIFT_ENDS
		while at < part.w - LIFT_ENDS:
			var wide := minf(48, part.w - LIFT_ENDS - at)
			game.draw_texture_rect_region(deck, Rect2(px + at, y, wide, 60), Rect2(LIFT_ENDS, 0, wide, 60))
			at += wide
		game.draw_texture_rect_region(deck, Rect2(px + part.w - LIFT_ENDS, y, LIFT_ENDS, 60), Rect2(88, 0, LIFT_ENDS, 60))
		var frame := posmod(int(game.clock * 7), 4) if game.motion_enabled else 1
		for sign_x in [px + 70, px + part.w - 122]: game.draw_texture_rect_region(level.sprites.lift_arrow, Rect2(sign_x, y + 12, 52, 40), Rect2(frame * 52, 0 if part.high > part.low else 40, 52, 40))
		game.draw_line(Vector2(px + part.w - 64, y - 3), Vector2(px + part.w - 14, y - 3), Color.WHITE if game.controls.contrast else game.MINT, 4)

func _girder_post(x: float) -> void:
	for part in [[0, 18, Color("0d0708")], [2, 14, Color("382824")], [13, 3, Color("82634f")]]: game.draw_rect(Rect2(roundf(x) + part[0], LIFT_TOP, part[1], game.FLOOR - LIFT_TOP), part[2])

## A chain from top to foot. `run` is how much of it has gone over the wheel.
func _hang(chain: Texture2D, x: float, top: float, foot: float, run: float, tint: Color = Color.WHITE) -> void:
	var tall := float(chain.get_height())
	var y := foot
	var from := fposmod(run, tall)
	while y > top:
		var part := minf(tall - from if y == foot and from > 0 else tall, y - top)
		var end := tall - from if y == foot and from > 0 else tall
		game.draw_texture_rect_region(chain, Rect2(x, y - part, chain.get_width(), part), Rect2(0, end - part, chain.get_width(), part), tint)
		y -= part

func _draw_press(part: Dictionary, camera: float) -> void:
	var texture: Texture2D = level.sprites.crusher
	var box := press_rect(part)
	var x := roundf(box.position.x - camera)
	for rod in [17, 69]:
		game.draw_rect(Rect2(x + rod, LIFT_TOP - 2, 8, box.end.y - 120 - LIFT_TOP), Color("0d0708"))
		game.draw_rect(Rect2(x + rod + 1, LIFT_TOP - 2, 6, box.end.y - 120 - LIFT_TOP), Color("574a4a"))
	if game.controls.contrast: game.draw_rect(Rect2(x, box.position.y, box.size.x, box.size.y).grow(4), Color.WHITE)
	game.draw_texture_rect_region(texture, Rect2(x, box.end.y - 126, 94, 126), Rect2(0, 40, 94, 126), Color("6d6480") if part.hit else Color.WHITE)
	game.markers.chevron(Vector2(x + 47, roundf(part.y) - 14), Vector2.DOWN, level.AMBER)

func _draw_tracks(piece: Dictionary, camera: float) -> void:
	var px: float = piece.from - camera
	var car: Texture2D = level.sprites.get("car", level.sprites.roof)
	var top: float = game.FLOOR - TRACK
	var at := 0.0
	while at < TRACK_LENGTH:
		var wide := minf(car.get_width(), TRACK_LENGTH - at)
		game.draw_texture_rect_region(car, Rect2(px + at, top, wide, TRACK), Rect2(0, 0, wide, TRACK), Color(0.62, 0.68, 0.72))
		at += wide
	for up in [true, false]:
		var safe: bool = piece.up == up
		var tint: Color = GO if safe else level.DANGER
		if game.controls.contrast: tint = Color.WHITE
		var y: float = top if up else game.FLOOR
		game.draw_rect(Rect2(px, y - (3 if up else 0), BLOCK_AT, 3), tint)
		# The signal stands well ahead of the points: an arrow for go, a cross for stop.
		for lamp in [Vector2(px - 330, 296 if up else 356), Vector2(px + 26, y - 88 if up else y - 34)]:
			if lamp.x < -60 or lamp.x > 1330: continue
			game.draw_rect(Rect2(lamp - Vector2(25, 25), Vector2(50, 50)), Color("08110e"))
			game.draw_rect(Rect2(lamp - Vector2(25, 25), Vector2(50, 50)), tint, false, 3)
			if safe:
				var way := Vector2.UP if up else Vector2.RIGHT
				var back: Vector2 = lamp - way * 9
				game.draw_line(back, lamp + way * 10, tint, 6)
				game.draw_polyline(PackedVector2Array([lamp + way.orthogonal() * 12, lamp + way * 13, lamp - way.orthogonal() * 12]), tint, 6)
			else:
				game.draw_line(lamp - Vector2(12, 12), lamp + Vector2(12, 12), tint, 6)
				game.draw_line(lamp + Vector2(-12, 12), lamp + Vector2(12, -12), tint, 6)
	game.draw_rect(Rect2(px - 334, 382, 8, game.FLOOR - 382), Color("2b3f38"))
	var block := block_rect(piece)
	block.position.x -= camera
	if game.controls.contrast and not piece.hit: game.draw_rect(block.grow(4), Color.WHITE)
	var wall: Texture2D = level.sprites.wall_low if piece.up else level.sprites.wall_high
	var tall := float(wall.get_height())
	var frame: int = 3 if piece.hit else (WALL_LIGHT[posmod(int(game.clock * 7), WALL_LIGHT.size())] if game.motion_enabled else 2)
	game.draw_texture_rect_region(wall, Rect2(Vector2(roundf(block.position.x) - WALL_SIDE, block.end.y - tall), Vector2(WALL, tall)), Rect2(frame * WALL, 0, WALL, tall))

func _draw_carriers(piece: Dictionary, camera: float) -> void:
	var texture: Texture2D = level.sprites.carrier
	for part in piece.parts:
		var px := roundf(carrier_x(part) - camera)
		if px > 1300 or px + part.w < -20: continue
		var y: float = part.y
		for jet in [56.0, part.w - 52]:
			# The two burners are never in step.
			var burn := posmod(int(game.clock * 20) + (0 if jet < 60 else 3) + int(part.meet) % 5, 8) if game.motion_enabled else 2
			game.draw_texture_rect_region(level.sprites.burner, Rect2(Vector2(px + jet, y + 88) - Vector2(BURNER.x / 2, 0), BURNER), Rect2(Vector2(burn, 0) * BURNER, BURNER))
		game.draw_texture(texture, Vector2(px, y))
		for jet in [56.0, part.w - 52]:
			# And they light the skirt over them.
			var shine: float = 0.5 + 0.25 * sin(game.clock * 37 + jet) if game.motion_enabled else 0.55
			for step in 3: game.draw_rect(Rect2(px + jet - 30 + step * 9, y + 86 - step * 5, 60 - step * 18, 5), Color(level.AMBER, shine * (0.7 - step * 0.2)))
		game.draw_line(Vector2(px + part.w - 64, y - 3), Vector2(px + part.w - 14, y - 3), Color.WHITE if game.controls.contrast else game.MINT, 4)
		if part.bar:
			var bar := bar_rect(part)
			bar.position.x -= camera
			if game.controls.contrast: game.draw_rect(bar.grow(3), Color.WHITE)
			var frame := posmod(int(game.clock * 7), 4) if game.motion_enabled else 1
			game.draw_texture_rect_region(level.sprites.arch, Rect2(Vector2(roundf(bar.position.x) - ARCH_EYE, y - ARCH.y + 2), ARCH), Rect2(Vector2(frame, 0) * ARCH, ARCH), Color("ffb0bc") if part.hit else Color.WHITE)
			game.markers.chevron(Vector2(bar.get_center().x, y - 14), Vector2.DOWN, level.AMBER)

## In front of obstacles, behind the runner.
func draw_over(camera: float) -> void:
	for piece in list:
		if not _seen(piece.from, piece.to + 900, camera): continue
		if piece.kind == "flood": _draw_wakes(piece, camera)
		if piece.kind == "scan": _draw_scan(piece, camera)

func _draw_scan(piece: Dictionary, camera: float) -> void:
	var foot: float = game.FLOOR - SCAN_GAP
	for part in piece.parts:
		var left := maxf(0, part.from - camera)
		var right := minf(1280, part.to - camera)
		if right <= left: continue
		game.draw_rect(Rect2(left, 0, right - left, foot), _danger(0.13))
		var roll: float = fposmod(game.clock * 120, 40) if game.motion_enabled else 0.0
		for y in range(80 + int(roll), int(foot) - 8, 40): game.draw_rect(Rect2(left, y, right - left, 2), _danger(0.28))
		game.draw_rect(Rect2(left, foot - 5, right - left, 5), _danger(1))
		game.draw_rect(Rect2(left, foot - 3, right - left, 1), Color(1, 0.92, 0.95))
		for edge in [part.from - camera, part.to - camera]:
			if edge > 0 and edge < 1280: game.draw_rect(Rect2(edge - 2, 0, 4, foot), _danger(0.9))
		for mark in range(int(part.from) + 30, int(part.to), 130):
			if mark - camera > 0 and mark - camera < 1280: game.markers.chevron(Vector2(mark - camera, game.FLOOR - 12), Vector2.DOWN, level.AMBER)
