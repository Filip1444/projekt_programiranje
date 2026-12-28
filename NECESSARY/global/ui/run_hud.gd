extends RefCounted
## Nothing sits over the city and nothing explains itself: status is in the bottom corners,
## and the top is only used by a boss's health and by names that come and go.

const PIXELS := preload("res://global/ui/pixel_text.gd")
const MUTED := Color("9bb2cb")
const DIM := Color("2c3d5a")
const PLATE := Color("070b19")
const HURT := Color("ff876b")
## Everything in the corners starts below this.
const CORNER := 640.0
const EDGE := 28.0
const SLOT := 178.0
const CARD := 2.6
const BAR := Rect2(340, 56, 600, 14)
var game: Node2D

# The name of the place, while it is shown.
var card_small := ""
var card_big := ""
var card_age := CARD
# The health bar follows the real value, so a hit can be seen leaving it.
var health := 0.0
var trail := 0.0
var health_key := ""
var bar_age := 0.0
## The bar under it, for a boss with two of them.
var lower := 0.0
var lower_trail := 0.0
# The objective jumps when it moves.
var objective := ""
var objective_age := 9.0

func _init(owner_game: Node2D) -> void: game = owner_game

func clear() -> void:
	card_age = CARD
	objective = ""
	health_key = ""

func title(small: String, big: String) -> void:
	card_small = small
	card_big = big
	card_age = 0.0

func titled() -> bool: return card_age < CARD

func advance(dt: float) -> void:
	card_age = minf(CARD, card_age + dt)
	objective_age += dt
	game.cues.watch()
	if not game.level.active or not game.district_course.shows_health(): return
	var bar: Array = game.district_course.armor_bar()
	var key := "%s%s" % [bar[0], bar[2]]
	if key != health_key:
		# A new fight, or a new form: it fills up first.
		health_key = key
		health = 0.0
		trail = 0.0
		lower = 0.0
		lower_trail = 0.0
		bar_age = 0.0
	if titled(): return
	bar_age += dt
	if bar_age < 0.7: health = minf(bar[1], bar[2] * bar_age / 0.7)
	else: health = bar[1]
	trail = maxf(health, trail - dt * bar[2] * 0.4) if bar_age > 0.7 else health
	var second: Dictionary = game.district_course.second_bar()
	if second.is_empty(): return
	lower = minf(second.now, second.most * bar_age / 0.7) if bar_age < 0.7 else float(second.now)
	lower_trail = maxf(lower, lower_trail - dt * second.most * 0.4) if bar_age > 0.7 else lower

func draw() -> void:
	if game.level.active: game.district_course.draw_status()
	else: _draw_run()
	_draw_card()
	_draw_notice()

# --- Corners -------------------------------------------------------------

## A plate that fills a bottom corner and is cut like the letters of the logo.
func plate(wide: float, right: bool, tint: Color) -> void:
	var points := PackedVector2Array([Vector2(0, CORNER), Vector2(wide, CORNER), Vector2(wide + 34, 720), Vector2(0, 720)])
	if right:
		for i in 4: points[i].x = 1280 - points[i].x
	game.draw_colored_polygon(points, Color(PLATE, 1.0 if game.controls.contrast else 0.86))
	game.draw_line(points[0], points[1], tint, 3)
	game.draw_line(points[1], points[2], Color(tint, 0.45), 2)

func words_right(words: String, y: float, size: int, color: Color) -> void:
	var real := roundi(size * game.controls.hud_size)
	game.hud_text(words, Vector2(1280 - EDGE - game.font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, real).x, y), size, color)

func _pip(at: Vector2, size: Vector2, color: Color) -> void:
	game.draw_colored_polygon(PackedVector2Array([at + Vector2(5, 0), at + Vector2(size.x + 5, 0), at + Vector2(size.x, size.y), at + Vector2(0, size.y)]), color)

## A plate of Parity's own porcelain, mended with gold. It stands in front of the next stumble
## and breaks instead of it. w: white, l: light, s: shade, g: gold, d: dark edge.
const PORCELAIN := [
	".dddddddddd.", "dllllwwwwwwd", "dlwwwwgwwwsd", "dlwwwggwwwsd", "dlwwwgwwwwsd", "dlggggwwwwsd",
	"dlgwwwggwwsd", "dlwwwwwggwsd", ".dlwwwwwgsd.", ".dlwwwwwgsd.", "..dlwwwssd..", "...dsssd...."]
