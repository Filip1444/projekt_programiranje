extends "res://../DEBUG/tests/global/district_test.gd"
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

## The press on the roof, played by the bot until `done`, then left alone for a moment.
func printed(armor: int, done: Callable, wait: float = 0.0) -> Callable:
	return func(at) -> void:
		var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
		at.armor = armor
		at._feed()
		for frame in 900:
			if done.call(at): break
			bot.play(load("res://../DEBUG/tests/c1/bots/archive.gd"))
		for frame in int(wait * 60): game.simulate(1.0 / 60, false)

func filed(armor: int, seconds: float) -> Callable:
	return func(at) -> void:
		game.motion_enabled = true
		at.armor = armor
		at._drawn().fed = true
		at.queue.clear()
		at._next()
		for step in int(seconds * 60): game.simulate(1.0 / 60, false)

func ending(seconds: float) -> Callable:
	return func(at) -> void:
		game.motion_enabled = true
		at.armor = 1
		at.set_mode("jam")
		for step in 40: game.simulate(1.0 / 60, false)
		at._jam()
		for step in int(seconds * 60): game.simulate(1.0 / 60, false)

func train(at_x: float) -> Callable:
	return func(_at) -> void:
		enter(0)
		game.motion_enabled = true
		game.clock = 3.1
		game.x = at_x
		game.simulate(0.001, false)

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
		["jam", pose("jam", "", 0.6)],
		["alive-signal", train(720)], ["alive-tube", train(13300)], ["alive-stacks", train(14300)], ["alive-tower", train(15180)], ["alive-stamp", train(25430)],
		["train-start", train(420)], ["train-short", train(1420)], ["train-mid", train(6300)], ["train-pad", train(3400)], ["train-engine", train(10280)],
		["feint", pose("feint", "high", 0.2)], ["feint-low", pose("feint", "low", 0.2)],
		["swap-shown", filed(2, 1.1)], ["swap", filed(2, 1.55)], ["swap-inked", filed(2, 2.6)], ["swap-row", filed(2, 4.0)], ["swap-four", filed(1, 1.5)],
		["print-bars", printed(3, func(at) -> bool: return at.feed.items.size() > 1 and at.feed.items[0].x < game.x + 330)],
		["print-high", printed(1, func(at) -> bool: return at.feed.items.any(func(item: Dictionary) -> bool: return item.kind == "high" and item.x < game.x + 200))],
		["print-wad", printed(3, func(at) -> bool: return at.feed.has("wad"), 0.2)],
		["choke", printed(3, func(at) -> bool: return at.mode == "choke", 0.1)], ["choke-late", printed(3, func(at) -> bool: return at.mode == "choke", 0.7)],
		["down-0", ending(0.3)], ["down-1", ending(0.95)], ["down-2", ending(1.3)], ["down-3", ending(1.6)], ["down-4", ending(2.05)], ["down-5", ending(2.7)]]

