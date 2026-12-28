extends RefCounted
## H.E.X.A's entrance and its end. blackout.gd decides when they run and owns
## the clock (mode_time); everything here is a picture of that moment.
##   intro   the four words smash onto the screen and leave the name behind
##   finish  the vote is in, one key ends it
##   blow    one press for each of six strikes, one for the dive, and H.E.X.A comes apart

const ART := preload("res://global/player/runner_art.gd")
const TEXT := preload("res://global/ui/pixel_text.gd")
const SECOND := preload("res://c1/assets/bosses/hexa_two.png")
const CELL := Vector2(360, 400)
const RED := Color("ff3566")
const PALE := Color("f3eef8")
const GOLD := Color("ffc85c")
const INK := Color("05050d")

# --- The entrance ---
const WORDS := ["HEAP OF", "ETHEREAL", "XENOGENEIC", "ALGORITHMS"]
const HITS := [0.7, 1.5, 2.3, 3.1]
const LEFT := 330.0
const FIRST_ROW := 222.0
const ROW := 118.0
const SIZE := 120
const LETS_GO := 4.0
const GATHER := 4.65
const NAME_HIT := 5.1
const INTRO := 7.5
const NAME_SIZE := 240

# --- The end ---
const WAIT := 5.0
const STRIKES_FROM := 0.12
const STRIKE := 0.55
## A press during a strike skips to the next one, but not before it has landed.
const LANDED := 0.24
## Nobody has to press. After this long the next one goes by itself.
const PATIENCE := 4.0
## Who strikes, in order. Dispatch has only a voice, so that one is pure light.
const STRIKERS := ["tether", "hush", "cinder", "parity", "vesper", "dispatch"]
const RISE := 3.5
const DIVE := 5.0
const IMPACT := 5.15
const CRACK := 5.5
const BOOM := 7.0
const BLOW := 10.9
const TILES := 170
## It was six Governors all along: seconds after the blast until their six heaps scatter.
const APART := 1.9
## Where each Governor's side sits in a cell of its sheet, in the order of the districts.
const SIDES := [Rect2(0, 176, 124, 114), Rect2(14, 21, 127, 111), Rect2(225, 21, 114, 114), Rect2(274, 160, 80, 92), Rect2(233, 279, 122, 116), Rect2(43, 291, 92, 106)]

var game: Node2D
## Seconds spent waiting for the next press, 0 while something moves.
var waited := 0.0
## Weak, because the level owns this object: two strong links would never be freed.
var owner_ref: WeakRef
var level: RefCounted:
	get: return owner_ref.get_ref()

func _init(owner_level: RefCounted) -> void:
	owner_ref = weakref(owner_level)
	game = owner_level.game

func playing() -> bool: return level.mode in ["intro", "finish", "blow"]
func hides_hud() -> bool: return level.mode in ["intro", "blow"]
func hides_runner() -> bool: return level.mode == "blow" and level.mode_time < BOOM + 0.12
func moving() -> bool: return game.motion_enabled
func core() -> Vector2: return level.at + Vector2(-8, 18)
func flash(alpha: float) -> float: return clampf(alpha, 0, 1) * game.controls.flash_strength

func shake(amount: float) -> void:
	if moving(): game.shake = amount

## How fast the world runs: slow while something big hangs in the air.
func pace() -> float:
	match level.mode:
		"finish": return 0.35
		"blow": return 0.12 if level.mode_time < BOOM else lerpf(0.12, 1.0, clampf((level.mode_time - BOOM - 0.8) / 1.6, 0, 1))
	return 1.0

# --- The clock -------------------------------------------------------------

func strike_at(k: int) -> float: return STRIKES_FROM + k * STRIKE

## Moments that need a press: every strike after the first, and the dive.
func gates() -> Array:
	var list := []
	for k in range(1, STRIKERS.size()): list.append(strike_at(k))
	return list + [DIVE]

## Who is ready and waiting: an index into STRIKERS, or 6 for Switch. -1 for nobody.
func ready_one() -> int:
	return gates().find_custom(func(gate: float) -> bool: return is_equal_approx(gate - 0.001, level.mode_time)) + 1 if waited > 0 else -1

