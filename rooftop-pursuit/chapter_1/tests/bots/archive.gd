extends RefCounted
## The shared bot reads covered rows from the course, as a player does from memory.

static func steer(game, level, input: Dictionary) -> void:
	if level.mode in ["warn", "strike"]:
		if level.attack == "high": input.duck = true
		elif level.mode == "warn" and level.mode_time > level.WARNING - 0.22 and game.grounded: input.jump = true
