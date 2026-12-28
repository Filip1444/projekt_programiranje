extends "res://../DEBUG/tests/global/district_test.gd"
## Rules of the Skybridge course and the WARDEN fight.

func district_id() -> String: return "skybridge"
func slot() -> int: return 5

func pose(mode: String, attack: String, time: float, armor: int) -> Callable:
	return func(at) -> void:
		game.motion_enabled = false
		game.controls.contrast = false
		at.armor = armor
		at.attack = attack
		at.distance = at.AHEAD
		at.set_mode(mode)
		at.mode_time = time

func shots() -> Array:
	var all := [["block", 600], ["spring", 3450], ["gate", 4560], ["sealed", 12850], ["lamps", 16700], ["convoy", 18900], ["convoybar", 19300], ["mine", 24100], ["heavy", 26400],
		["warden-stand", pose("walk", "", 0.5, 6)], ["warden-order", pose("pull", "home", 0.5, 2)],
		["cell-call", pose_cell(0, 0.6)], ["cell-down", pose_cell(0, 0.9)], ["cell-one", pose_cell(0, 2.0)], ["cell-high", pose_cell(2, 3.4, 1)], ["cell-low", pose_cell(2, 1.6)], ["cell-last", pose_cell(5, 6.0, 2)],
		["cell-blown", pose_cell(0, 2.2, 1, 0.16)], ["cell-struck", pose_cell(1, 2.6, 2, 0.5)], ["cell-struck-bare", pose_cell(5, 3.0, 3, 0.7)], ["cell-lifted", pose_cell(1, 5.9)]]
	# The beam in every phase, at both ends of WARDEN's reach.
	for since in [-0.7, -0.4, -0.1, 0.01, 0.04, 0.07, 0.1, 0.2, 0.26, 0.29, 0.32, 0.35]: all.append(["beam%+.2f" % since, pose_volley("high", 6, since)])
	for far in [440.0, 560.0, 700.0, 1000.0]: all.append(["beam-at-%d" % far, pose_volley("high", 2, 0.12, far)])
	for since in [-0.5, -0.1, 0.03, 0.15, 0.3]: all.append(["wave%+.2f" % since, pose_volley("low", 5, since)])
	all.append(["feint-high", pose_feint("?high low", 0.3)])
	all.append(["feint-low", pose_feint("?low high", 0.3)])
	all.append(["combo", pose_volley("low high", 3, 0.32)])
	for row in [["reach", 5, "low", 0.1], ["windlow", 5, "low", 0.8], ["thrown", 5, "low", 1.3], ["gone", 5, "low", 3.0], ["back", 5, "low", 3.6], ["catch", 5, "low", 4.35], ["windhigh", 4, "high", 0.8], ["high", 4, "high", 1.45], ["halves", 3, "low", 1.55], ["halves-wind", 3, "low", 1.4], ["halves-back", 3, "low", 4.6]]:
		all.append(["disc-" + row[0], pose_disc(row[1], row[2], row[3])])
	all.append(["disc-aside", pose_disc(5, "low", 1.3, 0.2)])
	all.append(["disc-struck", pose_disc(5, "low", 1.3, 0.55)])
	for row in [[0.4, 6], [1.6, 6], [2.9, 6], [2.9, 1]]: all.append(["open-%.1f-%d" % row, pose_open(row[0], row[1])])
	for row in [[0.4, 6], [0.8, 6], [1.1, 5], [1.35, 5], [0.6, 2]]: all.append(["blast-%.2f-%d" % row, pose_blast(row[0], row[1])])
	for t in [0.2, 0.6, 0.9, 1.2, 1.5]: all.append(["shieldfall-%.1f" % t, func(at) -> void:
		pose("stagger", "", t, 3).call(at)
		at.shield_fall = t
		at.shield_x = at.boss_x() + 56 - t * 250])
	for t in [0.1, 0.35, 0.7, 1.05, 1.35, 1.6, 1.9, 2.2, 2.55, 2.68, 2.8, 3.3, 3.9]: all.append(["down-%.2f" % t, pose_down(t)])
	# With high contrast.
	for row in [["beam", pose_volley("high", 6, 0.1)], ["wave", pose_volley("low", 6, 0.1)], ["disc", pose_disc(5, "low", 1.3)], ["disc-back", pose_disc(4, "high", 3.0)], ["open", pose_open(2.9, 6)], ["blast", pose_blast(1.1, 6)]]:
		all.append(["contrast-" + row[0], func(at) -> void:
			row[1].call(at)
			game.controls.contrast = true])
	return all

