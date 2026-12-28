extends SceneTree
## Ranks of story districts: the grades, what counts, saving and the screen.

const PATH := "user://rank-test.cfg"
const RANK := preload("res://global/story/rank.gd")
var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, description: String) -> void:
	if ok: print("PASS: " + description)
	else:
		push_error("FAIL: " + description)
		failures += 1

func clean() -> void:
	for suffix in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(PATH + suffix): DirAccess.remove_absolute(PATH + suffix)

func launch(motion: bool = false):
	var game = load("res://global/app/main.tscn").instantiate()
	game.store.path = PATH
	root.add_child(game)
	game.sound_enabled = false
	game.motion_enabled = motion
	game.set_physics_process(false)
	return game

func close(game) -> void:
	game.persist_records = false
	game.free()

func letter(found: int, hits: int, retries: int) -> String:
	return RANK.LETTERS[RANK.overall(RANK.grades(found, 7, hits, retries))]

func start(game, at: int) -> void:
	game.story.play_chapter(at)
	game.story.finish_scene()

func run() -> void:
	clean()
	check(letter(7, 0, 0) == "P", "everything collected without a stumble or a retry is a P")
	check(letter(6, 0, 0) == "S" and letter(7, 1, 0) == "S" and letter(7, 0, 1) == "S", "any single slip makes it an S")
	check(letter(5, 2, 1) == "A" and letter(4, 5, 2) == "B" and letter(3, 9, 4) == "C" and letter(0, 30, 9) == "D", "and it goes down to a D")
	var falling := true
	for found in 8:
		for hits in 12:
			for retries in 6:
				var here: int = RANK.overall(RANK.grades(found, 7, hits, retries))
				if RANK.overall(RANK.grades(found, 7, hits + 1, retries)) > here or RANK.overall(RANK.grades(found, 7, hits, retries + 1)) > here: falling = false
				if found < 7 and RANK.overall(RANK.grades(found + 1, 7, hits, retries)) < here: falling = false
	check(falling, "a worse run never ranks higher")

	var game = launch()
	var story = game.story
	start(game, 0)
	game.take_hit("TEST", 0, 0.1)
	game.take_hit("TEST", 0, 0.1)
	check(story.rank.hits == 1, "a stumble counts once")
	game.level.fail("TEST")
	story.retry()
	check(story.rank.hits == 0 and story.rank.retries == 0, "going back to the very start is a new attempt")
	game.take_hit("TEST", 0, 0.1)
	game.district_course._reach(1)
	game.district_course.hurt_time = 0
	game.take_hit("TEST", 0, 0.1)
	game.level.fail("TEST")
	story.retry()
	check(story.rank.hits == 2 and story.rank.retries == 1, "from a checkpoint the stumbles stay and a retry is added")
	close(game)
	game = launch()
	story = game.story
	start(game, 0)
	check(story.rank.hits == 2 and story.rank.retries == 2, "quitting does not wipe the slate")
	game.district_course.delivered = 7
	story.complete()
	check(game.state == "story_rank" and story.rank.result.grades == [4, 3, 2] and story.rank.best_of("lowline") == 3, "the result adds up to an A")
	check(story.rank.kept == [0, 0], "the next district starts clean")
	close(game)

	game = launch()
	story = game.story
	check(story.rank.best_of("lowline") == 3 and story.rank.best_of("span") == -1, "ranks are saved, and an unplayed district has none")
	start(game, 0)
	story.complete()
	check(story.rank.result.rank < 5 and story.rank.result.before == 3 and story.rank.best_of("lowline") >= 3, "a replay is compared with the best before it")
	story.run_again()
	check(game.state == "running" and game.x == 100.0 and story.rank.hits == 0 and game.district_course.delivered == 0 and story.completed == 1, "Run It Again starts the district from the front")
	game.district_course.delivered = 7
	story.complete()
	check(story.rank.best_of("lowline") == 5 and story.completed == 1, "a better replay raises the rank and nothing else")
	story.run_again()
	game.take_hit("TEST", 0, 0.1)
	story.complete()
	check(story.rank.result.rank < 5 and story.rank.best_of("lowline") == 5, "a worse one leaves it")
	story.leave_rank()
	check(game.state == "story_scene" and story.scene == "after", "Continue leads to the closing scene")

	# A replay must not touch the attempt waiting at a checkpoint.
	story.finish_scene()
	start(game, 1)
	game.take_hit("TEST", 0, 0.1)
	game.district_course._reach(2)
	start(game, 0)
	for hit in 2:
		game.district_course.hurt_time = 0
		game.take_hit("TEST", 0, 0.1)
	game.district_course._reach(1)
	start(game, 1)
	check(story.rank.hits == 1 and story.rank.retries == 1 and game.district_course.section == 2, "a replay leaves the story's own attempt alone")
	story.begin_new()
	check(story.rank.best_of("lowline") == 5 and story.rank.kept == [0, 0], "starting over keeps the ranks")

	# The finale: straight into the scene, then the end screen, then the rank.
	story.completed = 6
	start(game, 6)
	story.complete()
	check(game.state == "story_scene" and story.scene == "after", "the finale is not interrupted")
	story.finish_scene()
	story.leave_end()
	story.finish_scene()
	check(game.state == "story_rank" and story.rank.result.rank >= 0, "the rank follows the roof")
	story.leave_rank()
	check(game.state == "story_menu", "which leads to the story menu")
	close(game)

	# With motion, an early press shows the whole result instead of leaving.
	game = launch(true)
	story = game.story
	start(game, 0)
	story.complete()
	var button: Button = game.menu.navigation[0]
	button.pressed.emit()
	check(game.state == "story_rank" and game.menu.story_screens.rank_rows.all(func(row: Control) -> bool: return row.visible), "a press during the reveal shows everything")
	button.pressed.emit()
	check(game.state == "story_scene", "the next one goes on")
	close(game)

	for bad in [[7, "x"], [{"lowline": 99, "span": -3, "foundry": "S", "nowhere": 2}, [1]], [{"lowline": 5}, ["a", 2]]]:
		var config := ConfigFile.new()
		config.set_value("story", "version", 2)
		config.set_value("story", "ranks", bad[0])
		config.set_value("story", "tally", bad[1])
		clean()
		config.save(PATH)
		game = launch()
		check(game.story.rank.best_of("lowline") in [-1, 5] and game.story.rank.best.size() <= 1 and game.story.rank.kept == [0, 0], "damaged ranks %s load safely" % [bad])
		close(game)
	clean()
	await process_frame
	await process_frame
	print("RANK RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
