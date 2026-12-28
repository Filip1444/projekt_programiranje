extends "res://../DEBUG/tests/global/district_test.gd"
## Rules of Signal Ward's beams and the REGISTRAR fight.

func district_id() -> String: return "signal_ward"
func slot() -> int: return 2

func shots() -> Array:
	var list := [["kiosk", 560], ["beam", 2950], ["canopy", 5080], ["sealed", 7280], ["longscan", 18900], ["scangap", 24050]]
	for through in [true, false]:
		for step in [0.25, 0.75]:
			list.append(["sealed-%s-%d" % ["ghost" if through else "hit", step * 100], func(_at) -> void:
				enter(0)
				game.x = 7440
				if through: game.entangle()
				until(func() -> bool: return game.obstacles.any(func(o: Dictionary) -> bool: return o.get("touched", -1.0) >= 0 and game.clock - o.touched > step))
			])
	for pose in ["scan", "stamp", "carbon", "deep", "glitch"]:
		list.append(["registrar-" + pose, func(at) -> void:
			at.armor = 4 if pose != "glitch" else 2
			at.kind = "carbon" if pose == "carbon" else "two"
			at.set_mode("stamp" if pose == "carbon" else pose)
			at.mode_time = {"scan": 0.6, "stamp": 0.4, "carbon": 0.35, "deep": 2.2, "glitch": 0.6}[pose]
			at.seen.assign(["jump", "slide"] if pose in ["stamp", "carbon"] else [])
			at.prints.assign(at.seen)
			if pose in ["stamp", "carbon"]:
				at.sent = 1
				at.send("jump", 250, 150)
				at.send("slide", 440, 230)
		])
	for shot in [["in", 0, 0.6], ["page", 0, 1.5], ["torn", 1, 0.55], ["void", 1, -0.3], ["full", 3, 0.8], ["passage", 3, 9.0]]:
		list.append(["record-" + shot[0], at_record(shot[1], shot[2])])
	list.append(["record-nobody", func(at) -> void:
		at_record(3, 9.0).call(at)
		until(func() -> bool:
			if level.record.x - game.x < 150: game.entangle()
			return level.record.through > 0.15)])
	list.append(["record-stopped", func(at) -> void:
		at_record(3, 9.0).call(at)
		until(func() -> bool: return level.record.broken > 0.2)])
	for time in [0.3, 0.8, 1.05, 1.5, 2.1, 2.4, 3.0, 3.7]:
		list.append(["down-%d" % (time * 100), func(at) -> void:
			enter(3)
			level.armor = 1
			game.motion_enabled = true
			game.radio.clear()
			level._blank_row()
			until(func() -> bool: return level.mode_time >= time)
			game.set_deferred("motion_enabled", false)])
	return list

## A record in the last round, with so many pages full, and this long after that. A minus: the page was just missed.
func at_record(full: int, time: float) -> Callable:
	return func(_at) -> void:
		enter(3)
		level.armor = 1
		level._begin_record()
		if time < 1 and full == 0:
			until(func() -> bool: return level.mode_time >= time)
			return
		for frame in 1500:
			if level.record.at == full and (level.record.asked >= time if full == 3 else (level.record.t >= time if time > 0 else level.record.voided < -time)): break
			if level.record.released: break
			_match(time < 0 and level.record.at == full)

## One frame of a player who gives the record what it wants, or something else, and avoids the copies.
func _match(wrong: bool = false) -> void:
	var input := {"duck": false, "jump": false, "phase": false}
	var record: Dictionary = level.record
	if wrong and record.at < record.pages.size():
		var slot: int = record.order[record.at]
		var wanted: String = record.pages[slot]
		record.pages[slot] = "jump" if wanted != "jump" else "slide"
		BOT.steer(game, level, input)
		record.pages[slot] = wanted
	else: BOT.steer(game, level, input)
	if input.jump: game.jump_buffer = 0.14
	game.simulate(1.0 / 60, input.duck)

const BOT := preload("res://../DEBUG/tests/c1/bots/signal_ward.gd")

func start_record(armor: int) -> void:
	enter(3)
	level.armor = armor
	level.pictures = 0
	level.ending = "record"
	level.pause = 0.0
	until(func() -> bool: return level.mode == "record")

