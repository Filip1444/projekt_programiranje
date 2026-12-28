extends "res://../DEBUG/tests/global/district_test.gd"
## Rules of the Span course and the GANTRY fight.

func district_id() -> String: return "span"
func slot() -> int: return 1

func shots() -> Array:
	var list := [["girders", 1000], ["cue", 620], ["collapse", 14100], ["anchor", 2700], ["nameplate", 3160], ["tarp", 4860], ["sealed", 18350], ["glimpse", 29150], ["rivet", 29500]]
	list.append(["gantry-walk", func(at) -> void: at.distance = at.REST])
	for pose in [["warn", "high"], ["strike", "high"], ["warn", "low"], ["strike", "low"]]:
		list.append(["gantry-%s-%s" % pose, func(at) -> void:
			at.mode = pose[0]
			at.attack = pose[1]
			at.mode_time = 0.5 if pose[0] == "warn" else 0.15
			at.distance = at.REST if pose[0] == "warn" else at.REST - 60])
	for at in [["haul", 0.7, 0], ["front", 1.7, 0], ["low", 1.95, 0], ["turn", 2.6, 0], ["high", 3.3, 0], ["back", 3.9, 0]]:
		list.append(["swing-" + at[0], func(_at) -> void: swing_until(["low", "high"], func() -> bool: return level.mode_time >= at[1])])
	list.append(["swing-crash", func(_at) -> void: swing_until(["low", "high"], func() -> bool: return level.mode == "struck" and level.mode_time > 0.12)])
	list.append(["swing-worn", func(at) -> void:
		at.armor = 2
		at.hull = 2
		swing_until(["high", "low"], func() -> bool: return level.mode == "struck" and level.mode_time > 0.45)])
	list.append(["swing-behind", func(_at) -> void: swing_until(["high", "low", "high"], func() -> bool: return level.mode_time > 0.62)])
	list.append(["swing-held", func(_at) -> void: swing_until(["low", {"lane": "high", "half": 1.3, "hold": 0.8, "rivet": false}], func() -> bool: return level.mode_time > 3.2)])
	list.append(["swing-block", func(_at) -> void: swing_until(["high", {"lane": "low", "half": 1.3, "hold": 0.0, "rivet": true}], func() -> bool: return level.next_pass().get("lane", "") == "low" and level.next_pass().wait < 0.2)])
	list.append(["swing-spent", func(_at) -> void: swing_until(["low", "high"], func() -> bool: return level.mode == "spent" and level.mode_time > 0.2, ["stand"])])
	for lane in ["high", "low"]:
		list.append(["feint-" + lane, func(at) -> void:
			at.distance = at.REST
			at.attack = lane
			at.set_mode("feint")
			at.mode_time = 0.25])
	list.append(["gantry-no-bolts", func(at) -> void:
		at.armor = 0
		at.hull = 1
		at.distance = at.REST])
	list.append(["gantry-no-cab", func(at) -> void:
		at.armor = 1
		at.hull = 0
		at.distance = at.REST])
	list.append(["hoist-lash", func(_at) -> void: hoist_until(func(at) -> bool: return at.mode == "lash" and at.mode_time > 0.15)])
	list.append(["gantry-hook", func(at) -> void:
		at.offer_hook()
		at.distance = 800
		at.mode_time = 1.0
		at.hook.y = at.HOOK_Y
		game.x += 420])
	list.append(["gantry-swing", func(_at) -> void: swing(true, 0.2)])
	list.append(["hoist-drop", func(_at) -> void: hoist_until(func(at) -> bool: return at.hoist.x - game.x < 930)])
	list.append(["hoist-wall", func(_at) -> void: hoist_until(func(at) -> bool: return at.hoist.reeled >= 1 and at.hoist.ring.x - game.x < 330)])
	list.append(["hoist-swing", func(_at) -> void: hoist_until(func(_l) -> bool: return game.grapple.can_release)])
	list.append(["hoist-through", func(_at) -> void: hoist_until(func(at) -> bool: return game.x > at.hoist.x - 40)])
	list.append(["hoist-slam", func(_at) -> void: hoist_until(func(at) -> bool: return at.mode == "struck" and at.mode_time > 0.12)])
	list.append(["hoist-open", func(_at) -> void: hoist_until(func(at) -> bool: return at.hoist.open and at.hoist.x - game.x < 330, 0.0, -1.0)])
	list.append(["gantry-stagger", func(at) -> void:
		swing(true)
		until(func() -> bool: return at.mode_time > 0.35)])
	for part in [0.25, 0.7, 1.1, 1.7, 2.4, 2.8, 3.15]:
		list.append(["fall-%.2f" % part, func(at) -> void:
			at.armor = 0
			at.hull = 1
			at.distance = 520
			at._hurt_cab(Vector2(game.x + 480, 320))
			until(func() -> bool: return at.mode_time > part)])
	return list

