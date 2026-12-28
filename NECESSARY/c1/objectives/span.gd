extends "res://global/story/third.gd"
## GANTRY took half the supports down with it, and whole sections of the deck hang low on their
## cables. Tether's winch catches them from a run: held, a section comes up; let go, it sinks.
## Let go while it is level and it locks, and that is the road. Otherwise there is none.

## How low a section hangs, how high it can be pulled before the cable slips, and how fast it sinks.
const DEEP := 116.0
const TOP := -74.0
const SINKS := 150.0
## The winch gets faster with every section: up to this many pixels a second.
const REELS := [92.0, 108.0, 122.0, 134.0, 146.0, 156.0]
## The clamps catch it this far above and below level.
const ABOVE := 22.0
const BELOW := 16.0
## From this far off the winch reaches a section. Hauling one costs him some of his speed.
const REACH := 760.0
const LAST := 30.0
const DRAG := 0.9
const PULLEY := 168.0
const CYAN := Color("3ef4f2")
const COLD := Color("8494af")
## {gap, y (below level), speed, load, state: "hangs", "slips", "locked" or "lost", age}
var sections: Array[Dictionary] = []
## The one on the hook, or {}.
var hooked: Dictionary = {}
var held := false

func configure() -> void:
	name = "RAISE THE DECK"
	brief = "Hold {grapple} to winch a section up. Let go when it is level."
	done_words = "The bridge holds."
	goal = 6
	rows = [
		[1650, [[250, "deck", 420]]],
		[1750, [[0, "barrel"], [560, "deck", 460]]],
		[1950, [[0, "netting"], [600, "deck", 560, "winch"]]],
		[2150, [[250, "deck", 400], [900, "deck", 400]]],
		[2050, [[0, "winch"], [560, "deck", 600, "netting"]]]
	]

func place(item: Array) -> bool:
	if item[1] != "deck": return false
	var gap := Vector2(item[0], item[0] + item[2])
	game.gaps.append(gap)
	sections.append({"gap": gap, "y": DEEP, "speed": 0.0, "load": item[3] if item.size() > 3 else "", "state": "hangs", "age": 0.0})
	return true

## The next section he has not run into yet, near enough for the winch.
func next_section() -> Dictionary:
	for one in sections:
		if one.state in ["hangs", "slips"] and one.gap.x - game.x > LAST: return one if one.gap.x - game.x < REACH else {}
	return {}

func level_now(one: Dictionary) -> bool: return one.y <= BELOW and one.y >= -ABOVE

func pace() -> float: return 1.0 if hooked.is_empty() else DRAG

func step(dt: float, _body: Rect2) -> void:
	for one in sections: one.age += dt
	if over:
		hooked = {}
		# With six of them in place the bridge carries the rest: nothing left to fall into.
		for one in sections:
			if one.state in ["hangs", "slips"]: _fasten(one)
		return
	var pressed: bool = game.grapple_held
	var target := next_section()
	if not hooked.is_empty() and (not pressed or not is_same(hooked, target)):
		if level_now(hooked): _lock(hooked)
		elif hooked.y < -ABOVE: game.cues.miss("haul")
		hooked = {}
	# A cable that slipped has to be let go before it takes hold again.
	if not target.is_empty() and target.state == "slips" and not pressed: target.state = "hangs"
	if pressed and hooked.is_empty() and not target.is_empty() and target.state == "hangs":
		hooked = target
		game.play_sound("jump")
	for one in sections:
		if one.state == "locked": continue
		if one.state == "lost":
			# It goes down before he can take it for a road.
			one.speed += game.GRAVITY * dt
			one.y = minf(one.y + one.speed * dt, 900)
			continue
		var was := level_now(one)
		if is_same(one, hooked): one.speed = move_toward(one.speed, -REELS[mini(count, REELS.size() - 1)], 900 * dt)
		else: one.speed = move_toward(one.speed, SINKS, 700 * dt)
		one.y += one.speed * dt
		if one.y >= DEEP:
			one.y = DEEP
			one.speed = 0.0
		if one.y <= TOP and one.state == "hangs":
			# Past everything: the cable jumps off the wheel.
			one.state = "slips"
			one.y = TOP
			one.speed = 0.0
			hooked = {}
			game.cues.miss("haul")
			game.play_sound("land")
		if is_same(one, hooked) and not was and level_now(one): game.play_sound("click")
		if one.gap.x - game.x <= LAST:
			one.state = "lost"
			one.speed = 0.0
			game.cues.miss("haul")
	sections = sections.filter(func(one: Dictionary) -> bool: return one.gap.y > game.x - 900)

func _fasten(one: Dictionary) -> void:
	one.state = "locked"
	one.y = 0.0
	one.age = 0.0
	game.gaps.erase(one.gap)

func _lock(one: Dictionary) -> void:
	_fasten(one)
	if one.load != "": level.add_obstacle(load_x(one), one.load)
	for side in [one.gap.x, one.gap.y]: game.burst(Vector2(side, game.FLOOR), 10, CYAN)
	game.cues.learn("haul")
	game.play_sound("slam")
	if game.motion_enabled: game.shake = maxf(game.shake, 4)
	one_more()

func load_x(one: Dictionary) -> float: return one.gap.x + (one.gap.y - one.gap.x) * 0.55

