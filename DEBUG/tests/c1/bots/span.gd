extends RefCounted

static func steer(game, level, input: Dictionary) -> void:
	if level.mode in ["warn", "strike"]:
		if level.attack == "high": input.duck = true
		elif level.mode == "warn" and level.mode_time > level.wind - 0.22 and game.grounded: input.jump = true
	# The flat, from the front and from behind.
	var pass_: Dictionary = level.next_pass()
	if not pass_.is_empty():
		if pass_.lane == "high" and pass_.wait < 0.35: input.duck = true
		if pass_.lane == "low" and pass_.wait > 0 and pass_.wait < 0.4 and game.grounded: input.jump = true
	# The ring came to nothing: under the wall instead.
	if level.mode == "hoist" and level.hoist.open and absf(level.hoist.x - game.x) < 125: input.duck = true
