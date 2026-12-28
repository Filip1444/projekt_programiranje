extends "res://../DEBUG/tests/global/district_test.gd"
## Rules of the Lowline course and the TRACE fight.

func district_id() -> String: return "lowline"
func slot() -> int: return 0

func shots() -> Array:
	var list := [["stall", 900], ["awning", 3600], ["gates", 14700], ["flood", 18700], ["patrol", 16850], ["tower", 21150], ["drop", 28000]]
	for lane in ["high", "low"]:
		list.append(["trace-warn-" + lane, claw(lane, "warn", 0.6)])
		list.append(["trace-early-" + lane, claw(lane, "warn", 0.2)])
		list.append(["trace-strike-" + lane, claw(lane, "strike", 0.1)])
		list.append(["trace-feint-" + lane, claw(lane, "feint", 0.35)])
	list.append(["trace-aim", func(at) -> void: chance(at, ["lock", []], 0.8, "aim")])
	list.append(["trace-lock", func(at) -> void: chance(at, ["lock", []], 0.5, "lock")])
	list.append(["trace-lock-air", func(at) -> void:
		chance(at, ["lock", []], at.FIRST_AIM - 0.25, "aim")
		game.jump_buffer = 0.14
		until(func() -> bool: return at.mode == "lock" and at.mode_time > 0.3)])
	list.append(["trace-snare", func(at) -> void: chance(at, ["snare", ["high"]], 0.5, "warn")])
	list.append(["trace-charge", func(at) -> void: charging(at, 2, 260)])
	list.append(["trace-smash", func(at) -> void:
		charging(at, 2, 260)
		var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
		for frame in 300:
			if at.smash.get("broken", false) and game.clock - at.smash.broke_at > 0.15: break
			bot.play()])
	list.append(["trace-crash", func(at) -> void:
		at.distance = 300.0
		at.height = 90.0
		at._crash()
		at.mode_time = 0.3])
	for time in [0.15, 0.4, 1.2, 1.6, 2.0, 2.3, 2.8, 3.4]: list.append(["trace-fall-%.1f" % time, func(at) -> void:
		game.motion_enabled = true
		at.distance = at.CLOSE + 40
		at.height = 92.0
		at.armor = 1
		at._crash()
		until(func() -> bool: return at.mode_time > time)
		game.set_deferred("motion_enabled", false)])
	# Somebody who slides for a long time, in every part of the fight.
	for pose in ["hover", "aim", "warn", "charge"]: list.append(["trace-slide-" + pose, func(at) -> void:
		quiet()
		game.motion_enabled = true
		until(func() -> bool: return game.slide and at.mode_time > 1.2, true, 200)
		at.attack = "high"
		at.trap.x = game.x + 420
		at.charge_at = INF
		at.set_mode(pose)
		at.warning = 0.85
		at.mode_time = 0.0
		until(func() -> bool: return at.mode_time > 0.45, true, 60)
		game.set_deferred("motion_enabled", false)])
	return list

func claw(lane: String, mode: String, time: float) -> Callable:
	return func(at) -> void:
		at.attack = lane
		at.set_mode(mode)
		at.mode_time = time
		at.distance = 180.0 if mode == "strike" else at.REST
		at.height = at.level_of(at.other(lane) if mode == "feint" else lane)

## One move on an empty roof, up to a moment of it.
func chance(at, move: Array, time: float, mode: String) -> void:
	quiet()
	at._begin(move)
	until(func() -> bool: return at.mode == mode and at.mode_time > time)

func quiet() -> void:
	game.obstacles.clear()
	level.pads.clear()
	level.towers.clear()
	level.attacks.clear()
	level.smash = {}
	level.charge_at = INF
	level.distance = level.REST

## A charge on an empty roof with that much armor gone.
func charging(at, gone: int, ahead: float) -> void:
	quiet()
	at.armor = at.boss_armor - gone
	at._set_trap(game.x + 10)
	until(func() -> bool: return at.mode == "charge" and (at.smash if not at.smash.is_empty() else at.trap).x - game.x < ahead)

## Lets one move play out against somebody who does `answer` for each claw: "right", "wrong", or a function.
func play_move(move: Array, answer: Callable = Callable(), gone: int = 0) -> Dictionary:
	enter(3)
	quiet()
	level.armor = level.boss_armor - gone
	game.stumble = 0
	level._begin(move)
	var told := {"claws": [], "feint": false, "gaps": [], "last": -9.0}
	var before := ""
	for frame in 600:
		if level.mode == "hover" and frame > 5 and not game.obstacles.any(func(o: Dictionary) -> bool: return o.x > game.x - 60): break
		if level.mode == "strike" and before != "strike":
			told.claws.append(level.attack)
			told.gaps.append(game.clock - told.last)
			told.last = game.clock
		if level.mode == "feint": told.feint = true
		before = level.mode
		var input := {"jump": false, "duck": false}
		if answer.is_valid(): answer.call(input)
		if input.jump: game.jump_buffer = 0.14
		game.simulate(1.0 / 60, input.duck)
	return told

