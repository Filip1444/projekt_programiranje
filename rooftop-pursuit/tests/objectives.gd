extends SceneTree
## Third objectives: what a player who does nothing, or the wrong thing, runs into, and
## the order of the story. Run with "-- --shots" (and a window) for pictures.

const STEP := 1.0 / 60
var failures := 0
var game
var level
var last

func _initialize() -> void: call_deferred("run")

func check(ok: bool, words: String) -> void:
	if ok: print("PASS: " + words)
	else:
		push_error("FAIL: " + words)
		failures += 1

func enter(id: String, saved: int = 7) -> void:
	var slot: int = game.story.CHAPTERS.index_of(id)
	game.story.completed = slot
	game.story.pending_scene = false
	game.story.saved_checkpoint = [7, saved]
	game.story.play_chapter(slot)
	game.story.launch()
	level = game.district_course
	last = level.last

func clear_road() -> void:
	last.rows = []
	game.obstacles.clear()
	game.gaps.clear()
	level.pads.clear()
	level.towers.clear()
	level.snares.clear()

func until(done: Callable, duck: bool = false, limit: int = 2400) -> bool:
	for frame in limit:
		if done.call(): return true
		if game.state != "running": return false
		game.simulate(STEP, duck)
	return false

func bot_until(done: Callable, limit: int = 4000) -> bool:
	var bot = load("res://tests/story_bot.gd").new(game)
	for frame in limit:
		if done.call(): return true
		if game.state != "running": return false
		bot.play()
	return false

