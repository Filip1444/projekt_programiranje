extends SceneTree
## Plays the story for a video. Not a test. From the project root, for example:
##   py DEBUG/scripts/run-godot.py --write-movie <full path>.avi --fixed-fps 30 --script DEBUG/tests/c1/record_story.gd -- scenes 0 2
##   ... -- play 6 3 200     chapter, checkpoint, most seconds; the bot plays

var game

func _initialize() -> void: call_deferred("run")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	game = load("res://global/app/main.tscn").instantiate()
	game.persist_records = false
	root.add_child(game)
	game.motion_enabled = true
	game.sound_enabled = true
	game.story.completed = 7
	if args[0] == "scenes": await scenes(int(args[1]), int(args[2]), [args[3]] if args.size() > 3 else ["before", "after"])
	else: await play(int(args[1]), int(args[2]), float(args[3]))
	game.queue_free()
	await process_frame
	print("RECORDED: complete")
	quit()

func scenes(first: int, last: int, which: Array) -> void:
	var story = game.story
	for index in range(first, last + 1):
		for scene in which:
			story.play_chapter(index)
			story.parcels = game.district_course.door_total()
			story.play_scene(scene)
			while not story.last_line(): await process_frame
			while story.stage.line_time < maxf(story.stage.reading(), 5.6): await process_frame

func play(index: int, section: int, seconds: float) -> void:
	game.set_physics_process(false)
	game.story.completed = index
	game.story.saved_checkpoint = [section, 0]
	game.story.play_chapter(index)
	game.story.launch()
	var level_bot = load("res://../DEBUG/tests/c1/bots/%s.gd" % game.story.chapter().id)
	var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
	for frame in int(seconds * 30):
		for step in 2:
			if game.state == "running": bot.press(bot.read(level_bot))
		if game.state != "running": break
		game.queue_redraw()
		await process_frame
	print("RECORDED: ended in ", game.state)
