extends "res://global/tests/district_test.gd"
## Rules of Signal Ward's beams and the REGISTRAR fight.

func district_id() -> String: return "signal_ward"
func slot() -> int: return 2

func shots() -> Array:
	var list := [["kiosk", 560], ["beam", 2950], ["canopy", 5080], ["sealed", 7420], ["longscan", 18900], ["scangap", 24050]]
	for pose in ["scan", "run", "jump", "deep", "glitch", "down"]:
		list.append(["registrar-" + pose, func(at) -> void:
			at.armor = 4 if pose != "glitch" else 2
			at.pause = 0.0
			at.set_mode(pose if pose not in ["run", "jump"] else "stamp")
			at.mode_time = {"scan": 0.6, "run": 0.4, "jump": 0.4, "deep": 2.2, "glitch": 0.6, "down": 1.2}[pose]
			if pose in ["run", "jump"]:
				at.seen.assign([pose, "slide"])
				at.sent = 2
				at.copies.append({"x": game.x + 250, "move": pose, "hit": false})
				at.copies.append({"x": game.x + 440, "move": "slide", "hit": false})
		])
	return list

## Runs the boss up to a mode, untouched.
func reach(mode: String) -> void:
	enter(3)
	until(func() -> bool: return level.mode == mode)

func rules() -> void:
	enter(0)
	check(level.door_total() == 7 and level.strikes == 3 and level.mode == "away", "seven names, three stumbles and no REGISTRAR yet")
	check(game.entangle_ready(), "Hush starts with Entanglement ready")

	# Sweepers: slide or entangle, nothing else.
	for answer in ["stand", "slide", "jump", "phase"]:
		enter(0)
		game.obstacles.clear()
		var meet: float = level.sweepers[0].meet
		game.x = meet - 600
		if answer == "phase": game.entangle()
		until(func() -> bool:
			if answer == "jump" and meet - game.x < 100 and game.x < meet and game.grounded: game.jump_buffer = 0.14
			return game.x > meet + 160, answer == "slide")
		check((level.strikes == 3) == (answer in ["slide", "phase"]), "scan beam against %s" % answer)

	# The copy repeats the pose at the flash.
	for pose in ["run", "slide", "jump"]:
		reach("scan")
		until(func() -> bool:
			if pose == "jump" and level.mode_time > level.SCAN - 0.3 and game.grounded and level.mode == "scan": game.jump_buffer = 0.14
			return level.mode == "stamp", pose == "slide")
		check(level.seen == [pose], "the REGISTRAR copies a %s" % pose)

	# Copies: one safe answer each, for a short tap of the jump key as well.
	for move in ["run", "slide", "jump"]:
		for answer in ["stand", "slide", "jump", "tap"]:
			reach("scan")
			level.seen.assign([move])
			level.sent = 0
			level.set_mode("stamp")
			for frame in 200:
				var close: float = level.next_copy().get("x", INF) - game.x
				if answer in ["jump", "tap"] and close < 190 and close > 100 and game.grounded: game.jump_buffer = 0.14
				game.simulate(1.0 / 60, answer == "slide", false, answer == "tap")
				if level.mode == "hover": break
			var right: bool = answer == "slide" if move == "jump" else answer in ["jump", "tap"]
			# A well-timed high jump may sail over a copy in the air; that is fair.
			if move != "jump" or answer not in ["jump", "tap"]: check((level.strikes == 3) == right, "%s copy against %s" % [move, answer])

	# The deep scan: only an empty row hurts it.
	for ready in [true, false]:
		reach("scan")
		level.strikes = 2
		level.scans_left = 0
		level.pause = 0
		level.set_mode("hover")
		until(func() -> bool:
			if ready and level.mode_time > 2.2 and level.mode == "deep": game.entangle()
			return level.mode in ["glitch", "scan"])
		if ready: check(level.mode == "glitch" and level.armor == 3 and level.strikes == 3, "a blank row breaks armor and gives a stumble back")
		else: check(level.armor == 4 and level.strikes == 1 and level.scans_left == level.ROUNDS[0].scans - 1, "being read costs a stumble and the round repeats")

	# Pressed at the start of the scan it is over before the end, and it waits for the next chance.
	reach("scan")
	level.scans_left = 0
	level.pause = 0
	level.set_mode("hover")
	until(func() -> bool:
		if level.mode == "deep": game.entangle()
		return level.mode == "scan")
	check(level.armor == 4 and level.strikes == 2, "entangling too early does not hide Hush")
	var fair := true
	for frame in 4000:
		if level.mode == "deep":
			fair = game.entangle_wait <= level.DEEP_READY
			break
		level.strikes = 3
		game.simulate(1.0 / 60, true)
	check(level.mode == "deep" and fair, "the next deep scan waits until Hush can be ready")
	enter(3)
	level.armor = 2
	level._new_round(0.1)
	until(func() -> bool: return level.mode == "stamp")
	check(level.seen.size() == 2, "later rounds copy two moves in a row")
	enter(3)
	level.armor = 1
	level._blank_row()
	check(level.mode == "down" and not level.take_hit(), "a beaten REGISTRAR cannot hurt you")
	finish_last("the REGISTRAR")
