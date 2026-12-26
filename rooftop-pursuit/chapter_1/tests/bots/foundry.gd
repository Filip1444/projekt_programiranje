extends RefCounted

static func steer(game, level, input: Dictionary) -> void:
	for wall in level.barricades:
		if not wall.broken and wall.x > game.x and wall.x - game.x < 700: input.shoot = true
	if not level.in_boss(): return
	if level.mode in ["warn", "strike"]:
		if level.attack == "high": input.duck = true
		elif level.mode == "warn" and level.mode_time > level.WARNING - 0.22 and game.grounded: input.jump = true
	if level.mode in ["tank", "open"] and level.mode_time > 0.2: input.shoot = true