## One swing with an answer for every pass, until done(). "" lets the bot find it.
func swing_until(passes: Array, done: Callable, answers: Array = [], early: float = 0.0) -> void:
	level.distance = level.REST
	level.attacks.clear()
	level.begin_swing(passes)
	for frame in 900:
		if done.call(): return
		var next: Dictionary = level.next_pass()
		var duck := false
		if not next.is_empty():
			var k: int = level.pass_at(level.swing_time())
			var answer: String = answers[k] if k < answers.size() else ("slide" if next.lane == "high" else "jump")
			duck = answer == "slide" and next.wait < 0.35 + early
			if answer == "jump" and next.wait < 0.4 + early and next.wait > 0 and game.grounded: game.jump_buffer = 0.14
		game.simulate(1.0 / 60, duck)

func flats() -> void:
	var over := func() -> bool: return level.mode != "swing"
	for row in [[["low", "high"], [], 3], [["low", "high"], ["stand", "slide"], 2], [["low", "high"], ["slide", "slide"], 2], [["low", "high"], ["jump", "stand"], 2], [["high", "low"], ["stand", "stand"], 1], [["low", "high", "low"], [], 3], [["low", "high", "high", "low"], [], 3]]:
		enter(3)
		swing_until(row[0], over, row[1])
		var clean: bool = row[2] == 3
		check(level.strikes == row[2] and level.armor == 4, "a flat swung %s against %s: %d stumbles left" % [row[0], row[1] if not row[1].is_empty() else "the right answers", level.strikes])
		check(level.mode == ("struck" if clean else "spent") and level.hull == (2 if clean else 3) and level.rubble.size() == (3 if clean else 1), "it ends %s: %d of 3 left of the cab" % ["in GANTRY's own cab" if clean else "short of the cab, without its force", level.hull])
		until(func() -> bool: return level.mode == "offer", false, 300)
		check(level.mode == "offer", "and either way its hook hangs free")
		# Past the hook, and the swing is in the next approach again.
		until(func() -> bool: return level.mode != "offer")
		check(level.mode == "walk" and level.attacks[-1][1] == "swing", "with another swing in the next approach")
	# How much room there is, and that landing from one pass leaves time for the next.
	for half in [1.5, 1.26]:
		var room := []
		for early in range(-12, 21, 2):
			enter(3)
			swing_until([{"lane": "low", "half": half, "hold": 0.0, "rivet": false}, {"lane": "high", "half": half, "hold": 0.0, "rivet": false}], over, [], early * 0.02)
			if level.strikes == 3: room.append(early * 0.02)
		check(room.size() > 6 and room[-1] - room[0] > 0.25, "%.2f s a pass, a jump may be %.2f s early or late" % [half, room[-1] - room[0] if not room.is_empty() else 0.0])
	for passes in [["low", "high"], ["high", "low"], ["low", "high", "low"], ["low", "high", "high", "low"]]:
		enter(3)
		level.begin_swing(passes)
		check((level.swing_angle(0) > 0) == (passes.size() % 2 == 0), "%d passes begin %s" % [passes.size(), "ahead" if passes.size() % 2 == 0 else "behind"])
		var lowest := {"low": INF, "high": INF}
		for one in level.swung.passes:
			var bottom: float = game.FLOOR - level.flat_at(one.at + one.half / 2).y - level.FLAT.y / 2
			lowest[one.lane] = minf(lowest[one.lane], bottom)
		check(lowest.high >= level.HEAD_ROOM and lowest.low >= 0 and lowest.low < 10, "%s: %.0f px over the deck when it is jumped, %.0f when it is slid under" % [passes, lowest.low, lowest.high])
	# Held back at the end of its way: it hangs still, and comes later.
	enter(3)
	level.begin_swing(["low", {"lane": "high", "half": 1.3, "hold": 0.6, "rivet": false}])
	check(level.swing_angle(1.55) == level.swing_angle(2.05) and level.swing_angle(2.3) != level.swing_angle(2.05), "a flat that is held back hangs still, and then comes")
	# A block into a low pass: one jump is enough for both.
	for jumps in [true, false]:
		enter(3)
		var landed := [0.0]
		swing_until(["high", {"lane": "low", "half": 1.26, "hold": 0.0, "rivet": true}], func() -> bool:
			if landed[0] == 0 and not game.obstacles.is_empty() and game.obstacles[0].fall == 0: landed[0] = level.next_pass().wait
			return level.mode != "swing", ["slide", "jump" if jumps else "stand"])
		check(landed[0] > 0.3, "the block lies there %.2f s before the flat comes" % landed[0])
		check(game.obstacles.size() == 1 and level.strikes == (3 if jumps else 2), "a block falls into a pass: %d stumbles left after %s" % [level.strikes, "one jump" if jumps else "standing"])
	var block_room := []
	for early in range(-12, 21, 2):
		enter(3)
		swing_until(["high", {"lane": "low", "half": 1.26, "hold": 0.0, "rivet": true}], over, [], early * 0.02)
		if level.strikes == 3: block_room.append(early * 0.02)
	check(block_room.size() > 5 and block_room[-1] - block_room[0] >= 0.2, "that one jump may be %.2f s early or late: %s" % [block_room[-1] - block_room[0] if not block_room.is_empty() else 0.0, block_room])
	# Whatever chance makes of it.
	var bad := 0
	var counts := {}
	for at in 4:
		for time in 60:
			var made: Array = level._passes(at)
			counts[made.size()] = true
			level.begin_swing(made)
			var list: Array = level.swung.passes
			for k in range(1, list.size()):
				if list[k].at + list[k].half / 2 - list[k - 1].at - list[k - 1].half / 2 < 1.2: bad += 1
				if k > 1 and list[k].lane == list[k - 1].lane and list[k].lane == list[k - 2].lane: bad += 1
	check(bad == 0 and counts.has(2) and counts.has(3) and counts.has(4), "240 swings by chance: two to four passes, never under 1.2 s apart, never three alike")
	enter(3)
	swing_until(["low", "high"], func() -> bool: return level.mode_time > 1.5)
	level.hull = 1
	game.story.retry()
	check(level.swung.is_empty() and level.rubble.is_empty() and level.hull == 3, "a retry leaves nothing on the cable and mends the cab")

