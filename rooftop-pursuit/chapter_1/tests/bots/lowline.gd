extends RefCounted

static func steer(game, level, input: Dictionary) -> void:
	if level.mode in ["warn", "strike"]:
		if level.attack == "high": input.duck = true
		elif level.mode == "warn" and level.mode_time > level.WARNING - 0.22 and game.grounded: input.jump = true