const GLAZE := {"w": Color("e6f2f0"), "l": Color("ffffff"), "s": Color("a9c4c6"), "g": Color("f0b545"), "d": Color("24404a")}
const SHARDS := [["dwwd", ".wgs", "..d."], ["dww.", "dgws", ".dd."], [".dwd", "wwgs", "dsd."]]

func _pixels(rows: Array, at: Vector2, unit: float, tint: Color) -> void:
	for row in rows.size():
		var column := 0
		while column < rows[row].length():
			var kind: String = rows[row][column]
			var run := 1
			while column + run < rows[row].length() and rows[row][column + run] == kind: run += 1
			if kind != ".": game.draw_rect(Rect2(at + Vector2(column, row) * unit, Vector2(run, 1) * unit), GLAZE[kind] * tint)
			column += run

func shard(at: Vector2, kind: int, unit: float, alpha: float) -> void: _pixels(SHARDS[kind % 3], at - Vector2(2, 1.5) * unit, unit, Color(1, 1, 1, alpha))

func _draw_plating(left: int) -> void:
	var story = game.story
	var at := Vector2(EDGE + maxi(0, left - 1) * 38 - 1, 664)
	if story.plating:
		# It has just been put on, or somebody is only looking: now and then a light runs across it.
		_pixels(PORCELAIN, at, 3, Color.WHITE)
		var glint: float = fposmod(game.clock, 3.2) * 90 if game.motion_enabled else 99.0
		if glint < 30: game.draw_rect(Rect2(at + Vector2(3 + floorf(glint / 3) * 3, 3), Vector2(3, 21)), Color(1, 1, 1, 0.85))
	elif story.shell_age >= 0 and story.shell_age < story.SHELL:
		var part: float = story.shell_age / story.SHELL
		for k in 6:
			var way := Vector2.from_angle(k * TAU / 6 + 0.4)
			shard((at + Vector2(18, 18) + way * (8 + (44 * part if game.motion_enabled else 8.0)) + Vector2(0, 40 * part * part if game.motion_enabled else 0.0)).round(), k, 3, 1 - part * part)

## Stumbles left, and next to them the gun or Entanglement.
func draw_body(left: int, most: int) -> void:
	var more: bool = game.combat_mode or _has_entangle()
	var low := left <= 1
	plate(352 if more else 162, false, HURT if low else game.MINT)
	for i in most: _pip(Vector2(EDGE + i * 38, 670), Vector2(30, 26), (HURT if low else game.MINT) if i < left else DIM)
	if game.story.active: _draw_plating(left)
	if game.combat_mode: _draw_ammo()
	elif _has_entangle(): _draw_entangle(SLOT)

## Empty shells fill up again one by one while reloading.
func _draw_ammo() -> void:
	var gun = game.gunplay
	var loading: bool = gun.reload_timer > 0
	var full: int = int(gun.magazine * (1 - gun.reload_timer / gun.RELOAD_TIME)) if loading else gun.ammo
	if gun.shotgun():
		_draw_shells(full, loading)
		return
	for i in gun.magazine:
		var at := Vector2(SLOT + 8 + i * 20, 669)
		var tint := Color(1, 1, 1, 0.55 if loading else 1.0)
		game.draw_rect(Rect2(at + Vector2(3, 0), Vector2(6, 5)), Color("fff0a8") * tint if i < full else DIM)
		game.draw_rect(Rect2(at + Vector2(0, 5), Vector2(12, 16)), Color("ffc85c") * tint if i < full else DIM)
		game.draw_rect(Rect2(at + Vector2(0, 23), Vector2(12, 4)), Color("b8662f") * tint if i < full else DIM)
	if gun.loaded > 0: game.draw_rect(Rect2(SLOT + 4, 665, gun.magazine * 20, 35), Color(1, 1, 1, gun.loaded / gun.LOADED), false, 2)

