extends RefCounted

static func steer(game, level, input: Dictionary) -> void:
	# Shoot the locks in the second section, slide under the gates in the others.
	if level.section == 1:
		for gate in level.gates:
			if not gate.raised and gate.x > game.x and gate.x - game.x < 600: input.shoot = true
	if not level.in_boss(): return
	if level.mode in ["warn", "strike"]:
		if level.attack == "high": input.duck = true
		elif level.mode == "warn" and level.mode_time > level.WARNING - 0.22 and game.grounded: input.jump = true
	if level.mode in ["order", "pull"]: input.duck = true
	if level.mode == "open" and level.mode_time > 0.2: input.shoot = true