## Holds the clock just before each gate until somebody presses.
func _wait_for_press(dt: float) -> void:
	var t: float = level.mode_time
	if t < strike_at(STRIKERS.size() - 1) and level.wants_jump and waited == 0:
		# Pressed early: cut the end of this strike short.
		var into := fposmod(t - STRIKES_FROM, STRIKE)
		if t > STRIKES_FROM and into > LANDED: level.mode_time += STRIKE - into
	for gate in gates():
		if level.mode_time < gate or t - dt >= gate: continue
		if level.wants_jump or waited > PATIENCE:
			level.wants_jump = false
			waited = 0
			level.mode_time = gate + 0.001
		else:
			waited += dt
			level.mode_time = gate - 0.001
		return

func update(dt: float) -> void:
	if level.mode == "blow": _wait_for_press(dt)
	var t: float = level.mode_time
	var passed := func(moment: float) -> bool: return t >= moment and t - dt < moment
	match level.mode:
		"intro":
			for hit in HITS:
				if passed.call(hit): _slam(11)
			if passed.call(LETS_GO): game.play_sound("phase")
			if passed.call(NAME_HIT):
				_slam(18)
				game.play_sound("boom")
		"blow":
			for k in STRIKERS.size():
				if passed.call(strike_at(k)):
					game.play_sound("slash")
					shake(8)
					game.controls.rumble(0.08)
			if passed.call(RISE): game.play_sound("riser")
			if passed.call(DIVE): game.play_sound("slash")
			if passed.call(IMPACT):
				_slam(20)
				# The five of them could not take the last one. This one can.
				level.break_armor(Vector2(level.world_x(core().x), core().y))
			if passed.call(CRACK): game.play_sound("riser")
			if t > CRACK and t < BOOM: shake(3 + 9 * (t - CRACK) / (BOOM - CRACK))
			if passed.call(BOOM):
				level.become("switch", true)  # Whoever dived is who runs on.
				game.play_sound("boom")
				game.play_sound("drone_down")
				shake(26)
				game.controls.rumble(0.6)

func _slam(amount: float) -> void:
	game.play_sound("slam")
	shake(amount)
	game.controls.rumble(0.12)

# --- Drawing tools ---------------------------------------------------------

func _wide(words: String, size: int) -> float: return TEXT.width(words, size)

## Pixel text around its own middle, with a thick edge so that it looks heavy.
## `torn` is how often its rows slip, `own` keeps letters of one word together.
func _block(words: String, middle: Vector2, size: int, scale: float, turn: float, face: Color, side: Color, depth: int = 1, torn: float = 0.05, own: int = 0) -> void:
	game.draw_set_transform(middle + _jolt(), turn, Vector2(scale, scale))
	var from := Vector2(-_wide(words, size) / 2, size * 0.33)
	var edge := side
	edge.a *= face.a
	TEXT.draw(game, from, words, size, face, edge, depth, game.clock, torn if moving() else 0.0, own)
	game.draw_set_transform(Vector2.ZERO)

func _jolt() -> Vector2:
	return Vector2(sin(game.clock * 110), cos(game.clock * 91)) * game.shake if game.controls.use_shake else Vector2.ZERO

func _bars(amount: float) -> void:
	var tall := roundf(64 * clampf(amount, 0, 1))
	game.draw_rect(Rect2(0, 0, 1280, tall), INK)
	game.draw_rect(Rect2(0, 720 - tall, 1280, tall), INK)

func _hexagon(middle: Vector2, radius: float, turn: float = 0.0) -> PackedVector2Array:
	var points := PackedVector2Array()
	for k in 7: points.append(middle + Vector2.from_angle(turn + k * PI / 3 + PI / 6) * radius)
	return points

func _tile(at: Vector2, kind: int, size: float, turn: float, tint: Color) -> void:
	game.draw_set_transform(at + _jolt(), turn, Vector2(size, size))
	level.FRAGMENTS.tumble(game, Vector2.ZERO, kind, game.clock * 1.4 + kind * 0.23 if moving() else 0.0, tint, 0.8)
	game.draw_set_transform(Vector2.ZERO)

