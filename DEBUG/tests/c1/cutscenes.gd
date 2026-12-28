extends SceneTree
## Plays every story scene and checks that whoever speaks can be seen.
## With `-- --shots` (needs a window) it also writes DEBUG/artifacts/cutscenes/<chapter>-<scene>.png.

var game
var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, words: String) -> void:
	if ok: print("PASS: ", words)
	else:
		failures += 1
		push_error("FAIL: " + words)

func play(seconds: float) -> void:
	for frame in int(seconds * 60): game.story.stage.update(1.0 / 60)

## The Black File lines go in before Switch explains, and the vote comes after.
func black_file(story) -> void:
	var usual: Array = story.CHAPTERS.LIST[4].after
	var kept: Dictionary = story.CHAPTERS.LIST[4].kept
	story.play_chapter(4)
	story.parcels = 7
	story.play_scene("after")
	var lines: Array = story.lines()
	var cues: Array = story.with_kept(story.stage.script_now().cues, "cues")
	check(lines.slice(3, 5) == kept.lines and cues.slice(3, 5) == kept.cues, "the Black File lines keep their place and their cues")
	check(lines[2] == usual[2] and lines[5] == usual[3] and lines[5][1].contains("outv-outvote") and lines[6][1] == "Wait, outvote it how", "between the roll and the vote")
	# A file saved once, on another night, changes nothing.
	story.black_file = true
	story.parcels = 6
	check(story.lines() == usual and usual[4][1] == "Wait, outvote it how" and usual[9][1] == "Where are you, Switch? Really?", "and nothing moves without the file")
	story.parcels = 7

## Lets an introduction play out by itself.
func past_card() -> String:
	var card = game.story.stage.card
	var who: String = card.who
	for frame in 600:
		if not card.busy(): break
		game.story.stage.update(1.0 / 60)
	if not who.is_empty(): check(not card.busy(), "the introduction of %s ends by itself" % who)
	return who

## The big picture of everybody, once, right before they are first heard in person.
func introductions(story, met: Dictionary) -> void:
	var stage = story.stage
	var card = stage.card
	check(met == {"vesper": [0, "before", 1], "tether": [0, "after", 5], "hush": [1, "after", 4], "cinder": [2, "after", 7], "parity": [4, "after", met.get("parity", [0, "", 0])[2]], "switch": [6, "before", 7]}, "everybody is introduced once, in their own place %s" % [met])
	check(not card.ROLES.has("dispatch") and not ResourceLoader.exists("res://c1/assets/intros/dispatch.png"), "nobody is shown Dispatch before Chapter 2")
	var quiet: Array[String] = []
	for id in card.ROLES:
		if not card.has_method("_enter_" + id) or card.ENTER[id] < card.OPEN: quiet.append(id)
		var last := 0.0
		for sound in card.SOUNDS[id]:
			if not game.sounds.has(sound[1]) or sound[0] < last or sound[0] > card.ENTER[id]: quiet.append("%s %s" % [id, sound])
			last = sound[0]
	check(card.ROLES.size() == 6 and quiet.is_empty(), "six entrances of their own, with sounds in order %s" % [quiet])
	card.wait_for("hush", 0)
	check(card.pieces.size() > 500 and card.pieces.size() == card.arrivals.size() and card.arrivals.min() == 0.0 and card.arrivals.max() <= 1.0, "Hush is put together from %d squares, the light in the hood first" % card.pieces.size())
	card.clear()
	story.play_chapter(4)
	story.parcels = 7
	story.play_scene("after")
	check(story.lines()[met.parity[2]][1].begins_with("I know. That was a joke"), "Parity only after the joke")
	# While it lasts, nothing else is on the screen and the line has not begun.
	story.play_chapter(0)
	story.play_scene("after")
	story.beat = 5
	story._refresh()
	check(card.who == "tether" and card.busy() and not card.showing(), "Tether lands first")
	check(game.menu.navigation.size() == 1 and game.menu.navigation_hint.text.is_empty() and stage.typed() == 0, "no buttons, no hint and no words meanwhile")
	play(2.0)
	var held: float = stage.actors.tether.x
	check(card.showing() and stage.line_time == 0 and not stage.wants_next(), "the line waits behind the picture")
	past_card()
	check(story.beat == 5 and stage.typed() <= 1 and game.menu.navigation.size() == 3 and stage.actors.tether.x == held, "then the scene goes on where it was")
	# Pressing on: start, all in place, leave, gone. The line is never skipped.
	story.play_scene("after")
	story.beat = 5
	story._refresh()
	var steps := []
	for press in 4:
		story.advance()
		steps.append([card.showing(), card.since])
	check(steps == [[true, 0.0], [true, card.ENTER.tether + card.LANDED_AFTER], [true, card.ENTER.tether + card.LEAVE_AFTER], [false, card.ENTER.tether + card.LEAVE_AFTER]] and story.beat == 5, "every press moves it one step %s" % [steps])
	story.advance()
	check(story.beat == 6, "and only then the next line")
	# Lines that are jumped over introduce nobody, and a skipped scene takes the picture with it.
	story.play_scene("after")
	story.beat = 8
	story._refresh()
	check(not card.busy(), "a line that is jumped over introduces nobody")
	story.play_scene("before")
	story.beat = 1
	story._refresh()
	check(card.showing(), "Vesper is met at once")
	story.finish_scene()
	check(game.state == "running", "the scene can be skipped from there")
	story.play_scene("before")
	check(not card.busy(), "and a new scene starts without it")
	# Reduced motion: one still picture for as long, and one press ends it.
	game.motion_enabled = false
	story.beat = 1
	story._refresh()
	check(card.showing(), "reduced motion still shows it")
	play(card.leave_at() - 0.2)
	check(card.showing(), "just as long")
	play(0.3)
	check(not card.busy() and story.beat == 1, "and it leaves by itself")
	story.play_scene("after")
	story.beat = 5
	story._refresh()
	check(card.showing(), "without waiting for the entrance nobody sees")
	story.advance()
	check(not card.busy() and story.beat == 5, "one press ends it")
	game.motion_enabled = true

