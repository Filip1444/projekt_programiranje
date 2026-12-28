extends "res://../DEBUG/tests/global/district_test.gd"
## Rules of the Foundry course and the CRUCIBLE fight.

func district_id() -> String: return "foundry"
func slot() -> int: return 3

func pose(mode: String, attack: String, time: float, armor: int) -> Callable:
	return func(at) -> void:
		at.armor = armor
		at.attack = attack
		at.distance = at.AHEAD
		if mode == "intake": at.needle = clampf(time / at.INTAKE, 0, 1)
		if mode == "open": at.needle = 0.6
		at.set_mode(mode)
		at.mode_time = time

func shots() -> Array:
	return [["ingots", 600], ["bellows", 3500], ["scrap", 5300], ["press", 15080], ["lift", 19350], ["fire", 27050], ["climb", 27850], ["slag", 29345],
		["crucible-pour", pose("warn", "low", 0.7, 5)], ["crucible-fire", pose("strike", "low", 0.15, 5)], ["crucible-steam", steam(0.15)], ["crucible-torn", steam(0.5)],
		["cast-pour", cast("cast", 0.6)], ["cast-glow", cast("cast", 1.4)], ["cast-set", cast("cast", 2.2)], ["cast-plate", cast("hang", 1.35)], ["cast-iron", cast("hang", 2.4)],
		["cast-back", func(at) -> void:
			cast("cast", 1.5).call(at)
			at._melt(game.obstacles[-1])
			until(func() -> bool: return at.flung.t > 0.2)],
		["cast-splash", func(at) -> void:
			cast("cast", 1.5).call(at)
			at._melt(game.obstacles[-1])
			until(func() -> bool: return at.mode == "splash" and at.mode_time > 0.12)],
		["crucible-hot", func(at) -> void:
			at.heat = 2
			at.needle = 1.0
			pose("hot", "", 0.4, 4).call(at)],
		["crucible-burst", func(at) -> void:
			pose("tank", "", 1.0, 4).call(at)
			at._break_tank()
			until(func() -> bool: return at.tank_fall > 0.25)],
		["crucible-tank", pose("tank", "", 1.0, 4)], ["crucible-open", pose("open", "", 1.0, 2)],
		["draft-in", pose("intake", "", 1.1, 3)], ["draft-valve", pose("intake", "", 1.95, 3)], ["draft-open", pose("intake", "", 2.5, 3)], ["draft-back", pose("backfire", "", 0.16, 3)],
		["draft-stuck", func(at) -> void:
			pose("intake", "", 2.3, 3).call(at)
			at.jammed = true],
		["draft-wave", func(at) -> void:
			pose("spit", "", 0.7, 3).call(at)
			at.wave = {"x": game.x + 330, "hit": false}],
		["crucible-lane", pose("warn", "high", 0.8, 3)], ["feint-fire", pose("feint", "high", 0.3, 3)], ["feint-steam", pose("feint", "low", 0.3, 3)],
		["window-one", windows(1, 5)], ["window-two", windows(2, 4)], ["window-last", windows(0, 2)],
		["split-0.1", split(0.1)], ["split-0.4", split(0.4)], ["split-0.7", split(0.7)], ["split-0.9", split(0.9)], ["split-1.1", split(1.1)], ["split-1.4", split(1.4)], ["split-1.7", split(1.7)], ["split-2.0", split(2.0)],
		["jaws-shut", jaws("walk", 0.5, 1, 2)], ["jaws-strain", jaws("hot", 0.7, 2, 3)], ["jaws-open", jaws("open", 1.0, 2, 3)], ["jaws-last", jaws("open", 1.0, 1, 1)],
		["lock-off", func(at) -> void:
			pose("open", "", 1.0, 2).call(at)
			game.motion_enabled = true
			at._hit_core()
			until(func() -> bool: return at.hit_age > 0.2)
			game.set_deferred("motion_enabled", false)],
		["fall-0.1", fall(0.1)], ["fall-0.9", fall(0.9)], ["fall-1.4", fall(1.4)], ["fall-1.9", fall(1.9)], ["fall-2.5", fall(2.5)], ["fall-3.1", fall(3.1)], ["fall-3.7", fall(3.7)], ["fall-after", fall(4.3)]]

