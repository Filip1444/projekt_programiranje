extends "res://../DEBUG/tests/global/district_test.gd"
## Rules of the Blackout course, the fight with HEXA, and the ending.

var answered := -1.0
var votes_then := 0

func district_id() -> String: return "blackout"
func slot() -> int: return 6
## The finale also walks through six other districts.
func longest() -> float: return 430.0

func shots() -> Array:
	var list := [["rubble", 1050], ["mattress", 2800], ["anchor", 7000], ["hush", 12650], ["cinder", 16950], ["shard", 23350]]
	for pose in [[12, "warn", "high"], [11, "strike", "high"], [10, "deep", ""], [9, "strike", "low"], [9, "tank", ""], [7, "ribs", ""],
		[6, "hang", ""], [6, "warn", "high"], [6, "strike", "high"], [6, "warn", "low"], [6, "strike", "low"], [5, "hand", ""], [4, "hurt", ""], [3, "warn", "low"], [2, "strike", "high"], [1, "warn", "high"]]:
		list.append(["%s-%d" % [pose[1], pose[0]], func(_at) -> void: stage(pose[0], pose[1], pose[2])])
	list.append(["lure", func(_at) -> void:
		chance(12)
		until(func() -> bool: return level.mode_time > 1.9)])
	for shot in [["lock", 0.95, 3], ["swing", 1.05, 3], ["swing", 1.36, 4], ["rain", 0.75, 4], ["rain", 1.6, 4], ["hold", 1.0, 4]]: list.append(["own-%s-%.2f" % [shot[0], shot[1]], func(_at) -> void:
		own(shot[0], shot[2])
		var clock := [0.0]
		until(func() -> bool:
			clock[0] += 1.0 / 60
			return clock[0] > shot[1])])
	list.append(["shock", func(_at) -> void:
		chance(12)
		until(func() -> bool:
			var pad: float = level.trap.x - level.TOWER_AFTER
			jump_when(pad - game.x < 170 and pad > game.x)
			return level.mode == "shock" and level.mode_time > 0.3)])
	list.append(["hook", func(_at) -> void:
		chance(11)
		until(func() -> bool: return level.mode_time > 1.2)])
	list.append(["row", func(_at) -> void:
		chance(8)
		until(func() -> bool: return level.mode_time > 1.75)])
	for scene in [["lowline", 700], ["lowline", 1650], ["span", 420], ["foundry", 900], ["signal_ward", 300], ["skybridge", 560], ["archive", 160], ["span", -560]]:
		list.append(["recall-%s%d" % scene, func(_at) -> void:
			enter(4)
			level._forget()
			level.recalls.clear()
			level._recall(scene[0])
			var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
			var steer = load("res://../DEBUG/tests/c1/bots/blackout.gd")
			while level.recalling() and game.x < level.recall.from + scene[1]: bot.play(steer)])
	list.append(["guess", func(at) -> void:
		at.answers.assign(["jump", "slide", "slide", "jump", "slide"])
		at.second = true
		at.armor = 4
		at.become("tether", true)
		at._guess()
		at.at = Vector2(960, 318)
		at.mode_time = 0.9])
	for time in [0.5, 1.6, 2.6, 3.6, 4.6, 5.3]: list.append(["change-%.1f" % time, func(_at) -> void:
		stage(7, "hang", "")
		level.armor = level.SECOND
		level._change()
		until(func() -> bool: return level.mode_time > time)])
	for time in [0.62, 0.8, 1.7, 3.2, 4.4, 4.95, 5.2, 5.6, 6.6]: list.append(["intro-%.2f" % time, func(_at) -> void:
		intro()
		until(func() -> bool: return level.mode_time > time)])
	for moment in [["vote", 6.0], ["finish", 1.0], ["blow", 0.3], ["blow", 0.66], ["blow", 1.35], ["blow", 2.86], ["blow", 4.7], ["blow", 4.99], ["blow", 5.25], ["blow", 6.5], ["blow", 7.5], ["blow", 8.6], ["down", 0.8], ["door", 1.0], ["door", 2.7], ["out", 2.0], ["out", 3.7], ["out", 4.6], ["out", 5.5], ["out", 7.15], ["out", 9.7]]:
		list.append(["%s-%.1f" % moment, func(_at) -> void:
			vote()
			until(func() -> bool:
				if level.mode == moment[0] and level.mode_time > moment[1]: return true
				if level.last != null: level.objective_done()  # The relay has its own pictures.
				jump_when(level.mode == "blow" and level.show.waited > 0.2)
				return false, false, 4000)])
	return list

