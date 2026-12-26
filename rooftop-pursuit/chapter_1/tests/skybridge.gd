extends "res://global/tests/district_test.gd"
## Rules of the Skybridge course and the WARDEN fight.

func district_id() -> String: return "skybridge"
func slot() -> int: return 5

func pose(mode: String, attack: String, time: float, armor: int) -> Callable:
	return func(at) -> void:
		at.armor = armor
		at.attack = attack
		at.distance = at.AHEAD
		at.set_mode(mode)
		at.mode_time = time

func shots() -> Array:
	return [["block", 600], ["spring", 3450], ["gate", 4560], ["sealed", 12850], ["lamps", 16700], ["convoy", 18900], ["convoybar", 19300], ["mine", 24100], ["heavy", 26400],
		["warden-stand", pose("walk", "", 0.5, 6)], ["warden-aim", pose("warn", "high", 0.7, 6)], ["warden-cannon", pose("strike", "high", 0.15, 5)], ["warden-ram", pose("strike", "low", 0.15, 5)],
		["warden-order", pose("pull", "home", 0.5, 2)], ["warden-open", pose("open", "", 1.0, 3)], ["warden-shield", func(at) -> void:
			pose("stagger", "", 0.55, 3).call(at)
			at.shield_fall = 0.55
			at.shield_x = at.boss_x() + 56], ["warden-down", pose("down", "", 1.0, 0)]]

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

	# Cannon and shockwave: one safe answer each.
	for lane in ["high", "low"]:
		for answer in ["stand", "slide", "jump"]:
			if lane == "high" and answer == "jump": continue
			fight()
			level.attack = lane
			level.set_mode("warn")
			until(func() -> bool:
				if answer == "jump" and level.mode == "warn" and level.mode_time > level.WARNING - 0.15 and game.grounded: game.jump_buffer = 0.14
				return level.mode == "walk", answer == "slide")
			check((level.strikes == 3) == (answer == ("slide" if lane == "high" else "jump")), "%s against %s" % ["cannon" if lane == "high" else "shockwave", answer])

	# COME HOME.
	for slides in [true, false]:
		fight(3)
		level.plan = ["home"]
		level.wait = 0.0
		until(func() -> bool: return level.mode == "pull", slides)
		var began: bool = level.mode == "pull" and level.strikes == 3
		until(func() -> bool: return level.mode == "open", slides)
		check(began and level.mode == "open" and (level.strikes == 3) == slides, "the order is %s, and then the ribs open" % ("slid under" if slides else "a stumble when ignored"))

	# What the line shows is what the lane did: it breaks only when nobody was in it.
	for duck in ["before", "warning", "halfway", "never", "let go"]:
		fight(3)
		level.plan = ["home"]
		level.wait = 0.0
		var broke := false
		var early := false
		for frame in 220:
			var pull: bool = level.mode == "pull"
			var low: bool = {"before": true, "warning": level.mode in ["order", "pull"], "halfway": pull and level.mode_time > level.ORDER / 2, "never": false, "let go": not (pull and level.mode_time > level.ORDER / 2)}[duck]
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

	# Mines.
	for jumps in [true, false]:
		fight(3)
		level.plan = ["mine"]
		level.wait = 0.0
		until(func() -> bool:
			if jumps and not game.obstacles.is_empty() and game.obstacles[0].x - game.x < 95 and game.grounded: game.jump_buffer = 0.14
			return not game.obstacles.is_empty() and game.obstacles[0].x < game.x - 100, false, 260)
		check((level.strikes == 3) == jumps, "a mine is %s" % ("cleared by a jump" if jumps else "a stumble when ignored"))
	check(level.ROUNDS.slice(0, 3).all(func(turn): return turn.size() == 2) and level.ROUNDS.slice(3).all(func(turn): return "mine" in turn and turn[-1] == "home"), "mines and orders wait for the second phase")

	# The ribcage.
	fight()
	shoot_until(func() -> bool: return false, 110)
	check(level.armor == 6 and level.core == 4 and game.gunplay.ammo < 6, "shots ring off the closed ribs")
	fight()
	until(func() -> bool: return game.slide, true)
	level.set_mode("open")
	shoot_until(func() -> bool: return level.mode != "open", 200, true)
	check(level.armor == 6 and level.mode == "walk" and level.plan.size() == 2, "sliding shots pass under the light, and a missed opening comes round again")
	fight()
	level.strikes = 1
	level.set_mode("open")
	shoot_until(func() -> bool: return level.core == 1)
	check(level.armor == 6 and level.mode == "open", "three hits are not enough")
	shoot_until(func() -> bool: return level.mode != "open")
	check(level.armor == 5 and level.mode == "stagger" and level.strikes == 2 and not level.bare(), "four hits break one piece and give a stumble back")
	fight(4)
	level.set_mode("open")
	shoot_until(func() -> bool: return level.mode != "open")
	check(level.armor == 3 and level.bare() and level.shield_fall >= 0, "the third piece takes its shield")
	fight(1)
	level.set_mode("open")
	shoot_until(func() -> bool: return level.mode != "open")
	check(level.mode == "down" and not level.take_hit(), "a beaten WARDEN cannot hurt you")
	finish_last("WARDEN")