func split(time: float) -> Callable:
	return func(at) -> void:
		pose("tank", "", 1.0, 3).call(at)
		at._break_tank()
		until(func() -> bool: return at.mode_time >= time)

func jaws(mode: String, time: float, armor: int, core: int) -> Callable:
	return func(at) -> void:
		at.core = core
		pose(mode, "", time, armor).call(at)

func windows(heat: int, armor: int) -> Callable:
	return func(at) -> void:
		at.heat = heat
		at.needle = heat / float(1 if armor <= 2 else 2)
		pose("walk", "", 0.5, armor).call(at)

func fall(time: float) -> Callable:
	return func(at) -> void:
		pose("down", "", 0.0, 0).call(at)
		game.motion_enabled = true
		for frame in int(time * 60): game.simulate(1.0 / 60, false)
		game.set_deferred("motion_enabled", false)

## A blast of steam, that many seconds after it left.
func steam(time: float) -> Callable:
	return func(at) -> void:
		pose("warn", "high", 0.94, 4).call(at)
		at.wait = 9.0
		until(func() -> bool: return at.mode == "strike", true)
		until(func() -> bool: return at.vapor.is_empty() or at.vapor.t > time, true)

func cast(kind: String, time: float) -> Callable:
	return func(at) -> void:
		pose("walk", "", 0.0, 5).call(at)
		at.plan = [kind]
		at.wait = 0.0
		at.needle = 0.5
		until(func() -> bool: return at.mode == "cast")
		until(func() -> bool: return at.mode_time + (at.CAST if at.mode == "walk" else 0.0) > time)

## Steps the game with whatever `answer` puts into the input, until it returns true.
func drive(answer: Callable) -> void:
	for frame in 900:
		var input := {"jump": false, "duck": false, "shoot": false}
		if answer.call(input): return
		if input.jump: game.jump_buffer = 0.14
		if input.shoot: game.gunplay.fire()
		game.simulate(1.0 / 60, input.duck)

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

## CRUCIBLE's breath, with somebody who fires when `trigger` says so and jumps the wave or not.
## held: seconds since a trigger that is never let go last found a full magazine.
func breath(trigger: Callable, jumps: bool = true, ammo: int = 6, held: float = -1.0) -> Dictionary:
	level.wave = {}
	level.armor = 3
	level.strikes = 3
	level.hurt_time = 0
	game.stumble = 0
	game.obstacles.clear()
	game.gunplay.shots.clear()
	game.gunplay.reload_timer = 0
	game.gunplay.cooldown = 0
	game.gunplay.ammo = ammo
	if ammo == 0: game.gunplay.reload()
	if held >= 0:
		var gun: Object = game.gunplay
		var fired := mini(gun.magazine, int(held / gun.interval) + 1)
		gun.ammo = gun.magazine - fired
		gun.cooldown = maxf(0, fired * gun.interval - held)
		if fired == gun.magazine: gun.reload_timer = (fired - 1) * gun.interval + gun.RELOAD_TIME - held
	level.distance = level.AHEAD
	level.heat = 1
	level.plan = ["draft"]
	level.wait = 0.0
	level.set_mode("walk")
	var seen := {"wave": false, "back": false, "jam": false, "time": 0.0}
	for frame in 700:
		if level.mode == "hot" or level.mode == "tank": break
		if level.mode == "backfire": seen.back = true
		if level.jammed and level.mode == "intake": seen.jam = true
		if not level.wave.is_empty():
			seen.wave = true
			var ahead: float = level.wave.x - game.x
			if jumps and ahead < 150 and ahead > 60 and game.grounded: game.jump_buffer = 0.14
		if trigger.call(): game.gunplay.fire()
		game.simulate(1.0 / 60, false)
		seen.time += 1.0 / 60
	return seen