## Two pools, and both have to be empty.
func pools() -> void:
	enter(3)
	check(level.second_bar() == {"now": 3, "most": 3, "color": level.CAB_COLOR} and level.armor_bar().slice(1) == [4, 4], "two bars: four bolts and three hits on the cab")
	check(level.stage() == 0 and level.WARNINGS.min() >= 0.6, "never less than 0.6 s of warning")
	# The cab first.
	level.hull = 1
	level.armor = 2
	swing_until(["low", "high"], func() -> bool: return level.mode != "swing")
	check(level.hull == 0 and level.mode == "struck" and level.stage() == 3, "a cab that is done for does not end the fight, and GANTRY is at its angriest")
	level._plan(game.x)
	check(not level.attacks.any(func(item: Array) -> bool: return item[1] == "swing") and level.attacks.size() >= 8, "no more flats after that, but twice as much of the rest")
	swing(true)
	check(level.armor == 1 and level.mode == "stagger", "the bolts still come out")
	swing(true)
	check(level.armor == 0 and level.mode == "down", "and the last one ends it")
	# The bolts first.
	enter(3)
	level.armor = 1
	level.hull = 2
	swing(true)
	check(level.armor == 0 and level.mode == "stagger" and level.stage() == 3, "the last bolt does not end it either while the cab stands")
	level.attacks.clear()
	var offered := [false]
	until(func() -> bool:
		offered[0] = offered[0] or level.mode == "offer"
		return not level.attacks.is_empty(), false, 400)
	check(not offered[0] and level.attacks[-1][1] == "swing", "no hook any more, only the next approach with its swing")
	swing_until(["low", "high"], func() -> bool: return level.mode != "swing", ["stand"])
	check(level.hull == 2 and level.mode == "spent", "a flat that hit somebody does nothing to the cab")
	swing_until(["low", "high"], func() -> bool: return level.mode != "swing")
	check(level.hull == 1 and level.mode == "struck", "a clean one does")
	swing_until(["high", "low"], func() -> bool: return level.mode != "swing")
	check(level.hull == 0 and level.mode == "down" and level.swung.is_empty(), "and the last one ends it")
	var steps := {}
	until(func() -> bool:
		steps[level.fallen] = true
		return level.last != null, false, 400)
	check(steps.size() == 7, "it falls in %d steps" % (steps.size() - 1))

