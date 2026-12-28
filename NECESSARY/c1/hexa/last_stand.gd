extends RefCounted
## Switch at the door. The swarm comes up behind, Switch turns round and holds it until everybody
## else is through, and is alone with it once the door is shut. blackout.gd has the clock (mode_time)
## and the rules; everything here is a picture of a moment, so nothing in it is ever stored.

const ART := preload("res://global/player/runner_art.gd")
const FRAGMENTS := preload("res://c1/hexa/fragments.gd")
## Seconds in "out". It leans on the wall three times, and each time Switch gives way a little.
const LEANS := [6.7, 7.5, 8.2]
const LEAN := 13.0
## The arm goes down, and Switch looks at the door.
const LOOKS := 8.7
const BURIES := 9.5
const FALLS := 0.8
## Under there something still beats.
const BEATS := [10.75, 11.25]
const BURSTS := 11.75
const VANISHES := 12.65
const LINE := 0.22
const DOT := 0.75
const PLATES := 240
const MOUND := Vector2(250, 176)
const DEAD := Color("4a4468")
const PINK := Color("ff4fa3")
const CYAN := Color("3ef4f2")
const PALE := Color("fff0f8")

var game: Node2D
var owner_ref: WeakRef
var level: RefCounted:
	get: return owner_ref.get_ref()

func _init(owner_level: RefCounted) -> void:
	owner_ref = weakref(owner_level)
	game = owner_level.game

func out() -> float: return level.mode_time if level.mode == "out" else -1.0
func moving() -> bool: return game.motion_enabled
func clock() -> float: return game.clock if moving() else 0.0

## How firmly Switch holds it: from the moment Switch stands until the arm goes down.
func held() -> float:
	if level.mode == "door": return clampf((level.still - level.STILL - 0.25) / 0.4, 0, 1)
	if out() >= 0: return clampf(1 - (out() - LOOKS) / 0.25, 0, 1)
	return 0.0

## How far Switch has been pushed towards the door.
func shoved() -> float:
	var far := 0.0
	for at in LEANS: far += LEAN * (1 - pow(1 - clampf((out() - at) / 0.22, 0, 1), 2))
	return roundf(far)

func foot() -> Vector2: return Vector2(game.view_x + shoved(), game.FLOOR)
## Under the wave Switch is part of the picture here, and no longer the runner on the roof.
func draws_switch() -> bool: return out() >= BURIES

## The last blow against the wall, fading.
func lean() -> float:
	var hit := 0.0
	for at in LEANS:
		if out() >= at: hit = exp(-(out() - at) * 6)
	return hit

## [move, frame, side it is turned to] while Switch stands.
func pose() -> Array:
	var hold := 2 + int(clock() * 5) % 4
	var t := out()
	if t < 0: return ["reach", mini(hold, int(held() * 6)), -1] if held() > 0 else ["idle", int(clock() * 5) % 6, 1]
	if t < level.RAISE: return ["reach", mini(hold, int(t * 9)), 1]  # The arm that throws the packet to Vesper.
	if t < level.PUSH - 0.15: return ["reach", mini(hold, int((t - level.RAISE) * 9)), -1]
	if t < level.CLOSES + level.CLOSE + 0.2: return ["reach", mini(hold, int((t - level.PUSH + 0.15) * 9)), 1]  # One hand for the door. The other one still holds.
	if t < LOOKS: return ["raise" if lean() > 0.4 else "reach", hold, -1]
	return ["idle", int(clock() * 4) % 6, 1 if t > LOOKS + 0.25 else -1]

# --- The swarm --------------------------------------------------------------

func draw_swarm() -> void:
	var t := out()
	if t >= BURIES:
		_draw_buried(t)
		return
	# It comes in as high as it was during the relay, settles, and piles up against the wall.
	var settled: float = clampf(level.since / 1.5, 0, 1) if level.door_said.is_empty() else 1.0
	var pile := held() * (0.45 + 0.55 * clampf((t - 5.0) / 3.4, 0, 1)) if t < LOOKS else 1.0
	FRAGMENTS.pour(game, _front(), game.FLOOR, clock(), lerpf(0.58, 0.34, settled), lerpf(200, 118, settled) + 170 * pile, 150 * pile)
	if held() <= 0: return
	# What piles up against the wall lies closer together.
	if pile > 0: FRAGMENTS.pour(game, _front(), game.FLOOR, clock() + 0.37, 0.2, 60 + 190 * pile, 170 * pile)
	_draw_wall()

func _front() -> float: return game.view_x - level.swarm + shoved()

