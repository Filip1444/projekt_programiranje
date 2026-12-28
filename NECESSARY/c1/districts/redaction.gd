extends RefCounted
## REDACTOR's move, also used by H.E.X.A: a case folder drops over an obstacle that was just shown.
## One size for every obstacle, so nothing on the outside tells what is inside.

const FOLDER := preload("res://c1/assets/districts/archive/folder.png")
const STAMPS := [
	preload("res://c1/assets/districts/archive/redacted.png"), preload("res://c1/assets/districts/archive/confidential.png"),
	preload("res://c1/assets/districts/archive/censored.png"), preload("res://c1/assets/districts/archive/encrypted.png")]
## It drops when its obstacle is this close, after at least 1.2 s in full view.
const COVER := 430.0
const FALL := 0.14
## The word lands on it a moment later.
const STAMPED := 0.24
const FADE := 0.35

static func middle(obstacle: Dictionary) -> float: return obstacle.x + (24.0 if obstacle.kind == "crate" else 47.0)

## The word depends only on the place and the folder before it, never on what is inside,
## and two in a row always differ.
static var last_word := 0
static func _word(at_x: float) -> int:
	last_word = (last_word + 1 + posmod(hash(int(at_x)), STAMPS.size() - 1)) % STAMPS.size()
	return last_word

## {from, to, obstacle, age, word, cover}: age below zero means the folder has not dropped yet.
## It drops `cover` before the runner. More than a screen: it comes in shut.
static func add(bars: Array[Dictionary], obstacle: Dictionary, cover: float = COVER) -> void:
	var half := FOLDER.get_width() / 2.0
	bars.append({"from": middle(obstacle) - half, "to": middle(obstacle) + half, "obstacle": obstacle, "age": -1.0, "word": _word(obstacle.x), "cover": cover})

static func update(game: Node2D, bars: Array[Dictionary], dt: float) -> void:
	for bar in bars:
		if bar.age < 0:
			if bar.obstacle.x - game.x <= bar.get("cover", COVER):
				bar.age = 0.0
				game.play_sound("land")
			continue
		if bar.age < STAMPED and bar.age + dt >= STAMPED: game.play_sound("click")
		bar.age += dt
		# It opens once the runner is through, so a mistake can be understood.
		if not bar.has("torn") and (bar.obstacle.hit or game.x > middle(bar.obstacle) + 30): tear(bar)
		# With hazard outlines on, the folder stays see-through instead.
		bar.obstacle["covered"] = bar.age >= FALL and not bar.has("torn") and not game.controls.contrast

static func tear(bar: Dictionary) -> void:
	if bar.age < 0 or bar.has("torn"): return
	bar["torn"] = bar.age
	bar.obstacle["covered"] = false

static func draw(game: Node2D, bars: Array[Dictionary], camera: float) -> void:
	var size := FOLDER.get_size()
	for bar in bars:
		if bar.age < 0 or bar.from - camera > 1280 or bar.to - camera < 0: continue
		var fade := 1.0 if not bar.has("torn") else clampf(1.0 - (bar.age - bar.torn) / FADE, 0, 1)
		if fade <= 0: continue
		var left := 1.0 - clampf(bar.age / FALL, 0, 1)
		var at := Vector2(bar.from - camera, game.FLOOR - size.y + 2 - 480 * left * left - 26 * (1 - fade)).round()
		var tint := Color(1, 1, 1, (0.4 if game.controls.contrast else 1.0) * fade)
		game.draw_texture(FOLDER, at, tint)
		if bar.age < STAMPED - 0.06: continue
		var press := 1.0 + 0.5 * clampf((STAMPED - bar.age) / 0.06, 0, 1)
		var stamp: Texture2D = STAMPS[bar.word]
		var word := stamp.get_size() * press
		game.draw_texture_rect(stamp, Rect2((at + Vector2(size.x / 2, 104) - word / 2).round(), word), false, tint)