## Everything an approach can open with, answered right by the bot, at every stage.
func openings() -> void:
	var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
	var steer = load("res://../DEBUG/tests/c1/bots/span.gd")
	var hits := []
	var played := 0
	for at in 4:
		for opening in level.OPENINGS[at]:
			enter(3)
			level.armor = [4, 3, 2, 1][at]
			level.hull = [3, 3, 2, 0][at]
			level.fight_from = 0
			level.attacks = opening.map(func(move: String) -> Array: return [0.0, move])
			for frame in 1500:
				if level.mode == "offer": break
				bot.play(steer)
			played += 1
			if level.strikes < 3 or level.mode != "offer": hits.append([at, opening, level.strikes])
	check(hits.is_empty(), "%d openings can all be passed without a stumble: %s" % [played, hits])
	# A feint does nothing by itself, and whoever falls for it still has time.
	for lane in ["high", "low"]:
		for real in ["high", "low"]:
			enter(3)
			level.armor = 1
			level.hull = 0
			level.fight_from = 0
			level.attacks = [[0.0, "feint-" + lane], [0.0, real]]
			var fooled := false
			var longest_wind := 0.0
			for frame in 200:
				if level.mode == "strike" and level.mode_time > 0.3: break
				if level.mode == "feint" and level.mode_time > 0.45 and not fooled:
					fooled = true
					if lane == "low": game.jump_buffer = 0.14
				if level.mode == "warn":
					longest_wind = level.wind
					if real == "low" and level.mode_time > level.wind - 0.2 and game.grounded: game.jump_buffer = 0.14
				game.simulate(1.0 / 60, (level.mode == "feint" and lane == "high") or (level.mode in ["warn", "strike"] and real == "high" and (level.mode == "strike" or level.mode_time > level.wind - 0.2)))
			check(level.strikes == 3 and longest_wind >= 1.0, "falling for a %s feint leaves time for the %s one: %.1f s of warning" % [lane, real, longest_wind])
	# A stomp that comes with the block: one jump, or one stumble.
	for jumps in [true, false]:
		enter(3)
		level.armor = 1
		level.hull = 0
		level.fight_from = 0
		level.attacks = [[0.0, "rivet-low"]]
		until(func() -> bool:
			if jumps and level.mode == "warn" and level.mode_time > level.wind - 0.2 and game.grounded: game.jump_buffer = 0.14
			return level.mode == "strike" and level.mode_time > 0.3)
		until(func() -> bool: return game.x > level.block.x + 150)
		check(level.strikes == (3 if jumps else 2), "block and stomp together against %s: %d stumbles left" % ["one jump" if jumps else "running on", level.strikes])
	# The order is another one with every chance.
	var seen := {}
	for n in 12:
		DISTRICT.fixed_dice = 100 + n
		enter(3)
		level.armor = 2
		level.hull = 2
		var order := []
		for round in 4: order.append_array(level.attacks.map(func(item: Array) -> String: return item[1]) + [level._plan(0)])
		seen[str(order)] = true
	DISTRICT.fixed_dice = first_dice
	check(seen.size() >= 11, "%d different fights with 12 dice" % seen.size())