## Poses HEXA with some armor left.
func stage(armor: int, mode: String, attack: String, time: float = -1.0) -> void:
	level.armor = armor
	level.second = armor <= level.SECOND
	level.become(level._plan().shape, true)
	level.attack = attack
	level.at = level._place_for(mode)
	level.set_mode(mode)
	level.mode_time = time if time >= 0 else (0.12 if mode == "strike" else 0.6)
	level.hand = level._hand_place()

## Skips the places it remembers, for tests of the rounds themselves.
func forget() -> void:
	level._forget()
	level.recalls.clear()
	level.recalled = level.armor

## Starts the chance of the round with this much armor.
func chance(armor: int) -> void:
	enter(3)
	level.armor = armor
	level._round(0)
	level.queue.clear()
	level._next()

## One of the moves H.E.X.A has taken over, by itself.
func own(kind: String, form: int) -> void:
	enter(form)
	forget()
	level.queue = [kind]
	level._next()

func play_out(clever: bool) -> void:
	var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
	var steer = load("res://../DEBUG/tests/c1/bots/blackout.gd")
	for frame in 900:
		if level.mode == "hang" or game.state != "running": return
		if clever: bot.play(steer)
		else: game.simulate(1.0 / 60, false)

func prediction(last: String, armor: int = 4) -> void:
	enter(4)
	level.armor = armor
	forget()
	level._round(0)
	level.answers.assign([last])
	level._guess()

func vote() -> void:
	enter(4)
	level.armor = 1
	forget()
	level._round(0)
	level.queue.clear()
	level._next()

## Plays the second phase up to its first prediction, and says how long the lesson was on the screen.
func hear(from_change: bool) -> Dictionary:
	if from_change:
		chance(7)
		until(func() -> bool:
			game.gunplay.fire()
			return level.mode == "change")
	else: enter(4)
	var heard := {"times": 0, "seconds": 0.0, "quiet": 0.0, "speech": 0.0}
	var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
	var steer = load("res://../DEBUG/tests/c1/bots/blackout.gd")
	var before := ""
	for frame in 6000:
		if game.state != "running" or level.mode == "guess": break
		bot.play(steer)
		var words: String = game.radio.message if game.radio.remaining > 0 and not level.hides_hud() else ""
		if "It knows what you did last." in words:
			heard.seconds += 1.0 / 60
			if level.mode == "hang": heard.quiet += 1.0 / 60
			if words != before: heard.times += 1
		if "Six sides were never" in words: heard.speech += 1.0 / 60
		before = words
	return heard

