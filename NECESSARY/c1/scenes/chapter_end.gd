extends RefCounted
## The title after the last scene: the relit city, and two words stamped over it.
## It has no other text. It goes on by itself, to the runners on their roof.

const PIXELS := preload("res://global/ui/pixel_text.gd")
const FIRST := "CHAPTER 1"
const SECOND := "COMPLETED"
const FIRST_AT := 0.5
const SECOND_AT := 1.25
const DROP := 0.16
const LEAVE_AT := 5.0
const LEAVE := 0.8
const GOLD := Color("ffd76a")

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
	if since >= LEAVE_AT + LEAVE: game.story.leave_end()

## An early press only brings the words down. The next one goes on.
func press() -> void:
	if since < SECOND_AT + DROP: since = SECOND_AT
	else: since = maxf(since, LEAVE_AT)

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
	game.draw_rect(Rect2(-10, 560, 1300, 170), Color("04050d", 0.72))
	_word(FIRST, FIRST_AT, 80, 320, Color("fff0d8"), Color("6b2a5e"))
	_word(SECOND, SECOND_AT, 120, 440, GOLD, Color("7a2a4e"))
	game.draw_set_transform(Vector2.ZERO)
	var gone := clampf((since - LEAVE_AT) / (LEAVE - 0.2), 0, 1)
	if gone > 0: game.draw_rect(Rect2(0, 0, 1280, 720), Color(0.01, 0.012, 0.03, gone))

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
