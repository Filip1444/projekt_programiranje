extends SceneTree
## Shared checks for a district. A test extends this, names its district, and
## adds its own rules(). Run with "-- --shots" (and a window) for screenshots.

const LAGS := [0, 4, 8]
var failures := 0
var game
var level
var source: GDScript

func district_id() -> String: return ""
func slot() -> int: return 0
## Seconds a clean run may take.
func longest() -> float: return 300.0
## The district's own checks, using enter() and until().
func rules() -> void: pass
## [name, x] or [name, Callable]: the callable gets a level at its boss and poses it.
func shots() -> Array: return []

const DISTRICT := preload("res://global/story/district.gd")
var first_dice := 7

func _initialize() -> void: call_deferred("run")

func check(ok: bool, words: String) -> void:
	if ok: print("PASS: " + words)
	else:
		push_error("FAIL: " + words)
		failures += 1

func enter(section: int = 0) -> void:
	game.story.completed = slot()
	game.story.pending_scene = false
	game.story.saved_checkpoint = [section, 0]
	game.story.play_chapter(slot())
	game.story.launch()
	level = game.district_course

## Plays the third objective to its end. The boss alone does not clear a district.
func finish_last(boss: String) -> void:
	until(func() -> bool: return level.last != null)
	check(level.last != null and game.state == "running" and game.story.completed == slot() and game.story.saved_checkpoint[0] == level.LAST, "beating %s leads to the third objective, with its own checkpoint" % boss)
	var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
	for frame in 9000:
		if game.state != "running": break
		bot.play()
	if game.state == "story_rank": game.story.leave_rank()
	check(game.state == "story_scene" and game.story.scene == "after" and game.story.completed == slot() + 1, "and finishing that clears the district")

func until(done: Callable, duck: bool = false, limit: int = 1500) -> bool:
	for frame in limit:
		if done.call(): return true
		game.simulate(1.0 / 60, duck)
	return false

func run() -> void:
	source = load("res://c1/districts/%s.gd" % district_id())
	# The same chance on every run. dice=<number> after -- tries another.
	first_dice = 7
	for word in OS.get_cmdline_user_args():
		if word.begins_with("dice="): first_dice = int(word.trim_prefix("dice="))
	DISTRICT.fixed_dice = first_dice
	game = load("res://global/app/main.tscn").instantiate()
	game.persist_records = false
	root.add_child(game)
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	var chapters: Array = game.story.CHAPTERS.LIST
	chapters[slot()] = source.CHAPTER
	enter()
	if "--shots" in OS.get_cmdline_user_args(): await take_shots()
	else:
		await contract()
		rules()
		playthroughs()
	game.queue_free()
	await process_frame
	await process_frame
	print("%s RESULT: %d failures" % [district_id().to_upper(), failures])
	quit(0 if failures == 0 else 1)