## The second ability: pages to match, one that is torn, wrong pictures, and the last entry.
func theft() -> void:
	check(level.ROUNDS[1].end == ["record"] and level.ROUNDS[3].end == ["record"], "the record comes in the second and the last round, and perhaps in the third")
	for armor in [3, 2, 1]:
		start_record(armor)
		var pages: int = level.record.pages.size()
		check(pages == (2 if armor == 3 else 3) and (level.record.tear > 0) == (armor < 3), "%d pages, %s" % [pages, "one of them torn out on the way" if armor < 3 else "none of them torn"])
		var least := INF
		var torn := false
		var last_pages: Array = level.record.pages.duplicate()
		for frame in 1500:
			if level.record.is_empty() or level.record.asked >= 0: break
			if level.record.pages != last_pages:
				torn = true
				least = minf(least, level.to_flash())
				last_pages = level.record.pages.duplicate()
			_match()
		check(level.record.at == pages and level.strikes == 3 and torn == (armor < 3), "every page can be filled without a stumble")
		if torn: check(least > 1.3, "%.1f s to read the new page" % least)
		var notice := 0.0
		for frame in 600:
			if level.mode != "record": break
			if level.record.released:
				notice += 1.0 / 60
				if level.record.x - game.x < 150: game.entangle()
			_match()
		check(level.mode == ("glitch" if armor > 1 else "down") and level.armor == armor - 1 and level.strikes == 3 and notice > 0.9, "nobody goes through the gate, and that breaks armor (%.1f s of notice)" % notice)
	# A wrong picture fills nothing, comes back as a void copy and the page is asked for again.
	for armor in [3, 1]:
		start_record(armor)
		var voids := 0
		for frame in 900:
			if level.copies.any(func(copy: Dictionary) -> bool: return copy.void): voids += 1
			if level.record.voided < 0.02 or voids > 0 and level.next_copy().is_empty(): break
			_match(true)
		check(level.record.at == 0 and level.strikes == 3, "a wrong picture fills no page and is no stumble by itself")
		until(func() -> bool: return not level.copies.is_empty())
		check(level.copies[0].void, "it comes back stamped")
		for frame in 1500:
			if level.record.asked >= 0: break
			_match()
		check(level.record.asked >= 0 and level.strikes == 3, "and the same page can be filled the next time")
	# Every copy has one right answer: standing in its way costs one stumble.
	start_record(3)
	level.record.t = 5.0
	until(func() -> bool: return level.strikes < 3, false, 200)
	check(level.strikes == 2, "a copy that is not avoided costs one stumble")
	# Into the closed gate.
	for ready in [false, true]:
		start_record(2)
		var hits := 0
		for frame in 3000:
			if level.mode != "record": break
			level.strikes = 3
			if not ready and level.record.asked >= 0 and level.record.asked < 0.05: game.entangle_wait = 5.0
			_match_without_phase()
			hits += 3 - level.strikes
		check(level.mode == "hover" and level.armor == 2 and hits == 1, "running into the gate costs one stumble, and the round comes again%s" % ("" if ready else " (it waited for Entanglement)"))
	# It is not let loose before Hush can answer it, however long that takes, and it keeps sending copies.
	start_record(3)
	for frame in 1500:
		if level.record.asked >= 0: break
		_match()
	game.entangle_wait = 9.0
	for frame in 1500:
		if level.record.released: break
		_match()
	var sent: int = level.record.fill
	check(level.record.released and game.entangle_wait <= 0.8 and sent >= 3 and level.strikes == 3, "the gate waits for Entanglement and sends %d copies meanwhile" % sent)
	# Pressed as soon as the last page is full: it still lasts.
	start_record(3)
	for frame in 1500:
		if level.record.asked >= 0: break
		_match()
	game.entangle()
	until(func() -> bool: return level.mode != "record", false, 600)
	check(level.mode == "glitch" and level.strikes == 3, "Entanglement as early as the last page is full is not wasted")
	level.begin_boss()
	check(level.record.is_empty() and level.mode == "hover" and level.copies.is_empty(), "a restart leaves no gate behind")

func _match_without_phase() -> void:
	var input := {"duck": false, "jump": false, "phase": false}
	BOT.steer(game, level, input)
	if input.jump: game.jump_buffer = 0.14
	game.simulate(1.0 / 60, input.duck)

