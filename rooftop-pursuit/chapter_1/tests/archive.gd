extends "res://global/tests/district_test.gd"
## Rules of the Archive: redaction, the packet and the REDACTOR fight.

func district_id() -> String: return "archive"
func slot() -> int: return 4

func pose(mode: String, attack: String, time: float) -> Callable:
	return func(at) -> void:
		game.motion_enabled = false
		at.attack = attack
		at.set_mode(mode)
		at.mode_time = time
		at.at = at._place_for(mode)

func shots() -> Array:
	return [["trackup", 4150], ["trackstay", 5300], ["papers", 3560], ["packet", 9900], ["sealed", 14300], ["tower", 15330], ["shown", 22820],
		["bars", func(_at) -> void:
			enter(2)
			game.obstacles = game.obstacles.filter(func(o: Dictionary) -> bool: return o.x > 24500)
			game.gaps.clear()
			game.x = 24430
			for step in 24: game.simulate(1.0 / 60, false)],
		["warn-cut", pose("warn", "high", 0.5)], ["cut", pose("strike", "high", 0.12)], ["warn-roll", pose("warn", "low", 0.7)], ["roll", pose("strike", "low", 0.09)],
		["row", func(at) -> void:
			at.armor = 2
			at.queue.clear()
			at._next()
			for step in 60: game.simulate(1.0 / 60, false)],
		["filed", func(at) -> void:
			at.armor = 3
			at.queue.clear()
			at._next()
			for step in 128: game.simulate(1.0 / 60, false)],
		["train", func(_at) -> void:
			enter(0)
			game.motion_enabled = true
			game.clock = 3.1
			game.x = 4000
			game.simulate(0.001, false)],
		["jam", pose("jam", "", 0.6)], ["down", pose("down", "", 0.9)]]

## Plays one blacked-out row with the shared bot, or without any input.
func play_row(dodge: bool) -> void:
	var bot = load("res://global/tests/story_bot.gd").new(game)
	level.queue.clear()
	level._next()
	for frame in 900:
		if level.mode != "redact" or game.state != "running": return
		if dodge: bot.press(bot.read())
		else: game.simulate(1.0 / 60, false)