func contract() -> void:
	var chapter: Dictionary = source.CHAPTER
	check(chapter.id == district_id() and chapter.play == "district" and chapter.script == "res://c1/districts/%s.gd" % district_id(), "the chapter points at its own district")
	var ordered := true
	for at in range(1, level.course.size()):
		if level.course[at][0] <= level.course[at - 1][0]:
			ordered = false
			print("  out of order: ", level.course[at])
	check(ordered, "the course is in order")
	check(level.sections.size() == 4 and level.section_names.size() == 4 and level.section_hints.size() == 4, "three sections and a boss")
	var sizes := {"far": Vector2(640, 270), "mid": Vector2(640, 270), "near": Vector2(640, 270), "roof": Vector2(96, 200), "door": Vector2(64, 96), "door_lit": Vector2(64, 96)}
	for skin in level.low_skins: sizes[skin] = Vector2(48, 53)
	for skin in level.high_skins: sizes[skin] = Vector2(94, 166)
	if not level.tower_sprite.is_empty(): sizes[level.tower_sprite] = Vector2(70, 230)
	if not level.pad_sprite.is_empty(): sizes[level.pad_sprite] = Vector2(150, 64)
	for id in sizes: check(level.sprites.has(id) and level.sprites[id].get_size() == sizes[id], "%s.png is %s" % [id, sizes[id]])
	var fits := true
	for call in chapter.calls:
		var rows: PackedStringArray = call.line.split("\n")
		if rows.size() > 2: fits = false
		for row in rows:
			if game.font.get_string_size(row, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x > 337:
				fits = false
				print("  too wide: ", row)
	for spoken in chapter.before + chapter.after:
		if game.font.get_multiline_string_size(spoken[1], HORIZONTAL_ALIGNMENT_LEFT, 960, 28).y > 80:
			fits = false
			print("  too long: ", spoken[1])
	check(fits, "every line fits its panel")
	# Draw every scene line and a frame of each section, so a bad speaker or sprite shows up.
	for scene in ["before", "after"]:
		game.story.play_scene(scene)
		for beat in chapter[scene].size():
			game.story.beat = beat
			game.menu.refresh()
			await process_frame
	for section in [0, 1, 2, 3, 7]:
		enter(section)
		game.queue_redraw()
		await process_frame
	check(level.section == 3 and level.last != null, "every checkpoint opens")

func playthroughs() -> void:
	# The same bot with inputs arriving up to 0, 67 and 133 ms late.
	var level_bot = load("res://../DEBUG/tests/c1/bots/%s.gd" % district_id())
	for lag in LAGS:
		var dice := RandomNumberGenerator.new()
		dice.seed = 7
		var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
		DISTRICT.fixed_dice = first_dice + lag
		var ducks: Array = []
		var jumps: Array[int] = []
		var retries: Array[String] = []
		var heard := {}
		var seconds := 0.0
		enter()
		for frame in 40000:
			if game.state == "story_result":
				retries.append("%s at x%.0f, section %d %s" % [game.story.title, game.x, level.section, level.mode])
				if retries.size() > 5: break
				game.story.retry()
			if game.state != "running": break
			level = game.district_course
			var input: Dictionary = bot.read(level_bot)
			if lag > 0:
				if input.jump and jumps.is_empty(): jumps.append(dice.randi_range(0, lag))
				input.jump = not jumps.is_empty() and jumps[0] <= 0
				if input.jump: jumps.clear()
				elif not jumps.is_empty(): jumps[0] -= 1
				ducks.append(input.duck)
				if ducks.size() > lag / 2 + 1: ducks.pop_front()
				input.duck = ducks[0]
			bot.press(input)
			seconds += bot.STEP
			if game.state == "running" and not game.radio.message.is_empty(): heard[game.radio.message] = true
		var ranked: bool = game.state == "story_rank" or slot() == 6
		if game.state == "story_rank": game.story.leave_rank()
		if lag == 0: check(ranked and game.story.rank.best_of(district_id()) == 5, "a clean run earns a P: %s" % game.story.rank.result)
		var won: bool = game.state == "story_scene" and game.story.scene == "after"
		for line in retries: print("  retry: ", line)
		check(won and retries.size() <= (0 if lag == 0 else 2), "bot with %d ms of lag: %s, %d retries, %.0f s, %d of %d collected" % [lag * 1000 / 60, "won" if won else "stuck in " + game.state, retries.size(), seconds, game.story.parcels, game.district_course.door_total()])
		if lag == 0:
			check(seconds > 120 and seconds < longest(), "a clean run takes two to %.0f minutes" % (longest() / 60))
			for call in source.CHAPTER.calls: check(heard.has(call.line) or call.has("most"), "radio call heard: " + call.line.get_slice("\n", 0))

func take_shots() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../DEBUG/artifacts/districts"))
	var frames: Array[Image] = []
	for shot in shots():
		if shot[1] is Callable:
			enter(3)
			shot[1].call(level)
		else:
			enter(level.section_at(shot[1]))
			game.x = shot[1]
			game.simulate(0.001, false)
		game.radio.clear()
		game.queue_redraw()
		for wait in 2: await process_frame
		await RenderingServer.frame_post_draw
		frames.append(root.get_texture().get_image())
	# One contact sheet, two across, in the order of shots().
	var sheet := Image.create(1280, 360 * ceili(frames.size() / 2.0), false, Image.FORMAT_RGB8)
	for at in frames.size():
		frames[at].convert(Image.FORMAT_RGB8)
		frames[at].save_png(ProjectSettings.globalize_path("res://../DEBUG/artifacts/districts/%s-%s.png" % [district_id(), shots()[at][0]]))
		frames[at].resize(640, 360, Image.INTERPOLATE_BILINEAR)
		sheet.blit_rect(frames[at], Rect2i(0, 0, 640, 360), Vector2i(at % 2 * 640, at / 2 * 360))
	sheet.save_png(ProjectSettings.globalize_path("res://../DEBUG/artifacts/districts/%s.png" % district_id()))