## One picture on carbon paper, two in either order, and a scan line that stops on its way.
func exchanges() -> void:
	for pose in ["run", "slide", "jump"]:
		enter(3)
		level.armor = 2
		level.kind = "carbon"
		level._begin_scan()
		until(func() -> bool:
			if pose == "jump" and level.to_flash() < 0.3 and game.grounded and level.mode == "scan": game.jump_buffer = 0.14
			return level.mode == "stamp", pose == "slide")
		check(level.prints == ([pose, "slide"] if pose == "jump" else [pose, "jump"]), "carbon paper sends a %s, then a %s" % [pose, level.prints[1]])
	var orders := {}
	var longs := {}
	for turn in 24:
		if turn % 8 == 0:
			enter(3)
			level.dice.seed = first_dice + 100 * turn
			level.met["two"] = true
			level.met["one"] = true
		level.armor = 2
		level.kind = "two"
		level._begin_scan()
		longs[level.scan_long] = true
		until(func() -> bool: return level.mode == "scan" and level.seen.size() == 1 or level.mode == "stamp", true)
		longs[level.scan_long] = true
		until(func() -> bool: return level.mode == "stamp")
		orders[",".join(level.prints)] = true
		level.seen.clear()
		level.copies.clear()
		level.strikes = 3
	check(orders.size() == 2, "two pictures come back in either order: %s" % [orders.keys()])
	check(longs.size() == 3 and longs.keys().min() >= 0.7, "three lengths of scan, none under 0.7 s: %s" % [longs.keys()])
	enter(3)
	level.armor = 1
	level.kind = "one"
	level.scan_stall = true
	level.scan_long = level.SCAN_STALL
	level.set_mode("scan")
	var saw := {"top": 0.0, "early": false}
	until(func() -> bool:
		if level.mode == "scan":
			saw.top = level.scanning()
			saw.early = saw.early or level.flash > 0
		return level.mode != "scan")
	check(saw.top > 0.95 and not saw.early, "a line that stops on its way only flashes once it is all the way down")
	# Each deep scan can be answered, and the copy in front of it as well.
	for how in ["plain", "stall", "late"]:
		enter(3)
		level.armor = 2
		level.met["deep"] = true
		for go in 20:
			level._begin_deep()
			if level.deep_kind == how: break
		check(level.deep_kind == how and level.deep_long >= 3.0, "a %s deep scan of %.1f s" % [how, level.deep_long])
		until(func() -> bool:
			_match()
			if level.mode == "deep" and level.deep_long - level.mode_time < 1.6: game.entangle()
			return level.mode != "deep")
		check(level.mode == "glitch" and level.strikes == 3, "and it finds nobody")

## The sealed gate of the streets: one thing to see, two obstacles for the rules.
func gates() -> void:
	for answer in ["stand", "slide", "jump", "phase"]:
		enter(0)
		game.obstacles = game.obstacles.filter(func(o: Dictionary) -> bool: return o.get("sealed", false))
		var gate: Dictionary = game.obstacles[0]
		game.x = gate.x - 300
		if answer == "phase": until(func() -> bool: return gate.x - game.x < 120)
		if answer == "phase": game.entangle()
		until(func() -> bool:
			if answer == "jump" and gate.x - game.x < 90 and game.grounded: game.jump_buffer = 0.14
			return game.x > gate.x + 180, answer == "slide")
		check((level.strikes == 3) == (answer == "phase") and level.strikes >= 2, "sealed gate against %s" % answer)
		check(gate.touched >= 0 and gate.broken == (answer != "phase"), "and it shows it")
	check(game.obstacles.filter(func(o: Dictionary) -> bool: return o.get("sealed", false)).size() % 2 == 0 and level.COURSE.filter(func(item: Array) -> bool: return item[1] == "sealed").size() == 3, "three gates of two parts")