## Plays one blacked-out row with the shared bot, or without any input.
func play_row(dodge: bool) -> void:
	var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
	level.queue.clear()
	level._drawn().fed = true
	level._next()
	for frame in 1200:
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
			level.warning = 0.9
			level.set_mode("warn")
			until(func() -> bool:
				if answer == "jump" and level.mode == "warn" and level.mode_time > level.warning - 0.15 and game.grounded: game.jump_buffer = 0.14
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
	check(level.mode == "jam" and level.armor == 3 and level.strikes == 2, "a clean row jams the press and breaks armor, and no stumble comes back")
	enter(3)
	level.plan.row = ["low", "high"]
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
	var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
	for armor in [4, 3, 2, 1]:
		enter(3)
		level.armor = armor
		level.queue.clear()
		level._drawn().fed = true
		level._next()
		var paused := false
		var held := true
		for frame in 1200:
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

	moves()
	misfile()
	press()
	fights()
	enter(3)
	level.armor = 1
	play_row(true)
	check(level.mode == "down" and level.armor == 0 and not level.take_hit(), "a beaten REDACTOR cannot hurt you")
	finish_last("REDACTOR")

## Combinations and feints: what follows, how soon, and that each can be told and answered.
func moves() -> void:
	var asked := {}
	var least := INF
	for round_of in level.ROUNDS:
		check(round_of.warning >= 0.6 and level.LINKED >= 0.6, "never less than 0.6 s of warning")
		for list in round_of.attacks:
			for move in list: asked[move] = true
	least = level.STRIKE + level.LINK + level.LINKED - level.STRIKE
	check(least >= 0.75 and asked.size() > 8, "%.2f s between two blows of a combination, %d different moves" % [least, asked.size()])
	var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
	for move in asked:
		enter(3)
		level.armor = 1
		level._drawn()
		level.queue = [move]
		level._next()
		var seen: Array[String] = []
		for frame in 400:
			if level.mode == "hang": break
			if level.mode == "strike" and level.mode_time < 0.02: seen.append(level.attack)
			bot.play(load("res://../DEBUG/tests/c1/bots/archive.gd"))
		check(level.mode == "hang" and level.strikes == 3, "%s can be passed: %s" % [move, seen])
		if move.begins_with("~"):
			enter(3)
			level.armor = 1
			level.queue = [move]
			level._next()
			var shown: String = level.attack
			until(func() -> bool: return level.mode == "warn")
			check(level.strikes == 3 and shown != level.attack and level.attack == move.trim_prefix("~"), "%s reaches for the %s lane and hurts nobody there" % [move, shown])
	# The order is another one on another attempt.
	var orders := {}
	for number in 12:
		DISTRICT.fixed_dice = 100 + number
		enter(3)
		level.armor = 1
		level._plan(0.1)
		orders[str(level.queue) + str(level.plan.row) + str(level.plan.swap)] = true
	DISTRICT.fixed_dice = first_dice
	check(orders.size() > 8, "%d different rounds in twelve attempts" % orders.size())

func misfile() -> void:
	for armor in [2, 1]:
		enter(3)
		level.armor = armor
		level._drawn().fed = true
		level.queue.clear()
		level._next()
		var kinds := func() -> Array: return level.row.map(func(o: Dictionary) -> String: return o.kind)
		var places := func() -> Array: return level.row.map(func(o: Dictionary) -> float: return o.x)
		var before: Array = kinds.call()
		var nearest := INF
		var where: Array = places.call()
		while not level.plan.swapped:
			nearest = minf(nearest, level.row.map(func(o: Dictionary) -> float: return o.x - game.x).min())
			game.simulate(1.0 / 60, false)
		var after: Array = kinds.call()
		var one: int = level.plan.swap
		check(before != after and before[one] == after[one + 1] and before[one + 1] == after[one] and places.call() == where, "armor %d: two neighbours change places, on the sheet and on the roof: %s" % [armor, after])
		check(nearest > 940, "and none of them has been in sight before (%.0f px)" % nearest)
		var peeked := false
		for frame in 200:
			for obstacle in level.row:
				if obstacle.x - game.x < 930 and obstacle.x > game.x + 60 and not obstacle.get("covered", false): peeked = true
			game.simulate(1.0 / 60, false)
			level.strikes = 9
			if level.mode != "redact": break
		check(not peeked, "the folders come in shut")
		until(func() -> bool: return level.mode != "redact")
		check(level.mode == "hang" and level.armor == armor, "doing nothing breaks no armor")
		level.strikes = 3
		level.hurt_time = 0
		play_row(true)
		check(kinds.call() == after and level.armor == armor - 1, "the same change comes round again, and can be cleared")

## The paper feed: what hurts, what turns it against the press, and what happens when that is missed.
func press() -> void:
	var with = load("res://../DEBUG/tests/c1/bots/archive.gd")
	for armor in [3, 1]:
		var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
		enter(3)
		level.armor = armor
		level._feed()
		var sight := INF
		var coughs := 0
		for frame in 1500:
			if level.mode != "feed" or game.state != "running": break
			for item in level.feed.items:
				if not item.has("seen"):
					item["seen"] = true
					sight = minf(sight, (item.x - game.x) / level._closing())
			coughs = maxi(coughs, level.feed.stomps)
			bot.play(with)
		check(sight >= 0.95, "armor %d: everything it prints is in sight for %.2f s" % [armor, sight])
		check(level.mode == ("choke" if armor == 3 else "down") and level.armor == armor - 1 and level.strikes == 3 and coughs == level.ROUNDS[4 - armor].stomps - 1, "treading on %d folds sends the paper back and breaks armor" % level.ROUNDS[4 - armor].stomps)
	# Dodging everything but never coming down on a fold: no harm, no gain, and the row after all.
	enter(3)
	level.armor = 3
	level._feed()
	for frame in 1500:
		if level.mode != "feed": break
		level.aloft = false
		level.feed.items = level.feed.items.filter(func(item: Dictionary) -> bool: return item.kind == "fold")
		game.simulate(1.0 / 60, false)
	check(level.mode == "hang" and level.armor == 3 and level.strikes == 3, "running over a fold does nothing at all")
	level.queue.clear()
	level._next()
	check(level.mode == "redact", "and the row is filed after all")
	level.row[0].hit = true
	level._again()
	level.queue.clear()
	level._next()
	check(level.mode == "feed", "after a failed row the press comes down again")
	# One bar, one stumble. A jump over it comes down on the fold behind it.
	for jump in [false, true]:
		enter(3)
		level.armor = 3
		level._feed()
		level.feed.left = ["L"]
		until(func() -> bool:
			if jump and not level.feed.is_empty() and not level.feed.items.is_empty() and level.feed.items[0].x - game.x < 110 and game.grounded and level.mode == "feed": game.jump_buffer = 0.14
			return level.mode != "feed")
		check(level.mode == ("choke" if jump else "hang") and level.strikes == (3 if jump else 2), "a bar %s" % ("is jumped, right onto the fold" if jump else "that is not jumped costs one stumble"))
	# A high bar is slid under, and a jump does not clear it.
	for answer in ["slide", "stand", "jump"]:
		enter(3)
		level.armor = 3
		level._feed()
		level.feed.left = ["h"]
		until(func() -> bool:
			if answer == "jump" and not level.feed.is_empty() and not level.feed.items.is_empty() and level.feed.items[0].x - game.x < 180 and game.grounded: game.jump_buffer = 0.14
			return level.mode != "feed", answer == "slide")
		check(level.strikes == (3 if answer == "slide" else 2), "a hanging bar against %s" % answer)
	# A pause in the middle of it changes nothing.
	enter(3)
	level.armor = 3
	level._feed()
	for frame in 100: game.simulate(1.0 / 60, false)
	var was := str(level.feed)
	game.pause_run()
	for frame in 30: game.simulate(1.0 / 60, false)
	check(str(level.feed) == was, "a pause stops the paper")
	game.resume_run()
	# And every step of its end is drawn, with and without movement.
	for step in level.TRAIN:
		var joined: Array = level.cars.filter(func(car: Dictionary) -> bool: return is_same(car.set, step))
		var fits: bool = joined[0].x >= step[0] - 3 and joined[-1].x + joined[-1].wide <= step[1] + 3
		for i in joined.size() - 1: fits = fits and joined[i + 1].x - joined[i].x - joined[i].wide >= -1 and joined[i + 1].x - joined[i].x - joined[i].wide < 40
		check(fits, "%d cars between x%.0f and x%.0f" % [joined.size(), step[0], step[1]])
	var ends: Array = level.TRAIN.slice(1).map(func(step: Array) -> float: return step[0])
	# Every gap counts, also the ones that a climb or a crossing opens by itself.
	enter(0)
	var holes: Array = game.gaps.filter(func(gap: Vector2) -> bool: return gap.x < level.TRAIN_END)
	check(holes.map(func(gap: Vector2) -> float: return gap.y) == ends and holes.map(func(gap: Vector2) -> float: return gap.x) == level.TRAIN.slice(0, -1).map(func(step: Array) -> float: return step[1]), "the cars end where the gaps are: %s" % [holes])

## The whole fight, on six other attempts: how long it takes, and that it can be done unhurt.
func fights() -> void:
	var with = load("res://../DEBUG/tests/c1/bots/archive.gd")
	var times: Array[int] = []
	var clean := 0
	for number in 6:
		DISTRICT.fixed_dice = first_dice * 31 + number
		enter(3)
		var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
		var frames := 0
		while level.last == null and game.state == "running" and frames < 9000:
			bot.play(with)
			frames += 1
		times.append(frames / 60)
		if level.last != null and level.strikes == 3: clean += 1
	DISTRICT.fixed_dice = first_dice
	check(clean == 6 and times.min() >= 45 and times.max() <= 100, "%d of six fights unhurt, in %s seconds" % [clean, times])