func rules() -> void:
	enter(0)
	check(level.door_total() == 7 and level.strikes == 3 and level.mode == "away", "seven files, three stumbles and no REDACTOR yet")
	game.x = 10150
	game.obstacles.clear()
	until(func() -> bool: return level.packet_x == INF, false, 60)
	check(level.packet_x == INF, "the packet is won back at the end of the freight")

	# Every covered obstacle is in full view for 1.2 s, and the arrow comes in time.
	enter(2)
	var shown := {}
	var least := INF
	var covered := 0
	var frames := 0
	var words: Array[int] = []
	while game.x < 32900 and frames < 4000:
		frames += 1
		level.strikes = 3
		game.gaps.clear()
		game.y = game.FLOOR
		game.simulate(1.0 / 60, false)
		for bar in level.bars:
			var obstacle: Dictionary = bar.obstacle
			var wide := 48 if obstacle.kind == "crate" else 94
			if not shown.has(obstacle.x): shown[obstacle.x] = 0.0
			if bar.age < 0 and obstacle.x + wide - game.x + 340 <= 1280: shown[obstacle.x] += 1.0 / 60
			elif bar.age >= 0 and not bar.has("counted"):
				bar["counted"] = true
				covered += 1
				words.append(bar.word)
				least = minf(least, shown[obstacle.x])
				if bar.from > obstacle.x or bar.to < obstacle.x + wide: check(false, "a folder covers its whole obstacle")
	check(covered == 11 and least >= 1.18, "%d covered obstacles, each shown for at least %.2f s" % [covered, least])
	var used := {}
	for word in words: used[word] = true
	check(used.size() == 4 and range(1, words.size()).all(func(i: int) -> bool: return words[i] != words[i - 1]), "all four stamps turn up and never twice in a row: %s" % [words])
	var alike := true
	for at_x in range(20000, 33000, 90):
		var low: Array[Dictionary] = []
		var high: Array[Dictionary] = []
		level.REDACTION.last_word = 0
		level.REDACTION.add(low, {"x": float(at_x), "kind": "crate"})
		level.REDACTION.last_word = 0
		level.REDACTION.add(high, {"x": float(at_x), "kind": "beam"})
		alike = alike and low[0].word == high[0].word
	check(alike, "the word never tells what is inside")
	check(level.REMEMBER / 345.0 > 0.7, "Dispatch's arrow leaves time to act")

	# Shears and roller: one safe answer each.
	for lane in ["high", "low"]:
		for answer in ["stand", "slide", "jump"]:
			enter(3)
			level.attack = lane
			level.queue.clear()
			level.set_mode("warn")
			until(func() -> bool:
				if answer == "jump" and level.mode == "warn" and level.mode_time > level.WARNING - 0.15 and game.grounded: game.jump_buffer = 0.14
				return level.mode == "hang", answer == "slide")
			var safe: bool = level.strikes == 3
			if lane == "high" and answer != "jump": check(safe == (answer == "slide"), "shears against %s" % answer)
			if lane == "low": check(safe == (answer == "jump"), "roller against %s" % answer)

	# The stamp is jumped.
	for jump in [true, false]:
		enter(3)
		level.queue = ["stamp"]
		level._next()
		var stamp: Dictionary = game.obstacles[-1]
		until(func() -> bool:
			if jump and stamp.x - game.x < 95 and stamp.x > game.x and game.grounded: game.jump_buffer = 0.14
			return level.mode == "hang")
		check(stamp.hit != jump and level.strikes == (3 if jump else 2), "the stamp %s" % ("is jumped" if jump else "catches a runner who does nothing"))

	# Rows: only a clean one jams the press.
	enter(3)
	level.strikes = 2
	play_row(true)
	check(level.mode == "jam" and level.armor == 3 and level.strikes == 3, "a clean row jams the press, breaks armor and gives a stumble back")
	enter(3)
	play_row(false)
	check(level.mode == "hang" and level.armor == 4 and level.strikes < 3, "a hit in the row breaks no armor")
	check(not level.missed.is_empty() and level.missed.all(func(i: int) -> bool: return level.row[i].hit), "the sheet knows which places caught the runner")
	level.mode_time = level.AGAIN
	game.simulate(1.0 / 60, false)
	check(level.mode != "hang" and level.missed.is_empty(), "and it is gone once the next attack starts")
	var kinds := func() -> Array: return level.row.map(func(o: Dictionary) -> String: return o.kind)
	var before: Array = kinds.call()
	level.queue.clear()
	level._next()
	check(level.mode == "redact" and level.missed.is_empty() and kinds.call() == before and level.row[0].x > game.x + 900, "the same row comes round again")

	# Every plate: only the last place wrong, a pause while it is covered, then a clean try.
	var bot = load("res://global/tests/story_bot.gd").new(game)
	for armor in [4, 3, 2, 1]:
		enter(3)
		level.armor = armor
		level.queue.clear()
		level._next()
		var paused := false
		var held := true
		for frame in 900:
			if level.mode != "redact" or game.state != "running": break
			if not paused and level.row[-1].get("covered", false):
				paused = true
				var was: Array = [game.x, level.mode_time, level.bars.map(func(bar: Dictionary) -> float: return bar.age)]
				game.pause_run()
				for wait in 30: game.simulate(1.0 / 60, false)
				held = was == [game.x, level.mode_time, level.bars.map(func(bar: Dictionary) -> float: return bar.age)] and level.row[-1].get("covered", false)
				game.resume_run()
			if level.row[-1].x - game.x > 200: bot.press(bot.read())
			else: game.simulate(1.0 / 60, false)
		check(paused and held and level.armor == armor and level.missed == ([level.row.size() - 1] as Array[int]), "plate %d: a pause changes nothing, and only the last place is marked: %s" % [5 - armor, level.missed])
		play_row(true)
		check(level.armor == armor - 1, "and the next try can be clean")

	enter(3)
	level.armor = 1
	play_row(true)
	check(level.mode == "down" and level.armor == 0 and not level.take_hit(), "a beaten REDACTOR cannot hurt you")
	finish_last("REDACTOR")