## Cinder's are red and thick, with a brass end.
func _draw_shells(full: int, loading: bool) -> void:
	var gun = game.gunplay
	for i in gun.magazine:
		var at := Vector2(SLOT + 8 + i * 30, 669)
		var tint := Color(1, 1, 1, 0.55 if loading else 1.0)
		var there: bool = i < full
		game.draw_rect(Rect2(at, Vector2(20, 18)), Color("e8452c") * tint if there else DIM)
		game.draw_rect(Rect2(at + Vector2(0, 0), Vector2(20, 3)), Color("ff9a5c") * tint if there else DIM)
		game.draw_rect(Rect2(at + Vector2(13, 3), Vector2(3, 15)), Color("ff7a4a") * tint if there else DIM)
		game.draw_rect(Rect2(at + Vector2(0, 20), Vector2(20, 7)), Color("ffc85c") * tint if there else DIM)
	if gun.loaded > 0: game.draw_rect(Rect2(SLOT + 4, 665, gun.magazine * 30, 35), Color(1, 1, 1, gun.loaded / gun.LOADED), false, 2)

func _has_entangle() -> bool: return game.can_entangle() or game.entangled_time > 0

## Framed and full: ready. Two halves shrinking to the ends: in use. Grey: coming back.
func _draw_entangle(x: float) -> void:
	var active: bool = game.entangled_time > 0
	var ready: bool = game.entangle_ready()
	var glow: Color = game.MINT if active or ready else MUTED
	game.art.sprite(game, "entanglement", Rect2(x + 8, 660, 40, 40), Color.WHITE if active or ready else Color(0.5, 0.55, 0.7, 0.7))
	var part: float = game.entangled_time / game.ENTANGLED if active else 1.0 - game.entangle_wait / game.entangle_rest()
	var bar := Rect2(x + 58, 674, 96, 14)
	var wide := roundf(48 * clampf(part, 0, 1))
	game.draw_rect(bar, DIM)
	if active:
		# The two of them, coming back together.
		game.draw_rect(Rect2(bar.position, Vector2(wide, 14)), glow)
		game.draw_rect(Rect2(bar.end - Vector2(wide, 14), Vector2(wide, 14)), Color("b880ff"))
		return
	game.draw_rect(Rect2(bar.position, Vector2(wide * 2, 14)), glow)
	if ready: game.draw_rect(bar.grow(3), Color.WHITE, false, 2)

## What to collect, how much of it, and a bar. It jumps when there is one more.
func draw_objective(icon: Texture2D, value: String, part: float) -> void:
	var tint := Color("ffbe51")
	if value != objective:
		if not objective.is_empty(): objective_age = 0.0
		objective = value
	var pop := clampf(1 - objective_age / 0.35, 0, 1)
	plate(178, true, tint)
	if not value.is_empty(): words_right(value, 691 - (6 * pop if game.motion_enabled else 0.0), 28, tint.lerp(Color.WHITE, pop))
	if icon != null: game.draw_texture_rect(icon, Rect2(Vector2(1280 - EDGE - 142, 662 - (6 * pop if game.motion_enabled else 0.0)).round(), icon.get_size() * 2), false)
	var bar := Rect2(1280 - EDGE - 142, 702, 142, 5) if not value.is_empty() else Rect2(1280 - EDGE - 142, 674, 142, 16)
	game.draw_rect(bar, DIM)
	game.draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(part, 0, 1), bar.size.y)), tint)

func _draw_run() -> void:
	var color: Color = game.runner_color()
	plate(330, false, color)
	game.hud_text(str(int(game.progress.score)), Vector2(EDGE, 692), 32)
	game.hud_text("x%d" % game.progress.multiplier(), Vector2(SLOT, 684), 26, color)
	var duration: float = game.director.flow_time()
	game.draw_rect(Rect2(SLOT, 692, 130, 5), DIM)
	if game.progress.combo > 0: game.draw_rect(Rect2(SLOT, 692, 130 * game.progress.combo_time / duration, 5), color)
	if _has_entangle():
		plate(190, true, game.MINT)
		_draw_entangle(1090)
	elif _races():
		plate(210, true, MUTED)
	if _races(): words_right(game.ghost.pace_text(), 634 if _has_entangle() else 690, 15, MUTED)

func _races() -> bool:
	var ghost = game.ghost
	return ghost.enabled and not ghost.playback.is_empty() and game.clock >= ghost.playback.front().time and game.clock <= ghost.playback.back().time

# --- The top ----------------------------------------------------------------

