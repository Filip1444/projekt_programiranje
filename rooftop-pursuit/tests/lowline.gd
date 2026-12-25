extends "res://tests/district_test.gd"
## Rules of the Lowline course and the TRACE fight.

func district_id() -> String: return "lowline"
func slot() -> int: return 0

func shots() -> Array:
	var list := [["stall", 900], ["awning", 3600], ["gates", 14700], ["flood", 18700], ["patrol", 16850], ["tower", 21150], ["drop", 28000]]
	for pose in [["warn", "high"], ["strike", "low"], ["charge", ""], ["crash", ""]]:
		list.append(["trace-" + pose[0], func(at) -> void:
			at.mode = pose[0]
			at.attack = pose[1]
			at.mode_time = 0.15
			at.distance = at.REST if pose[0] in ["warn", "crash"] else at.CLOSE
			at.height = 62.0 if pose[1] == "low" else 105.0
			if pose[0] == "charge": game.x = at.trap.x - 260])
	return list

func rules() -> void:
	enter(0)
	check(level.door_total() == 7 and level.strikes == 3 and level.mode == "away", "seven parcels, three stumbles and no TRACE yet")
	# Bounce, from any part of the awning, clears the tower behind it.
	var clears := true
	for part in [15.0, 45.0, 75.0, 105.0, 135.0]:
		enter(1)
		var at_x: float = level.towers[0].x - level.TOWER_AFTER
		game.obstacles.clear()
		game.gaps.clear()
		game.x = at_x + part - 6
		game.y = game.FLOOR - level.PAD.y - 4
		game.vy = 60
		game.grounded = false
		until(func() -> bool: return game.x > at_x + 420)
		if level.towers[0].hit: clears = false
	check(clears, "a bounce from anywhere on the awning clears the tower")

	enter(0)
	var from: float = game.x
	game.take_hit("TEST", 55, 0.55)
	check(level.strikes == 2 and is_equal_approx(game.stumble, level.STUMBLE) and game.state == "running", "a stumble is short for Vesper and does not end the run")
	game.take_hit("TEST", 55, 0.55)
	check(level.strikes == 2, "one mistake cannot count twice")
	for hit in 2:
		level.hurt_time = 0
		game.take_hit("TEST", 55, 0.55)
	game.simulate(1.0 / 60, false)
	check(game.state == "story_result" and game.story.title == "THE PATROL CAUGHT YOU" and game.x < from + 50, "the third stumble ends the attempt")

	# Claws: one safe answer each.
	for lane in ["high", "low"]:
		for answer in ["stand", "slide", "jump"]:
			enter(3)
			game.obstacles.clear()
			level.attack = lane
			level.distance = level.REST
			level.set_mode("warn")
			until(func() -> bool:
				if answer == "jump" and level.mode == "warn" and level.mode_time > level.WARNING - 0.15 and game.grounded: game.jump_buffer = 0.14
				return level.mode == "hover", answer == "slide")
			var safe: bool = level.strikes == 3
			if lane == "high" and answer != "jump": check(safe == (answer == "slide"), "high claw against %s" % answer)
			if lane == "low": check(safe == (answer == "jump"), "low claw against %s" % answer)

	# Traps: only a clean pass hurts TRACE.
	for clean in [true, false]:
		enter(3)
		level.attacks.clear()
		game.x = level.trap.x - 700
		until(func() -> bool: return level.mode in ["crash", "dodge"], clean)
		if clean: check(level.mode == "crash" and level.armor == 4 and level.strikes == 3, "sliding under the sign makes TRACE crash into it")
		else:
			check(level.mode == "dodge" and level.armor == 5 and level.strikes == 2, "hitting the sign saves TRACE")
			until(func() -> bool: return level.mode == "hover")
			check(level.trap_name() == "sign" and level.trap.x > game.x + 1000, "the same trap comes round again")
	# TRACE has the left of the screen, Vesper the place where bosses usually are.
	enter(3)
	check(game.view_x == level.PREY, "from the checkpoint, the fight opens in its own framing")
	game.view_x = game.VIEW
	var backwards := false
	var camera: float = game.x - game.view_x
	var worst := 1280.0
	until(func() -> bool:
		backwards = backwards or game.x - game.view_x < camera
		camera = game.x - game.view_x
		if game.view_x == level.PREY: worst = minf(worst, game.view_x - level.distance)
		return level.trap.x < game.x + 80)
	check(game.view_x == level.PREY and not backwards, "the picture moves over without the city running backwards")
	check(worst > 200, "TRACE stays in the picture (%d)" % worst)
	enter(3)
	game.obstacles.clear()
	level.trap = level.add_obstacle(game.x + 700, "sign")
	check(level.incoming().get("up", true) == false, "what is still off the edge is announced")
	level.trap.x = game.x + 300
	check(level.incoming().is_empty(), "and not once it can be seen")
	level.armor = 1
	level._crash()
	check(level.mode == "down" and not level.take_hit(), "a beaten TRACE cannot hurt you")
	finish_last("TRACE")
