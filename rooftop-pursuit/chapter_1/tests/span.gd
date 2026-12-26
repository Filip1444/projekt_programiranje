extends "res://global/tests/district_test.gd"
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
	list.append(["gantry-hook", func(at) -> void:
		at.offer_hook()
		at.distance = 800
		at.mode_time = 1.0
		at.hook.y = at.HOOK_Y
		game.x += 420])
	list.append(["gantry-swing", func(_at) -> void: swing(true, 0.2)])
	list.append(["gantry-stagger", func(at) -> void:
		swing(true)
		until(func() -> bool: return at.mode_time > 0.35)])
	list.append(["gantry-fall", func(at) -> void:
		at.armor = 1
		swing(true)
		until(func() -> bool: return at.mode_time > 1.45)])
	return list

## Takes GANTRY's hook. Lets go on the cue, or straight away. A stop angle leaves the runner swinging.
func swing(on_cue: bool, stop: float = 9.0) -> void:
	level.attacks.clear()
	if level.mode != "offer": level.offer_hook()
	for frame in 400:
		if level.mode != "offer" or (game.grapple.active and game.grapple.angle > stop): return
		var holding: bool = level.hook.x - game.x < 210 and level.hook.x - game.x > 45
		if game.grapple.active: holding = on_cue and not game.grapple.can_release
		game.simulate(1.0 / 60, false, false, false, holding)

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
	check(level.door_total() == 7 and level.strikes == 3 and level.mode == "away" and level.boss_armor == 4, "seven bolts, three stumbles, four pieces of armor")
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
			level.set_mode("warn")
			until(func() -> bool:
				if answer == "jump" and level.mode == "warn" and level.mode_time > level.WARNING - 0.15 and game.grounded: game.jump_buffer = 0.14
				return level.mode == "walk", answer == "slide")
			var safe: bool = level.strikes == 3
			if lane == "high" and answer != "jump": check(safe == (answer == "slide"), "boom against %s" % answer)
			if lane == "low": check(safe == (answer == "jump"), "stomp against %s" % answer)
	# The falling block: jumped or hit.
	for jumps in [true, false]:
		enter(3)
		level.attacks = [[-900, "rivet"]]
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
	check(level.mode == "stagger" and level.armor == 3 and level.strikes == 3, "letting go on the cue pulls a bolt and gives a stumble back")
	enter(3)
	swing(false)
	check(level.mode == "walk" and level.armor == 4 and level.strikes == 3, "letting go early pulls nothing and costs no stumble")
	enter(3)
	level.attacks.clear()
	level.offer_hook()
	until(func() -> bool: return level.mode != "offer")
	check(level.mode == "walk" and level.armor == 4 and level.attacks.size() == 4, "running past the hook starts the same attacks again")
	var first: Dictionary = level.hook
	level.attacks.clear()
	until(func() -> bool: return level.mode == "offer")
	check(level.mode == "offer" and not is_same(first, level.hook) and level.hook.x > game.x + 600, "the hook comes round again")

	outcomes()
	enter(3)
	level.armor = 1
	swing(true)
	check(level.mode == "down" and level.armor == 0 and not level.take_hit(), "a beaten GANTRY cannot hurt you")
	finish_last("GANTRY")