## The key over him, as long as he has not got one level yet: down to pull, up to let go.
func cue() -> String:
	if game.cues.known("haul") or over: return ""
	return "haul" if not next_section().is_empty() else ""
func cue_held() -> bool: return not hooked.is_empty() and not level_now(hooked)

func jumpable(gap: Vector2) -> bool: return not sections.any(func(one: Dictionary) -> bool: return one.gap == gap)

func hint() -> String:
	if not hooked.is_empty(): return "Let go of {grapple} now." if level_now(hooked) else "Let go when the section is level."
	return "Hold {grapple} to winch the section up. Let go when it is level."

# --- Drawing -------------------------------------------------------------

func draw_back(camera: float) -> void:
	# Loose steel drops out of the sky for as long as the bridge is moving.
	if over or not game.motion_enabled: return
	# Every section back in its place steadies it: less and less comes down.
	for i in maxi(0, 7 - count * 7 / goal):
		var x := fposmod(i * 331.0 - camera * (0.35 + i % 3 * 0.1), 1500.0) - 100
		var y := fposmod(clock * (190 + i % 4 * 45) + i * 173, 760.0) - 60
		game.draw_set_transform(Vector2(x, y), clock * (1 + i % 3) + i)
		game.draw_rect(Rect2(-24, -4, 48, 8), Color("25405f"))
		game.draw_rect(Rect2(-24, -4, 48, 2), Color("52789c"))
		game.draw_set_transform(Vector2.ZERO)

func draw_behind(camera: float) -> void:
	for one in sections:
		var left: float = roundf(one.gap.x - camera)
		var wide: float = one.gap.y - one.gap.x
		if left > 1400 or left + wide < -100 or (over and one.state != "locked"): continue
		_draw_section(one, left, wide)

func _draw_section(one: Dictionary, left: float, wide: float) -> void:
	var locked: bool = one.state == "locked"
	var on: bool = is_same(one, hooked)
	var lit: bool = locked or (one.state == "hangs" and level_now(one))
	var face := tint(CYAN if lit else (COLD if one.state in ["slips", "lost"] else AMBER))
	var y: float = roundf(game.FLOOR + one.y)
	var wheel := Vector2(left + wide / 2, PULLEY)
	# The slings, and how they hum once the weight is off them.
	var hum: float = sin(one.age * 60) * 5 * clampf(1 - one.age * 1.4, 0, 1) if locked and game.motion_enabled else 0.0
	for foot in [left + 34, left + wide - 34]:
		var line := PackedVector2Array([wheel + Vector2(0, 20), (wheel + Vector2(foot, y)) / 2 + Vector2(hum, 10), Vector2(foot, y)]) if locked else PackedVector2Array([wheel + Vector2(0, 20), Vector2(foot, y)])
		game.draw_polyline(line, Color("0b1220"), 7)
		game.draw_polyline(line, face if lit or on else Color("7089a0"), 3)
	game.crossings.draw_anchor(wheel, face, on)
	if not locked:
		_draw_deck(left, wide, y)
		if one.load != "":
			game.draw_set_transform(Vector2(0, y - game.FLOOR))
			level.draw_obstacle({"x": load_x(one), "skin": one.load, "kind": "beam" if one.load in level.high_skins else "crate", "quiet": true}, left + load_x(one) - one.gap.x)
			game.draw_set_transform(Vector2.ZERO)
	# The clamps on both edges of the hole. They stand open until there is something to bite.
	var open := 0.0 if locked else (5.0 if lit else 14.0)
	for side in [-1, 1]:
		var at := Vector2(left if side < 0 else left + wide, game.FLOOR + 9)
		for jaw in [-1, 1]:
			var bite := Rect2(at.x - 13, at.y + jaw * (9 + open) - 5, 26, 10)
			game.draw_rect(bite.grow(3), DARK)
			game.draw_rect(bite, face)

## The same steel as the roof it belongs to, with its torn ends showing.
func _draw_deck(left: float, wide: float, y: float) -> void:
	var at := 0.0
	while at < wide:
		var piece := minf(96, wide - at)
		game.draw_texture_rect_region(level.sprites.roof, Rect2(left + at, y, piece, 60), Rect2(0, 0, piece, 60))
		at += piece
	for end in [left, left + wide - 4]: game.draw_rect(Rect2(end, y, 4, 60), Color("0b1220"))

func draw_over(camera: float) -> void:
	if hooked.is_empty(): return
	# From the winch on his belt, over the wheel, down to the section.
	var face := tint(CYAN if level_now(hooked) else AMBER)
	var drum := Vector2(game.view_x - 12, game.y - (20 if game.slide else 34)).round()
	var wheel := Vector2(roundf((hooked.gap.x + hooked.gap.y) / 2 - camera), PULLEY)
	game.draw_line(drum, wheel, DARK, 7)
	game.draw_line(drum, wheel, face, 3)
	game.crossings.draw_drum(drum)
	# Sparks off the drum while it pulls.
	if not game.motion_enabled: return
	for k in 4:
		var t := fposmod(clock * 5 + k * 0.25, 1.0)
		game.draw_rect(Rect2((drum + Vector2(-10 - t * 26, -4 + k * 4 - t * 14 + t * t * 34)).round(), Vector2(4, 4)), Color(AMBER, 1 - t))