## The defeat, moment by moment, and nothing in it can hurt.
func ending() -> void:
	for motion in [false, true]:
		enter(3)
		game.motion_enabled = motion
		level.armor = 1
		level._blank_row()
		check(level.mode == "down" and not level.take_hit(), "a beaten REGISTRAR cannot hurt you")
		until(func() -> bool: return level.mode_time > level.FALL.dead + 0.8)
		check(level.wreck.size() == (0 if not motion else (12 if level.mode_time >= level.FALL.drop else 6)), "its scanner arms come off one by one, %s" % ("with motion" if motion else "but not with reduced motion"))
		until(func() -> bool: return level.mode_time > level.FALL.land + 0.1)
		check(absf(level.down_at().y - game.FLOOR + 146) < 1 and level.strikes == 3, "then it lies on the roof")
	game.motion_enabled = false

## Runs the boss up to a mode, untouched.
func reach(mode: String) -> void:
	enter(3)
	until(func() -> bool: return level.mode == mode)

func rules() -> void:
	enter(0)
	check(level.door_total() == 7 and level.strikes == 3 and level.mode == "away", "seven names, three stumbles and no REGISTRAR yet")
	check(game.entangle_ready(), "Hush starts with Entanglement ready")

	# Sweepers: slide or entangle, nothing else.
	for answer in ["stand", "slide", "jump", "phase"]:
		enter(0)
		game.obstacles.clear()
		var meet: float = level.sweepers[0].meet
		game.x = meet - 600
		if answer == "phase": game.entangle()
		until(func() -> bool:
			if answer == "jump" and meet - game.x < 100 and game.x < meet and game.grounded: game.jump_buffer = 0.14
			return game.x > meet + 160, answer == "slide")
		check((level.strikes == 3) == (answer in ["slide", "phase"]), "scan beam against %s" % answer)

	# The copy repeats the pose at the flash.
	for pose in ["run", "slide", "jump"]:
		reach("scan")
		until(func() -> bool:
			if pose == "jump" and level.to_flash() < 0.3 and game.grounded and level.mode == "scan": game.jump_buffer = 0.14
			return level.mode == "stamp", pose == "slide")
		check(level.seen == [pose], "the REGISTRAR copies a %s" % pose)

	# Copies: one safe answer each, for a short tap of the jump key as well.
	for move in ["run", "slide", "jump"]:
		for answer in ["stand", "slide", "jump", "tap"]:
			reach("scan")
			level.seen.assign([move])
			level.prints.assign([move])
			level.sent = 0
			level.set_mode("stamp")
			for frame in 200:
				var close: float = level.next_copy().get("x", INF) - game.x
				if answer in ["jump", "tap"] and close < 190 and close > 100 and game.grounded: game.jump_buffer = 0.14
				game.simulate(1.0 / 60, answer == "slide", false, answer == "tap")
				if level.mode == "hover": break
			var right: bool = answer == "slide" if move == "jump" else answer in ["jump", "tap"]
			# A well-timed high jump may sail over a copy in the air; that is fair.
			if move != "jump" or answer not in ["jump", "tap"]: check((level.strikes == 3) == right, "%s copy against %s" % [move, answer])

	# The deep scan: only an empty row hurts it.
	for ready in [true, false]:
		reach("scan")
		level.strikes = 2
		level.pictures = 0
		level.pause = 0
		level.set_mode("hover")
		until(func() -> bool:
			if ready and level.mode_time > 2.2 and level.mode == "deep": game.entangle()
			return level.mode in ["glitch", "scan"])
		if ready: check(level.mode == "glitch" and level.armor == 3 and level.strikes == 2, "a blank row breaks armor, and no stumble comes back")
		else: check(level.armor == 4 and level.strikes == 1 and level.pictures == level.ROUNDS[0].pictures - 1, "being read costs a stumble and the round repeats")

	# Pressed at the start of the scan it is over before the end, and it waits for the next chance.
	reach("scan")
	level.pictures = 0
	level.pause = 0
	level.set_mode("hover")
	until(func() -> bool:
		if level.mode == "deep": game.entangle()
		return level.mode == "scan")
	check(level.armor == 4 and level.strikes == 2, "entangling too early does not hide Hush")
	var fair := true
	for frame in 4000:
		if level.mode == "deep":
			fair = game.entangle_wait <= level.DEEP_READY
			break
		level.strikes = 3
		game.simulate(1.0 / 60, true)
	check(level.mode == "deep" and fair, "the next deep scan waits until Hush can be ready")
	gates()
	exchanges()
	theft()
	ending()
	enter(3)
	level.armor = 1
	level._blank_row()
	finish_last("the REGISTRAR")