func draw_health(name: String, color: Color, most: int, second: Dictionary = {}) -> void:
	if titled() or (health <= 0 and trail <= 0 and (second.is_empty() or lower_trail <= 0)): return
	var tint: Color = Color.WHITE if game.controls.contrast else color
	var drop := roundf(-60 * pow(1 - clampf(bar_age / 0.25, 0, 1), 2))
	var bar := BAR
	bar.position.y += drop
	PIXELS.draw(game, Vector2(bar.position.x, bar.position.y - 12), name, 40, Color("fff4ea"), Color("3d0a2c"), 1, bar_age, 0.0)
	_bar(bar, tint, health, trail, most)
	if second.is_empty(): return
	_bar(Rect2(bar.position + Vector2(0, bar.size.y + 12), bar.size), Color.WHITE if game.controls.contrast else second.color, lower, lower_trail, second.most)

func _bar(bar: Rect2, tint: Color, now: float, before: float, most: int) -> void:
	game.draw_rect(bar.grow(5), PLATE)
	game.draw_rect(bar.grow(5), Color(tint, 0.8), false, 2)
	game.draw_rect(bar, Color("241a33"))
	var one := bar.size.x / most
	game.draw_rect(Rect2(bar.position, Vector2(one * before, bar.size.y)), Color("fff0d8"))
	game.draw_rect(Rect2(bar.position, Vector2(one * now, bar.size.y)), tint)
	game.draw_rect(Rect2(bar.position, Vector2(one * now, 4)), tint.lightened(0.45))
	game.draw_rect(Rect2(bar.position + Vector2(0, bar.size.y - 4), Vector2(one * now, 4)), tint.darkened(0.3))
	for i in range(1, most): game.draw_rect(Rect2(roundf(bar.position.x + one * i) - 2, bar.position.y, 4, bar.size.y), PLATE)

## Where you are: it lands, tears for a moment, and is gone.
func _draw_card() -> void:
	if not titled() or card_big.is_empty(): return
	var shown := clampf(card_age / 0.12, 0, 1) * clampf((CARD - card_age) / 0.35, 0, 1)
	var wide := PIXELS.width(card_big, 60)
	var size := 60 if wide < 900 else 40
	wide = PIXELS.width(card_big, size)
	var tint: Color = game.runner_color()
	var slide := 0.0
	if game.motion_enabled: slide = roundf(-90 * pow(1 - clampf(card_age / 0.22, 0, 1), 3) + 90 * pow(1 - clampf((CARD - card_age) / 0.35, 0, 1), 3))
	var x := roundf(640 - wide / 2) + slide
	game.text_at(card_small, Vector2(640 - game.font.get_string_size(card_small, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x / 2 + 1, 71), 18, Color(PLATE, shown))
	game.text_at(card_small, Vector2(640 - game.font.get_string_size(card_small, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x / 2, 70), 18, Color(tint, shown))
	var tearing := 0.0
	if game.motion_enabled and (card_age < 0.5 or card_age > CARD - 0.35): tearing = 0.5
	PIXELS.draw(game, Vector2(x, 122), card_big, size, Color(1, 0.96, 0.92, shown), Color(PLATE, shown), 2, card_age, tearing)
	# The slash under the logo, drawn from left to right.
	var long := (wide + 60) * (1 - pow(1 - clampf((card_age - 0.1) / 0.3, 0, 1), 3))
	if long > 1:
		var from := Vector2(640 - wide / 2 - 30, 142)
		game.draw_colored_polygon(PackedVector2Array([from, from + Vector2(long, -5), from + Vector2(long - 6, -1), from + Vector2(4, 4)]), Color(tint, shown))

func _draw_notice() -> void:
	if game.notice_time <= 0 or game.grapple.active: return
	var size := roundi(20 * game.controls.hud_size)
	var wide: float = game.font.get_string_size(game.notice, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 44
	var alpha := minf(1, game.notice_time * 4)
	var y := 160.0 if titled() else 96.0
	var x := roundf(640 - wide / 2)
	game.draw_colored_polygon(PackedVector2Array([Vector2(x + 10, y), Vector2(x + wide + 10, y), Vector2(x + wide - 10, y + 36), Vector2(x - 10, y + 36)]), Color(PLATE, alpha * 0.9))
	game.draw_line(Vector2(x + 10, y), Vector2(x - 10, y + 36), Color(game.MINT, alpha), 4)
	game.text_at(game.notice, Vector2(x + 22, y + 25), size, Color(game.MINT, alpha))