## One casting against one way of dealing with it, until it is behind the runner.
func against(kind: String, answer: String, armor: int = 5) -> Dictionary:
	fight(armor)
	level.plan = [kind, "low"]
	level.wait = 0.0
	level.heat = 0
	var seen := {"laid": false, "splash": false, "ahead": INF, "hot": false}
	for frame in 420:
		if level.laid and level.mode == "cast": seen.laid = true
		if level.mode == "splash": seen.splash = true
		if level.mode in ["hot", "tank", "open"]: seen.hot = true
		var here: Array = game.obstacles.filter(func(one: Dictionary) -> bool: return one.has("heat"))
		if not here.is_empty():
			var ahead: float = here[0].x - game.x
			if here[0].heat <= 0 and seen.ahead == INF: seen.ahead = ahead
			if answer in ["jump", "late"] and ahead < 95 and ahead > 60 and game.grounded: game.jump_buffer = 0.14
			if answer == "shoot": game.gunplay.fire()
			if answer == "late" and here[0].heat <= 0: game.gunplay.fire()
			if answer == "hop" and here[0].heat > 0.7 and game.grounded: game.jump_buffer = 0.14
			if answer == "hop" and not game.grounded and game.vy < 100 and game.FLOOR - game.gunplay.gun_y() > 70 and game.FLOOR - game.gunplay.gun_y() < 120: game.gunplay.fire()
		if level.mode == "warn" or seen.hot: break
		game.simulate(1.0 / 60, answer == "slide" and level.laid)
	return seen

func castings() -> void:
	for row in [["cast", "stand", false, 2], ["cast", "jump", false, 3], ["cast", "shoot", true, 3], ["cast", "late", false, 3], ["hang", "stand", false, 2], ["hang", "slide", false, 3], ["hang", "shoot", false, 2], ["hang", "hop", true, 3]]:
		var seen := against(row[0], row[1])
		if row[0] == "cast" and row[1] == "stand":
			check(seen.ahead > 130, "a slab nobody touched has set %d px before the runner gets there" % seen.ahead)
		check(seen.laid and seen.splash == row[2] and level.strikes == row[3] and level.heat == int(row[2]), "%s against %s: %s, %d stumbles left" % ["slab" if row[0] == "cast" else "plate", row[1], "back in its face" if row[2] else "it stays where it is", level.strikes])
	# Two of them make it too hot, and then the tank comes whatever it had planned.
	fight()
	level.heat = 1
	level.plan = ["low", "low", "low"]
	level._splashed()
	until(func() -> bool: return level.mode in ["tank", "warn"])
	check(level.mode == "tank" and level.plan.is_empty(), "the second splash is too much: it has to cool down at once")
	until(func() -> bool: return level.mode == "walk")
	check(level.heat == 0 and level.plan.size() == 4, "a tank nobody shot cools it down again")
	# Whoever never shoots a casting gets there as well.
	fight()
	level.heat = 0
	level.wait = 0.0
	level.plan.clear()
	until(func() -> bool: return level.mode == "walk" and not level.plan.is_empty())
	check(level.heat == 1 and level.mode == "walk", "a round that ran its course warms it halfway")
	level.plan.clear()
	level.wait = 0.0
	until(func() -> bool: return level.mode not in ["walk", "hot"])
	check(level.mode == "tank", "and the next one all the way")
	fight(2)
	level.heat = 0
	level._splashed()
	until(func() -> bool: return level.mode not in ["splash", "walk", "hot"])
	check(level.mode == "open", "without its tanks one casting is enough")
	var kinds: Array = level.ROUNDS.map(func(turn: Array) -> Array:
		var all := []
		for group in turn: all.append_array(group)
		return all)
	check(kinds.all(func(turn: Array) -> bool: return "cast" in turn or "twin" in turn) and "hang" not in kinds[0], "every round has a casting, and the first one only slabs")
	# Two castings close together, in the rounds that have them: both passed, or one of them shot.
	for armor in [2, 1]:
		var bad: Array = []
		for answer in ["pass", "shoot"]:
			for turn in 6:
				fight(armor)
				level.dice.seed = turn
				level.plan = ["twin"]
				level.wait = 0.0
				var player = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
				var laid := {}
				drive(func(input: Dictionary) -> bool:
					for one in game.obstacles: if one.has("heat"): laid[one.x] = one.skin
					input.merge(player.read(load("res://../DEBUG/tests/c1/bots/foundry.gd")), true)
					if answer == "pass": input.shoot = false
					return level.mode in ["hot", "open"] if answer == "shoot" else laid.size() == 2 and laid.keys().max() < game.x - 60)
				if level.strikes != 3: bad.append("%s %d: a stumble" % [answer, turn])
				if answer == "pass" and (laid.size() != 2 or laid.values()[0] == laid.values()[1]): bad.append("not one of each: %s" % laid)
				if answer == "shoot" and (level.mode not in ["hot", "open"] or level.heat < level.limit()): bad.append("shot, but no opening: %s" % level.mode)
		check(bad.is_empty(), "armor %d: twins come one of each, both can be passed, and one shot back opens the door %s" % [armor, bad])
	fight()
	level.plan = ["cast"]
	level.wait = 0.0
	until(func() -> bool: return level.laid)
	level._melt(game.obstacles[-1])
	game.story.retry()
	check(level.flung.is_empty() and level.vapor.is_empty() and level.heat == 0 and not game.obstacles.any(func(one: Dictionary) -> bool: return one.has("heat")), "a retry leaves no metal in the air")