## since: from the moment the first blow lands.
func pose_volley(words: String, armor: int, since: float, far: float = 610.0) -> Callable:
	return func(at) -> void:
		pose("walk", "", 0.0, armor).call(at)
		at._start_volley(words)
		at.mode_time = at.volley.at[0] + since
		at.distance = far

func pose_feint(words: String, time: float) -> Callable:
	return func(at) -> void:
		pose("walk", "", 0.0, 4).call(at)
		at._start_volley(words)
		at.mode_time = time

func pose_disc(armor: int, lane: String, time: float, after: float = -1.0) -> Callable:
	return func(at) -> void:
		pose("walk", "", 0.0, armor).call(at)
		at._start_throw()
		if armor > 3:
			at.discs[0].lane = lane
			at.discs[0].back = lane
		game.motion_enabled = true
		game.story.plating = false
		var bot = load("res://../DEBUG/tests/c1/bots/skybridge.gd")
		for step in int(time * 60):
			var input := {"jump": false, "duck": false, "shoot": false}
			bot.shield(game, at, input, false)
			if input.jump: game.jump_buffer = 0.14
			game.simulate(1.0 / 60, input.duck)
		if after >= 0:
			while at.discs[0].state == "out": at._hit_disc(at.discs[0])
			for step in int(after * 60): game.simulate(1.0 / 60, false)

func pose_open(time: float, armor: int) -> Callable:
	return func(at) -> void:
		pose("walk", "", 0.0, armor).call(at)
		at.plan.clear()
		at._next()
		at.mode_time = time

func pose_blast(time: float, armor: int) -> Callable:
	return func(at) -> void:
		pose("open", "", 0.0, armor).call(at)
		at._let_go()
		at.mode_time = time

func pose_down(time: float) -> Callable:
	return func(at) -> void:
		pose("open", "", 0.5, 1).call(at)
		at.core = 1
		at._hit_core()
		game.particles.clear()
		game.motion_enabled = true
		for step in int(time * 60): game.simulate(1.0 / 60, false)

## A cell with some of its locks broken, and then some time to see what follows.
func pose_cell(turn: int, time: float, broken: int = 0, after: float = 0.0) -> Callable:
	return func(at) -> void:
		pose("walk", "", 0.0, 6 - turn).call(at)
		at.plan = ["cell"]
		at._next()
		at.cage.locks = [["run"], ["run", "jump"], ["slide", "jump", "run"], [], [], ["jump", "slide", "run"]][turn]
		game.gunplay.ammo = 6
		at.game.simulate(1.0 / 60, false)
		var steps := int(time * 60)
		for step in steps:
			if step == int(steps * 0.8): for k in broken: at._break_lock()
			if at.mode in ["blown", "struck", "open"]: break
			var low: bool = at.lit_lock() == "slide"
			if at.lit_lock() == "jump" and game.grounded and step > steps - 24: game.jump_buffer = 0.14
			game.simulate(1.0 / 60, low)
		for step in int(after * 60): game.simulate(1.0 / 60, false)

## The plating would hide the first hit of every check.
func start(section: int = 0) -> void:
	enter(section)
	game.story.plating = false

func fight(armor: int = 6) -> void:
	start(3)
	level.armor = armor
	level.distance = level.AHEAD
	level.plan.clear()
	level.wait = 99.0

## Fires whenever the gun allows, until done() or the limit.
func shoot_until(done: Callable, limit: int = 300, duck: bool = false) -> void:
	until(func() -> bool:
		if done.call(): return true
		game.gunplay.fire()
		return false, duck, limit)

## Puts one move in front of a runner played by `answer` (a line of input for the frame),
## and says what it cost and which modes were seen.
func face(armor: int, begin: Callable, answer: Callable, limit: int = 720) -> Dictionary:
	fight(armor)
	game.gunplay.ammo = 6
	var seen := {"modes": {}, "stumbles": 0, "left": 0.0}
	begin.call()
	for frame in limit:
		seen.modes[level.mode] = true
		if level.mode in ["walk", "stagger", "down", "struck"]: break
		var input := {"jump": false, "duck": false, "shoot": false}
		answer.call(input)
		if input.jump: game.jump_buffer = 0.14
		if input.shoot: game.gunplay.fire()
		game.simulate(1.0 / 60, input.duck)
	seen.stumbles = 3 - level.strikes
	return seen

