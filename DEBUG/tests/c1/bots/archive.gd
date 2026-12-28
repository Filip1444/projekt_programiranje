extends RefCounted
## The shared bot reads covered rows from the course, as a player does from memory.

static func steer(game, level, input: Dictionary) -> void:
	if level.mode in ["warn", "strike"]:
		if level.attack == "high": input.duck = true
		elif level.mode == "warn" and level.mode_time > level.warning - 0.22 and game.grounded: input.jump = true
	if level.feed.is_empty() or not level.mode in ["feed", "hang"]: return
	for item in level.feed.items:
		var ahead: float = item.x - game.x
		if item.kind == "low" and ahead > 0 and ahead < level._closing() * 0.29 and game.grounded: input.jump = true
		if item.kind == "high" and ahead > -90 and ahead < 170: input.duck = true
