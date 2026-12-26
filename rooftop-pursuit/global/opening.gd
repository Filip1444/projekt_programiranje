extends Control
## The loading screen and the title. Vesper runs along the line while the game loads,
## then the dark opens on the city and any key goes on to the menu.

signal started(device: String)

const PIXELS := preload("res://global/pixel_text.gd")
const RUNNER := preload("res://global/assets/characters/runners/vesper.png")
const CELL := Vector2(96, 104)
const FEET := Vector2(50, 98)
const FRAMES := 12
const FPS := 27.0
const NIGHT := Color("04060f")
const LIGHT := Color("3ef4f2")
const CORAL := Color("ff7a66")
const LINE := 540.0
const DOT := 4.0
## Where the runner stops for the title.
const REST := 640.0
const OPENS := 0.4
const SLAMS := 0.3
const HIT := 0.12
const NAME := "BREAKLINE"
const NAME_SIZE := 240
const COVERED := 0.18
const GONE := 0.46
var moving := true
## How much of the game is there, 0 to 1.
var loaded := 0.0
var play := Callable()
var shown := 0.0
var clock := 0.0
## Seconds since the title began and since a key was pressed, or -1.
var title := -1.0
var leaving := -1.0
var early := ""
var device := "key"
var slammed := false

func _init() -> void: texture_filter = TEXTURE_FILTER_NEAREST

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)  # A long step while the game is put together must not skip anything.
	clock += dt
	if title < 0:
		# The engine reports progress in two or three jumps, so the line catches up with them.
		var goal := 1.0 if loaded >= 1 else maxf(loaded, 1 - exp(-clock)) * 0.85
		shown = move_toward(shown, goal, dt * (2.4 if loaded >= 1 else 0.9))
		if shown >= 1:
			title = 0.0
			if not early.is_empty(): press(early)
	else: title += dt
	if title >= SLAMS + HIT and not slammed and leaving < 0:
		slammed = true
		if play.is_valid(): play.call("slam")
	if leaving >= 0:
		var before := leaving
		leaving += dt
		if before < COVERED and (leaving >= COVERED or not moving): started.emit(device)
		if leaving >= GONE or not moving:
			set_process(false)
			hide()
	queue_redraw()

## A key pressed too soon is remembered, so nobody has to wait for the title.
func press(from: String) -> void:
	if leaving >= 0: return
	if title < 0:
		early = from
		return
	device = from
	leaving = 0.0
	if play.is_valid(): play.call("slash")

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT: press("key")

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, size / Vector2(1280, 720))
	if leaving < COVERED:
		if title < 0: draw_rect(Rect2(0, 0, 1280, 720), NIGHT)
		else: _draw_title()
		_draw_line()
	if leaving >= 0: _draw_wipe()

func _snap(x: float) -> float: return roundf(x / DOT) * DOT

func _draw_line() -> void:
	var front := 1280.0 if title >= 0 else _snap(lerpf(120, REST, shown))
	# A dim track the whole way, lit as far as the game is loaded, with a break in it.
	draw_rect(Rect2(0, LINE, 1280, DOT), Color("1a2440"))
	for part in [[0.0, 300.0], [324.0, 392.0], [404.0, 1280.0]]:
		var end := minf(part[1], front)
		if end > part[0]: draw_rect(Rect2(part[0], LINE, end - part[0], DOT), LIGHT)
	var x := _snap(lerpf(120, REST, shown))
	var frame := int(clock * FPS) % FRAMES if moving else 3
	draw_texture_rect_region(RUNNER, Rect2(Vector2(x, LINE) - FEET * 2, CELL * 2), Rect2(Vector2(frame, 1) * CELL, CELL))
	if moving:
		for i in 7:
			var back := fposmod(clock * (380 + i * 60) + i * 97, 330)
			draw_rect(Rect2(_snap(x - 40 - back), LINE - 24 - _snap(i * 19), 16 + i % 3 * 12, DOT), Color(CORAL if i % 2 else Color("fff0d8"), 0.5 * (1 - back / 330)))
	if title < 0: PIXELS.draw(self, Vector2(640 - PIXELS.width("LOADING", 40) / 2, 624), "LOADING", 40, Color("91a8c6"), NIGHT, 0, 0, 0)

func _draw_title() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(NIGHT, 0.45))
	draw_rect(Rect2(0, LINE, 1280, 720 - LINE), Color(NIGHT, 0.8))
	# The dark parts along the line.
	var open := clampf(title / OPENS, 0, 1) if moving else 1.0
	open = open * open
	if open < 1:
		draw_rect(Rect2(0, 0, 1280, _snap(LINE * (1 - open))), NIGHT)
		draw_rect(Rect2(0, _snap(lerpf(LINE, 720, open)), 1280, 720), NIGHT)
	var age := title - SLAMS if moving else 9.0
	if age < 0: return
	var real := NAME_SIZE + 20 * roundi((1 - clampf(age / HIT, 0, 1)) * 5)
	var torn := 0.0 if not moving else 0.35 if age < 0.5 else 0.02
	var pen := Vector2(_snap(640 - PIXELS.width(NAME, real) / 2), 288 + (real - NAME_SIZE) * 0.3)
	PIXELS.draw(self, pen, NAME, real, Color(Color("fff6ec"), clampf(age / HIT, 0.4, 1)), Color("17686e"), 1 if age >= HIT else 0, clock, torn, 5)
	if age > 0.6 and (not moving or fposmod(age - 0.6, 1.3) < 0.9):
		PIXELS.draw(self, Vector2(640 - PIXELS.width("PRESS ANY KEY", 40) / 2, 624), "PRESS ANY KEY", 40, LIGHT, NIGHT, 1, 0, 0)

## The slanted sheet the introductions use: over everything, then off again.
func _draw_wipe() -> void:
	var front := lerpf(-420, 1700, minf(1, leaving / COVERED))
	var back := lerpf(-420, 1700, clampf((leaving - COVERED) / (GONE - COVERED), 0, 1))
	for row in 90:
		var lean := (90 - row) * DOT - 420
		var a := _snap(clampf(back + lean, 0, 1280))
		var b := _snap(clampf(front + lean, 0, 1280))
		if b > a: draw_rect(Rect2(a, row * 8, b - a, 8), NIGHT)
		for edge in [[back + lean, 24.0, LIGHT], [front + lean, 12.0, CORAL]]:
			var x := _snap(edge[0])
			if x > -edge[1] and x < 1280: draw_rect(Rect2(maxf(0, x), row * 8, minf(1280, x + edge[1]) - maxf(0, x), 8), edge[2])