## Both ways into the second phase explain the prediction before it is needed.
func lesson() -> void:
	for from_change in [true, false]:
		var heard := hear(from_change)
		var way := "after the sixth side" if from_change else "from the second checkpoint"
		check(level.mode == "guess" and heard.times == 1 and heard.seconds > 4.4 and heard.quiet > 2.5, "%s, the prediction is explained once, in the quiet before it: %s" % [way, heard])
		if from_change: check(heard.speech > 4.4, "and HEXA finishes its own line first")
		# The same answer again: stay on the ground or duck, whichever it expects.
		var armor: int = level.armor
		var duck: bool = level.expected == "slide"
		for frame in 600:
			if level.mode == "hang": break
			if not duck: jump_when(level.mode == "guess" and level.mode_time > 1.2)
			game.simulate(1.0 / 60, duck)
		check(level.mode == "hang" and level.guess_failed and level.armor == armor, "doing the expected thing fails")
		game.radio.clear()
		var again := 0
		for frame in 900:
			if level.mode == "guess": break
			game.simulate(1.0 / 60, false)
			if "It knows" in game.radio.message: again += 1
		check(level.mode == "guess" and again == 0, "and the next try comes without the speech: %s, %d" % [level.mode, again])
	# Whenever it expects a jump, no jump gets past it.
	var got_past := 0
	for step in 14:
		prediction("jump")
		var jumped := false
		for frame in 200:
			if level.mode not in ["guess", "answer"]: break
			if not jumped and level.mode_time > 1.0 + step * 0.03:
				game.jump_buffer = 0.14
				jumped = true
			game.simulate(1.0 / 60, false, true, true)
		if not level.guess_failed: got_past += 1
	check(got_past == 0, "a jump it expected never counts as a surprise (%d of 14 did)" % got_past)
	enter(7)
	for frame in 600: game.simulate(1.0 / 60, false)
	check("It knows" not in game.radio.message, "and the relay never brings it up")
	# Two in a row: the first stays visible, and a failure takes it back.
	prediction("jump", level.LAST_GUESS)
	check(not level.cracked(), "HEXA starts the last pair whole")
	until(func() -> bool: return level.surprised, true)
	check(level.cracked() and level.mode == "guess", "the first surprise leaves a crack")
	until(func() -> bool: return level.mode == "hang", true)
	check(not level.cracked() and level.mend > 0, "and the same answer again closes it in plain sight")
	# With nothing remembered it still bets on something, and shows what.
	enter(4)
	forget()
	level.answers.clear()
	level._guess()
	check(level.expected == "slide" and level.attack == "low", "an empty memory expects a slide")

## Runs into the fight as a player does.
func intro() -> void:
	enter(2)
	game.x = level.sections[3] + 1
	level._reach(3)

func door() -> void:
	vote()
	until(func() -> bool:
		if level.last != null: level.objective_done()  # The relay has its own checks.
		return level.mode == "door", false, 5000)

func jump_when(ready: bool) -> void:
	if ready and game.grounded: game.jump_buffer = 0.14

