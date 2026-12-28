extends RefCounted

static func steer(game, level, input: Dictionary) -> void:
	if level.mode in ["warn", "strike", "lock"]:
		var left: float = (level.warning if level.mode == "warn" else level.LOCK) - level.mode_time
		if level.attack == "high": input.duck = true
		elif level.mode != "strike" and left < 0.22 and game.grounded: input.jump = true