## Takes GANTRY's hook. Lets go on the cue, or straight away. A stop angle leaves the runner swinging.
func swing(on_cue: bool, stop: float = 9.0) -> void:
	level.attacks.clear()
	if level.mode != "offer": level.offer_hook()
	for frame in 400:
		if level.mode != "offer" or (game.grapple.active and game.grapple.angle > stop): return
		var holding: bool = level.hook.x - game.x < 210 and level.hook.x - game.x > 45
		if game.grapple.active: holding = on_cue and not game.grapple.can_release
		game.simulate(1.0 / 60, false, false, false, holding)

## One hoist, taken `ahead` of the ring and let go at an angle (9 holds on to the end), until done(level).
func hoist_until(done: Callable, angle: float = 0.56, ahead: float = 210.0, duck: Callable = Callable(), jump: bool = false) -> void:
	level.attacks.clear()
	level.begin_hoist()
	for frame in 700:
		if done.call(level): return
		var ring: Dictionary = level.hoist.ring if not level.hoist.is_empty() else {"x": -INF, "used": true}
		var holding: bool = ring.x - game.x < ahead and not ring.used
		if game.grapple.active: holding = game.grapple.angle < angle
		if jump and not level.hoist.is_empty() and level.hoist.x - game.x < 120 and game.grounded: game.jump_buffer = 0.14
		game.simulate(1.0 / 60, duck.is_valid() and duck.call(), true, false, holding)

## GANTRY's wall: what each way of taking the ring, or not, comes to.
func hoist() -> void:
	var over := func(at) -> bool: return at.mode != "hoist"
	var low := func() -> bool: return level.hoist.open
	enter(3)
	level.armor = 3
	level.distance = level.REST
	hoist_until(over)
	check(level.mode == "lash", "a timed release drops the wall, and the cable whips back")
	until(func() -> bool: return level.mode != "lash")
	check(level.mode == "struck" and level.armor == 3 and level.hull == 2 and level.strikes == 3 and level.attacks.is_empty(), "into the cab: one load come home, no bolt, no stumble")
	until(func() -> bool: return level.mode == "offer", false, 120)
	check(level.mode == "offer" and level.armor == 3, "and brings its hook early")
	enter(3)
	level.armor = 2
	level.hull = 0
	hoist_until(func(at) -> bool: return at.mode == "struck")
	check(level.mode == "struck" and level.hull == 0 and level.armor == 2, "with the cab done for already it is only a short cut")
	for row in [["missed", 0.0, -1.0, true, 3], ["missed, standing", 0.0, -1.0, false, 2], ["missed, jumping", 0.0, -1.0, false, 2], ["let go at once", -9.0, 210.0, true, 3], ["held to the end", 9.0, 210.0, false, 3]]:
		enter(3)
		level.armor = 3
		hoist_until(over, row[1], row[2], low if row[3] else Callable(), row[0].ends_with("jumping"))
		check(level.mode == "walk" and level.strikes == row[4] and level.armor == 3 and level.hull == 3, "the ring %s: %d stumbles left, and GANTRY fights on" % [row[0], level.strikes])
	# Every place to catch it from and every moment to let go: through the opening, or
	# down in front of the wall with time to slide. Never into it.
	var least := INF
	var hits := 0
	var passed := 0
	enter(3)
	for ahead in range(50, 281, 46):
		for step in 26:
			game.grapple.clear()
			level.begin_boss()
			level.armor = 3
			level.strikes = 3
			level.hurt_time = 0
			game.stumble = 0
			var angle := -0.7 + step * 0.08
			var landed := [INF]
			hoist_until(func(at) -> bool:
				if at.hoist.open and game.grounded and landed[0] == INF and at.hoist.ring.used: landed[0] = at.hoist.x - game.x
				return at.mode != "hoist", angle, ahead, low)
			least = minf(least, landed[0])
			hits += 3 - level.strikes
			passed += int(level.hoist.carried)
	check(hits == 0 and passed > 50, "156 swings from everywhere: none ends in the wall, %d go through it" % passed)
	check(least > 170, "whoever lets go too early lands with at least %d px, %.2f s, to slide" % [least, least / game.SPEED])
	# Holding nothing but the slide key is enough without the ring, and a restart clears it.
	enter(3)
	hoist_until(func(at) -> bool: return at.hoist.open, 0.0, -1.0)
	game.story.retry()
	check(level.hoist.is_empty() and not game.grapple.active and not game.grapple.anchors.any(func(at: Dictionary) -> bool: return at.get("ring", false)), "a retry leaves no wall and no ring behind")
	# What the pause menu says while hanging on.
	enter(3)
	level.armor = 3
	hoist_until(func(_at) -> bool: return game.grapple.active and game.grapple.can_release, 9.0)
	check(game.grapple.can_release and level.boss_hint().begins_with("Let go of"), "on the lit ring, the hint is to let go")
	var first := {}
	for n in 12:
		DISTRICT.fixed_dice = 200 + n
		enter(3)
		check(not level.attacks.any(func(item: Array) -> bool: return item[1] == "hoist"), "no wall in the first approach")
		first[level.hoist_round] = true
	DISTRICT.fixed_dice = first_dice
	check(first.keys().size() == 2 and first.has(2) and first.has(3), "the wall comes in the second approach or the third")