## Every volley there is, at every piece of armor: played well, and played wrong.
func volleys() -> void:
	var bot = load("res://../DEBUG/tests/c1/bots/skybridge.gd")
	var good := func(input: Dictionary) -> void:
		for obstacle in game.obstacles:
			var distance: float = obstacle.x - game.x
			if distance > 80 and distance < 105 and game.grounded: input.jump = true
		bot.blows(game, level, input)
	var stand := func(_input: Dictionary) -> void: pass
	var low := func(input: Dictionary) -> void: input.duck = true
	var up := func(input: Dictionary) -> void: input.jump = game.grounded and level.mode_time > level.volley.at[0] - 0.2
	for armor in range(6, 0, -1):
		var failed: Array = []
		for words in level.SINGLES + level.PAIRS + level.FEINTS + level.TRIPLES + level.MINES + ["?low high low", "?high low high"]:
			var begin := func() -> void: level._start_volley(words)
			if face(armor, begin, good).stumbles != 0: failed.append(words + " played well")
			if face(armor, begin, stand).stumbles != 1: failed.append(words + " ignored")
			if "low" in words.trim_prefix("?low").trim_prefix("?high") and face(armor, begin, low).stumbles != 1: failed.append(words + " slid under")
		check(failed.is_empty(), "armor %d: every volley can be passed clean, and ignoring one costs one stumble %s" % [armor, failed])
	check(face(6, func() -> void: level._start_volley("high"), low).stumbles == 0 and face(6, func() -> void: level._start_volley("low"), up).stumbles == 0, "slide under the cannon, jump the shockwave")
	check(level.WARNINGS.min() >= 0.6 and level.LOW_THEN_HIGH.min() >= 0.75 and level.HIGH_THEN_LOW.min() >= 0.6 and level.THROW_WARNINGS.min() >= 0.6 and level.BACK_WARNING >= 0.6 and level.OVERLOAD >= 0.6, "nothing comes with less than 0.6 s of warning")
	# And that is how long each lane can really be seen before its blow.
	var shortest := 9.0
	for armor in range(6, 0, -1):
		for words in level.PAIRS + level.TRIPLES + ["low low", "high high"]:
			fight(armor)
			level._start_volley(words)
			var seen := {}
			for frame in 400:
				if level.mode != "volley": break
				for n in level.coming(): seen[n] = seen.get(n, 0) + 1
				level.strikes = 3
				game.simulate(1.0 / 60, false)
			for n in level.volley.at.size(): shortest = minf(shortest, seen.get(n, 0) / 60.0)
	check(shortest >= 0.58, "every blow of a volley is announced for %.2f s or more" % shortest)
	# A feint hurts nobody, and the real one still has its whole warning.
	fight(4)
	level._start_volley("?high low")
	check(level.feinting() and level.attack == "high" and is_equal_approx(level.volley.at[0], level.FEINT + level.warning()), "a feint comes before a whole warning")
	# Another order every time, and what belongs where.
	for stage in 6:
		fight(6 - stage)
		var kinds := {}
		var always := true
		for turn in 40:
			var made: Array = level.setup_round()
			kinds["/".join(made)] = true
			if stage == 0 and made[-1] != "cell" or stage == 1 and made[-1] != "disc" or stage == 3 and made[0] != "home": always = false
			if stage < 3 and ("home" in made or "home low" in made): always = false
		check(kinds.size() >= 2 and always, "piece %d: %d different rounds" % [stage + 1, kinds.size()])

