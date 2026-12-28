extends RefCounted
## Plays any story chapter by reading the course ahead.

const DISTRICT := preload("res://global/story/district.gd")
const STEP := 1.0 / 60.0
var game

func _init(owner_game) -> void:
	game = owner_game
	# The same chance on every run, unless the test has chosen one.
	if DISTRICT.fixed_dice < 0: DISTRICT.fixed_dice = 7

func near(distance: float, low: float, high: float) -> bool: return distance > low and distance < high

func swing_gap(gap: Vector2) -> bool:
	for point in game.grapple.anchors:
		if point.drill and absf(gap.y - point.x - game.crossings.DECK_START) < 1: return true
	return false

## One frame of input: {jump, duck, hold, shoot, swing, phase}. District bots adjust it.
func read(level_bot = null) -> Dictionary:
	var jump := false
	var phase := false
	var duck := false
	var hold := true
	var shoot := false
	for route in game.routes:
		if near(game.x - route.start, 12, 36) and game.grounded and game.y > 500: jump = true
		if near(game.x - route.start, 365, 390) and game.grounded and game.y < 450: jump = true
	for obstacle in game.obstacles:
		var distance: float = obstacle.x - game.x
		if obstacle.kind == "crate" and near(distance, 80, 105) and game.grounded and game.y > 500: jump = true
		if obstacle.kind == "beam" and near(distance, -110, 115): duck = true
		if obstacle.get("sealed", false) and near(distance, 0, 140) and game.entangle_ready():
			duck = false
			phase = true
	if game.entangled_time > 0: duck = false
	for gap in game.gaps:
		if near(gap.x - game.x, 40, 65) and game.grounded and not swing_gap(gap): jump = true
	if game.district() != null:
		for at_x in game.district().pads:
			if near(at_x - game.x, 155, 175) and game.grounded and game.y > 500: jump = true
		for piece in game.district().pieces.list:
			var pieces = game.district().pieces
			match piece.kind:
				"collapse":
					for slab in piece.parts:
						if near(slab.x + slab.w - game.x, 35, 65) and game.grounded: jump = true
				"convoy":
					for part in piece.parts:
						var left: float = pieces.carrier_x(part)
						if near(left + part.w - game.x, 35, 65) and game.grounded: jump = true
						if part.bar and near(left + 190 - game.x, -15, 95) and game.grounded: duck = true
				"junction":
					if piece.up and near(game.x - piece.from, 30, 60) and game.grounded and game.y > 500: jump = true
				"lift":
					for part in piece.parts:
						if near(part.x + part.w - game.x, 35, 65) and game.grounded: jump = true
						if part.press and near(part.x + pieces.PRESS_AT + 94 - game.x, -15, 135) and game.grounded: duck = true
				"scan":
					for part in piece.parts:
						if game.x > part.from - 40 and game.x < part.to + 14: duck = true
		for target in game.gunplay.targets:
			if near(target.x - game.x, 0, 700): shoot = true
	var swing := false
	for point in game.grapple.anchors:
		if not point.used and near(point.x - game.x, 45, 210): swing = true
	if game.grapple.active: swing = not game.grapple.can_release
	var input := {"jump": jump, "duck": duck, "hold": hold, "shoot": shoot, "swing": swing, "phase": phase}
	if level_bot != null and game.district() != null: level_bot.steer(game, game.district(), input)
	if game.district() != null and game.district().last != null: load("res://../DEBUG/tests/c1/bots/third.gd").steer(game, game.district().last, input)
	return input

func press(input: Dictionary) -> void:
	if input.jump: game.jump_buffer = 0.14
	if input.phase: game.entangle()
	if input.shoot: game.gunplay.fire()
	elif game.combat_mode and game.gunplay.ammo < game.gunplay.magazine: game.gunplay.reload()
	game.simulate(STEP, input.duck, input.hold, false, input.swing)

func play(level_bot = null) -> void: press(read(level_bot))