## Six-sided panes of static, one on top of the other. The harder it leans on them, the fewer are left.
func _draw_wall() -> void:
	var x := _front() + 16
	var strong := held()
	var broken := 0
	for at in LEANS: broken += int(out() >= at)
	var hand := foot() + Vector2(-28, -48)
	for k in 14:
		var row := k / 2
		var spot := Vector2(x + (18 if k % 2 else 0), game.FLOOR - 20 - k * 15)
		if posmod(k * 5 + 3, 14) < broken * 3: continue
		if row > strong * 8: continue
		# A pane is six rows of light, and thicker where it is being hit.
		for band in 6:
			var wide: float = [12, 18, 24, 24, 18, 12][band]
			game.draw_rect(Rect2(roundf(spot.x - wide / 2), roundf(spot.y - 15 + band * 5), wide, 5), Color([PINK, CYAN][k % 2], (0.16 + 0.34 * lean()) * strong))
		var flick: float = 0.55 + 0.45 * sin(clock() * 23 + k * 1.9) if moving() else 0.8
		var hot := maxf(lean(), 0.25)
		level._hex_ring(spot + Vector2(-6 * lean(), 0), 17, [PINK, CYAN, PALE][(k + int(clock() * 9)) % 3], strong * clampf(flick * 0.6 + hot, 0.3, 1))
	game.draw_rect(Rect2(x - 4, game.FLOOR - 196 * strong, 4, 196 * strong), Color(PALE, 0.18 + 0.6 * lean()))
	# What holds it up comes out of one hand.
	for k in 3:
		var end := Vector2(x + 12, game.FLOOR - 34 - k * 58)
		if posmod(int(clock() * 17) + k, 4) == 0: continue
		var last := hand
		for step in range(1, 5):
			var p := hand.lerp(end, step / 4.0) + Vector2(0, float(posmod(int(clock() * 19) * 7 + k * 5 + step * 3, 9) - 4) * 1.6 if step < 4 else 0.0)
			game.draw_line(last.round(), p.round(), Color(PINK if k % 2 else CYAN, 0.7 * strong), 2)
			last = p
	for ring in 3: game.draw_circle(hand, 4 + ring * 6, Color(PALE, 0.22 * strong))

## Where one plate lies in the heap over Switch.
func _rest(i: int) -> Vector2:
	var side := fposmod(i * 0.618034, 1.0) * 2 - 1
	return Vector2(foot().x + side * MOUND.x, game.FLOOR - 13 - fposmod(i * 0.377, 1.0) * MOUND.y * (1 - side * side))

func _draw_buried(t: float) -> void:
	var fallen := clampf((t - BURIES) / FALLS, 0, 1)
	var beat := 0.0
	for at in BEATS:
		if t >= at: beat = exp(-(t - at) * 5)
	var charge := clampf((t - BURSTS + 0.35) / 0.35, 0, 1)
	var after := t - BURSTS
	if fallen < 0.7: _draw_static(foot(), ["raise", 3], 1.0, 0.0, Color.WHITE)
	if after < 0:
		# In square steps, and only above the roof.
		for ring in 4:
			var far := 56.0 + ring * 44
			for row in range(0, int(far / 12)):
				var wide := roundf(sqrt(far * far - pow(row * 12, 2)) / 12) * 12
				game.draw_rect(Rect2(roundf(foot().x - wide), game.FLOOR - (row + 1) * 12, wide * 2, 12), Color(PINK, 0.08 * beat + 0.13 * charge))
	var middle := foot() - Vector2(0, 46)
	for i in range(PLATES - 1, -1, -1):
		var rest := _rest(i)
		var pos := rest
		var phase := i * 0.17
		var tint := Color.WHITE.lerp(Color("6f6796"), 0.0 if i % 3 else 0.7)
		if fallen < 1:
			# The front of it stands up and comes down over Switch.
			var from := FRAGMENTS.poured(i, _front(), game.FLOOR, BURIES if not moving() else game.clock - (t - BURIES), 0.34, 288, 150)
			var part := clampf(fallen * 1.5 - fposmod(i * 0.29, 1.0) * 0.5, 0, 1)
			part = part * part * (3 - 2 * part) if moving() else 1.0
			pos = from.lerp(rest, part) - Vector2(0, sin(part * PI) * 130)
			phase += part * 2
		elif after < 0:
			var near := clampf(1 - pos.distance_to(middle) / 190, 0, 1)
			tint = tint.lerp(Color(2.4, 0.9, 1.6), near * maxf(beat, charge))
			if moving(): pos += Vector2(sin(t * 41 + i), cos(t * 37 + i * 2)) * (0.6 + 3 * charge + 2 * beat)
		else:
			# Out of the middle, up and away, and then they are only scrap.
			var way := (pos - middle).normalized() if pos.distance_to(middle) > 4 else Vector2.UP
			var speed := way * (240 + (i * 97) % 420) + Vector2(0, -260 - (i * 53) % 260)
			var floor_at: float = game.FLOOR - 6 - i % 5
			var lands := (-speed.y + sqrt(maxf(0, speed.y * speed.y + 2 * 900 * (floor_at - pos.y)))) / 900
			var time := minf(after, lands) if moving() else lands
			pos += speed * time + Vector2(0, 450 * time * time)
			phase += time * (1.4 + i % 4)
			tint = Color(2.6, 2.2, 2.6).lerp(DEAD, clampf(after / 0.5, 0, 1))
			if pos.x < -40 or pos.x > 1320: continue
		FRAGMENTS.tumble(game, pos, i, phase, tint, 1.0 if after < 0 else 0.8)
	if after >= 0: _draw_end(after)

