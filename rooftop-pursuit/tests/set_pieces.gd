extends SceneTree
## Set pieces, timing cues and boss prompts. Run with "-- --shots" (and a window) for screenshots.

const STEP := 1.0 / 60
var failures := 0
var game
var level

func _initialize() -> void: call_deferred("run")

func check(ok: bool, words: String) -> void:
	if ok: print("PASS: " + words)
	else:
		push_error("FAIL: " + words)
		failures += 1

func enter(slot: int, section: int = 0) -> void:
	game.story.completed = slot
	game.story.pending_scene = false
	game.story.saved_checkpoint = [section, 0]
	game.story.play_chapter(slot)
	game.story.launch()
	game.story.plating = false
	level = game.district_course

func shot(name: String) -> void:
	game.radio.clear()
	game.queue_redraw()
	for wait in 2: await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../artifacts/variety"))
	image.save_png(ProjectSettings.globalize_path("res://../artifacts/variety/shot-%s.png" % name))

func run() -> void:
	game = load("res://main.tscn").instantiate()
	game.persist_records = false
	root.add_child(game)
	game.sound_enabled = false
	game.set_physics_process(false)
	if "--shots" in OS.get_cmdline_user_args(): await shots()
	else:
		game.motion_enabled = false
		pieces()
		windows()
		honest()
		prompts()
		openings()
	game.queue_free()
	await process_frame
	await process_frame
	print("SET PIECES RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)

## Starts just before a piece with nothing else changed.
func approach(slot: int, piece: Dictionary) -> void:
	enter(slot, level.section_at(piece.from))
	game.x = piece.from - 300
	game.obstacles = game.obstacles.filter(func(o: Dictionary) -> bool: return o.x > game.x)
	if slot == 6: level.become("vesper", true)

func pieces() -> void:
	var kinds := {}
	for slot in 7:
		enter(slot)
		var found: Array = level.pieces.list.duplicate()
		check(not found.is_empty(), "%s has a set piece" % game.story.chapter().title)
		for piece in found:
			kinds[piece.kind] = true
			var name := "%s at %d" % [piece.kind, piece.from]
			var level_bot = load("res://tests/bots/%s.gd" % game.story.chapter().id)
			approach(slot, piece)
			var bot = load("res://tests/story_bot.gd").new(game)
			while game.state == "running" and game.x < piece.to + 60: bot.play(level_bot)
			check(game.state == "running" and level.strikes == 3, name + ": can be passed without a stumble")
			approach(slot, piece)
			while game.state == "running" and game.x < piece.to + 60: game.simulate(STEP, false)
			check(game.state != "running" or level.strikes < 3 or (piece.kind == "junction" and not piece.up), name + ": doing nothing is punished")
	check(kinds.size() == 7, "seven different kinds")

## Jumps once from the given x, holding the key, and says whether that worked.
func jump_from(at_x: float, start: float, done: float, good: Callable) -> bool:
	game.x = start
	game.y = game.FLOOR
	game.vy = 0
	game.grounded = true
	var pressed := false
	while game.x < done and game.state == "running":
		if not pressed and game.x >= at_x:
			game.jump_buffer = 0.02
			pressed = true
		game.simulate(STEP, false, true, true)
	return game.state == "running" and good.call()

func windows() -> void:
	# A cue is a promise: jumping anywhere in the lit window works.
	for step in 6:
		var part := step / 5.0
		enter(0)
		var gap: Vector2 = game.gaps[0]
		game.obstacles.clear()
		check(jump_from(lerpf(gap.x + game.cues.GAP.x, gap.x + game.cues.GAP.y - 6, part), gap.x - 300, gap.y + 90, func() -> bool: return game.y <= game.FLOOR), "gap cue, %d%% through the window" % (part * 100))
		enter(0)
		var route: Dictionary = game.routes[0]
		game.obstacles.clear()
		game.gaps.clear()
		check(jump_from(lerpf(route.start + 90 + game.cues.WALL.x, route.start + 90 + game.cues.WALL.y - 6, part), route.start - 200, route.start + 330, func() -> bool: return route.wallrun and game.y < game.FLOOR - 100), "wall cue, %d%% through the window" % (part * 100))
		enter(3)
		var lift: Dictionary = level.pieces.list[0]
		var slip: Dictionary = lift.parts[0]
		enter(3, 1)
		game.obstacles.clear()
		check(jump_from(lerpf(slip.tower - 330, slip.tower - 196, part), slip.from + 5, slip.tower + 320, func() -> bool: return level.strikes == 3), "lift cue, %d%% through the window" % (part * 100))
		for slot in [1, 5]:
			enter(slot, 1)
			for piece in level.pieces.list:
				if piece.kind not in ["collapse", "convoy"] or level.section_at(piece.from) != 1: continue
				# The first slab or carrier, then the cue on its far edge.
				approach(slot, piece)
				var bot = load("res://tests/story_bot.gd").new(game)
				var cue: Array = level.pieces.cues()[0]
				while game.state == "running" and not (game.grounded and game.x > piece.from + 60): bot.play()
				var pressed := false
				while game.state == "running" and game.x < cue[1] + 200:
					if not pressed and game.x >= lerpf(cue[0], cue[1] - 6, part):
						game.jump_buffer = 0.02
						pressed = true
					game.simulate(STEP, false, true, true)
				check(game.state == "running" and game.y < game.FLOOR + 110, "%s cue, %d%% through the window" % [piece.kind, part * 100])
	enter(0)
	game.x = game.gaps[0].x - 300
	check(not game.cues.next().is_empty() and not game.cues.ready(game.cues.next()), "the cue waits before the window")
	game.x = game.gaps[0].x - 50
	check(game.cues.ready(game.cues.next()), "and lights up inside it")
	game.obstacles.append({"x": game.x + 20, "kind": "crate", "skin": "stall", "hit": false, "passed": false})
	check(game.cues.next().is_empty(), "an obstacle in between comes first")
	enter(0, 2)
	game.x = 26600
	check(game.cues.next().is_empty(), "practised moves get no cue")

## Whatever the screen says, doing it at once must be right.
func honest() -> void:
	# The jump between two scans works all over its window, and the words change with it.
	for slot in [2, 6]:
		var spots := []
		enter(slot, 1)
		if slot == 6:
			level.recall = {}
			level.pieces.clear()
			for item in level.PLACES.signal_ward.pieces: level.pieces.add(level._shifted(item, 14000.0))
			spots.append([level.pieces.list[0], 780.0 + 14000])
		else:
			for piece in level.pieces.list:
				if piece.kind == "scan": spots.append([piece, 0.0])
		for spot in spots:
			for at in spot[0].parts.size() - 1:
				for step in 5:
					var piece: Dictionary = spot[0]
					var part: Dictionary = piece.parts[at]
					var next: float = piece.parts[at + 1].from
					enter(slot, 1)
					if slot == 6:
						level.become("hush", true)
						game.obstacles.clear()
						game.gaps.clear()
						level.pieces.clear()
						level.pieces.add(level._shifted(level.PLACES.signal_ward.pieces[0], 14000.0))
						level.add_obstacle(spot[1], "barrier")
					var here: Dictionary = level.pieces.list.filter(func(p: Dictionary) -> bool: return p.from == piece.from)[0]
					var jump: Array = level.pieces.scan_jump(here.parts[at], next)
					if jump.is_empty(): continue
					if "sweepers" in level: level.sweepers.clear()
					game.x = part.to - 150
					var goal := lerpf(jump[0], jump[1] - 6, step / 4.0)
					var told := true
					var pressed := false
					while game.state == "running" and game.x < next + 60:
						if game.x < part.to - 4 and slot == 2 and not level.hint().begins_with("Stay down"): told = false
						if game.x > jump[0] + 6 and not pressed and slot == 2 and not level.hint().begins_with("Now!"): told = false
						var now: bool = not pressed and game.x >= goal
						if now:
							pressed = true
							game.jump_buffer = 0.02
						game.simulate(STEP, (game.x < part.to + 12) if not pressed else not now, true, true)
					check(told and game.state == "running" and level.strikes == 3, "%s: the jump after the scan ending at %d, %d%% through its window" % [game.story.chapter().title, part.to, step * 25])
	# Every slide or jump prompt on every course names the next thing in the way.
	for slot in 7:
		enter(slot)
		var wrong := {}
		var ends: Array = level.sections.slice(1)
		for section in 3:
			enter(slot, section)
			game.x = level.sections[section]
			while game.x < ends[section]:
				var words: String = level.hint()
				var next: String = _next_thing()
				var slides: bool = words == level.slide_words()
				var jumps: bool = not slides and not words.begins_with("Stay down") and level.with_keys("{jump}") in words and "wall" not in words and "slide" not in words
				if (slides and next == "low") or (jumps and next == "high"): wrong[words] = int(game.x)
				level.pieces.update(0.0, Rect2(game.x - 13, -5000, 26, 25))
				if "sweepers" in level: level.sweepers = level.sweepers.filter(func(b: Dictionary) -> bool: return b.meet > game.x - 60)
				game.x += 20
		check(wrong.is_empty(), "%s: no prompt asks for the wrong move %s" % [game.story.chapter().title, wrong])

## "high" to slide under, "low" to jump, "" when nothing is close enough to matter.
func _next_thing() -> String:
	var best := 230.0
	var found := ""
	for obstacle in game.obstacles:
		var ahead: float = obstacle.x - game.x
		if obstacle.get("sealed", false): continue
		if ahead > (-94.0 if obstacle.kind == "beam" else 25.0) and ahead < best:
			best = ahead
			found = "high" if obstacle.kind == "beam" else "low"
	for gap in game.gaps:
		if gap.x - game.x > 0 and gap.x - game.x < best:
			best = gap.x - game.x
			found = "low"
	if "sweepers" in level:
		for beam in level.sweepers:
			var ahead: float = level.beam_x(beam) - game.x
			if ahead > -30 and ahead < best:
				best = ahead
				found = "high"
	for piece in level.pieces.list:
		if piece.kind == "convoy":
			for part in piece.parts:
				var ahead: float = level.pieces.bar_rect(part).position.x - game.x
				if part.bar and ahead > -74 and ahead < minf(best, 150):
					best = ahead
					found = "high"
				var edge: float = level.pieces.carrier_x(part) + part.w - game.x
				if edge > 0 and edge < best and found != "high":
					best = edge
					found = "low"
		if piece.kind != "scan": continue
		for part in piece.parts:
			if game.x > part.from - 330 and game.x < part.to + 10 and part.from - game.x < best:
				best = part.from - game.x
				found = "high"
	return found

func prompts() -> void:
	enter(0, 3)
	check(level.lessons == 3, "the first boss explains the most")
	for turn in 4:
		level.attack = "low"
		level.set_mode("warn")
		var told: bool = level.spelled_out()
		check(told == (turn < 3) and (level.hint() == level.boss_watch) == (turn == 3), "TRACE's claw, time %d: %s" % [turn + 1, "explained" if told else "on your own"])
		level.set_mode("strike")
		level.set_mode("hover")
	level.set_mode("warn")
	level.set_mode("strike")
	level.hurt("TEST")
	level.set_mode("hover")
	level.set_mode("warn")
	check(level.spelled_out(), "being hit brings the explanation back")
	level.set_mode("strike")
	level.set_mode("hover")
	level.set_mode("warn")
	check(not level.spelled_out(), "once")
	level.set_mode("hover")
	game.story.retry()
	level.attack = "low"
	level.set_mode("warn")
	check(not level.spelled_out(), "a retry does not start the lesson over")
	var last := 9
	for slot in 7:
		enter(slot, 3)
		if level.quiet_boss: continue
		check(level.lessons <= last, "%s explains no more than the boss before" % game.story.chapter().title)
		last = level.lessons
	# REDACTOR says nothing at all, not even after a hit.
	enter(4, 3)
	for move in ["warn", "strike", "stamp", "redact", "jam", "hang"]:
		for lane in ["high", "low"]:
			level.attack = lane
			level.hurt_time = 0
			level.strikes = 3
			level.mode = move
			level.hurt("TEST")
			check(level.hint() == "" and not level.spelled_out(), "REDACTOR's %s, %s: no instructions" % [move, lane])

func openings() -> void:
	var seen := {}
	for slot in 7:
		enter(slot)
		var steps := []
		for item in level.course.slice(0, 4): steps.append(int(item[0]))
		check(not seen.has(steps[0]) and not seen.has(steps), "%s opens in its own way: %s" % [game.story.chapter().title, steps])
		seen[steps] = true
		seen[steps[0]] = true

func shots() -> void:
	game.motion_enabled = true
	for want in [["flood", 0, 1, 18960.0], ["flood2", 0, 2, 31020.0], ["tank", 0, 1, 20250.0], ["entangled", 2, 0, 7480.0], ["resting", 2, 0, 8420.0], ["collapse", 1, 1, 14080.0], ["scan", 2, 1, 18900.0], ["scan2", 2, 2, 24040.0], ["lift", 3, 1, 19480.0], ["slip", 3, 1, 20140.0],
		["up", 4, 0, 4080.0], ["stay", 4, 0, 5200.0], ["convoy", 5, 1, 18780.0], ["bar", 5, 1, 19120.0], ["dark", 6, 2, 22900.0], ["darklit", 6, 2, 23105.0]]:
		enter(want[1], want[2])
		game.x = want[3] - (640 if want[0] in ["scan2", "slip"] else 900)
		game.obstacles = game.obstacles.filter(func(o: Dictionary) -> bool: return o.x > game.x)
		game.gaps = game.gaps.filter(func(g: Vector2) -> bool: return g.x > game.x)
		if want[1] == 6: level.become("vesper", true)
		game.simulate(0.001, false)
		var bot = load("res://tests/story_bot.gd").new(game)
		var level_bot = load("res://tests/bots/%s.gd" % game.story.chapter().id)
		while game.state == "running" and game.x < want[3]: bot.play(level_bot)
		await shot(want[0])
	for want in [["cuewait", 0, 1600.0], ["cuenow", 0, 1840.0]]:
		enter(want[1])
		game.obstacles.clear()
		game.x = want[2]
		game.simulate(0.001, false)
		await shot(want[0])
	for turn in [0, 3]:
		enter(0, 3)
		level.taught["low"] = turn
		level.attack = "low"
		level.distance = level.REST
		level.height = 62
		level.set_mode("warn")
		level.mode_time = 0.5
		await shot("boss-told" if turn == 0 else "boss-alone")
