extends SceneTree
## Plays every story scene and checks that whoever speaks can be seen.
## With `-- --shots` (needs a window) it also writes artifacts/cutscenes/<chapter>-<scene>.png.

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

func run() -> void:
	var shots := "--shots" in OS.get_cmdline_user_args()
	game = load("res://main.tscn").instantiate()
	game.persist_records = false
	root.add_child(game)
	game.sound_enabled = false
	game.set_process(false)
	game.set_physics_process(false)
	var story = game.story
	var stage = story.stage
	story.completed = 7
	if shots: DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../artifacts/cutscenes"))
	for index in 7:
		for scene in ["before", "after"]:
			story.black_file = true
			story.play_chapter(index)
			story.play_scene(scene)
			var title: String = "%s, %s" % [story.chapter().title, scene]
			check(story.with_kept(stage.script_now().cues, "cues").size() == story.lines().size(), title + ": every line has its cues")
			var hidden: Array[String] = []
			var frames: Array[Image] = []
			for beat in story.lines().size():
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
				sheet.save_png(ProjectSettings.globalize_path("res://../artifacts/cutscenes/%d-%s.png" % [index + 1, scene]))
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
		for scene in ["before", "after"]:
			story.play_chapter(index)
			story.play_scene(scene)
			while not story.last_line():
				stage.update(0.1)
				story.advance()
			stage.sync()
			if stage.cam != stage.goal or not stage.waiting.is_empty() or stage.typed() != -1: check(false, "reduced motion holds still in %d %s" % [index, scene])
	check(true, "reduced motion shows each line as a still picture")
	game.queue_free()
	await process_frame
	await process_frame
	print("CUTSCENES RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