func bot(input: Dictionary) -> void:
	var read: Dictionary = load("res://../DEBUG/tests/global/story_bot.gd").new(game).read(load("res://../DEBUG/tests/c1/bots/lowline.gd"))
	input.merge(read, true)

func chase_moves() -> void:
	check(level.WARNINGS.min() >= 0.6 and level.FOLLOW >= 0.6 and level.WARNINGS[0] > level.WARNINGS[-1], "no claw is announced for less than 0.6 s")
	for gone in 5:
		for row in [["high"], ["low"], ["high", "low"], ["low", "high"], ["low", "high", "low"], ["high", "low", "high"]]:
			var told := play_move(["claw", row], bot, gone)
			if told.claws != row or level.strikes != 3: check(false, "%s with %d plates gone: %s, %d left" % [row, gone, told.claws, level.strikes])
			if told.gaps.slice(1).any(func(gap: float) -> bool: return gap < 0.9): check(false, "two claws come %s apart" % [told.gaps])
	check(level.strikes == 3, "one, two and three claws in a row can be passed at every speed")
	var still := play_move(["claw", ["high", "low"]])
	check(level.strikes == 2, "standing through two claws costs one stumble (%d left)" % level.strikes)
	# A feint shows one claw and uses the other.
	for lane in ["high", "low"]:
		var told := play_move(["fake", [lane]], bot)
		check(told.feint and told.claws == [lane] and level.strikes == 3, "a feint ends in one claw, %s" % lane)
		# Whoever believes it, and notices a quarter of a second after the claw changes, is still safe.
		play_move(["fake", [lane]], func(input: Dictionary) -> void:
			if level.mode == "feint" or level.mode == "warn" and level.mode_time < 0.25:
				if lane == "low": input.duck = true
				elif level.mode == "feint" and level.mode_time > 0.5: input.jump = game.grounded
			else: bot(input), 4)
		check(level.strikes == 3, "falling for it leaves time for the right answer")
	# Pursuit Lock: the lane is where Vesper was, not where he is.
	for air in [false, true]:
		for right in [true, false]:
			var told := play_move(["lock", []], func(input: Dictionary) -> void:
				if level.mode == "aim":
					input.jump = air and level.mode_time > level.FIRST_AIM - 0.2 and level.mode_time < level.FIRST_AIM - 0.15
				elif right: bot(input))
			check(told.claws == ["high" if air else "low"], "caught %s, the claw goes %s" % ["in the air" if air else "on the roof", told.claws])
			check(level.strikes == (3 if right else 2), "and %s" % ("the other way is safe" if right else "staying there costs one stumble"))
	# The worst moment to jump: just before the picture, at every distance from it.
	var safe := true
	for step in 14:
		play_move(["lock", []], func(input: Dictionary) -> void:
			if level.mode == "aim" and absf(level.mode_time - (level.FIRST_AIM - step * 0.05)) < 0.009: input.jump = true
			elif level.mode != "aim" and not (level.mode == "lock" and level.mode_time < 0.25): bot(input))
		if level.strikes < 3: safe = false
	check(safe, "from any jump there is time to land and answer")
	play_move(["lock", []], func(input: Dictionary) -> void:
		if level.mode == "aim": input.duck = true
		else: bot(input))
	check(level.strikes == 3, "a slider is recorded low")
	# A net and a claw above it.
	for gone in 5:
		play_move(["snare", ["high"]], bot, gone)
		if level.strikes < 3: check(false, "the net with %d plates gone" % gone)
	check(level.strikes == 3, "the claw over a net leaves room to jump the net")
	# What stands in the way of a charge is smashed, whoever ran into it.
	for skin in ["sign", "wire", "tower"]:
		enter(3)
		level.trap_kind = skin
		charging(level, 2, 400)
		var player = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
		for frame in 400:
			if level.mode == "crash": break
			player.play()
		check(level.mode == "crash" and level.smash.get("broken", false) and level.strikes == 3, "TRACE goes through the %s before the %s" % [level.smash.skin, skin])
	# Chance: rounds differ, the first is always gentle.
	var orders := {}
	for turn in 12:
		enter(3)
		check(level.attacks.size() == 2 and level.attacks.all(func(one: Array) -> bool: return one[1][0] == "claw" and one[1][1].size() == 1), "the first round is two single claws") if turn == 0 else null
		level.dice.seed = turn
		level.armor = 1
		level._plan(game.x)
		orders[str(level.attacks.map(func(one: Array) -> Array: return one[1]))] = true
	check(orders.size() > 7, "the last round comes in %d of 12 different orders" % orders.size())
	# The glow of a long slide belongs to Vesper, not to the place where he usually is.
	enter(3)
	quiet()
	game.motion_enabled = true
	until(func() -> bool: return game.slide and game.clock > 0 and level.mode_time > 1.5, true, 200)
	check(game.slide and absf(game.view_x - game.VIEW) > 100 and absf(game.view.slide_heel().x - game.view_x - 31) < 1, "the glow of a long slide is at Vesper's heel, not under TRACE")
	game.motion_enabled = false