## Lines and chips thrown out of a hit.
func _impact(middle: Vector2, half: Vector2, age: float, tint: Color, seed_at: int) -> void:
	if age < 0 or age > 0.6 or not moving(): return
	var out := 1.0 - pow(1.0 - age / 0.6, 3)
	for i in 26:
		var angle := i * 2.399 + seed_at
		var way := Vector2.from_angle(angle)
		var from := middle + way * half * 1.05
		var reach := (90.0 + (i * 53) % 150) * out
		game.draw_line(from + way * reach * 0.55 + _jolt(), from + way * reach + _jolt(), Color(tint, 1 - out), 3 + i % 3)
		if i % 2: _tile(from + way * reach * 1.3 + Vector2(0, 260 * age * age), i, 0.35 + (i % 5) * 0.12, angle + age * 9, Color(1, 1, 1, 1 - out))

# --- The entrance ----------------------------------------------------------

## Middle of a letter while its word stands in its row.
func _letter_at(row: int, index: int) -> Vector2:
	var word: String = WORDS[row]
	var before := _wide(word.substr(0, index), SIZE)
	return Vector2(LEFT + before + _wide(word[index], SIZE) / 2, FIRST_ROW + row * ROW - SIZE * 0.33)

## Where the four initials meet as the name.
func _name_at(k: int) -> Vector2:
	var full := "H.E.X.A"
	var from := 640 - _wide(full, NAME_SIZE) / 2
	return Vector2(from + _wide(full.substr(0, k * 2), NAME_SIZE) + _wide(full[k * 2], NAME_SIZE) / 2, 330)

func _draw_intro(t: float) -> void:
	var dark := 0.86 * clampf(t / 0.45, 0, 1)
	if t > NAME_HIT: dark = lerpf(0.86, 0.62, clampf((t - NAME_HIT) / 0.8, 0, 1)) * clampf((INTRO - t) / 0.5, 0, 1)
	game.draw_rect(Rect2(0, 0, 1280, 720), Color(0.012, 0.01, 0.03, dark))
	_bars(t / 0.4 if t < INTRO - 0.4 else (INTRO - t) / 0.4)
	if t < NAME_HIT:
		for row in 4: _draw_word(row, t)
	else: _draw_name(t - NAME_HIT)
	if t >= NAME_HIT: game.draw_rect(Rect2(0, 0, 1280, 720), Color(1, 0.9, 0.93, flash(0.85 * (1 - (t - NAME_HIT) / 0.45))))

func _draw_word(row: int, t: float) -> void:
	var age: float = t - HITS[row] + 0.13
	if age < 0: return
	var word: String = WORDS[row]
	var middle := Vector2(LEFT + _wide(word, SIZE) / 2, FIRST_ROW + row * ROW - SIZE * 0.33)
	var hit := age - 0.13
	if hit < 0 and moving():
		# Coming in from in front of the screen.
		var near := 1 - age / 0.13
		_block(word, middle, SIZE, 1 + 5 * near * near, 0.12 * near * (1 if row % 2 else -1), Color(PALE, 1 - near * 0.7), Color("5c0f36"), 1, 0.3, row)
		return
	_impact(middle, Vector2(_wide(word, SIZE) / 2, 40), hit, RED, row * 7)
	var settle := 1 + 0.07 * exp(-maxf(0, hit) * 13) * cos(hit * 40) if moving() else 1.0
	for index in word.length():
		if word[index] == " ": continue
		var at := _letter_at(row, index)
		at = middle + (at - middle) * settle
		var turn := 0.0
		var face := RED if index == 0 else PALE
		var size := settle
		if t > LETS_GO:
			if index == 0:
				# The initials glow, then fly together.
				var fly := clampf((t - GATHER) / (NAME_HIT - GATHER), 0, 1)
				fly = fly * fly * fly
				at = at.lerp(_name_at(row), fly)
				size = lerpf(1.0 + 0.1 * sin((t - LETS_GO) * 9), NAME_SIZE / float(SIZE), fly)
				for ring in 3: game.draw_circle(at, 50 + ring * 16, Color(RED, 0.07))
			else:
				var fall := maxf(0, t - LETS_GO - fposmod(index * 0.37 + row * 0.21, 0.3))
				at += Vector2((index * 37 + row * 91) % 160 - 80, 0) * fall + Vector2(0, 1500 * fall * fall)
				turn = fall * ((index * 29 + row * 17) % 9 - 4)
				face.a = clampf(1.2 - fall * 1.6, 0, 1)
				if face.a <= 0: continue
		_block(word[index], at, SIZE, size, turn, face, Color("5c0f36") if index == 0 else Color("2a1238"), 1, 0.05 + 0.5 * exp(-maxf(0, hit) * 7), row)