# --- The end of Switch ------------------------------------------------------

func _draw_end(after: float) -> void:
	var up := foot() - Vector2(0, 26 * (1 - pow(1 - clampf(after / 0.5, 0, 1), 2)))
	var middle := up - Vector2(0, 38)
	var gone := out() - VANISHES
	if after < 0.8:
		var part := after / 0.8
		var far := 1 - pow(1 - part, 3)
		for ring in 2: _dome(middle, 40 + (620 - ring * 210) * far, Color([PALE, PINK][ring], 1 - part))
		if moving():
			for i in 18:
				var way := Vector2.from_angle(-PI * (i + 0.5) / 18 + 0.05 * (i % 3 - 1))
				var from := middle + way * (50 + 560 * far)
				game.draw_line(from.round(), (from + way * (90 + i % 4 * 40) * (1 - part)).round(), Color([PALE, PINK, CYAN][i % 3], 1 - part), 4)
		game.draw_rect(Rect2(-20, -20, 1320, 760), Color(1, 0.95, 0.99, clampf(0.9 - after / 0.3, 0, 1) * game.controls.flash_strength))
	if gone < 0:
		# Everything that held the picture together lets go, row by row.
		_draw_static(up, ["raise", 3 + int(clock() * 9) % 3], 1.0, clampf(after / (VANISHES - BURSTS), 0, 1), Color(1.7, 1.5, 1.7).lerp(Color.WHITE, clampf(after / 0.4, 0, 1)))
		return
	# And then it is a picture nobody is sending any more: a line, a point, nothing.
	if gone < LINE:
		var part := gone / LINE
		var wide := lerpf(44, 420, part)
		var tall := maxf(3, roundf(70 * pow(1 - part, 3)))
		game.draw_rect(Rect2(roundf(middle.x - wide / 2 - 14), roundf(middle.y - tall / 2) - 3, wide + 28, tall + 6), Color(PINK, 0.35))
		game.draw_rect(Rect2(roundf(middle.x - wide / 2), roundf(middle.y - tall / 2), wide, tall), PALE)
	elif gone < LINE + DOT:
		var part := (gone - LINE) / DOT
		var wide := maxf(4, roundf(420 * pow(1 - minf(1, part * 2.6), 3)))
		var alpha := 1.0 if part < 0.7 else 1 - (part - 0.7) / 0.3
		game.draw_rect(Rect2(roundf(middle.x - wide / 2) - 4, roundf(middle.y) - 4, wide + 8, 10), Color(PINK, 0.3 * alpha))
		game.draw_rect(Rect2(roundf(middle.x - wide / 2), roundf(middle.y) - 1, wide, 4), Color(PALE, alpha))

## A ring of square pixels that ends at the roof.
func _dome(middle: Vector2, radius: float, color: Color) -> void:
	var count := int(TAU * radius / 10)
	for i in count:
		var spot := ((middle + Vector2.from_angle(i * TAU / count) * radius) / 6).floor() * 6
		if spot.y < game.FLOOR - 6 and spot.x > -10 and spot.x < 1290: game.draw_rect(Rect2(spot, Vector2(6, 6)), color)

## Switch in rows that slip further and further apart. torn: 0 whole, 1 hardly anybody.
func _draw_static(at: Vector2, chosen: Array, alpha: float, torn: float, tint: Color) -> void:
	var area := ART.region(chosen[0], chosen[1])
	if torn <= 0 or not moving():
		ART.glitch(game, ART.SHEETS.switch, at.round(), area, Color(tint, alpha * (1 - torn * 0.7)), clock())
		return
	var tick := int(game.clock * 24)
	var y := 0
	var row := 0
	while y < ART.CELL.y:
		var roll := posmod(hash(row * 71 + tick / 3 * 13), 997)
		var tall := mini(2 + roll % 6, int(ART.CELL.y) - y)
		var slide := float(roll % 41 - 20) / 20 * (4 + 74 * torn * torn)
		if roll % 100 > torn * 55:
			for layer in 3:
				var split: float = [-1, 1, 0][layer] * (3 + 16 * torn)
				game.draw_texture_rect_region(ART.SHEETS.switch, Rect2((at + Vector2(-ART.FEET.x + slide + split, y - ART.FEET.y)).round(), Vector2(ART.CELL.x, tall)), Rect2(area.position + Vector2(0, y), Vector2(area.size.x, tall)), [Color(PINK, 0.7), Color(CYAN, 0.7), Color(tint, 1)][layer])
		y += tall
		row += 1
