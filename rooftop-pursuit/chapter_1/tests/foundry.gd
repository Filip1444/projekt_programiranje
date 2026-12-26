extends "res://global/tests/district_test.gd"
## Rules of the Foundry course and the CRUCIBLE fight.

func district_id() -> String: return "foundry"
func slot() -> int: return 3

func pose(mode: String, attack: String, time: float, armor: int) -> Callable:
	return func(at) -> void:
		at.armor = armor
		at.attack = attack
		at.distance = at.AHEAD
		at.set_mode(mode)
		at.mode_time = time

func shots() -> Array:
	return [["ingots", 600], ["bellows", 3500], ["scrap", 5300], ["press", 15080], ["lift", 19950], ["fire", 27050], ["climb", 27850], ["slag", 29345],
		["crucible-pour", pose("warn", "low", 0.7, 5)], ["crucible-fire", pose("strike", "low", 0.15, 5)], ["crucible-steam", pose("strike", "high", 0.15, 4)],
		["crucible-tank", pose("tank", "", 1.0, 4)], ["crucible-open", pose("open", "", 1.0, 2)], ["crucible-down", pose("down", "", 1.0, 0)]]

func fight(armor: int = 5) -> void:
	enter(3)
	level.armor = armor
	level.distance = level.AHEAD
	level.plan.clear()
	level.wait = 99.0

## Fires whenever the gun allows, standing, until done() or the limit.
func shoot_until(done: Callable, limit: int = 300, duck: bool = false) -> void:
	until(func() -> bool:
		if done.call(): return true
		game.gunplay.fire()
		return false, duck, limit)

func rules() -> void:
	enter(0)
	check(level.door_total() == 7 and level.strikes == 3 and game.combat_mode and level.mode == "away", "seven records, three stumbles, armed, no CRUCIBLE yet")

	# Scrap walls.
	for answer in ["shoot", "jump", "phase"]:
		enter(0)
		var wall: Dictionary = level.barricades[0]
		game.obstacles.clear()
		game.gaps.clear()
		game.x = wall.x - 500
		if answer == "shoot": game.gunplay.fire()
		until(func() -> bool:
			if answer == "jump" and wall.x - game.x < 125 and game.grounded: game.jump_buffer = 0.14
			if answer == "phase": game.entangled_time = 1.0
			return game.x > wall.x + 150)
		if answer == "shoot": check(wall.broken and level.strikes == 3 and game.gunplay.ammo == 5, "one round breaks a scrap wall")
		if answer == "jump": check(wall.broken and level.strikes == 2, "a scrap wall is too tall to jump, and breaks when hit")
		if answer == "phase": check(not wall.broken and level.strikes == 3, "Entanglement passes through a scrap wall")

	# Fire and steam: one safe answer each.
	for lane in ["high", "low"]:
		for answer in ["stand", "slide", "jump"]:
			fight()
			level.attack = lane
			level.set_mode("warn")
			until(func() -> bool:
				if answer == "jump" and level.mode == "warn" and level.mode_time > level.WARNING - 0.15 and game.grounded: game.jump_buffer = 0.14
				return level.mode == "walk", answer == "slide")
			if lane == "high" and answer == "jump": continue
			check((level.strikes == 3) == (answer == ("slide" if lane == "high" else "jump")), "%s against %s" % ["steam" if lane == "high" else "fire", answer])

	# Slag lands in front of the runner and is jumped.
	for jumps in [true, false]:
		fight()
		level.plan = ["slag"]
		level.wait = 0.0
		until(func() -> bool:
			if jumps and not game.obstacles.is_empty() and game.obstacles[0].x - game.x < 95 and game.grounded: game.jump_buffer = 0.14
			return game.clock > 99 or (not game.obstacles.is_empty() and game.obstacles[0].x < game.x - 100), false, 260)
		check((level.strikes == 3) == jumps, "slag is %s" % ("cleared by a jump" if jumps else "a stumble when ignored"))

	# Tanks.
	fight()
	shoot_until(func() -> bool: return false, 90)
	check(level.armor == 5, "shots ring off the iron while no tank is out")
	fight()
	until(func() -> bool: return game.slide, true)
	level.set_mode("tank")
	shoot_until(func() -> bool: return level.mode != "tank", 160, true)
	check(level.armor == 5 and level.mode == "walk" and level.plan.size() == level.ROUNDS[0].size(), "sliding shots pass under the tank, and a missed tank comes round again")
	fight()
	level.strikes = 1
	level.set_mode("tank")
	shoot_until(func() -> bool: return level.mode != "tank")
	check(level.armor == 4 and level.mode == "stagger" and level.strikes == 2, "one shot breaks a tank and gives a stumble back")

	# The cracked belly.
	fight(3)
	level.set_mode("tank")
	shoot_until(func() -> bool: return level.mode != "tank")
	check(level.armor == 2 and level.cracked(), "the third tank cracks the belly")
	until(func() -> bool: return level.mode == "walk")
	level.plan.clear()
	level.wait = 0.0
	until(func() -> bool: return level.mode != "walk")
	check(level.mode == "open", "a cracked CRUCIBLE opens its door instead of hanging out a tank")
	game.gunplay.shots.clear()
	game.gunplay.reload_timer = 0
	game.gunplay.ammo = 6
	shoot_until(func() -> bool: return level.core < 3)
	check(level.armor == 2 and level.core == 2, "one hit on the fire is not enough")
	shoot_until(func() -> bool: return level.mode != "open")
	check(level.armor == 1 and level.mode == "stagger", "three hits on the fire break a piece")
	# Partial damage outlives the door, and one round is one hit.
	fight(2)
	level.set_mode("open")
	level.hit_shot({}, level.core_rect())
	check(level.core == 2, "one round, one lock")
	var round_: Dictionary = {}
	level.hit_shot(round_, level.core_rect())
	check(not level.hit_shot(round_, level.core_rect()) and level.core == 1, "a spent round cannot count twice")
	until(func() -> bool: return level.mode == "walk")
	check(level.core == 1 and level.armor == 2, "locks that are gone stay gone while the door is shut")
	level.set_mode("open")
	level.hit_shot({}, level.core_rect())
	check(level.armor == 1 and level.core == 3 and level.mode == "stagger", "the last lock ends the stage")
	level.hit_shot({}, level.core_rect())
	check(level.armor == 1 and level.core == 3, "a round already in the air cannot start the next stage")
	# Held fire from an empty magazine: the reload finishes, and it says so.
	fight(2)
	game.gunplay.ammo = 1
	game.gunplay.fire()
	check(game.gunplay.reload_timer > 0, "the last round starts the reload")
	level.set_mode("open")
	shoot_until(func() -> bool: return game.gunplay.reload_timer == 0)
	check(game.gunplay.loaded > 0 and game.gunplay.ammo == 6 and level.mode == "open", "a full magazine is shown, with the door still open")
	shoot_until(func() -> bool: return level.mode != "open")
	check(level.core < 3 and level.armor == 2 or level.armor == 1, "an opening that starts on a reload still leaves time to hurt it")
	fight(1)
	level.set_mode("open")
	shoot_until(func() -> bool: return level.mode != "open")
	check(level.mode == "down" and not level.take_hit(), "a beaten CRUCIBLE cannot hurt you")
	finish_last("CRUCIBLE")