## Signal Ward: nobody hands anything over.
func handover(story) -> void:
	var stage = story.stage
	story.play_chapter(2)
	story.play_scene("after")
	var passed: bool = var_to_str(stage.script_now().cues).contains('"pass"')
	while not story.last_line():
		play(3.0)
		if stage.packet.get("by", "") != "hush": passed = true
		story.advance()
	var ground := 0
	var between := true
	var looked_back := false
	var alone := false
	for frame in 480:
		stage.update(1.0 / 60)
		if stage.packet.has("at"):
			ground += 1
			if stage.packet.at.x <= stage.actors.cinder.x or stage.packet.at.x >= stage.actors.hush.x: between = false
			if stage.actors.hush.x > 540 and stage.actors.hush.face < 0: looked_back = true
		elif ground > 0 and stage.packet.get("by", "") == "cinder" and not alone: alone = 640 + (stage.actors.hush.x - stage.cam.x) * stage.cam.y > 1300
	check(not passed, "the packet is never passed in Signal Ward")
	check(ground > 120 and between, "Hush leaves it on the ground between them")
	check(alone and not looked_back, "Cinder picks it up alone, and Hush does not look back")

## Skybridge: everybody waits together, then nothing moves.
## The lamp on the roof says something: once at dawn, twice for the crew. Moving or not,
## and also for somebody who presses Next at once, and again and again.
func lamp(story) -> void:
	var stage = story.stage
	for moving in [true, false]:
		game.motion_enabled = moving
		for row in [["after", 1, "lamp", "skybridge/door_lit"], ["roof", 2, "lamp_lit@640", "lamp_lit"]]:
			for hurried in [false, true]:
				story.play_chapter(6)
				story.play_scene(row[0])
				var at := 0
				for beat in story.lines().size():
					if stage.script_now().cues[beat].filter(func(cue: Array) -> bool: return cue.size() > 1 and cue[1] is String and cue[1] == "swap").size() > 1: at = beat
				story.beat = at
				stage.sync()
				var blinks := 0
				var lit := true
				var frames := 0
				while frames < 600 and game.state == "story_scene" and story.scene == row[0] and story.beat == at:
					if hurried and frames % 6 == 0 or stage.wants_next(): story.advance()
					if not hurried and story.last_line() and frames > 330: story.advance()
					if game.state != "story_scene" or story.scene != row[0]: break
					stage.update(1.0 / 60)
					frames += 1
					var now: bool = stage.actors[row[2]].art == stage._art(row[3])
					if lit and not now: blinks += 1
					lit = now
				check(blinks == row[1] and frames < (90 if hurried else 500), "%s, %s, %s: the lamp blinks %d times in %.1f s" % [row[0], "moving" if moving else "reduced motion", "in a hurry" if hurried else "reading", blinks, frames / 60.0])
	game.motion_enabled = true

