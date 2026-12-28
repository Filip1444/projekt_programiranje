extends RefCounted

## A jump clears the shield this long before it arrives, give or take a fifth of a second.
const OVER := 0.45

static func steer(game, level, input: Dictionary) -> void:
	# Shoot the locks in the second section, slide under the gates in the others.
	if level.section == 1:
		for gate in level.gates:
			if not gate.raised and gate.x > game.x and gate.x - game.x < 600: input.shoot = true
	if not level.in_boss(): return
	match level.mode:
		"volley": blows(game, level, input)
		"throw": shield(game, level, input, level.throws % 2 == 1)
		"order", "pull": input.duck = true
	# The cell: low, level or high, whichever lock is lit.
	match level.lit_lock():
		"run": input.shoot = game.grounded and not game.slide
		"slide":
			input.duck = true
			input.shoot = game.slide
		"jump":
			if game.grounded: input.jump = true
			input.shoot = absf(game.FLOOR - game.gunplay.gun_y() - 160) < 20
	if level.mode == "open" and level.mode_time > 0.2: input.shoot = true

## Down for the high ones, up for the low ones, and no notice of a feint.
static func blows(game, level, input: Dictionary) -> void:
	for k in level.volley.at.size():
		var to_go: float = level.volley.at[k] - level.mode_time
		if level.volley.lanes[k] == "high":
			if to_go < 0.3 and to_go > -level.STRIKE: input.duck = true
		elif to_go > 0 and to_go < (0.4 if level.volley.core else 0.24):
			input.duck = false
			if game.grounded: input.jump = true

static func shield(game, level, input: Dictionary, shoots: bool) -> void:
	for part in level.discs:
		var out: bool = part.state == "out"
		if not out and part.state != "back": continue
		var arrives: float = part.x / level.DISC_SPEED if out else -part.x / level.BACK_SPEED
		if arrives < -0.12: continue
		if (part.lane if out else part.back) == "high":
			if arrives < 0.36: input.duck = true
		elif arrives > 0.1 and arrives < OVER:
			input.duck = false
			if game.grounded: input.jump = true
		if out and shoots and part.lane == "low" and part.x > 120 and game.grounded and not game.slide: input.shoot = true
