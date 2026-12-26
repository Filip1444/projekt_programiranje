extends RefCounted

static func steer(game, level, input: Dictionary) -> void:
	if not level.in_boss():
		# Slide under what the drones fire.
		for shot in game.gunplay.hostile_shots:
			if shot.x > game.x - 30 and shot.x - game.x < 220 and game.grounded and not input.jump: input.duck = true
		return
	# In the prediction the pink lane is real: do the other thing.
	for pair in [["warn", "strike", level.WARNING], ["guess", "answer", level.GUESS]]:
		if level.mode not in [pair[0], pair[1]]: continue
		if level.attack == "high": input.duck = level.mode == pair[1] or level.mode_time > pair[2] - 0.6
		elif level.mode == pair[0] and level.mode_time > pair[2] - 0.22 and game.grounded: input.jump = true
	if level.mode == "deep" and level.mode_time > level.DEEP - 1.2: input.phase = true
	if level.mode in ["tank", "ribs", "hand"] and level.mode_time > 0.2: input.shoot = true
	if level.mode == "finish" and level.mode_time > 1.4 or level.mode == "blow" and level.show.waited > 0.45: input.jump = true
