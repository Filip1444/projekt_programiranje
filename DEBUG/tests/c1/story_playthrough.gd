extends SceneTree
## Plays the whole story with real movement, from New Story to the ending.

var game

func _initialize() -> void: call_deferred("run")

## Presses Next through one scene, a few frames apart, like somebody in a hurry.
func watch(scene: String) -> void:
	for press in 1500:
		if game.state != "story_scene" or game.story.scene != scene: return
		game.story.advance()
		for frame in 4: game.story.stage.update(1.0 / 60)
	push_error("FAIL: %s %s does not end" % [game.story.chapter().id, scene])

func run() -> void:
	game = load("res://global/app/main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
	game.story.begin_new()
	var ran: Array[String] = []
	for chapter in game.story.CHAPTERS.LIST.size():
		var level: Dictionary = game.story.chapter()
		watch("before")
		var level_bot = load("res://../DEBUG/tests/c1/bots/%s.gd" % level.id) if level.play == "district" else null
		var attempts := 1
		var heard := {}
		for frame in 30000:
			if game.state == "story_result":
				if game.story.checkpoint == 0 and attempts > 1: print("  back at the start")
				print("  retry %s: %s at x%.0f" % [level.id, game.story.title, game.x])
				if attempts == 4: break
				attempts += 1
				game.story.retry()
			if game.state != "running": break
			bot.play(level_bot)
			if game.state == "running" and not game.radio.message.is_empty(): heard[game.radio.message] = true
		if game.state == "story_rank": game.story.leave_rank()
		if game.state != "story_scene":
			push_error("FAIL: %s stopped in %s at x%.0f" % [level.id, game.state, game.x])
			break
		ran.append(level.runner)
		if level.play == "district": print("  %d of %d collected, %.0f s" % [game.story.parcels, game.district_course.door_total(), game.clock])
		var missed: Array = level.calls.filter(func(call: Dictionary) -> bool: return not heard.has(call.line) and not call.has("most"))
		if missed.is_empty(): print("PASS: chapter %d %s cleared by %s in %d attempt(s), every radio call heard" % [chapter + 1, level.id, level.runner, attempts])
		else: push_error("FAIL: %s never played: %s" % [level.id, missed])
		watch("after")
	var titled: bool = game.state == "story_end"
	game.story.leave_end()
	watch("roof")
	var done: bool = game.story.finished() and not game.story.pending_scene and titled and game.state == "story_rank"
	if done and ran == ["vesper", "tether", "hush", "cinder", "vesper", "parity", "switch"]: print("PASS: the story reaches its ending and returns to the story menu")
	else: push_error("FAIL: story ended early: %s / %s" % [ran, game.state])
	game.queue_free()
	await process_frame
	await process_frame
	print("STORY PLAYTHROUGH RESULT: %d / 7 chapters" % ran.size())
	quit(0 if done else 1)