func _draw_name(age: float) -> void:
	var leave := clampf((age - (INTRO - NAME_HIT) + 0.5) / 0.5, 0, 1)
	var settle := 1 + 0.10 * exp(-age * 10) * cos(age * 36) if moving() else 1.0
	settle *= 1 + leave * leave * 0.5
	var middle := Vector2(640, 330)
	_impact(middle, Vector2(_wide("H.E.X.A", NAME_SIZE) / 2, 80), age, RED, 3)
	if moving() and age < 0.8:
		for ring in 2: game.draw_arc(middle, 120 + (900 + ring * 260) * (1 - pow(1 - age / 0.8, 2)), 0, TAU, 60, Color(RED, 0.8 * (1 - age / 0.8)), 14 - ring * 6)
	_block("H.E.X.A", middle, NAME_SIZE, settle, 0, Color(RED.lerp(Color.WHITE, clampf(1 - age * 2, 0, 1)), 1 - leave), Color("3d0a2c"), 1, 0.07 + 0.6 * exp(-age * 5))
	var early := clampf(age / 0.2, 0, 1) * (1 - leave)
	if early > 0: _block("THE", Vector2(640, 172), 80, 1, 0, Color(PALE, early), Color("3d0a2c"), 1, 0.05)
	var small := "HEAP OF ETHEREAL XENOGENEIC ALGORITHMS"
	var shown := clampf((age - 0.35) / 0.3, 0, 1) * (1 - leave)
	if shown > 0: _block(small, Vector2(640, 466), 40, 1, 0, Color(PALE, shown), INK, 1, 0.0)

# --- The end ---------------------------------------------------------------

func _draw_finish(t: float) -> void:
	_bars(t / 0.4)
	var pulse := 0.5 + 0.5 * sin(t * 7) if moving() else 1.0
	# Seven votes, all of them behind the runner.
	var hand := Vector2(352, game.y - 38)
	for k in 7:
		var board: Vector2 = level.vote_place(k) + Vector2(60, 42)
		var points := PackedVector2Array()
		for step in 13:
			var p := step / 12.0 * clampf(t / 0.5 - k * 0.08, 0, 1)
			points.append(board.lerp(hand, p) + Vector2(0, sin(p * PI) * (30 + k * 7) + (sin(p * 14 - t * 9 + k) * 4 if moving() else 0.0)))
		if points[0] != points[-1]: game.draw_polyline(points, Color(GOLD, 0.55 + 0.35 * pulse), 3)
	for ring in 4: game.draw_circle(hand, 12 + ring * 11 + pulse * 5, Color(GOLD, 0.12))
	var middle := core()
	game.draw_polyline(_hexagon(middle, 74 + 8 * pulse), Color(GOLD, 0.95), 5)
	var grow := 1 + 0.6 * exp(-t * 9) + 0.02 * pulse if moving() else 1.0
	_block("END IT", Vector2(640, 158), 100, grow, 0, GOLD, Color("5a2c14"))
	_prompt(Vector2(640, 232))

func _prompt(at: Vector2) -> void: _block(level.with_keys("Press {jump}"), at, 40, 1, 0, PALE, INK, 1, 0.0)

## One tile for every press: how many have struck and who is left.
func _draw_count(t: float) -> void:
	var done := gates().filter(func(gate: float) -> bool: return t >= gate).size() + int(t >= STRIKES_FROM)
	for k in 7:
		var at := Vector2(300 + (k - 3) * 38, 414)
		var tint: Color = ART.COLORS.switch if k == 6 else _color(STRIKERS[k])
		if k < done: game.draw_colored_polygon(_hexagon(at, 13).slice(0, 6), tint)
		game.draw_polyline(_hexagon(at, 13), Color(tint, 0.9), 2)

## The next one stands ready, and the world waits for them.
func _draw_ready() -> void:
	var k := ready_one()
	if k < 1: return
	var pulse := 0.5 + 0.5 * sin(game.clock * 9) if moving() else 1.0
	var tint: Color = ART.COLORS.switch if k == 6 else _color(STRIKERS[k])
	if k < 6:
		var at := _strike_point(k)
		for ring in 3: game.draw_circle(at, 26 + ring * 16 + pulse * 6, Color(tint, 0.12))
		game.draw_polyline(_hexagon(at, 52 + pulse * 6), Color(tint, 0.9), 3)
		if STRIKERS[k] == "dispatch": game.draw_circle(at, 9 + pulse * 3, Color(tint.lerp(Color.WHITE, 0.5), 0.95))
		else: _runner(STRIKERS[k], at, "land", 0, 1 if _strike_point(k + 1).x >= at.x else -1, Color.WHITE, 1.35)
		_name(STRIKERS[k], 1 + 0.35 * exp(-waited * 16))
	_prompt(Vector2(300, 346))