## The shield: over it, under it, and back into the one who threw it.
func shield() -> void:
	var bot = load("res://../DEBUG/tests/c1/bots/skybridge.gd")
	var dodge := func(input: Dictionary) -> void: bot.shield(game, level, input, false)
	var stand := func(_input: Dictionary) -> void: pass
	var shoot := func(input: Dictionary) -> void: bot.shield(game, level, input, true)
	var high_shot := func(input: Dictionary) -> void:
		bot.shield(game, level, input, false)
		for part in level.discs:
			if part.state != "out" or part.x < 150: continue
			input.duck = false
			if game.grounded and part.x > 330: input.jump = true
			if absf(game.gunplay.gun_y() - part.y) < 24: input.shoot = true
	for out in ["low", "high"]:
		for back in ["low", "high"]:
			var begin := func() -> void:
				level._start_throw()
				level.discs[0].merge({"lane": out, "back": back, "hp": level.DISC_HITS[out], "most": level.DISC_HITS[out]}, true)
			var clean: Dictionary = face(5, begin, dodge)
			check(clean.stumbles == 0 and level.mode == "walk" and not level.bonus and level.discs[0].state == "caught", "the shield out %s and back %s is dodged, and WARDEN catches it" % [out, back])
			check(face(5, begin, stand).stumbles == 1, "standing still in front of it costs one stumble")
	var hit := func() -> void:
		level.throws = 0
		level._start_throw()
	check(face(5, hit, shoot).modes.has("struck") and level.strikes == 3 and level.mode != "throw", "three shots send the low one back into WARDEN")
	fight(5)
	hit.call()
	check(level.discs[0].lane == "low" and level.discs[0].back == "low", "the first one is low both ways")
	until(func() -> bool: return level.discs[0].state == "out")
	level._hit_disc(level.discs[0])
	check(level.discs[0].hp == 2 and level.discs[0].state == "out", "one hit is not enough")
	level._hit_disc(level.discs[0])
	level._hit_disc(level.discs[0])
	until(func() -> bool: return level.mode == "open", false, 200)
	check(level.mode == "open" and level.chance > level.CHANCES[1] and level.armor == 5, "the ribs stay open longer after that")
	var up := func() -> void:
		level._start_throw()
		level.discs[0].merge({"lane": "high", "back": "high", "hp": 2, "most": 2}, true)
	check(face(5, up, high_shot).modes.has("struck") and level.strikes == 3, "the high one is shot from a jump")
	fight(5)
	up.call()
	until(func() -> bool:
		game.gunplay.fire()
		return level.discs[0].state in ["away", "spent"], false, 300)
	check(level.discs[0].hp == 2 and level.strikes == 2, "a standing shot passes under the high one")
	# Its two halves.
	for armor in [3, 2, 1]:
		for turn in 6:
			var clean: Dictionary = face(armor, func() -> void: level._start_throw(), dodge)
			check(clean.stumbles == 0 and level.discs.size() == 2 and level.mode == "walk", "armor %d: both halves dodged, %s and back %s" % [armor, level.discs.map(func(part): return part.lane), level.discs.map(func(part): return part.back)])
		check(face(armor, func() -> void: level._start_throw(), stand).stumbles in [1, 2], "ignoring them out and back costs a stumble each way at most")

## The ribs are open and nobody breaks the core.
func too_late() -> void:
	var bot = load("res://../DEBUG/tests/c1/bots/skybridge.gd")
	var begin := func() -> void: level._next()
	var good := func(input: Dictionary) -> void:
		if level.mode == "volley": bot.blows(game, level, input)
	var stand := func(_input: Dictionary) -> void: pass
	for armor in range(6, 0, -1):
		var clean: Dictionary = face(armor, begin, good)
		check(clean.stumbles == 0 and clean.modes.has("volley") and level.armor == armor, "armor %d: the core goes off, and it can be survived" % armor)
		for way in [stand, func(input: Dictionary) -> void: input.duck = true, func(input: Dictionary) -> void: input.jump = game.grounded and level.mode == "volley"]:
			var worst: int = face(armor, begin, way).stumbles
			check(worst <= 1, "and a wrong answer costs %d stumble" % worst)
		check(face(armor, begin, stand).stumbles == 1 and level.mode == "walk" and level.plan.size() > 0, "standing still costs one, and the next round leads to another opening")
		# Ribs that open on an empty gun still give time enough.
		var empty: Dictionary = face(armor, func() -> void:
			level._next()
			game.gunplay.ammo = 0, func(input: Dictionary) -> void: input.shoot = level.mode == "open" and level.mode_time > 0.25)
		check(empty.stumbles == 0 and level.armor == armor - 1, "an empty gun can still break it")
	fight(5)
	level._next()
	level.core = 1
	level.mode_time = level.chance * 0.5
	var early: int = level.bars_lit()
	level.mode_time = level.chance * 0.9
	check(early > 0 and early < level.BARS and level.bars_lit() == level.BARS and level.is_late(), "the bars around the core count the time")
	until(func() -> bool: return level.mode == "volley")
	check(level.core == level.core_most(), "what was shot off the core comes back")
	fight()
	until(func() -> bool: return game.slide, true)
	level._next()
	shoot_until(func() -> bool: return level.mode != "open", 260, true)
	check(level.armor == 6 and level.core == level.core_most(), "sliding shots pass under the light")