func run() -> void:
	game = load("res://main.tscn").instantiate()
	game.persist_records = false
	root.add_child(game)
	game.sound_enabled = false
	game.set_physics_process(false)
	if "--shots" in OS.get_cmdline_user_args(): await shots()
	else: rules()
	game.queue_free()
	await process_frame
	await process_frame
	print("OBJECTIVES RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func rules() -> void:
	for id in game.story.CHAPTERS.DISTRICTS:
		enter(id)
		check(last != null and not level.in_boss() and level.strikes == 3 and not last.name.is_empty(), "%s: %s" % [id, last.name])
		var wide: float = game.font.get_string_size(level.with_keys(last.brief), HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		check(wide < 1200 and last.PIXELS.width(last.name, 40) < 1240, "its card fits")
		# Falling costs one stumble, and the run goes on.
		clear_road()
		game.gaps.append(Vector2(game.x + 60, game.x + 260))
		until(func() -> bool: return game.y > 700)
		until(func() -> bool: return game.y == game.FLOOR)
		check(game.state == "running" and level.last == last and (level.strikes == 2 or game.story.has_perk("plating") and level.strikes == 3) and game.x > game.gaps[0].y, "a fall costs a stumble and puts you back on the roof")
		if id != "blackout": check(last.count == 0, "nothing is won by waiting")
	# Lowline
	enter("lowline")
	clear_road()
	until(func() -> bool: return false)
	check(game.state == "story_result" and game.story.title == "THE SWEEP CAUGHT YOU", "ignoring every awning, the light catches up")
	game.story.retry()
	last = game.district_course.last
	check(last != null and last.lead == last.START and game.state == "running", "a retry starts at the objective again, not at the boss")
	# Whatever hangs, hangs from something that stands on the roof.
	for id in game.story.CHAPTERS.DISTRICTS:
		game.story.completed = game.story.CHAPTERS.index_of(id)
		for saved in [[0, 0], [7, 7]]:
			game.story.saved_checkpoint = saved
			game.story.play_chapter(game.story.completed)
			game.story.launch()
			if saved[0] == 7:
				for ahead in 12:
					game.x += 900
					game.district_course.last.update(0.0, Rect2())
			for one in game.obstacles:
				if one.kind != "beam" or (id == "skybridge" and one.skin == "gate"): continue
				var level_floor: bool = [-16.0, 110.0].all(func(foot: float) -> bool: return game.has_roof(one.x + foot))
				if not level_floor: check(false, "%s: the support of the %s at %d stands on the roof" % [id, one.skin, one.x])
	# The way out: nothing cuts from a run to a scene without going dark first.
	enter("lowline")
	clear_road()
	last.count = last.goal
	var veils: Array = []
	while game.state == "running" and veils.size() < 400:
		game.simulate(STEP, false)
		if game.state == "running": veils.append(last.veil())
	check(game.state == "story_rank", "the rank comes up in the dark")
	game.story.leave_rank()
	check(game.state == "story_scene" and veils[-1] == 1.0 and veils[0] == 0.0 and veils.size() > 150, "the run fades out before the closing scene, which fades in")
	# Span
	enter("span")
	bot_until(func() -> bool: return last.count == 2)
	check(last.count == 2 and not game.grapple.anchors.filter(func(a: Dictionary) -> bool: return a.has("tied")).is_empty(), "a clean swing ties a cable")
	# Ward
	enter("signal_ward")
	clear_road()
	check(last.people.is_empty() and game.entangle_ready(), "nobody is there to be seen at first")
	game.entangle()
	until(func() -> bool: return game.entangled_time <= 0)
	var found: int = last.count
	check(found in [3, 4], "entangled and only running: %d of 5" % found)
	until(func() -> bool: return last.clock > 3.4)
	check(last.people.all(func(one: Dictionary) -> bool: return one.found >= 0), "the others are gone with the superposition")
	check(until(func() -> bool: return game.entangle_ready(), false, 500), "and Entanglement comes back sooner here")
	# Foundry
	enter("foundry")
	clear_road()
	until(func() -> bool: return false)
	check(game.state == "story_result" and game.story.title == "THE FURNACE BLEW" , "left alone, the furnace blows")
	for pose in ["run", "slide", "jump"]:
		for aim in ["run", "slide", "jump"]:
			enter("foundry")
			clear_road()
			last.wheels.clear()
			last.place([game.x + 420, "wheel", aim])
			if pose == "jump": game.jump_buffer = 0.14
			until(func() -> bool:
				if pose != "jump" and game.x > last.from + 30 or pose == "jump" and game.vy > -260 and not game.grounded: game.gunplay.fire()
				return last.wheels.is_empty() or last.wheels[0].open >= 0 or last.wheels[0].missed, pose == "slide", 200)
			var hit: bool = not last.wheels.is_empty() and last.wheels[0].open >= 0
			if hit != (pose == aim): check(false, "shooting a %s wheel from a %s: %s" % [aim, pose, hit])
	check(true, "every wheel wants its own stance")
	enter("foundry")
	var missed := {}
	until(func() -> bool:
		game.obstacles.clear()
		game.gaps.clear()
		for wheel in last.wheels:
			if wheel.missed: missed[wheel.x] = true
		return missed.size() == 3, false, 1500)
	check(game.state == "running" and last.heat < 95, "missing the first three wheels can still be made good (%d)" % last.heat)
	# Archive
	enter("archive", 0)
	check(last.goal == 3, "without a single file, there are still the packet's own names")
	enter("archive", 5)
	check(last.goal == 5 and game.obstacles.is_empty(), "as many names as files saved")
	for entry in last.NAMES:
		for gone in entry[1]:
			if entry[0][gone[0]] == gone[1]: check(false, "%s has a wrong letter that is right" % entry[0])
	until(func() -> bool: return not last.pair.is_empty())
	var seen: float = (last.pair.x - game.x) / game.SPEED
	check(seen > 2.3, "%.1f seconds to choose a letter" % seen)
	var before: int = last.hole
	var wrong_up: bool = not last.pair.right
	until(func() -> bool:
		if wrong_up and last.pair.x - game.x < 110 and game.grounded: game.jump_buffer = 0.14
		return level.strikes < 3)
	check(level.strikes == 2 and last.hole == before and not last.pair.is_empty(), "a wrong letter costs a stumble and is asked again")
	game.story.black_file = false
	enter("archive", 6)
	last.finish()
	game.story.leave_rank()
	check(not game.story.black_file and game.story.lines().size() == game.story.chapter().after.size(), "six files are not the whole file")
	enter("archive", 7)
	check("Vesper keeps" in last.done_words and last.NAMES.all(func(entry: Array) -> bool: return entry[0] in last.WHO), "everybody in the file is somebody")
	last.finish()
	game.story.leave_rank()
	check(game.story.black_file and game.story.lines().size() == game.story.chapter().after.size() + 2 and "Naomi" in game.story.lines()[3][1], "all seven files add to the closing scene")
	var kept := ConfigFile.new()
	game.story.save(kept)
	game.story.black_file = false
	game.story.restore(kept)
	check(game.story.black_file, "and the file is kept for good")
	game.state = "black_file"
	game.menu.refresh()
	var read: Array = game.menu.screen.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	check(last.NAMES.all(func(entry: Array) -> bool: return entry[0] in read and last.WHO[entry[0]] in read), "all seven can be read again from the story menu")
	game.handle_action("", true)
	check(game.state == "story_menu", "and back leads to the story menu")
	enter("archive", 5)
	last.count = 2
	last.phase = "fill"
	check(last.counter() == "2 / 5", "a name with holes does not count yet")
	last.phase = "whole"
	check(last.counter() == "3 / 5", "it counts as soon as it is whole")
	last.count = 4
	check(last.counter() == "5 / 5", "and so does the last one")
	# The theft during the fight.
	game.story.completed = 4
	game.story.saved_checkpoint = [3, 6]
	game.story.play_chapter(4)
	game.story.launch()
	level = game.district_course
	var taken := []
	for armor in [4, 3, 2, 1]:
		level.armor = armor
		level._file_row()
		taken.append(level.stolen)
	check(taken[0] > 0 and taken[0] < taken[1] and taken[-1] == 6 and level.delivered == 6, "REDACTOR blacks out the saved files row by row: %s" % [taken])
	# Skybridge
	enter("skybridge")
	bot_until(func() -> bool: return last.count == 3)
	check(last.line.size() == 3 and last.count == 3, "freed couriers follow in line")
	game.story.plating = false
	level.hurt_time = 0
	level.hurt("TEST")
	check(last.count == 2 and last.lost.size() == 1, "a stumble loses the last one")
	# Blackout
	enter("blackout")
	var ran: Array = []
	bot_until(func() -> bool:
		if ran.is_empty() or ran[-1] != level.runner(): ran.append(level.runner())
		return level.last == null, 5000)
	check(ran == ["switch", "vesper", "tether", "hush", "cinder", "parity", "switch"] and level.mode == "door", "everybody runs a leg, then Switch is alone at the door: %s" % [ran])
	check(level.scene_x - last.marks[-1] < 12, "Switch takes over from Parity right at the mark")
	var from_door: Array = level.CREW.map(func(one: Array) -> float: return level.crew_x(one) - level.scene_x)
	check(range(6).all(func(k: int) -> bool: return absf(from_door[k] - level.CREW[k][1]) < 25), "the crew starts from where it was waiting: %s" % [from_door])
	# One district after another.
	game.story.completed = 0
	game.story.pending_scene = false
	for at in range(1, 7): check(not game.story.play_chapter(at), "district %d is locked in a new story" % (at + 1))
	game.story.saved_checkpoint = [0, 0]
	game.story.play_chapter(0)
	game.story.launch()
	game.district_course.section = 3
	game.district_course.begin_boss()
	game.district_course.win()
	check(game.story.completed == 0 and game.state == "running" and not game.story.unlocked(1), "beating only the boss does not open the next district")
	game.district_course.last.count = 1
	game.district_course.last.over = true
	game.district_course.last.over_time = 9.0
	game.simulate(STEP, false)
	check(game.story.completed == 1 and game.story.unlocked(1) and not game.story.unlocked(2), "clearing the third objective opens exactly the next one")

func snap(name: String) -> void:
	game.queue_redraw()
	for wait in 2: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../artifacts/third/%s.png" % name))

func shots() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../artifacts/third"))
	for id in game.story.CHAPTERS.DISTRICTS:
		enter(id)
		bot_until(func() -> bool: return last.clock > 1.2)
		await snap(id + "-0")
		var index := 1
		for moment in {"archive": [3.9, 6.2, 9.5], "signal_ward": [2.6, 11.0, 12.2], "blackout": [4.6, 11.0, 24.0]}.get(id, [6.0, 13.0, 24.0]):
			bot_until(func() -> bool: return last.clock > moment)
			game.radio.clear()
			await snap("%s-%d" % [id, index])
			index += 1
		bot_until(func() -> bool: return last.over and last.over_time > (0.2 if id == "lowline" else 0.9) or level.last == null)
		await snap(id + "-9")
		bot_until(func() -> bool: return last.over_time > 1.0 or level.last == null)
		await snap(id + "-10")
		if id == "span":
			bot_until(func() -> bool: return last.veil() > 0.45)
			await snap("veil")
	for want in [["lowline", 1200], ["span", 3300], ["signal_ward", 900], ["foundry", 900], ["archive", 700], ["skybridge", 600], ["blackout", 600]]:
		game.story.completed = game.story.CHAPTERS.index_of(want[0])
		game.story.saved_checkpoint = [0, 0]
		game.story.play_chapter(game.story.completed)
		game.story.launch()
		level = game.district_course
		var high: Array = game.obstacles.filter(func(o: Dictionary) -> bool: return o.kind == "beam" and o.x > want[1])
		game.x = high[0].x - 260
		game.radio.clear()
		await snap("hang-" + want[0])
	enter("archive")
	game.handle_action("pause", true)
	for wait in 20: await process_frame
	await snap("pause")
	game.story.saved_checkpoint = [3, 6]
	game.story.play_chapter(4)
	game.story.launch()
	level = game.district_course
	level.queue.clear()
	level.armor = 3
	level.stolen = 2
	for step in 70: game.simulate(STEP, false)
	level._file_row()
	for step in 24: game.simulate(STEP, false)
	game.radio.clear()
	await snap("theft")
	enter("archive")
	bot_until(func() -> bool: return last.phase == "whole" and last.count == 1 and last.phase_time > 0.3)
	game.radio.clear()
	await snap("who")
	game.story.saved_checkpoint = [3, 6]
	game.story.completed = 0
	game.story.play_chapter(0)
	game.story.launch()
	level = game.district_course
	bot_until(func() -> bool: return level.trap.x - game.x < 640)
	await snap("incoming")
	game.story.black_file = true
	game.story.completed = 6
	game.story.open_menu()
	for wait in 20: await process_frame
	await snap("menu")