func _name(id: String, grow: float) -> void:
	_block("DISPATCH" if id == "dispatch" else ART.NAMES[id], Vector2(300, 260), 80, grow, -0.05, _color(id), INK)

## What it has left: one piece that stays, however hard the others hit it.
func _draw_last_hit(t: float) -> void:
	var bar: Rect2 = game.hud.BAR
	bar.position.y = 92
	if t >= STRIKES_FROM and t < RISE and moving(): bar.position.x += roundf(sin(t * 90) * 7 * exp(-fposmod(t - STRIKES_FROM, STRIKE) * 12))
	game.hud._bar(bar, Color.WHITE if game.controls.contrast else level.CHAPTER.boss.color, game.hud.health, game.hud.trail, level.SECOND)

func _strike_point(k: int) -> Vector2:
	if k == 0: return Vector2(340, 486)
	var point := core() + Vector2.from_angle(deg_to_rad(-24 + (k - 1) * 152)) * Vector2(236, 196)
	return Vector2(clampf(point.x, 60, 1230), clampf(point.y, 110, 500))

func _runner(id: String, at: Vector2, move: String, frame: int, face: int, tint: Color, size: float = 1.0) -> void:
	var left := ART.FEET.x if face > 0 else ART.CELL.x - ART.FEET.x
	if id == "switch":
		ART.glitch(game, ART.SHEETS[id], at + _jolt() + Vector2(0, 34 * size), ART.region(move, frame), tint, game.clock if moving() else 0.0, face, size)
		return
	game.draw_set_transform(at + _jolt(), 0, Vector2(size, size))
	game.draw_texture_rect_region(ART.SHEETS[id], Rect2(-left, -ART.FEET.y + 34, ART.CELL.x * face, ART.CELL.y), ART.region(move, frame), tint)
	game.draw_set_transform(Vector2.ZERO)

## A cut through the air: wide in the middle, white inside.
func _cut(from: Vector2, to: Vector2, tint: Color, wide: float) -> void:
	if wide <= 0.4 or from.is_equal_approx(to): return
	var side := (to - from).orthogonal().normalized() * wide
	var middle := from.lerp(to, 0.6)
	for layer in [[1.9, Color(tint, 0.28)], [1.0, tint], [0.4, Color(1, 1, 1, tint.a)]]:
		game.draw_colored_polygon(PackedVector2Array([from, middle + side * layer[0], to, middle - side * layer[0]]), layer[1])

## H.E.X.A itself, drawn by draw_boss so that the strikes land on top of it.
func draw_body() -> void:
	var t: float = level.mode_time
	if t >= BOOM: return
	var struck := clampf((t - STRIKES_FROM) / STRIKE, 0, STRIKERS.size())
	var tint := Color.WHITE
	var frame := 0.0
	var move := "open"
	if struck > 0 and t < RISE:
		move = "break"
		frame = fposmod(struck, 1.0) * 5.99
		if fposmod(struck, 1.0) < 0.3: tint = Color(1.9, 1.7, 1.8)
	elif t < RISE:
		# As it stood in "finish".
		move = "break"
		frame = 2
	elif t >= RISE: frame = 6 + int(t * 12) % 6 if moving() else 6
	if t >= CRACK:
		move = "break"
		frame = 2 + int(t * 24) % 4 if moving() else 3
		var heat := (t - CRACK) / (BOOM - CRACK)
		tint = Color(1 + heat * 4, 1 + heat * 3, 1 + heat * 2)
	var home: Vector2 = level.at
	if moving() and t > CRACK: level.at += Vector2(sin(t * 97), cos(t * 83)) * (3 + 8 * (t - CRACK) / (BOOM - CRACK))
	level._sprite(move, frame, tint)
	level.at = home