func rules() -> void:
	enter(0)
	check(level.door_total() == 7 and level.boss_armor == 12 and level.strikes == 3, "seven lights, three stumbles, six sides and six pieces of armor")
	var seen := {}
	for item in level.course:
		if item[1] == "shape": seen[item[2]] = true
	check(seen.size() == 5, "every runner is borrowed on the way")
	check(level.runner() == "switch" and not game.combat_mode, "it starts as Switch, unarmed")
	until(func() -> bool:
		jump_when(false)
		return game.x > 1000)
	check(level.runner() == "vesper", "and turns into Vesper first")
	level.become("cinder")
	check(level.runner() == "cinder" and game.story.runner() == "cinder" and game.combat_mode and level.armed, "Cinder brings a gun")
	level.become("tether")
	check(not game.combat_mode and not level.armed, "Tether puts it away")
	enter(1)
	check(level.runner() == "tether", "a checkpoint remembers the shape")

	# Every side has a high and a low attack, one safe answer each.
	for armor in range(12, 6, -1):
		var right := true
		for lane in ["high", "low"]:
			for answer in ["stand", "slide", "jump"]:
				enter(3)
				level.armor = armor
				level.become(level.ROUNDS[12 - armor].shape, true)
				level.attack = lane
				level.set_mode("warn")
				until(func() -> bool:
					jump_when(answer == "jump" and level.mode == "warn" and level.mode_time > level.warning - 0.15)
					return level.mode == "hang", answer == "slide")
				var safe: bool = level.strikes == 3
				if lane == "high" and answer != "jump" and safe != (answer == "slide"): right = false
				if lane == "low" and safe != (answer == "jump"): right = false
		check(right, "%s's side: slide under the high attack, jump the low one" % level.BROKEN[12 - armor])

	# The chances: taken, and missed.
	for takes in [true, false]:
		chance(12)
		until(func() -> bool:
			var pad: float = level.trap.x - level.TOWER_AFTER
			jump_when(takes and pad - game.x < 170 and pad > game.x)
			return level.mode not in ["lure", "shock"])
		check(level.armor == (11 if takes else 12), "the tower %s" % ("breaks TRACE's side" if takes else "saves HEXA if you hit it"))
	for takes in [true, false]:
		chance(11)
		check(game.gaps.filter(func(gap: Vector2) -> bool: return gap.y > game.x and gap.x < game.x + 1500).is_empty(), "the hook leaves the roof whole")
		for frame in 500:
			if level.mode != "hook": break
			var holding: bool = takes and level.hook.x - game.x < 210 and level.hook.x - game.x > 45
			if game.grapple.active: holding = not game.grapple.can_release
			game.simulate(1.0 / 60, false, false, false, holding)
		check(level.armor == (10 if takes else 11) and level.strikes == 3, "%s the hook" % ("swinging on" if takes else "running past"))
	for takes in [true, false]:
		chance(10)
		until(func() -> bool:
			if takes and level.mode_time > 2.0: game.entangle()
			return level.mode != "deep")
		check(level.armor == (9 if takes else 10) and level.strikes == (3 if takes else 2), "the deep scan against %s" % ("Entanglement" if takes else "a runner it can read"))
	for armor in [9, 7]:
		for takes in [true, false]:
			chance(armor)
			until(func() -> bool:
				if takes: game.gunplay.fire()
				return level.mode not in ["tank", "ribs"])
			check(level.armor == (armor - 1 if takes else armor), "%s %s" % ["the tank" if armor == 9 else "the ribs", "shot" if takes else "left alone"])
	for takes in [true, false]:
		chance(8)
		for frame in 600:
			if level.mode != "row": break
			var low: Dictionary = level.row[0]
			var high: Dictionary = level.row[1]
			jump_when(takes and low.x - game.x < 105 and low.x > game.x)
			game.simulate(1.0 / 60, takes and high.x - game.x < 115 and high.x - game.x > -110)
		check(level.armor == (7 if takes else 8), "the covered row %s" % ("remembered" if takes else "walked into"))
	chance(10)
	until(func() -> bool: return level.mode == "hang")
	check(not level.queue.is_empty(), "a missed chance starts the same round again")
	level.queue.clear()
	until(func() -> bool: return level.mode == "deep")
	check(level.mode == "deep" and level.armor == 10, "a missed chance comes round again")

	# What it took from its Governors. Each has one right answer, and a mistake costs one stumble.
	for form in [3, 4]:
		for high in [false, true]:
			for right in [true, false]:
				own("lock", form)
				until(func() -> bool:
					# Up in the air, or on the ground, when the corners close.
					jump_when(high and level.mode == "lock" and level.mode_time > 0.65)
					if level.mode == "warn" and not high: jump_when(right and level.mode_time > level.warning - 0.15)
					game.controls.slide_latched = false
					return level.mode == "strike" or level.mode == "hang")
				var aimed: String = level.attack
				until(func() -> bool: return level.mode == "hang", right and high)
				check(aimed == ("high" if high else "low") and level.strikes == (3 if right else 2), "the lock takes the height of the feet: %s, %s" % ["in the air" if high else "on the roof", "answered" if right else "ignored"])
		for lanes in ([["low", "low"], ["low", "high"], ["high", "low"]] if form == 3 else [["low", "low", "low"], ["low", "high", "low"], ["low", "low", "high"], ["low", "high", "high"]]):
			for right in [true, false]:
				own("swing", form)
				level.moves.passes = lanes.duplicate()
				var before := 3
				if not right and form == 4: level.strikes = 4  # One more, or the third ends the try.
				before = level.strikes
				play_out(right)
				check(level.mode == "hang" and level.strikes == (before if right else before - lanes.size()), "the load, %s: %s" % [lanes, "passed" if right else "a stumble for each pass"])
		own("hold", form)
		until(func() -> bool: return level.mode == "hang", true)
		check(level.strikes == 3, "the long beam goes over a slide")
		own("hold", form)
		until(func() -> bool: return level.mode == "hang")
		check(level.strikes == 2, "and costs one stumble, however long it lasts")
	for seed_ in 8:
		own("rain", 4)
		level.dice.seed = seed_
		level.moves.start("rain")
		play_out(true)
		check(level.mode == "hang" and level.strikes == 3 and level.moves.down.size() == 2, "castings %d can be passed" % seed_)
	var orders := {}
	var feints := 0
	for seed_ in 20:
		level.dice.seed = seed_
		level.second = true
		level.armor = 3
		orders[str(level._attacks(level.SECOND_ROUNDS[3]))] = true
		level.queue = ["high"]
		level._next()
		if not level.feint.is_empty(): feints += 1
	check(orders.size() > 12 and feints > 2 and feints < 14, "nobody can learn the order: %d of 20 differ, %d change their mind" % [orders.size(), feints])

	# Between the phases.
	chance(7)
	level.strikes = 2
	until(func() -> bool:
		game.gunplay.fire()
		return level.mode == "change")
	check(level.armor == level.SECOND and not level.second and level.strikes == 2, "the sixth side starts the change, and no stumble comes back")
	until(func() -> bool: return level.second)
	check(level.mode == "change" and level.strikes == 2 and game.story.saved_checkpoint[0] == 4 and level.armor_bar() == ["FORM 2 / 2", 6, 6], "it stands up again with new armor, behind a checkpoint")
	until(func() -> bool: return level.mode == "recall")
	check(level.strikes == 2 and level.runner() == "vesper" and level.recall.id == "lowline", "nothing hurts during the change, and then it remembers the Lowline")
	game.story.failed("TEST")
	game.story.retry()
	level = game.district_course
	check(level.in_boss() and level.second and level.armor == 6 and game.level.completed == 6, "losing now starts at the second phase")

	lesson()

	# Each past district comes back once, with its own set piece, its own runner and no way to die.
	var kinds := {}
	var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
	var level_bot = load("res://../DEBUG/tests/c1/bots/blackout.gd")
	for armor in [6, 5, 4, 3, 2]:
		enter(4)
		level.armor = armor
		level._forget()
		level.recalled = 0
		level._round(0)
		var places: Array[String] = []
		for frame in 3000:
			if level.mode != "recall": break
			if level.recalling() and level.recall.id not in places:
				places.append(level.recall.id)
				check(level.recall.from - game.x > 940 and level.runner() == level.PLACES[level.recall.id].runner, "%s starts out of sight, with the right runner" % level.recall.id)
			for piece in level.pieces.list: kinds[piece.kind] = true
			bot.play(level_bot)
		check(level.mode == "hang" and level.strikes == 3 and places == Array(level.RECALLS[6 - armor], TYPE_STRING, "", null), "%s: passed without a stumble" % ", ".join(places))
		check(level.runner() == level._plan().shape and not level.recalling(), "then the round begins")
		level._again()
		check(level.mode == "hang", "a missed chance does not bring the place back")
		for place in places:
			enter(4)
			level._forget()
			level.recalls.clear()
			level._recall(place)
			var fair := true
			for frame in 1500:
				if game.state != "running" or not level.recalling(): break
				var before: int = level.strikes
				game.simulate(1.0 / 60, false)
				if before - level.strikes > 1: fair = false
			check(fair and (level.strikes < 3 or game.state == "story_result") and (game.state == "story_result" or game.has_roof(game.x)), "%s costs stumbles, not the fight" % place)
	check(kinds.size() == 6, "all six districts had their say")
	for place in ["span", "skybridge"]:
		enter(4)
		level._forget()
		level.recalls.clear()
		level._recall(place)
		until(func() -> bool: return not level.recalling())
		check(game.state == "running" and level.strikes == 2 and game.y == game.FLOOR and game.gaps.is_empty(), "falling in %s costs one stumble and puts you back" % place)
	enter(4)
	game.radio.receive("switch", "TEST")
	check(game.radio.unmasked, "the radio shows Switch themselves in the fight")
	enter(0)
	game.radio.receive("switch", "TEST")
	check(not game.radio.unmasked, "and static before it")

	# The second phase: the hand, the fist, and the hand stuck in the roof.
	for armor in [6, 1]:
		var right := true
		for lane in ["high", "low"]:
			for answer in ["stand", "slide", "jump"]:
				enter(4)
				level.armor = armor
				forget()
				level.attack = lane
				level.set_mode("warn")
				until(func() -> bool:
					jump_when(answer == "jump" and level.mode == "warn" and level.mode_time > level.warning - 0.15)
					return level.mode == "hang", answer == "slide")
				var safe: bool = level.strikes == 3
				if lane == "high" and answer != "jump" and safe != (answer == "slide"): right = false
				if lane == "low" and safe != (answer == "jump"): right = false
		check(right, "second phase, armor %d: slide under the hand, jump the fist" % armor)
	for armor in [5, 3]:
		for takes in [true, false]:
			enter(4)
			level.armor = armor
			forget()
			level._round(0)
			level.queue.clear()
			level._next()
			check(level.mode == "hand" and game.combat_mode, "the hand is stuck and somebody has a gun")
			until(func() -> bool:
				if takes: game.gunplay.fire()
				return level.mode != "hand")
			check(level.armor == (armor - 1 if takes else armor) and level.hands() == ((armor - 1) / 2 - int(takes)), "the hand %s" % ("shot off" if takes else "left alone"))

	# The prediction: the last answer is wrong, the other one is right.
	for last in ["jump", "slide"]:
		for answer in ["jump", "slide", "stand"]:
			prediction(last)
			until(func() -> bool:
				jump_when(answer == "jump" and level.mode == "guess" and level.mode_time > level.GUESS - 0.15)
				return level.mode in ["hurt", "hang"], answer == "slide")
			var surprised: bool = answer != last and answer != "stand"
			check(level.armor == (3 if surprised else 4) and level.strikes == 3 - int(not surprised), "it expects a %s, you %s" % [last, answer])
	prediction("jump", level.LAST_GUESS)
	until(func() -> bool: return level.surprised, true)
	check(level.armor == 2 and level.mode == "guess" and level.expected == "slide", "the fifth hit asks for a second surprise")
	until(func() -> bool:
		jump_when(level.mode == "guess" and level.mode_time > level.GUESS - 0.15)
		return level.mode in ["hurt", "hang"])
	check(level.mode == "hurt" and level.armor == 1, "two surprises in a row leave one hit")
	until(func() -> bool: return level.mode == "warn" or level.mode == "vote")
	check(level.runner() == "switch" and not level.recalling() and not level.decided(), "and Switch comes for that one themselves")
	until(func() -> bool:
		level.strikes = 3
		return level.mode == "vote")
	check(level.armor == 1, "its last attacks end in the vote")
	prediction("jump", level.LAST_GUESS)
	until(func() -> bool: return level.surprised, true)
	until(func() -> bool: return level.mode in ["hurt", "hang"], true)
	check(level.armor == 2 and level.mode == "hang" and not level.surprised, "the same answer twice starts the pair again")
	enter(3)
	game.jump_buffer = 0.14
	game.simulate(1.0 / 60, false)
	until(func() -> bool: return game.grounded)
	game.simulate(1.0 / 60, true)
	check(level.answers == (["jump", "slide"] as Array[String]), "it remembers jumps and slides in order")

	# The entrance: no key does anything, nothing hurts, and a retry skips it.
	intro()
	check(level.mode == "intro" and level.hides_hud(), "the fight opens with its name")
	until(func() -> bool:
		game.jump_buffer = 0.14
		return level.mode != "intro", true)
	check(level.mode == "hang" and level.strikes == 3 and is_equal_approx(game.y, game.FLOOR) and not level.hides_hud(), "the entrance leads into the first round")
	game.story.failed("TEST")
	game.story.retry()
	level = game.district_course
	check(level.in_boss() and level.mode != "intro", "the entrance plays once, not on a retry")

	# The vote cannot be lost.
	vote()
	check(level.mode == "vote" and level.armor == 1 and level.runner() == "switch", "the vote starts with one hit left, and with Switch")
	var speaker := {}
	level.hurt("NOTHING")
	check(level.strikes == 3 and game.stumble == 0 and not level.take_hit(), "HEXA cannot hurt anyone any more")
	var announced := {}
	var said := {}
	until(func() -> bool:
		if answered < 0 and game.radio.message == "Then you've lost. I still say no.":
			answered = level.mode_time
			votes_then = level.votes
			speaker["who"] = level.runner()
		announced[game.notice] = true
		said[game.radio.message] = true
		return level.mode == "finish")
	check(level.VOTES.all(func(name: String) -> bool: return announced.has(name)), "every district is named")
	check(said.has("Then you've lost. I still say no."), "Switch has the last word")
	check(speaker.get("who") == "switch", "and it is Switch who is running when they say it")
	check(answered > level.VOTE_FROM and votes_then > 0, "after the city has begun to vote")
	until(func() -> bool:
		jump_when(level.mode == "finish" and level.mode_time > 1)
		return level.mode != "finish", false, 120)
	check(level.mode == "blow" and game.grounded, "one press ends it, and is not a jump")
	until(func() -> bool: return level.show.waited > 1)
	check(level.show.ready_one() == 1, "the second strike waits for a press")
	var waits := []
	var last_hit := {}
	until(func() -> bool:
		var one: int = level.show.ready_one()
		if one > 0 and one not in waits: waits.append(one)
		jump_when(level.show.waited > 0.2)
		if level.armor == 0 and last_hit.is_empty(): last_hit.merge({"who": level.runner(), "at": level.mode_time})
		return level.mode != "blow")
	check(last_hit.get("who") == "switch" and last_hit.at > level.show.DIVE and level.armor == 0, "the other six strikes leave the last hit standing, and Switch's own takes it: %s" % [last_hit])
	check(waits == [1, 2, 3, 4, 5, 6], "every strike and the dive take one press")
	check(level.runner() == "switch", "Switch is the one who lands")
	check(level.mode == "down" and level.strikes == 3 and game.state == "running", "the blow plays out")
	var out_of: Array = level.SPLIT.map(func(one: Array) -> String: return one[0])
	out_of.sort()
	check(out_of == ["cinder", "hush", "parity", "tether", "vesper"] and level.SPLIT.all(func(one: Array) -> bool: return one[1] + level.COMES_OUT < level.RUN_AHEAD and one[1] > 0), "all five come out of Switch before anybody runs ahead")
	until(func() -> bool: return level.mode != "down")
	check(level.runner() == "switch" and level.last != null and level.strikes == 3, "and Switch still has a body of their own")
	vote()
	until(func() -> bool: return level.mode == "blow")
	until(func() -> bool:
		game.jump_buffer = 0.14
		return level.mode_time > level.show.DIVE)
	check(level.show.waited == 0 and level.strikes == 3, "hurried presses are taken one strike at a time")
	vote()
	until(func() -> bool: return level.mode == "blow")
	until(func() -> bool: return level.mode == "down", false, 3000)
	check(level.mode == "down", "it ends without a press too")

	# The door. Standing still ends it.
	game.controls.toggle_slide = true
	game.controls.slide_latched = true
	until(func() -> bool:
		if level.last != null: level.objective_done()  # The relay has its own checks.
		return level.mode == "door", false, 5000)
	check(level.runner() == "switch" and not game.controls.slide_latched, "Switch is alone, and a latched slide is let go")
	game.controls.toggle_slide = false
	check(level.boss_hint() == "You don't have to run." and level.hint() == "", "the hint is said once")
	var from: float = game.x
	var lines: Array[String] = []
	var heard := func() -> void:
		if not game.radio.message.is_empty() and (lines.is_empty() or lines[-1] != game.radio.message): lines.append(game.radio.message)
	until(func() -> bool:
		heard.call()
		return level.mode != "door")
	check(level.in_doorway() and level.closed() == 0, "Vesper waits in the doorway, and the door is open")
	check(level.mode == "out" and game.x < level.door_x - 150 and game.x > from + 450, "no input stops Switch in sight of the door: %.0f run, %.0f left" % [game.x - from, level.door_x - game.x])
	var stopped: float = game.x
	for frame in 60:
		game.jump_buffer = 0.14
		game.simulate(1.0 / 60, true, true)
	check(level.mode == "out" and is_equal_approx(game.x, stopped) and is_equal_approx(game.y, game.FLOOR), "once the light is out, no key moves Switch")
	# From here it ends by itself, in seventeen seconds.
	var order := {"held": true, "gone": -1.0, "closing": -1.0, "shut": -1.0, "dark": -1.0, "let_go": false, "buried": -1.0}
	until(func() -> bool:
		heard.call()
		if level.closed() > 0 and level.in_doorway(): order.held = false
		if order.gone < 0 and not level.in_doorway(): order.gone = level.mode_time
		if order.dark < 0 and level.power() == 0.0: order.dark = level.mode_time
		if order.closing < 0 and level.closed() > 0: order.closing = level.mode_time
		if order.shut < 0 and level.closed() >= 1: order.shut = level.mode_time
		if level.mode == "out":
			if level.stand.held() < 1 and level.mode_time > 0.1 and level.mode_time < level.stand.LOOKS: order.let_go = true
			if level.stand.draws_switch() and order.buried < 0: order.buried = level.mode_time
		return game.state != "running", false, 1020)
	check(order.held and order.gone > level.LAMPS + level.LAMPS_LAST and order.closing > order.gone and order.shut < level.KNOCKS[0], "the lamps go out, Vesper is through, and only then the door closes")
	check(order.dark > 0 and order.dark < order.closing and level.OVER < 17 and level.OVER - level.KNOCKS[-1] > 1.7, "the lights are out, and nearly two silent seconds follow the last knock")
	check(not order.let_go and order.buried > order.shut + 2 and level.stand.VANISHES + level.stand.LINE + level.stand.DOT < level.KNOCKS[-1], "Switch holds the swarm until everybody is out, and is gone before the last knock")
	check(lines == (["Come ON, there's room", "I know. I'm staying. It's my vote."] as Array[String]), "Vesper asks and Switch answers: %s" % [lines])
	check(game.state == "story_scene" and game.story.scene == "after" and game.story.completed == 7, "standing still ends the game")
	check(game.runner_art.get_script() == load("res://global/player/runner_art.gd"), "the ordinary runner art is back")

	# Running only brings the moment round again.
	for way in ["jump", "slide"]:
		door()
		var rounds := 0
		var closer: float = level.swarm_from
		var fine := true
		var calls := {"vesper": 0, "switch": 0}
		var listen := func() -> void:
			if game.radio.contact_id in calls and game.radio.shown == 0: calls[game.radio.contact_id] += 1
		for frame in 2400:
			var before: String = level.mode
			if way == "jump" and frame % 50 == 0: game.jump_buffer = 0.14
			game.simulate(1.0 / 60, way == "slide" and frame % 60 < 30)
			listen.call()
			if level.strikes != 3 or game.stumble > 0 or game.state != "running" or level.mode == "out": fine = false
			if before == "again" and level.mode == "door":
				rounds += 1
				if level.swarm_from > closer or level.door_x - game.x < 1000: fine = false
				closer = level.swarm_from
		check(fine and rounds >= 4 and closer == level.SWARM_NEAR, "a %s every second: %d more tries, no stumble, no failure" % [way, rounds])
		check(calls == {"vesper": 1, "switch": 0}, "Vesper calls once, however often it comes round: %s" % calls)
		until(func() -> bool:
			listen.call()
			return game.state != "running")
		check(game.state == "story_scene", "and standing still ends it then too")
		check(level.door_x - game.x > level.CLOSEST - 20, "with Switch in front of the door, not on it: %.0f away" % (level.door_x - game.x))
		check(calls == {"vesper": 1, "switch": 1}, "and Switch answers once: %s" % calls)
	# A slide left switched on lasts no longer than one try.
	door()
	game.controls.toggle_slide = true
	game.controls.slide_latched = true
	game.jump_buffer = 0.14
	for frame in 2400:
		if game.state != "running": break
		game.simulate(1.0 / 60, game.controls.slide_latched)
	check(game.state == "story_scene", "a latched slide and a buffered jump cannot trap Switch at the door")
	game.controls.toggle_slide = false
	game.controls.slide_latched = false
	door()
	until(func() -> bool: return level.pace() < 0.5)
	game.jump_buffer = 0.14
	game.simulate(1.0 / 60, false)
	check(level.pace() == 1.0 and level.still == 0, "changing your mind while slowing down is allowed")
