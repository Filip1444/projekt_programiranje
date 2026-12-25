extends RefCounted
## The last screen of the story: the relit city, five runners on a roof, one lamp with
## nobody under it, and the words stamped over all of it.

const ART := preload("res://runner_art.gd")
const PIXELS := preload("res://pixel_text.gd")
const FIRST := "CHAPTER 1"
const SECOND := "DONE"
const FIRST_AT := 0.5
const SECOND_AT := 1.25
const DROP := 0.16
const CAST := [["cinder", 180, 1], ["tether", 330, 1], ["vesper", 480, 1], ["hush", 800, -1], ["parity", 950, -1]]
const LAMP_X := 640.0
const GOLD := Color("ffd76a")
const PINK := Color("ff8fc8")

var game: Node2D
var since := 0.0
var landed := 0

func _init(owner_game: Node2D) -> void: game = owner_game

func open() -> void:
	since = 0
	landed = 0

func update(dt: float) -> void:
	since += dt
	for at in [FIRST_AT, SECOND_AT]:
		if landed < [FIRST_AT, SECOND_AT].find(at) + 1 and since >= at + DROP:
			landed += 1
			game.play_sound("land")

func still() -> bool: return not game.motion_enabled
func time() -> float: return 0.0 if still() else since

func draw() -> void:
	var level = game.district_course
	var jolt := 0.0
	if not still() and game.controls.use_shake:
		for at in [FIRST_AT, SECOND_AT]:
			var age: float = since - at - DROP
			if age >= 0 and age < 0.3: jolt = 7 * (1 - age / 0.3)
	game.draw_set_transform(Vector2(sin(since * 110), cos(since * 91)) * jolt)
	var world := time() * 9
	game.draw_rect(Rect2(-10, -10, 1300, 740), Color("0a0a1c"))
	for layer in [["far_lit", 0.1], ["mid_lit", 0.4], ["near_lit", 1.0]]:
		var offset := fposmod(world * layer[1], 1280.0)
		for copy in 2:
			var area := Rect2(roundf(copy * 1280.0 - offset), 0, 1280, 540)
			game.draw_texture_rect(level.sprites[layer[0].trim_suffix("_lit")], area, false)
			game.draw_texture_rect(level.sprites[layer[0]], area, false)
	# One row per name that came back.
	for i in 40:
		var rise := fposmod(i * 0.137 + time() * 0.05, 1.0)
		game.draw_rect(Rect2(roundf(fposmod(i * 271.0, 1280.0) + sin(time() + i) * 6), roundf(530 - rise * 470), 3, 3), Color(GOLD, 0.55 * sin(rise * PI)))
	for x in range(0, 1280, 96):
		game.draw_texture(level.sprites.roof, Vector2(x, 540))
		game.draw_texture(level.sprites.roof_lit, Vector2(x, 540))
	var lamp: Texture2D = level.sprites.lamp_lit
	for ring in 5: game.draw_circle(Vector2(LAMP_X, 540 - lamp.get_height() + 24), 24 + ring * 20, Color(GOLD, 0.05))
	game.draw_colored_polygon(PackedVector2Array([Vector2(LAMP_X - 8, 566 - lamp.get_height()), Vector2(LAMP_X + 8, 566 - lamp.get_height()), Vector2(LAMP_X + 62, 540), Vector2(LAMP_X - 62, 540)]), Color(GOLD, 0.16))
	game.draw_texture(lamp, Vector2(LAMP_X - lamp.get_width() / 2.0, 540 - lamp.get_height()))
	for one in CAST:
		var area := ART.region("idle", posmod(int(time() * 6 + one[1]), 6))
		var left: float = ART.FEET.x if one[2] > 0 else ART.CELL.x - ART.FEET.x
		game.draw_rect(Rect2(one[1] - 17, 539, 34, 3), Color(0, 0, 0, 0.35))
		game.draw_texture_rect_region(ART.SHEETS[one[0]], Rect2(Vector2(one[1] - left, 540 - ART.FEET.y), Vector2(ART.CELL.x * one[2], ART.CELL.y)), area)
	game.draw_rect(Rect2(-10, 560, 1300, 170), Color("04050d", 0.72))
	_word(FIRST, FIRST_AT, 80, 142, Color("fff0d8"), Color("6b2a5e"))
	_word(SECOND, SECOND_AT, 120, 250, GOLD, Color("7a2a4e"))
	var shown := 1.0 if still() else clampf((since - SECOND_AT - 0.7) / 0.5, 0, 1)
	_line("Seven districts. Forty thousand names, handed back.", 290, 22, Color(0.9, 0.93, 1, shown))
	_line("Switch held the door. The lamp stays on.", 592, 19, Color(PINK, shown))
	game.draw_set_transform(Vector2.ZERO)

func _line(words: String, y: float, size: int, color: Color) -> void:
	var wide: float = game.font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	game.draw_rect(Rect2(640 - wide / 2 - 14, y - size, wide + 28, size + 9), Color("04050d", 0.72 * color.a))
	game.text_at(words, Vector2(640 - wide / 2, y), size, color)

## Falls onto the screen from very close, in whole pixel sizes, then keeps still.
func _word(words: String, at: float, size: int, y: float, face: Color, side: Color) -> void:
	var age := since - at if not still() else 99.0
	if age < 0: return
	var real := size
	if age < DROP: real = size + 20 * roundi((1 - age / DROP) * 6)
	var pen := Vector2(roundf(640 - PIXELS.width(words, real) / 2), y + (real - size) * 0.35)
	PIXELS.draw(game, pen, words, real, Color(face, clampf(age / DROP, 0.3, 1)), side, 3 if age >= DROP else 0, since, 0.0 if still() else (0.3 if age < 0.6 else 0.02), size)
	if age < 0.35 and age >= DROP and game.controls.flash_strength > 0:
		game.draw_rect(Rect2(0, y - size * 0.45, 1280, 6), Color(face, (0.35 - age) * 2 * game.controls.flash_strength))