func fall() -> void:
	fight(1)
	level._next()
	level.core = 1
	level._hit_core()
	check(level.mode == "down" and not level.take_hit(), "a beaten WARDEN cannot hurt you")
	var frames := {}
	var clock_ := 0.0
	while level.mode == "down" and clock_ < 6:
		frames[level.fall_frame()] = true
		game.simulate(1.0 / 60, false)
		clock_ += 1.0 / 60
	check(frames.size() == 12 and clock_ > 3 and clock_ < 4 and level.strikes == 3, "it falls in twelve pictures and %.1f s" % clock_)
	check(level.wreck_x > 0 and level.wreck_speed == 0 and level.pieces_off.size() == 7 and level.last != null, "and stays on the bridge, with what came off it, when the next thing begins")

## The cell: every lock gives to one stance, and the door goes into WARDEN.
func cells() -> void:
	var answer := func(turn: int, locks: Array, stances: Array, empty: bool, limit: int = 700) -> Dictionary:
		fight(6 - turn)
		level.plan = ["cell"]
		level.wait = 0.0
		if empty: game.gunplay.ammo = 0
		var seen := {"modes": {}, "left": 0.0}
		for frame in limit:
			seen.modes[level.mode] = true
			if level.mode == "open": break
			var stance := ""
			if level.mode == "cell" and level.cage.state == "down": level.cage.locks = locks
			if level.caged():
				stance = stances[mini(level.cage.broken, stances.size() - 1)]
				seen.left = level.CALL + level.CLOSES[level.cage.locks.size()] - level.mode_time
			var ready_: bool = stance == "run" and game.grounded and not game.slide or stance == "slide" and game.slide
			if stance == "jump":
				if game.grounded: game.jump_buffer = 0.14
				ready_ = absf(game.FLOOR - game.gunplay.gun_y() - 160) < 22
			if ready_: game.gunplay.fire()
			game.simulate(1.0 / 60, stance == "slide")
		return seen
	for turn in 3:
		for locks in level.CELLS[turn]:
			for empty in [false, true]:
				var seen: Dictionary = answer.call(turn, locks, locks, empty)
				check(seen.modes.has("struck") and level.mode == "open" and level.strikes == 3 and level.armor == 6 - turn and level.chance > level.CHANCES[turn] and seen.left > 0.4,
					"cell %s%s: the door goes into WARDEN with %.1f s left, and its ribs stay open longer" % [locks, " with an empty gun" if empty else "", seen.left])
	for lock in ["slide", "run", "jump"]:
		for stance in ["slide", "run", "jump"]:
			fight(5)
			level.plan = ["cell"]
			level.wait = 0.0
			until(func() -> bool: return level.mode == "cell")
			level.cage.locks = [lock]
			for frame in 200:
				if level.mode != "cell": break
				if level.caged():
					if stance == "jump" and game.grounded: game.jump_buffer = 0.14
					if (stance == "run" and game.grounded and not game.slide) or (stance == "slide" and game.slide) or (stance == "jump" and absf(game.FLOOR - game.gunplay.gun_y() - 160) < 22): game.gunplay.fire()
				game.simulate(1.0 / 60, stance == "slide" and level.caged())
			check((level.mode in ["blown", "struck"]) == (lock == stance), "a %s lock against a %s shot" % [lock, stance])
	# Doing nothing costs one stumble, and the ribs still open.
	var none: Dictionary = answer.call(1, ["run", "jump"], [""], false)
	check(not none.modes.has("struck") and level.strikes == 2 and level.mode == "open" and is_equal_approx(level.chance, level.CHANCES[1]), "nobody shoots: one stumble, the cell lifts, and the ribs open as always")
	until(func() -> bool: return level.cage.is_empty(), false, 200)
	check(level.cage.is_empty(), "nothing of it stays behind")
	fight(5)
	level.plan = ["cell"]
	level.wait = 0.0
	until(func() -> bool: return level.caged())
	check(level.TEETH[0] < -100 and level.TEETH[1] < -13 and level.CELL_TALL > 136 + 65 + 10, "there is room in it to run and to jump")
	game.story.retry()
	check(level.cage.is_empty() and level.lit_lock() == "", "a retry opens the cell")

