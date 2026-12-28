extends RefCounted

static func steer(game, level, input: Dictionary) -> void:
	for wall in level.barricades:
		if not wall.broken and wall.x > game.x and game.gunplay.reaches(wall.x): input.shoot = true
	if not level.in_boss(): return
	if level.mode in ["warn", "strike"]:
		if level.attack == "high": input.duck = true
		elif level.mode == "warn" and level.mode_time > level.warning - 0.22 and game.grounded: input.jump = true
	# Fire on seeing the valve: the round needs half a second to get there.
	if level.mode == "intake": input.shoot = level.mode_time > level.INTAKE - level.VALVE_OUT + 0.12
	if not level.wave.is_empty() and not level.wave.hit and level.wave.x - game.x < 190 and level.wave.x - game.x > 60 and game.grounded: input.jump = true
	# A casting that glows: from the roof if it stands there, from a jump if it hangs.
	for casting in game.obstacles:
		if not casting.has("heat") or casting.heat <= 0.1 or casting.x < game.x + 60: continue
		if casting.skin == "slab": input.shoot = game.grounded and not game.slide
		else:
			if game.grounded and casting.heat > 0.75: input.jump = true
			input.shoot = game.FLOOR - game.gunplay.gun_y() > level.HEAD_ROOM + 12 and game.FLOOR - game.gunplay.gun_y() < level.HEAD_ROOM + 74
	if level.mode in ["tank", "open"] and level.mode_time > 0.2: input.shoot = true