func backdraft() -> void:
	check(level.ROUNDS.map(func(turn: Array) -> int: return turn.count(["draft"])) == [0, 0, 1, 0, 0] and level.ROUNDS[2][-1] == ["draft"], "it breathes in once, right before the third tank")
	fight(3)
	var on_sight := func() -> bool: return level.mode == "intake" and level.mode_time > level.INTAKE - level.VALVE_OUT + 0.2
	var hit := breath(on_sight)
	check(hit.back and not hit.wave and level.mode in ["hot", "tank"] and level.armor == 3 and level.strikes == 3, "one round through the open valve: no wave, straight to the tank, which still has to be shot")
	var last := breath(on_sight, true, 1)
	check(last.back, "a single saved round is enough")
	var idle := breath(func() -> bool: return false)
	check(idle.wave and not idle.back and level.mode == "hot" and level.strikes == 3, "never firing: the wave is jumped, and the tank comes as usual")
	check(idle.time > hit.time + 0.8, "the round through the valve saves %.1f s" % (idle.time - hit.time))
	var stands := breath(func() -> bool: return false, false)
	check(stands.wave and level.mode == "hot" and level.strikes == 2 and level.armor == 3, "standing in the wave costs one stumble, and the tank still comes")
	var empty := breath(func() -> bool: return false, true, 0)
	check(not empty.back and level.strikes == 3, "an empty magazine gets through it as well")
	var early := breath(func() -> bool: return level.mode == "intake" and level.mode_time > level.INTAKE - level.VALVE_OUT - 0.42 and level.mode_time < level.INTAKE - level.VALVE_OUT - 0.3)
	check(early.jam and early.wave and not early.back and level.strikes == 3, "a round that lands on the shut valve jams it, and it shows")
	# Holding the trigger, from the first breath and from any moment before it.
	check(not breath(func() -> bool: return true).back, "holding fire from the first breath does not do it")
	var lucky := 0
	for step in 31: lucky += int(breath(func() -> bool: return true, true, 6, step * 0.1).back)
	check(lucky <= 12, "a trigger that is never let go gets lucky %d times in 31" % lucky)
	fight(3)
	level.plan = ["draft"]
	level.wait = 0.0
	until(func() -> bool: return not level.wave.is_empty())
	check(level.jammed == false, "an untouched valve is not stuck")
	level.jammed = true
	game.story.retry()
	check(level.wave.is_empty() and level.mode in ["walk", "away"] and not level.jammed, "a retry leaves no wave and no stuck valve behind")
	# A round only counts where the door is, and only while there is a gap in it.
	fight(3)
	level.set_mode("intake")
	var apart := 0
	for step in 60:
		level.mode_time = step * 0.05
		var drawn: Vector2 = Vector2(level.boss_x(), game.FLOOR - level.CELL.y / 2 + 1) - level.CELL / 2 + level.leant(level.LEANS.gate[2], level.DOOR)
		if level.relief_rect().get_center().distance_to(drawn) > 8: apart += 1
		if level.valve_out() == 0 and (level.shot_at(Rect2(level.boss_x() - 140, game.FLOOR - 40, 95, 4)) or level.jammed): apart += 1
	check(apart == 0, "the door is hit where it is drawn, and a shut one only rings")
	# The windows say how much is missing.
	fight()
	var shown := []
	for heat in 3:
		level.heat = heat
		until(func() -> bool: return is_equal_approx(level.needle, heat / 2.0))
		shown.append([roundi(level.window_fill(0)), roundi(level.window_fill(1))])
	check(shown == [[0, 0], [1, 0], [1, 1]], "one window for each casting: %s" % [shown])
	# A paused game draws, but throws no sparks.
	game.particles.clear()
	game.state = "paused"
	level.spray({"pos": Vector2.ZERO})
	check(game.particles.is_empty(), "no sparks pile up while the game is paused")
	game.state = "running"
	level.spray({"pos": Vector2.ZERO, "vel": Vector2.ZERO, "life": 0.1, "color": Color.WHITE})
	check(game.particles.size() == int(game.motion_enabled), "and they fly on afterwards")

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
		if answer == "shoot": check(wall.broken and level.strikes == 3 and game.gunplay.ammo == 3, "one round breaks a scrap wall")
		if answer == "jump": check(wall.broken and level.strikes == 2, "a scrap wall is too tall to jump, and breaks when hit")
		if answer == "phase": check(not wall.broken and level.strikes == 3, "Entanglement passes through a scrap wall")

	# Fire and steam: one safe answer each.
	for lane in ["high", "low"]:
		for answer in ["stand", "slide", "jump"]:
			fight()
			level._warn(lane, level.WARNINGS[0])
			until(func() -> bool:
				if answer == "jump" and level.mode == "warn" and level.mode_time > level.warning - 0.15 and game.grounded: game.jump_buffer = 0.14
				return level.mode == "walk", answer == "slide")
			if lane == "high" and answer == "jump": continue
			check((level.strikes == 3) == (answer == ("slide" if lane == "high" else "jump")), "%s against %s" % ["steam" if lane == "high" else "fire", answer])

	check(level.WARNINGS.min() >= 0.6 and level.FOLLOW >= 0.6 and level.WARNINGS[0] > level.WARNINGS[-1], "nothing is announced for less than 0.6 s")
	# Rows and feints, at every speed: right answers, no answer, and somebody who falls for it.
	var steer = load("res://../DEBUG/tests/c1/bots/foundry.gd")
	for armor in [5, 4, 3, 2, 1]:
		for move in ["high-low", "low-high", "fake-high", "fake-low"]:
			for believes in [false, true]:
				fight(armor)
				level.plan = [move]
				level.wait = 0.0
				level.heat = 0
				var seen := {"n": 0, "was": ""}
				drive(func(input: Dictionary) -> bool:
					if level.mode == "strike" and seen.was != "strike": seen.n += 1
					seen.was = level.mode
					if level.mode == "walk" and seen.n > 0: return true
					if believes and (level.mode == "feint" or level.mode == "warn" and level.mode_time < 0.25 and seen.n == 0 and "fake" in move):
						if level.attack == "low": input.duck = true
						elif level.mode == "feint" and level.mode_time > 0.5: input.jump = game.grounded
					else: steer.steer(game, level, input)
					return false)
				if level.strikes != 3 or seen.n != (1 if "fake" in move else 2): check(false, "%s at armor %d, %s: %d left, %d came" % [move, armor, believes, level.strikes, seen.n])
	check(true, "fire and steam in a row, and feints, can all be passed")
	fight()
	level.plan = ["low-high"]
	level.wait = 0.0
	until(func() -> bool: return level.mode == "strike")
	until(func() -> bool: return level.mode == "walk")
	check(level.strikes == 2, "standing through both costs one stumble")
	var orders := {}
	for turn in 12:
		fight(1)
		level.dice.seed = turn
		level._new_round(1.0)
		orders[str(level.plan)] = true
	check(orders.size() > 6, "the last round comes in %d of 12 different orders" % orders.size())

	castings()

	# Tanks.
	fight()
	shoot_until(func() -> bool: return false, 90)
	check(level.armor == 5, "shots ring off the iron while no tank is out")
	fight()
	until(func() -> bool: return game.slide, true)
	level.set_mode("tank")
	shoot_until(func() -> bool: return level.mode != "tank", 160, true)
	check(level.armor == 4, "a sliding shot reaches the tank as well")
	fight()
	level.strikes = 1
	level.set_mode("tank")
	shoot_until(func() -> bool: return level.mode != "tank")
	check(level.armor == 4 and level.mode == "stagger" and level.strikes == 1, "one shot breaks a tank, and no stumble comes back")

	backdraft()

	# The cracked belly.
	fight(3)
	level.set_mode("tank")
	shoot_until(func() -> bool: return level.mode != "tank")
	check(level.armor == 2 and level.cracked(), "the third tank cracks the belly")
	check(level.mode == "split" and level.jaws_lost() == 0, "and its front changes, with all six jaws on it")
	level.hit_shot({}, level.core_rect())
	check(level.core == 3, "nothing hurts it while it changes")
	until(func() -> bool: return level.mode == "walk")
	level.plan.clear()
	level.wait = 0.0
	until(func() -> bool: return level.mode != "walk")
	until(func() -> bool: return level.mode != "hot")
	check(level.mode == "open", "a cracked CRUCIBLE opens its jaws instead of hanging out a tank")
	game.gunplay.shots.clear()
	game.gunplay.reload_timer = 0
	game.gunplay.ammo = 4
	shoot_until(func() -> bool: return level.core < 3)
	check(level.armor == 2 and level.core == 2, "one hit on the fire is not enough")
	shoot_until(func() -> bool: return level.mode != "open")
	check(level.armor == 1 and level.mode == "stagger", "three hits on the fire break a piece")
	# The ending in motion: every pose it takes there has a picture.
	var staged := []
	for cue in load("res://c1/scenes/cutscene_scripts.gd").SCENES.foundry.after.set + load("res://c1/scenes/cutscene_scripts.gd").SCENES.foundry.after.cues[0]:
		if "boss" in cue and (cue[0] is String and cue[0] == "boss" or "pose" in cue): staged.append(level.scene_move(cue[-1])[1].size() > 1)
	check(staged == [true, true, true], "bare heart, fall and cold wreck are all there for the ending")
	check(level.scene_move("down")[0] == level.SECOND_SHEET and level.scene_move("stoke")[0] == level.SHEET, "the cutscenes find it on the right sheet")
	# Torn jaws stay torn, and one round is one hit.
	fight(2)
	level.set_mode("open")
	level.hit_shot({}, level.core_rect())
	check(level.core == 2 and level.jaws_lost() == 1, "one round, one jaw")
	var round_: Dictionary = {}
	level.hit_shot(round_, level.core_rect())
	check(not level.hit_shot(round_, level.core_rect()) and level.core == 1, "a spent round cannot count twice")
	until(func() -> bool: return level.mode == "walk")
	check(level.core == 1 and level.armor == 2 and level.jaws_lost() == 2, "jaws that are gone stay gone while the rest are shut")
	level.set_mode("open")
	level.hit_shot({}, level.core_rect())
	check(level.armor == 1 and level.core == 3 and level.mode == "stagger" and level.jaws_lost() == 3, "the third jaw ends the round, and three are left for the last one")
	level.hit_shot({}, level.core_rect())
	check(level.armor == 1 and level.core == 3, "a round already in the air cannot start the next stage")
	# Held fire from an empty magazine: the reload finishes, and it says so.
	fight(2)
	game.gunplay.ammo = 1
	game.gunplay.fire()
	check(game.gunplay.reload_timer > 0, "the last round starts the reload")
	level.set_mode("open")
	shoot_until(func() -> bool: return game.gunplay.reload_timer == 0)
	check(game.gunplay.loaded > 0 and game.gunplay.ammo == 4 and level.mode == "open", "a full magazine is shown, with the door still open")
	shoot_until(func() -> bool: return level.mode != "open")
	check(level.core < 3 and level.armor == 2 or level.armor == 1, "an opening that starts on a reload still leaves time to hurt it")
	fight(1)
	level.set_mode("open")
	shoot_until(func() -> bool: return level.mode != "open")
	check(level.mode == "down" and not level.take_hit(), "a beaten CRUCIBLE cannot hurt you")
	var where := {"drop": 0.0, "out": 0.0}
	until(func() -> bool:
		if level.last != null: return true
		if level.mode_time < level.DROPS: where.drop = level.distance
		if level.mode_time < level.GOES_OUT + 0.6: where.out = level.distance
		return false)
	check(where.drop > 400 and where.drop < 800 and where.out > 100, "it goes down and out in front of her (%d, then %d px)" % [where.drop, where.out])
	finish_last("CRUCIBLE")