func _draw_blow(t: float) -> void:
	if t < BOOM: game.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.01, 0.05, 0.45 * clampf(t / 0.4, 0, 1)))
	if t >= CRACK and t < BOOM: _draw_beams(t)
	if t < BOOM: draw_body()
	if t < CRACK: _draw_strikes(t)
	if t < IMPACT: _draw_count(t)
	if t < IMPACT or t >= CRACK: _draw_last_hit(t)
	_draw_ready()
	if t >= RISE and t < IMPACT: _draw_rise(t)
	if t >= IMPACT and t < CRACK: _draw_impact_frame(t)
	if t >= BOOM: _draw_boom(t - BOOM)
	elif t >= CRACK: game.draw_rect(Rect2(0, 0, 1280, 720), Color(1, 0.96, 0.86, flash(pow((t - CRACK) / (BOOM - CRACK), 5))))
	_bars(1.0 if t < BLOW - 0.5 else (BLOW - t) / 0.5)

func _color(id: String) -> Color: return Color("72effe") if id == "dispatch" else ART.COLORS[id]

func _draw_strikes(t: float) -> void:
	for k in STRIKERS.size():
		var age: float = t - STRIKES_FROM - k * STRIKE
		if age < 0: continue
		var id: String = STRIKERS[k]
		var from := _strike_point(k)
		var to := _strike_point(k + 1)
		var out := 1 - pow(1 - clampf(age / 0.13, 0, 1), 2)
		var tip := from.lerp(to, out)
		# The cuts stay open until the dive.
		_cut(from, tip, Color(_color(id), 1.0 if age < 0.3 else 0.75), 13.0 if age < 0.12 else maxf(5, 13 - age * 22))
		if age < 0.3 and moving():
			for i in 14:
				var way := Vector2.from_angle(i * 2.4 + k)
				var at := core() + way * (30 + 420 * age)
				game.draw_line(at, at + way * 26 * (1 - age / 0.3), Color(_color(id).lerp(Color.WHITE, 0.4), 1 - age / 0.3), 4)
		if id != "dispatch" and age < LANDED + 0.1:
			var face := 1 if to.x >= from.x else -1
			for echo in range(3, -1, -1):
				var spot := from.lerp(to, maxf(0, out - echo * 0.09))
				_runner(id, spot, "jump", 1, face, Color(1, 1, 1, 1.0 - echo * 0.27) if echo == 0 else Color(_color(id), 0.45 - echo * 0.1), 1.35)
		if age < STRIKE and t < RISE and ready_one() < 0: _name(id, 1 + 0.5 * exp(-age * 22))

func _above() -> Vector2: return Vector2(core().x, 150)

func _draw_rise(t: float) -> void:
	# All of them at once. Everything holds its breath.
	var charge := clampf((t - RISE) / (DIVE - RISE), 0, 1)
	var at := _strike_point(6).lerp(_above(), 1 - pow(1 - clampf((t - RISE) / 0.45, 0, 1), 3))
	if t >= DIVE: at = _above().lerp(Vector2(_above().x, game.FLOOR - 30), clampf((t - DIVE) / 0.1, 0, 1))
	if t >= DIVE: _cut(_above() - Vector2(0, 160), at, Color(GOLD), 30)
	for i in 6:
		var angle := i * TAU / 6 + (t * (2 + charge * 9) + waited * 11 if moving() else 0.0)
		var far := 150 * (1 - charge) + 12
		var spark := at + Vector2.from_angle(angle) * far
		game.draw_line(spark, at, Color(_color(STRIKERS[i]), 0.5), 2)
		game.draw_circle(spark, 7, _color(STRIKERS[i]))
	for ring in 5: game.draw_circle(at, 14 + ring * 14 * (0.5 + charge), Color(GOLD, 0.10 + 0.05 * charge))
	_runner("switch", at, "jump", 0, -1, Color.WHITE, 1.35)
	if t > RISE + 0.45:
		var said := "Unanimous."
		var shown := said.substr(0, int((t - RISE - 0.45) * 22))
		_block(shown, Vector2(300, 262), 80, 1, 0, ART.COLORS.switch, INK)