## What can become of one hook: what breaks, and what the next one explains.
func outcomes() -> void:
	var cues = game.cues
	for row in [["missed", 0, "grapple"], ["early", 0, "letgo"], ["late", 0, "letgo"], ["short", 0, "deck"], ["clean", 1, ""]]:
		enter(3)
		cues.learned = {"grapple": true}
		cues.missed.clear()
		level.attacks.clear()
		level.offer_hook()
		var hook: Dictionary = level.hook
		var strained := 0.0
		for frame in 500:
			if level.mode != "offer": break
			var ahead: float = hook.x - game.x
			var holding: bool = row[0] != "missed" and ahead < 210 and ahead > 45
			if game.grapple.active: holding = row[0] == "late" or (row[0] in ["short", "clean"] and not game.grapple.can_release)
			game.simulate(1.0 / 60, false, false, false, holding)
			# Blown off course after a good release: past the deck, onto the roof.
			if row[0] == "short" and game.grapple.released and game.x > hook.x + 90: game.vy = 900
			if hook.get("let_go", "") == "timed" and not hook.scored: strained = maxf(strained, level.strain())
		check(level.boss_armor - level.armor == row[1] and level.strikes == 3, "%s: %d bolts out, no stumble" % [row[0], row[1]])
		check((strained >= 1) == (row[0] in ["short", "clean"]), "%s: the bolt %s" % [row[0], "comes half out" if strained >= 1 else "stays in"])
		var taught: Array = ["grapple", "letgo", "deck"].filter(func(id: String) -> bool: return not cues.known(id))
		check(taught == ([] if row[2] == "" else [row[2]]), "%s: next time only this is explained: %s" % [row[0], taught])
		if row[0] == "clean":
			for frame in 20:
				level.mode_time = 0
				game.simulate(1.0 / 60, false)
			check(level.armor == level.boss_armor - 1, "one hook is one bolt, however long the landing takes")
		game.story.retry()
		level = game.district_course
		check(level.hook.is_empty() and level.strain() == 0 and game.grapple.anchor.is_empty(), "and a restart leaves nothing hanging")
	cues.missed.clear()
	for part in ["letgo", "grapple", "deck", "letgo"]:
		cues.miss(part)
		var taught: Array = ["grapple", "letgo", "deck"].filter(func(id: String) -> bool: return not cues.known(id))
		check(taught == [part], "after different mistakes only the latest is explained: %s" % [taught])
	cues.missed.clear()
	# The boom gives way a little more with each bolt.
	var sags := []
	for armor in [4, 3, 2, 1]:
		level.armor = armor
		sags.append(level.sag())
	check(sags[0] == 0 and sags[1] > 0 and sags[2] > sags[1] and sags[3] > sags[2], "the boom sags further with every bolt: %s" % [sags])