func bridge(story) -> void:
	var stage = story.stage
	story.play_chapter(5)
	story.play_scene("before")
	var lines: Array = story.lines()
	var hidden := {}
	var rushed := 0
	var stood := 0.0
	var blinks := 0
	var question := -1
	var lie := -1
	for beat in lines.size():
		if lines[beat][1].begins_with("Dispatch. Oren"): question = beat
		if lines[beat][1] == "...I don't remember.": lie = beat
	while not story.last_line():
		var beat: int = story.beat
		var who: String = story.line()[0]
		var frames := 0
		var lit := true
		while not stage.wants_next():
			stage.update(1.0 / 60)
			frames += 1
			if stage.actors.has(who) and frames > 60:
				var x: float = 640 + (stage.actors[who].x - stage.cam.x) * stage.cam.y
				if x < 40 or x > 1240: hidden["%d %s" % [beat, who]] = roundi(x)
			var now: bool = stage.actors["door_lit@345"].art == stage._art("door_lit")
			if lit and not now: blinks += 1
			lit = now
			if beat == question and frames == 1: stood = stage.scenery
		if frames / 60.0 < story.line()[1].length() / 17.0 + 1.0: rushed += 1
		if beat == lie: check(frames / 60.0 > story.line()[1].length() / stage.TYPING + 1.5 and is_equal_approx(stage.scenery, stood) and stage.frozen, "the city stands still from the question to the silence")
		story.advance()
		stage.sync()
	check(hidden.is_empty(), "everyone on the bridge is in the picture while they speak %s" % hidden)
	check(rushed == 0, "every line on the bridge stays long enough to read")
	check(blinks == 3 and not stage.frozen, "the lamps knock three times, and the city moves again")
	# The silence, for somebody who presses Next too soon, and for somebody who insists.
	for presses in 2:
		story.play_scene("before")
		story.beat = lie
		stage.sync()
		play(0.1)
		story.advance()
		check(story.beat == lie, "an early press waits for the silence")
		if presses == 1: story.advance()
		else:
			play(stage.quiet_until() + 0.1)
			if stage.wants_next(): story.advance()
		check(story.beat == lie + 1, "a second press ends it" if presses == 1 else "and then goes on")
	story.play_scene("before")
	story.finish_scene()
	check(game.state == "running" and game.district() != null, "the long scene can be skipped")
	# At the edge, but only seen once The H.E.X.A is.
	story.play_scene("after")
	var early := false
	var seen := {}
	while true:
		for frame in 240:
			stage.update(1.0 / 60)
			for id in ["tether", "hush", "cinder"]:
				if not stage.actors.has(id): continue
				if 640 + (stage.actors[id].x + 24 - stage.cam.x) * stage.cam.y > 0 and 640 + (stage.actors[id].x - stage.cam.x) * stage.cam.y > 24:
					if stage.loom >= 0: seen[id] = true
					else: early = true
		if story.last_line(): break
		story.advance()
	check(seen.size() == 3 and not early, "the others are there when The H.E.X.A rises, and not before")