## Two still frames in pure black and white, the moment it lands.
func _draw_impact_frame(t: float) -> void:
	var first := t < IMPACT + 0.16
	var strength: float = game.controls.flash_strength
	var back := Color.WHITE if first else INK
	var front := INK if first else Color(9, 9, 9)
	if strength < 0.5:
		back = Color("2a1238")
		front = Color(9, 9, 9)
	game.draw_rect(Rect2(0, 0, 1280, 720), back)
	level._sprite("break", 3, front)
	var ink := front if front == INK else Color.WHITE
	_cut(_above() - Vector2(0, 160), Vector2(core().x, 700), RED if first else GOLD, 34)
	for i in 30:
		var way := Vector2.from_angle(i * TAU / 30 + 0.1 * (i % 3))
		game.draw_line(core() + way * (250 + (i * 47) % 90), core() + way * 1300, ink, 2 + (i * 7) % 9)
	_runner("switch", Vector2(core().x, game.FLOOR - 30), "land", 0, -1, front, 1.35)

func _draw_beams(t: float) -> void:
	var heat := (t - CRACK) / (BOOM - CRACK)
	var middle := core()
	for i in 14:
		if i > 14 * heat * 1.3: break
		var angle := i * 2.4 + t * (0.5 if i % 2 else -0.35) * (1.0 if moving() else 0.0)
		var wide := 0.035 + 0.09 * heat
		var tint := GOLD if i % 3 else RED
		game.draw_colored_polygon(PackedVector2Array([middle, middle + Vector2.from_angle(angle - wide) * 1500, middle + Vector2.from_angle(angle + wide) * 1500]), Color(tint, 0.35 + 0.35 * heat))
		game.draw_colored_polygon(PackedVector2Array([middle, middle + Vector2.from_angle(angle - wide * 0.4) * 1500, middle + Vector2.from_angle(angle + wide * 0.4) * 1500]), Color(1, 1, 0.9, 0.5 + 0.4 * heat))
	for ring in 6: game.draw_circle(middle, 60 + ring * 40 * heat, Color(1, 0.9, 0.6, 0.10 * heat))

func _draw_boom(age: float) -> void:
	var middle := core()
	game.draw_rect(Rect2(0, 0, 1280, 720), Color(1, 0.62, 0.2, 0.42 * clampf(1 - age / 2.6, 0, 1)))
	# The fireball, in chunky frames, from the middle outwards.
	var frames: Array = game.art.animations.explosion
	for i in 64:
		var born := (i % 16) * 0.055
		var life := (age - born) / 0.62
		if life < 0 or life >= 1: continue
		var at := middle + Vector2.from_angle(i * 2.399) * (18 + 46 * sqrt(i)) * (0.6 + 0.6 * life)
		var size := 150.0 + (i * 61) % 190
		game.draw_texture_rect(frames[int(life * 6)], Rect2((at - Vector2(size, size) / 2 + _jolt()).round(), Vector2(size, size)), false)
	for ring in 4:
		var life := (age - ring * 0.13) / 1.0
		if life <= 0 or life >= 1: continue
		var out := 1 - pow(1 - life, 3)
		game.draw_arc(middle, 60 + 1250 * out, 0, TAU, 72, Color([Color.WHITE, GOLD, RED, Color("8a7cc8")][ring], 1 - life), 40 * (1 - life) + 3)
	if age < 0.9: game.draw_rect(Rect2(0, middle.y - 26 * (1 - age / 0.9), 1280, 52 * (1 - age / 0.9)), Color(1, 0.95, 0.8, 0.9 * (1 - age / 0.9)))
	_draw_debris(age, middle)
	game.draw_rect(Rect2(0, 0, 1280, 720), Color(1, 0.98, 0.92, flash(1.15 - age / 0.85)))

func governor_color(k: int) -> Color: return load("res://global/story/story_chapters.gd").LIST[k].boss.color

func governor_at(k: int, age: float) -> Vector2:
	var out := 1 - pow(1 - clampf(age / 0.8, 0, 1), 3)
	return Vector2(640, 352).lerp(core(), 1 - out) + Vector2.from_angle(-PI * 0.75 + k * TAU / 6 + 0.26) * Vector2(400, 176) * out

## One of the six: its own piece of the heap, in its own light.
func _draw_governor(k: int, age: float, alpha: float) -> void:
	var at := governor_at(k, age)
	var tint := governor_color(k)
	for ring in 4: game.draw_circle(at + _jolt(), 46 + ring * 20, Color(tint, 0.13 * alpha))
	game.draw_polyline(_hexagon(at + _jolt(), 104), Color.WHITE if game.controls.contrast else Color(tint, 0.9 * alpha), 4)
	var own: Rect2 = SIDES[k]
	game.draw_texture_rect_region(level.sprites.sides, Rect2((at - own.size / 2 + _jolt()).round(), own.size), Rect2(own.position + Vector2(k * 360, 0), own.size), Color(tint * 1.3, alpha))

