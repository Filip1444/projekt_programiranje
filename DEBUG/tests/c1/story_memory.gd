extends SceneTree
## What the story says has to fit what the player did, and what is on the screen.

var failures := 0
var game
var level

func _initialize() -> void: call_deferred("run")

func check(ok: bool, words: String) -> void:
	if ok: print("PASS: " + words)
	else:
		push_error("FAIL: " + words)
		failures += 1

func enter(id: String, at: int, found: int = 0) -> void:
	var slot: int = game.story.CHAPTERS.index_of(id)
	game.story.completed = slot
	game.story.pending_scene = false
	game.story.saved_checkpoint = [at, found]
	game.story.play_chapter(slot)
	game.story.launch()
	level = game.district_course

## Every radio message until `done`, or `seconds` have passed.
func listen(seconds: float, done: Callable = func() -> bool: return false) -> Array[String]:
	var heard: Array[String] = []
	for frame in int(seconds * 60):
		level.strikes = 3
		game.obstacles.clear()
		game.gaps.clear()
		game.simulate(1.0 / 60, false)
		if not game.radio.message.is_empty() and game.radio.message not in heard: heard.append(game.radio.message)
		if done.call(): break
	return heard

func says(heard: Array[String], words: String) -> bool: return heard.any(func(line: String) -> bool: return words in line)

func run() -> void:
	game = load("res://global/app/main.tscn").instantiate()
	game.persist_records = false
	root.add_child(game)
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	forms()
	files()
	pickups()
	couriers()
	erased()
	lights()
	rescues()
	packet()
	bodies()
	game.queue_free()
	await process_frame
	print("STORY MEMORY RESULT: %d failures" % failures)
	quit(1 if failures else 0)

func forms() -> void:
	enter("blackout", 3)
	check(says(listen(3), "We are not cruel"), "H.E.X.A greets everybody in its first form")
	level.set_mode("intro")
	game.story.called.clear()
	game.radio.clear()
	game.simulate(1.0 / 60, false)
	check(game.radio.message.is_empty() and game.story.called.is_empty(), "nobody speaks behind its entrance")
	enter("blackout", 4)
	check(level.second and not says(listen(3), "We are not cruel"), "and does not start over in its second")
	enter("blackout", 4)
	game.level.completed = 11
	check(says(listen(1), "six years I've had"), "but what belongs to the second is still said")

func files() -> void:
	for found in [0, 1, 7]:
		enter("archive", 3, found)
		game.level.completed = 1
		var heard := listen(1)
		check(says(heard, "Those are MY files") == (found > 0) and says(heard, "somebody's name under") == (found == 0), "with %d saved, Vesper is angry about the right thing" % found)

func pickups() -> void:
	for one in [["signal_ward", 8500.0, "oren... ines", 0], ["skybridge", 28030.0, "the\nlast lamp", 2]]:
		for taken in [false, true]:
			enter(one[0], one[3])
			game.x = one[1] - 60
			game.y = game.FLOOR
			level.doors = level.doors.filter(func(door: Dictionary) -> bool: return door.x == one[1])
			if taken: level.doors[0].done = true
			var heard := listen(2.5)
			check(level.doors.size() == 1 and says(heard, one[2]) == taken, "%s: \"%s\" is %s" % [one[0], one[2].replace("\n", " "), "said over the pickup" if taken else "not said without it"])

func couriers() -> void:
	enter("skybridge", 7)
	var last = level.last
	last.rows = []
	for k in 8:
		if k == 7: last.place([game.x + 700, "cell", "run"])  # One more, still shut when it is over.
		last.place([game.x + 300, "cell", "run"])
		last.shot_at(last.lock_rect(last.cells[-1]))
		if k in [2, 4]: last.hurt()
		if k < 7: listen(1.5)
	listen(0.2, func() -> bool: return last.over)
	check(last.over and last.freed == 8 and last.count == 6, "six of eight got through, and two were knocked down")
	var who: Array = last.line.map(func(one: Dictionary) -> int: return one.who)
	who.sort()
	check(who == range(8) and last.behind.is_empty() and last.lost.is_empty(), "the two get up again and come along %s" % [who])
	check(last.cells.all(func(cell: Dictionary) -> bool: return cell.open >= 0), "and no cell is left shut behind the words \"%s\"" % last.done_words)
	listen(2)
	check(last.line.all(func(one: Dictionary) -> bool: return one.x > game.x - game.view_x + 30), "everybody is on the screen before the picture goes dark")

func erased() -> void:
	enter("signal_ward", 7)
	level.last.rows = []
	check(not says(listen(5), "they are still here"), "Hush says nothing before there is somebody to see")
	game.entangled_time = 2.0
	var heard := listen(0.3)
	check(says(heard, "they are still here") and level.last.count == 0, "and is surprised at once when they appear")

func lights() -> void:
	enter("lowline", 1)
	check(level.outage() == 0.0, "the lights are on along the permit line")
	enter("lowline", 2)
	listen(1)
	check(level.outage() == 1.0, "and out from THE LONG DROP")
	for at in [3, 7]:
		enter("lowline", at)
		check(level.outage() == 1.0, "still out at checkpoint %d" % at)
	game.story.play_scene("after")
	check(level.outage() == 1.0, "and in the closing scene")
	game.story.play_scene("before")
	check(level.outage() == 0.0, "but not yet in the first one")
	# Another place behind the same scene.
	var stage = game.story.stage
	game.story.completed = 7
	game.story.play_chapter(4)
	game.story.play_scene("after")
	stage.sync()
	var archive: bool = stage.elsewhere == null
	game.story.beat = game.story.lines().size() - 3
	stage.sync()
	check(archive and stage.elsewhere != null and stage.elsewhere.folder.contains("skybridge"), "Parity halts Vesper on Skybridge")