func rules() -> void:
	enter(0)
	check(level.door_total() == 6 and level.strikes == 3 and level.mode == "away" and level.boss_armor == 4, "six names, three stumbles, four pieces of armor")
	var anchors := [0, 0, 0]
	for item in level.course:
		if item[1] == "anchor": anchors[level.section_at(item[0])] += 1
	check(anchors == [1, 3, 4], "one anchor, then three, then two pairs")
	check(game.story.has_perk("cable"), "Tether has the long cable")

	# Boom and stomp: one safe answer each.
	for lane in ["high", "low"]:
		for answer in ["stand", "slide", "jump"]:
			enter(3)
			level.attack = lane
			level.attacks.clear()
			level.wind = 0.9
			level.set_mode("warn")
			until(func() -> bool:
				if answer == "jump" and level.mode == "warn" and level.mode_time > level.wind - 0.15 and game.grounded: game.jump_buffer = 0.14
				return level.mode == "walk", answer == "slide")
			var safe: bool = level.strikes == 3
			if lane == "high" and answer != "jump": check(safe == (answer == "slide"), "boom against %s" % answer)
			if lane == "low": check(safe == (answer == "jump"), "stomp against %s" % answer)
	# The falling block: jumped or hit.
	for jumps in [true, false]:
		enter(3)
		level.fight_from = 0
		level.attacks = [[0.0, "rivet"]]
		game.simulate(1.0 / 60, false)
		check(level.mode == "drop" and game.obstacles.size() == 1, "GANTRY drops one block")
		until(func() -> bool:
			var block: Dictionary = game.obstacles[0]
			if jumps and block.x - game.x < 100 and block.x > game.x and game.grounded: game.jump_buffer = 0.14
			return game.x > block.x + 150)
		check((level.strikes == 3) == jumps, "a falling block against %s" % ("a jump" if jumps else "running on"))

	# The hook: only a swing released on the cue pulls a bolt.
	enter(3)
	level.offer_hook()
	check(game.gaps.filter(func(gap: Vector2) -> bool: return gap.y > game.x and gap.x < game.x + 1500).is_empty(), "GANTRY's hook leaves the deck whole")
	level.strikes = 2
	swing(true)
	check(level.mode == "stagger" and level.armor == 3 and level.strikes == 2, "letting go on the cue pulls a bolt, and no stumble comes back")
	enter(3)
	swing(false)
	check(level.mode == "walk" and level.armor == 4 and level.strikes == 3, "letting go early pulls nothing and costs no stumble")
	enter(3)
	level.attacks.clear()
	level.offer_hook()
	until(func() -> bool: return level.mode != "offer")
	check(level.mode == "walk" and level.armor == 4 and level.rounds == 2 and level.attacks[-1][1] == "swing" and level.attacks.size() == (4 if level.attacks.any(func(item: Array) -> bool: return item[1] == "hoist") else 3), "running past the hook leads to another approach")
	var first: Dictionary = level.hook
	level.attacks.clear()
	until(func() -> bool: return level.mode == "offer")
	check(level.mode == "offer" and not is_same(first, level.hook) and level.hook.x > game.x + 600, "the hook comes round again")

	flats()
	pools()
	openings()
	hoist()
	outcomes()
	enter(3)
	level.armor = 1
	level.hull = 0
	swing(true)
	check(level.mode == "down" and level.armor == 0 and not level.take_hit(), "a beaten GANTRY cannot hurt you")
	finish_last("GANTRY")