func rules() -> void:
	enter(0)
	check(level.door_total() == 7 and level.strikes == 3 and game.combat_mode and level.mode == "away", "seven couriers, three stumbles, armed, no WARDEN yet")
	level.hurt("TEST")
	var first: int = level.strikes
	level.hurt_time = 0
	level.hurt("TEST")
	check(first == 3 and level.strikes == 2, "the plating absorbs the first hit only")

	# Gates.
	for answer in ["stand", "slide", "shoot"]:
		start(0)
		var gate: Dictionary = level.gates[0]
		game.obstacles.assign([gate.obstacle])
		game.gaps.clear()
		game.x = gate.x - 600
		if answer == "shoot": game.gunplay.fire()
		until(func() -> bool: return game.x > gate.x + 130, answer == "slide")
		check((level.strikes == 3) == (answer != "stand") and gate.raised == (answer == "shoot"), "a gate against %s" % answer)
	start(0)
	game.x = level.gates[0].x - 1000
	game.gunplay.fire()
	until(func() -> bool: return false, false, 5)
	check(not level.gates[0].raised, "a lock out of sight cannot be shot")

	volleys()
	shield()

	# COME HOME.
	for slides in [true, false]:
		fight(3)
		level.plan = ["home"]
		level.wait = 0.0
		until(func() -> bool: return level.mode == "pull", slides)
		var began: bool = level.mode == "pull" and level.strikes == 3
		until(func() -> bool: return level.mode == "open", slides)
		check(began and level.mode == "open" and (level.strikes == 3) == slides, "the order is %s, and then the ribs open" % ("slid under" if slides else "a stumble when ignored"))

	# The longest pull outlasts the moment nothing can hurt after a stumble. It still costs one.
	for shell in [false, true]:
		fight(2)
		game.story.plating = shell
		level.plan = ["home"]
		level.wait = 0.0
		until(func() -> bool: return level.mode == "pull")
		level.pull_time = 1.25
		until(func() -> bool: return level.mode != "pull")
		check(level.dragged and level.strikes == (3 if shell else 2) and not game.story.plating, "a pull of 1.25 s costs %s" % ("the shell and nothing more" if shell else "one stumble"))

	# What the line shows is what the lane did: it breaks only when nobody was in it.
	for duck in ["before", "warning", "halfway", "never", "let go"]:
		fight(3)
		level.plan = ["home"]
		level.wait = 0.0
		var broke := false
		var early := false
		for frame in 220:
			var pull: bool = level.mode == "pull"
			var low: bool = {"before": true, "warning": level.mode in ["order", "pull"], "halfway": pull and level.mode_time > level.pull_time / 2, "never": false, "let go": not (pull and level.mode_time > level.pull_time / 2)}[duck]
			game.simulate(1.0 / 60, low)
			broke = broke or level.snapped >= 0
			early = early or (level.snapped >= 0 and level.mode == "pull")
			if level.mode == "open": break
		var clean: bool = duck in ["before", "warning"]
		check(broke == clean and not early and level.dragged != clean and (level.strikes == 3) == clean, "the line %s when the slide is: %s" % ["snaps" if clean else "holds", duck])
	enter(3)
	level.armor = 3
	level.plan = ["home"]
	level.wait = 0.0
	level.distance = level.AHEAD
	until(func() -> bool: return level.mode == "pull")
	until(func() -> bool: return level.mode_time > 0.6)
	check(level.strikes == 3 and level.dragged and level.snapped < 0 and game.story.shell_age >= 0 and level.distance < level.AHEAD - 60, "a pull the shell takes still drags, and the shell is seen breaking")
	game.story.leave()
	check(game.story.shell_age < 0, "leaving the story leaves no pieces of it behind")

	cells()

	# The ribcage.
	fight()
	shoot_until(func() -> bool: return false, 110)
	check(level.armor == 6 and level.core == level.core_most() and game.gunplay.ammo < 6, "shots ring off the closed ribs")
	fight()
	level.strikes = 1
	level.set_mode("open")
	shoot_until(func() -> bool: return level.core == 1)
	check(level.armor == 6 and level.mode == "open", "three hits are not enough")
	shoot_until(func() -> bool: return level.mode != "open")
	check(level.armor == 5 and level.mode == "stagger" and level.strikes == 1 and not level.bare(), "four hits break one piece, and no stumble comes back")
	fight(4)
	level.set_mode("open")
	shoot_until(func() -> bool: return level.mode != "open")
	check(level.armor == 3 and level.bare() and level.shield_fall >= 0, "the third piece takes its shield")
	too_late()
	fall()
	finish_last("WARDEN")
