extends "res://global/third.gd"
## Nobody feeds the furnace now, and nobody cools it either: bleed the pressure off.

## It climbs slowly until the first few wheels have been turned.
const RISE := 4.0
const GENTLE := 2.6
const WARM_UP := 4
const VENT := 12.0
const MISSED := 8.0
const BUMP := 5.0
const FULL := 100.0
const SIGHT := 760.0
## Height of the wheel above the roof, and how tall its target is: slide, run, jump.
const HEIGHTS := {"slide": [16.0, 22.0], "run": [48.0, 34.0], "jump": [146.0, 62.0]}
const STEAM := Color("ffe2c4")
var heat := 22.0
## {x, level, open (seconds since, or -1), missed}
var wheels: Array[Dictionary] = []

func configure() -> void:
	name = "BLEED THE FURNACE"
	brief = "Shoot every wheel with {fire}: some running, some jumping, some sliding."
	done_words = "The furnace is cold."
	goal = 10
	rows = [
		[1150, [[0, "ingots"], [560, "wheel", "run"]]],
		[1250, [[0, "wheel", "jump"], [640, "hoist"]]],
		[1150, [[0, "wheel", "slide"], [600, "crate"]]],
		[1250, [[0, "gap", 170], [640, "wheel", "jump"]]],
		[1250, [[0, "wheel", "run"], [620, "crusher"]]],
		[1250, [[0, "snare"], [640, "wheel", "slide"]]]
	]

func place(item: Array) -> bool:
	if item[1] != "wheel": return false
	wheels.append({"x": float(item[0]), "level": item[2], "open": -1.0, "missed": false})
	return true

func wheel_rect(wheel: Dictionary) -> Rect2:
	var high: Array = HEIGHTS[wheel.level]
	return Rect2(wheel.x - 24, game.FLOOR - high[0] - high[1] / 2, 48, high[1])

func next_wheel() -> Dictionary:
	for wheel in wheels:
		if wheel.open < 0 and not wheel.missed and wheel.x > game.x + 20: return wheel
	return {}

func hurt() -> void: _change(BUMP)

func _change(by: float) -> void:
	kick(heat / FULL)
	heat = maxf(0, heat + by)

func step(dt: float, _body: Rect2) -> void:
	for wheel in wheels:
		if wheel.open >= 0: wheel.open += dt
		elif not wheel.missed and wheel.x < game.x and not over:
			wheel.missed = true
			_change(MISSED)
			game.play_sound("land")
	wheels = wheels.filter(func(wheel: Dictionary) -> bool: return wheel.x > game.x - 900)
	if over:
		heat = maxf(0, heat - 40 * dt)
		return
	heat = maxf(0, heat + (GENTLE if count < WARM_UP else RISE) * dt)
	if heat >= FULL: level.fail("THE FURNACE BLEW")

func shot_at(sweep: Rect2) -> bool:
	for wheel in wheels:
		if wheel.open >= 0 or wheel.x - game.x > SIGHT or wheel.x < game.x: continue
		if not sweep.intersects(wheel_rect(wheel)): continue
		wheel.open = 0.0
		_change(-VENT)
		game.burst(wheel_rect(wheel).get_center(), 14, STEAM)
		game.play_sound("drone_down")
		one_more()
		return true
	return false

func hint() -> String:
	var wheel := next_wheel()
	if wheel.is_empty() or wheel.x - game.x > SIGHT: return "Every wheel you miss makes it hotter."
	match wheel.level:
		"jump": return "High wheel. Press {jump}, then {fire}."
		"slide":
			if game.slide and (not game.controls.toggle_slide or game.district_course.stays_low()): return "Low wheel. Shoot with {fire}."
			if game.district_course.stays_low(): return "Low wheel. Land, then {fire}."
			return "Low wheel. %s {slide}, then {fire}." % ("Tap" if game.controls.toggle_slide else "Hold")
	return "Shoot the wheel with {fire}."

func draw_back(_camera: float) -> void:
	var hot := heat / FULL
	for band in 5: game.draw_rect(Rect2(0, 420 - band * 60, 1280, 120 + band * 60), Color(1, 0.32, 0.08, 0.045 * hot))
	if over: game.draw_rect(Rect2(0, 0, 1280, 540), Color(0.02, 0.03, 0.08, 0.45 * clampf(over_time / 1.5, 0, 1)))

func draw_behind(camera: float) -> void:
	draw_rail(camera)
	for wheel in wheels:
		var px: float = roundf(wheel.x - camera)
		if px < -200 or px > 1400: continue
		var middle: float = game.FLOOR - HEIGHTS[wheel.level][0]
		var opened: bool = wheel.open >= 0
		# A pipe down from the main, so it is clearly a fixture and not an obstacle.
		game.draw_rect(Rect2(px + 12, RAIL + 20, 26, middle - RAIL - 20), Color("1c0f0c"))
		game.draw_rect(Rect2(px + 15, RAIL + 20, 20, middle - RAIL - 20), Color("6b3a24") if not opened else Color("4a4348"))
		game.draw_rect(Rect2(px + 18, RAIL + 20, 4, middle - RAIL - 20), Color("c07a44") if not opened else Color("7d7480"))
		var face := tint(Color("ff6a3c")) if not opened and not wheel.missed else Color("6f6670")
		var turn: float = wheel.open * 9 if opened and game.motion_enabled else 0.0
		var radius: float = 13.0 if wheel.level == "slide" else 22.0
		game.draw_circle(Vector2(px, middle), radius + 5, DARK)
		game.draw_rect(Rect2(px, middle - 6, 22, 12), Color("8a4a2a"))
		game.draw_arc(Vector2(px, middle), radius, 0, TAU, 20, face, 5)
		for spoke in 3:
			var arm := Vector2.from_angle(turn + spoke * PI / 3) * (radius - 2)
			game.draw_line(Vector2(px, middle) - arm, Vector2(px, middle) + arm, face, 3)
		if opened:
			for puff in 7:
				var life := fposmod(wheel.open * 1.3 + puff / 7.0, 1.0) if game.motion_enabled else puff / 7.0
				game.draw_circle(Vector2(px - 10 - life * 90, middle - life * 70 + sin(puff * 3.0) * 12), 6 + life * 18, Color(STEAM, 0.4 * (1 - life) * clampf(3 - wheel.open, 0, 1)))
		elif not wheel.missed and wheel.x > game.x:
			game.markers.target(Vector2(px, middle))
			if wheel.level != "run": game.markers.chevron(Vector2(px, middle + (48 if wheel.level == "jump" else -34)), Vector2.UP if wheel.level == "jump" else Vector2.DOWN, AMBER)

func draw_over(_camera: float) -> void: draw_gauge(heat / FULL, Color("ff9a3c"), heat > 75)