func opening() -> void:
	# QUICK FEET promises less than half the time, and only after an obstacle.
	enter(0)
	game.obstacles.clear()
	level.add_obstacle(game.x + 60, "stall")
	until(func() -> bool: return game.stumble > 0)
	var usual: float = game.DIFFICULTIES[game.difficulty].stun
	check(game.stumble < usual / 2 and "obstacle" in game.story.chapter().edge, "Vesper recovers from an obstacle in %.2f s instead of %.2f, and the card says so" % [game.stumble, usual])
	# The awning is marked until it has thrown somebody, and again after it was missed.
	game.cues.learned.clear()
	game.cues.missed.clear()
	game.story.furthest = 0
	enter(0)
	game.story.furthest = 0
	game.obstacles.clear()
	game.gaps.clear()
	var pad: float = level.pads[0]
	game.x = pad - 500
	check(not game.cues.known("pad"), "the first awning is marked")
	until(func() -> bool:
		if pad - game.x < 165 and game.grounded and game.x < pad: game.jump_buffer = 0.14
		return game.x > pad + 300)
	check(game.cues.known("pad"), "one bounce is enough")
	game.gaps.clear()
	game.obstacles.clear()
	pad = level.pads[1]
	game.x = pad - 300
	until(func() -> bool: return game.x > pad + 300)
	check(not game.cues.known("pad"), "running past one brings the mark back")
	game.story.retry()
	level = game.district_course
	check(not game.cues.known("pad"), "also on a retry")
	# TRACE runs into the thing itself, and stays there for a moment.
	for skin in ["sign", "wire", "tower"]:
		enter(3)
		game.obstacles.clear()
		level.pads.clear()
		level.towers.clear()
		level.trap_kind = skin
		level.attacks.clear()
		level._set_trap(game.x + 60)
		game.x = level.trap.x - 600
		var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
		for frame in 300:
			if level.mode == "crash": break
			bot.play()
		var trap: Dictionary = level.trap
		var nose: float = game.x - level.distance + 112
		check(level.mode == "crash" and trap.get("broken", false) and nose > trap.x and nose < trap.x + level.trap_width() + 60, "TRACE is in the %s when it breaks" % skin)
		var from: float = game.x - level.distance
		for frame in 12: game.simulate(1.0 / 60, false)
		check(absf(game.x - level.distance - from) < 12, "and does not slide away from it at once (%.0f)" % (game.x - level.distance - from))
		until(func() -> bool: return level.mode == "hover")
		check(level.strikes == 3 and level.distance > 300, "then it falls back")
	# The picture has turned around before the first claw.
	enter(2)
	game.obstacles.clear()
	game.gaps.clear()
	level.pads.clear()
	level.towers.clear()
	game.x = level.sections[3] - 5
	until(func() -> bool: return level.mode == "warn", false, 600)
	check(level.mode == "warn" and level.PREY - game.view_x < 15, "Vesper is where the fight is run from before the first warning (%d)" % game.view_x)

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
			quiet()
			level._warn(lane, level.WARNINGS[0])
			until(func() -> bool:
				if answer == "jump" and level.mode == "warn" and level.mode_time > level.warning - 0.15 and game.grounded: game.jump_buffer = 0.14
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
	opening()
	chase_moves()
	enter(3)
	level.armor = 1
	level.distance = level.CLOSE + 40
	level._crash()
	var fall := {"near": 999.0, "low": 999.0, "left": 0.0}
	until(func() -> bool:
		fall.near = minf(fall.near, level.distance)
		fall.low = minf(fall.low, level.height)
		fall.left = game.view_x - level.distance
		return level.mode_time > 3.2)
	check(fall.near > 95 and fall.near < 150 and is_equal_approx(fall.low, 60.0), "it reaches for him once more (%d px behind) and falls onto the roof" % fall.near)
	check(fall.left > 0 and level.last == null, "all of it in the picture (%d)" % fall.left)
	check(level.mode == "down" and not level.take_hit(), "a beaten TRACE cannot hurt you")
	finish_last("TRACE")
