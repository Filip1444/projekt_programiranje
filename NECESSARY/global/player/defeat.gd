extends RefCounted
## The moment after the last stumble: the city stops, whoever is running goes down in their own
## way, and only then does the menu come. A press skips it.

const ART := preload("res://global/player/runner_art.gd")
## The menu comes this long after the runner has touched the ground.
const LASTS := 1.75
## A fall off the roof is over sooner: they are gone.
const GONE := 0.3
## Presses this early were still meant for the run.
const DEAF := 0.45
const SKID := 46.0
var game: Node2D
var age := -1.0
var landed := -1.0
var y := 0.0
var speed := 0.0
var bottomless := false
var ground := 0.0

func _init(owner_game: Node2D) -> void: game = owner_game

func begin() -> void:
	age = 0.0
	y = game.y
	speed = maxf(0, game.vy)
	ground = _ground()
	bottomless = ground == INF
	landed = 0.0 if not bottomless and y >= ground - 1 else -1.0
	game.controls.slide_latched = false
	if not game.motion_enabled: _finish()

## Where whoever stands or falls here ends up. INF if there is nothing below.
func _ground() -> float:
	var best := float(game.FLOOR) if game.has_roof(game.x) and game.y <= game.FLOOR + 30 else INF
	for platform in game.raised_platforms():
		if game.x >= platform.position.x and game.x <= platform.end.x and platform.position.y >= game.y - 2: best = minf(best, platform.position.y)
	return best

func _finish() -> void:
	age = 99.0
	landed = 99.0
	if not bottomless: y = ground

func clear() -> void: age = -1.0
## Somebody lies there, and the menu has not come yet.
func playing() -> bool: return shown() and game.motion_enabled and (age < GONE if bottomless else landed < LASTS)
func shown() -> bool: return age >= 0 and game.state in ["dead", "story_result"]

func update(dt: float) -> void:
	if not playing(): return
	age += dt
	if landed >= 0: landed += dt
	else:
		speed += game.GRAVITY * dt
		y += speed * dt
		if not bottomless and y >= ground:
			y = ground
			landed = 0.0
			game.play_sound("land")
	if not playing(): game.menu.refresh()

## True if this press only ended the scene.
func press() -> bool:
	if not playing(): return false
	if age > DEAF:
		_finish()
		game.menu.refresh()
	return true

func skid() -> float: return SKID * (1 - pow(1 - clampf(age / 0.5, 0, 1), 2)) if game.motion_enabled else 0.0
func place() -> Vector2: return Vector2(game.view_x + (0.0 if bottomless else skid()), y)
func pose() -> Array:
	if bottomless or (landed < 0 and game.motion_enabled): return ["hurt", 0]
	if not ART.MOVES.has("defeat"): return ["hurt", 1]
	return ["defeat", game.runner_art.defeat_frame(landed if game.motion_enabled else 99.0)]