func _draw_debris(age: float, middle: Vector2) -> void:
	# First into six, each in its own Governor's colour. Then into nothing.
	var loose := maxf(0, age - APART)
	for k in 6:
		if loose < 0.25: _draw_governor(k, age, clampf(1 - loose / 0.25, 0, 1))
	for i in TILES:
		var k := i % 6
		var angle := i * 2.399
		var fast := 260.0 + (i * 97) % 760
		var size := 0.45 + (i * 31 % 100) / 100.0 * (1.5 if i % 5 == 0 else 0.8)
		var at := governor_at(k, age) + Vector2.from_angle(angle) * (30 + 9.5 * sqrt(i / 6) * 1.6)
		at += Vector2.from_angle(angle) * Vector2(fast, fast * 0.85) * (1 - exp(-loose * 1.7)) / 1.1 + Vector2(-60 * loose, -230 * loose + 215 * loose * loose)
		if at.y > 780 or at.x < -80 or at.x > 1360: continue
		var tint := Color.WHITE.lerp(governor_color(k) * 1.5, clampf(1 - loose * 0.6, 0.35, 0.85))
		tint.a = clampf((BLOW - BOOM - age) / 0.6, 0, 1)
		var turn := angle + (age * 0.4 + loose * ((i * 13) % 11 - 5) if moving() else 0.0)
		_tile(at, i, size, turn, tint)
		var own := Color(governor_color(k), 0.45 * clampf(1 - loose, 0, 1))
		if own.a > 0:
			game.draw_colored_polygon(_hexagon(at + _jolt(), 13 * size, turn).slice(0, 6), own)
			game.draw_polyline(_hexagon(at + _jolt(), 13 * size, turn), Color(own, own.a * 2), 2)
	if loose <= 0: return
	# The letters it was named for.
	var letters := "HEAPOFETHEREALXENOGENEICALGORITHMS"
	for i in letters.length():
		var angle := -PI + i * PI / letters.length() + sin(i * 5.1) * 0.35
		var at := middle + Vector2.from_angle(angle) * (520.0 + (i * 71) % 420) * (1 - exp(-loose * 1.5)) + Vector2(-60 * loose, 210 * loose * loose)
		if at.y < 780: _block(letters[i], at, 60, 1 + 0.02 * (i % 20), loose * ((i * 7) % 9 - 4), Color(RED if i in [0, 6, 14, 24] else PALE, clampf((BLOW - BOOM - age) / 0.6, 0, 1)), Color("2a1238"), 1, 0.05, i)
	# Its mask, in two halves, past the camera.
	for side in [-1, 1]:
		var at := middle + Vector2(-22 + side * 30, -130) + Vector2(side * (330 if side < 0 else 190), -330) * loose + Vector2(0, 420 * loose * loose)
		var size := 1.2 + loose * 2.1
		game.draw_set_transform(at + _jolt(), side * loose * 1.9, Vector2(size, size))
		game.draw_texture_rect_region(SECOND, Rect2(-34 if side < 0 else 0, -46, 34, 92), Rect2(360 * 11 + (116 if side < 0 else 150), 400 * 3 + 42, 34, 92))
		game.draw_set_transform(Vector2.ZERO)

## What still comes down once it is quiet.
func draw_calm(age: float) -> void:
	if not moving(): return
	for i in 60:
		var part := fposmod(age * (0.16 + (i % 7) * 0.03) + i * 0.173, 1.0)
		var at := Vector2(fposmod(i * 131.0 - age * 90 + sin(age * 2 + i) * 18, 1300), part * 520)
		game.draw_rect(Rect2(at.round(), Vector2(3, 3)), Color(GOLD if i % 4 else RED, sin(part * PI) * clampf(3.4 - age, 0, 1)))

## Over everything else on the screen.
func draw_front() -> void:
	match level.mode:
		"intro": _draw_intro(level.mode_time)
		"finish": _draw_finish(level.mode_time)
		"blow": _draw_blow(level.mode_time)
		"down": draw_calm(level.mode_time)