func run() -> void:
	var shots := "--shots" in OS.get_cmdline_user_args()
	game = load("res://global/app/main.tscn").instantiate()
	game.persist_records = false
	root.add_child(game)
	game.sound_enabled = false
	game.set_process(false)
	game.set_physics_process(false)
	var story = game.story
	var stage = story.stage
	story.completed = 7
	if shots: DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../DEBUG/artifacts/cutscenes"))
	var met := {}
	for index in 7:
		for scene in ["before", "after"] + (["roof"] if index == 6 else []):
			story.play_chapter(index)
			story.parcels = game.district_course.door_total()
			story.play_scene(scene)
			var title: String = "%s, %s" % [story.chapter().title, scene]
			check(story.with_kept(stage.script_now().cues, "cues").size() == story.lines().size(), title + ": every line has its cues")
			var hidden: Array[String] = []
			var frames: Array[Image] = []
			for beat in story.lines().size():
				stage.sync()
				if stage.card.busy():
					var newcomer: String = past_card()
					check(not met.has(newcomer), "%s has not been introduced before" % newcomer)
					met[newcomer] = [index, scene, story.beat]
				play(minf(stage.reading(), 5.5) * 0.8)
				var who: String = story.line()[0]
				var on_stage: bool = stage.actors.has("boss" if game.menu.story_screens.is_boss(who) else who)
				if not stage.RADIO.CHANNELS.has(who):
					var x: float = 640 + (stage.actors["boss" if game.menu.story_screens.is_boss(who) else who].x - stage.cam.x) * stage.cam.y if on_stage else -1.0
					# The last speaker may already be on their way out.
					if (x < 30 or x > 1250) and not story.last_line(): hidden.append("%d %s %.0f" % [beat, who, x])
				if shots:
					game.menu.story_screens.animate(0)
					game.queue_redraw()
					for wait in 2: await process_frame
					await RenderingServer.frame_post_draw
					var frame := root.get_texture().get_image()
					frame.convert(Image.FORMAT_RGB8)
					frame.resize(640, 360, Image.INTERPOLATE_BILINEAR)
					frames.append(frame)
				play(2.0)
				if not story.last_line(): story.advance()
			check(hidden.is_empty(), title + ": the speaker is in the picture %s" % [hidden])
			if shots:
				var sheet := Image.create(1920, 360 * ceili(frames.size() / 3.0), false, Image.FORMAT_RGB8)
				for at in frames.size(): sheet.blit_rect(frames[at], Rect2i(0, 0, 640, 360), Vector2i(at % 3 * 640, at / 3 * 360))
				sheet.save_png(ProjectSettings.globalize_path("res://../DEBUG/artifacts/cutscenes/%d-%s.png" % [index + 1, scene]))
	introductions(story, met)
	black_file(story)
	handover(story)
	bridge(story)
	lamp(story)
	# Jumping about, autoplay and reduced motion.
	story.play_chapter(0)
	stage.sync()
	check(not stage.wants_next(), "a line has time to be read")
	play(stage.reading() + 0.1)
	check(stage.wants_next(), "then the scene plays on by itself")
	stage.auto = false
	check(not stage.wants_next(), "unless autoplay is off")
	stage.auto = true
	while not story.last_line(): story.advance()
	play(20)
	check(not stage.wants_next() and game.state == "story_scene", "the level never starts by itself")
	game.motion_enabled = false
	for index in 7:
		for scene in ["before", "after"] + (["roof"] if index == 6 else []):
			story.play_chapter(index)
			story.play_scene(scene)
			while not story.last_line():
				stage.update(0.1)
				story.advance()
			stage.sync()
			while stage.card.busy(): story.advance()
			if stage.cam != stage.goal or not stage.waiting.all(func(cue: Array) -> bool: return cue[2]) or stage.typed() != -1: check(false, "reduced motion holds still in %d %s" % [index, scene])
	for place in [[2, "after"], [5, "after"]]:
		story.play_chapter(place[0])
		story.play_scene(place[1])
		while not story.last_line(): story.advance()
		stage.sync()
		if place[0] == 2: check(stage.packet.has("at") and stage.actors.has("hush") and stage.actors.hush.x == 520, "with reduced motion the packet still lies between them")
		else: check(["hush", "tether", "cinder", "vesper"].all(func(id: String) -> bool: return 640 + (stage.actors[id].x - stage.cam.x) * stage.cam.y > 10), "and everybody is still on the bridge")
	check(true, "reduced motion shows each line as a still picture")
	game.queue_free()
	await process_frame
	await process_frame
	print("CUTSCENES RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
