extends SceneTree
## Visits every screen, scene, district and runner using only the files packed into the build:
##   py scripts/run-godot.py --headless --main-pack artifacts/playtest/BREAKLINE.exe --script <full path to this file>

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://global/main.tscn").instantiate()
	game.persist_records = false
	game.sound_enabled = false
	root.add_child(game)
	# The game pauses behind another window. Use --headless or --write-movie, which ignore that, or leave it in front.
	root.grab_focus()
	DisplayServer.window_move_to_foreground()
	await physics_frame
	var problems := 0
	for folder in ["global", "chapter_1", "chapter_2", "chapter_3"]:
		if DirAccess.dir_exists_absolute("res://%s/tests" % folder): problems += 1; printerr("The tests are in the build")
	for screen in ["settings", "controls", "accessibility", "credits", "difficulty_select"]:
		game.state = screen
		game.menu.refresh()
		await process_frame
	for at in 7:
		game.story.completed = at
		game.show_menu()
		game.story.play_chapter(at)
		if game.state != "story_scene": problems += 1; printerr("District %d has no opening scene" % (at + 1))
		game.story.finish_scene()
		for frame in 80: await physics_frame
		# Short enough that nobody reaches the first gap without a jump.
		if game.state != "running" or game.x < 300: problems += 1; printerr("District %d did not run: %s at %d" % [at + 1, game.state, game.x])
		game.story.complete()
		for frame in 10: await process_frame
		if at < 6 and game.state != "story_rank": problems += 1; printerr("District %d gave no rank: %s" % [at + 1, game.state])
	game.show_menu()
	for id in game.roster.RUNNERS:
		game.choose_runner(id)
		game.start_run(2)
		for frame in 60: await physics_frame
		if game.runner_id() != id or game.x < 200: problems += 1; printerr(id + " did not run")
	print("PLAYTEST BUILD: %d problems, version %s" % [problems, ProjectSettings.get_setting("application/config/version")])
	game.queue_free()
	await process_frame
	await process_frame
	quit(1 if problems else 0)