func rescues() -> void:
	enter("signal_ward", 1)
	var looks := []
	for at in [11100.0, 11240.0, 11500.0, 12000.0]:
		game.x = at
		looks.append([level._camera_looks(11600.0), level._camera_looks(12050.0)])
	check(looks == [["camera", "camera"], ["camera_turn", "camera"], ["camera_off", "camera"], ["camera_off", "camera_off"]], "both cameras look away before Hush gets there")
	enter("foundry", 1)
	check(level.course.any(func(item: Array) -> bool: return item[0] == level.STALLED and item[1] == "crusher"), "the press that Switch holds is in the course")
	game.motion_enabled = true
	var low := -99.0
	for step in 120:
		game.x = level.CAUGHT - 480 + step * 4
		if game.x < level.CAUGHT: low = maxf(low, level.stall_drop())
	game.x = level.CAUGHT + 330
	check(low > 40 and level.stall_drop() <= 0 and level.STALLED - game.x > 200, "it pounds the roof until then, and hangs still before Cinder is under it")
	game.motion_enabled = false
	check(level.stall_drop() == 0.0, "with reduced motion it simply hangs")

## They fall on Skybridge, Dispatch goes silent, and they wake up in the same places.
func bodies() -> void:
	const CREW := ["vesper", "tether", "cinder", "hush", "parity"]
	var stage = game.story.stage
	var where := func() -> Dictionary:
		var spots := {}
		for id in CREW: spots[id] = stage.actors[id].x
		return spots
	for way in ["watched", "hurried", "reduced motion"]:
		game.motion_enabled = way != "reduced motion"
		game.story.completed = 7
		game.story.play_chapter(5)
		game.story.play_scene("after")
		var last: int = game.story.lines().size() - 1
		game.story.beat = last - 1
		for frame in 400 if way == "watched" else 5: stage.update(1.0 / 60)
		if way == "watched": check(CREW.all(func(id: String) -> bool: return stage.actors[id].pose == "lying") and not stage.actors.has("boss"), "all five lie on the bridge, and WARDEN is gone")
		var fell: Dictionary = where.call() if way == "watched" else {}
		game.story.beat = last
		for frame in 200: stage.update(1.0 / 60)
		check(CREW.all(func(id: String) -> bool: return stage.actors[id].pose == "lying") and not stage.packet.has("by") and (fell.is_empty() or fell == where.call()), "%s: they stay down, and nobody holds the packet" % way)
		check(game.story.line()[0] == "dispatch" and (stage.cutoff > 0.18) == game.motion_enabled, "%s: Dispatch is the last one" % way)
		# Whoever presses on at once still hears the line break off, and only then goes on.
		if way == "hurried":
			game.story.beat = last - 1
			stage.sync()
			game.story.beat = last
			for frame in 12: stage.update(1.0 / 60)
			game.story.advance()
			check(game.state == "story_scene" and stage.cutoff < 0, "an early press does not skip the end of the line")
			for frame in 12: stage.update(1.0 / 60)
			check(stage.cutoff >= 0 and not stage.wants_next(), "it brings the silence")
			for frame in 40: stage.update(1.0 / 60)
			check(stage.wants_next(), "and then the scene goes on by itself")
		fell = where.call()
		game.story.play_chapter(6)
		game.story.play_scene("after")
		stage.sync()
		check(stage.elsewhere != null and stage.elsewhere.folder.contains("skybridge") and where.call() == fell and stage.actors.shut.x == 940.0, "%s: they wake up where they fell, by the same door" % way)
		for beat in 4:
			game.story.beat = beat
			for frame in 180: stage.update(1.0 / 60)
		check(CREW.all(func(id: String) -> bool: return stage.actors[id].pose == "idle"), "%s: and all of them get up" % way)
	game.motion_enabled = false

func packet() -> void:
	enter("blackout", 7)
	check(level.holds_packet(), "the packet is in a hand from the start of the relay")
	for who in level.last.ORDER:
		level.become(who)
		check(level.holds_packet(), "%s has it" % who)
	for move in game.runner_art.MOVES:
		var hand: Vector2 = level.hand_in([move, 0])
		if absf(hand.x) > 30 or hand.y > -14 or hand.y < -70: check(false, "the packet hangs in the air in " + move)
	# The relay left behind, the whole district again: everybody speaks again.
	game.story.restart_chapter()
	check(game.x < 1000 and game.story.called.is_empty(), "from the start, no call is behind the runner")
	enter("blackout", 7)
	level.objective_done()
	check(level.runner() == "switch" and level.holds_packet(), "Switch brings it to the door")
	var said_at := -1.0
	var out_at := -1.0
	var over := false
	for frame in 900:
		game.simulate(1.0 / 60, false)
		if said_at < 0 and "there's room" in game.radio.message: said_at = game.clock
		if out_at < 0 and level.mode == "out": out_at = game.clock
		if "I'm staying" in game.radio.message:
			over = true
			break
	check(over and said_at > 0 and game.clock - said_at >= 4.4, "Vesper can finish: %.1f seconds before Switch answers" % (game.clock - said_at))
	check(not level.holds_packet() and level.CATCHES < level.SPEAKS and level.in_doorway(), "and Vesper has the packet by then")
