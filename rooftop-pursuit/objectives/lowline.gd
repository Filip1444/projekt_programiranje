extends "res://objectives/third.gd"
## TRACE's last ping brings every patrol on the Lowline: outrun their light.

const LENGTH := 15500.0
const START := 300.0
const MOST := 330.0
const CLOSING := 8.5
const BOOST := 46.0
const LOST := 70.0
const CAUGHT := 26.0
const LIGHT := Color("ff5c7a")
## How far behind the runner the light is.
var lead := START
var shown := 700.0

func configure() -> void:
	name = "OUTRUN THE SWEEP"
	brief = "Stay ahead of the light. Awnings throw you forward."
	advice = "Every awning you hit buys distance. Every stumble costs some."
	done_words = "The light stops at the shutter."
	label = "TO THE GATE"
	rows = [
		[1920, [[0, "aircon"], [560, "sign"], [1080, "pad"], [1317, "tower"]]],
		[1920, [[0, "gap", 170], [580, "stall"], [1090, "pad"]]],
		[1960, [[0, "laundry"], [540, "turnstile"], [1120, "pad"], [1357, "tower"]]],
		[2300, [[0, "stall"], [520, "gap", 180], [1080, "sign"], [1480, "pad"]]]
	]

func pace() -> float: return 1.12
func gate_x() -> float: return from + LENGTH
func progress() -> float: return clampf((game.x - from) / LENGTH, 0, 1)
func counter() -> String: return "%d m" % maxi(0, int((gate_x() - game.x) / 10))
func hurt() -> void: lead -= LOST
func bounced() -> void: lead = minf(MOST, lead + BOOST)
func hint() -> String: return "It is right behind you! Hit the awnings." if lead < 150 else brief

func step(dt: float, _body: Rect2) -> void:
	if over:
		# It runs into the shutter and stays outside.
		shown = maxf(shown - 700 * dt, game.x - shutter_x() + 4)
		if over_time >= DROP and over_time - dt < DROP:
			game.play_sound("land")
			if game.motion_enabled: game.shake = 8
		return
	if cursor > gate_x() - 700: rows = []
	lead -= CLOSING * dt
	shown = lerpf(shown, lead, minf(1, dt * 4))
	if game.x >= gate_x(): count = goal
	elif lead <= CAUGHT: level.fail("THE SWEEP CAUGHT YOU", advice)

## The market hall. Runners go in on the left, and the shutter drops right behind them.
const HALL := Vector2(460, 300)
const DROP := 0.28
func hall_x() -> float: return gate_x() - 70
func shutter_x() -> float: return hall_x() + 24

## Nothing stands in front of the hall.
func place(item: Array) -> bool: return item[0] > gate_x() - 420

func draw_behind(camera: float) -> void:
	var px := roundf(hall_x() - camera)
	if px < -HALL.x or px > 1290: return
	game.draw_texture(level.sprites.market_back, Vector2(px, game.FLOOR - HALL.y))

func _draw_hall(camera: float) -> void:
	var px := roundf(hall_x() - camera)
	if px < -HALL.x or px > 1290: return
	var fall := clampf(over_time / DROP, 0, 1)
	var tall := 14 + 182 * fall * fall
	var shutter := Vector2(roundf(shutter_x() - camera), game.FLOOR - 196)
	game.draw_texture_rect_region(level.sprites.market_shutter, Rect2(shutter, Vector2(18, tall)), Rect2(0, 196 - tall, 18, tall))
	game.draw_texture(level.sprites.market_front, Vector2(px, game.FLOOR - HALL.y))
	if over and over_time < DROP + 0.4 and over_time > DROP:
		for puff in 6: game.draw_circle(shutter + Vector2(-8 - puff * 9 * (over_time - DROP) * 5, 192 - puff % 3 * 4), 7 + puff % 3 * 3, Color(1, 0.85, 0.7, 0.5 * (1 - (over_time - DROP) / 0.4)))

func draw_over(camera: float) -> void:
	_draw_light(camera)
	_draw_hall(camera)

func _draw_light(_camera: float) -> void:
	var edge := roundf(game.view_x - shown)
	if edge < -60: return
	var top := 76.0
	for band in 6: game.draw_rect(Rect2(0, top, maxf(0, edge - band * 26), 644), Color(LIGHT, 0.075))
	game.draw_rect(Rect2(edge - 4, top, 8, 644), tint(Color(LIGHT, 0.85)))
	game.draw_rect(Rect2(edge - 1, top, 3, 644), Color(1, 0.93, 0.93))
	var sway := fposmod(time() * 260, 64.0)
	for line in 11: game.draw_rect(Rect2(0, top + line * 64 + sway - 64, maxf(0, edge), 2), Color(1, 0.8, 0.85, 0.2))
	for k in 5:
		var pos := Vector2(edge - 30 - (k * 67) % 150, 150 + k * 78 + sin(time() * 3 + k * 2) * 10)
		if pos.x > -60: game.art.drone(game, pos, time() + k, "hunter", lead < 150)
