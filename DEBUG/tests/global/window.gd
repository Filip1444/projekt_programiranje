extends SceneTree
## What happens around the game: other windows, pauses, lost controllers and the display setting.

const PATH := "user://window-test.cfg"
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL: " + what)

func forget() -> void:
	for file in [PATH, PATH + ".bak", PATH + ".tmp"]:
		if FileAccess.file_exists(file): DirAccess.remove_absolute(file)

func launch() -> Node:
	var game = load("res://global/app/main.tscn").instantiate()
	game.store.path = PATH  # Never the display choice of whoever runs this.
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	return game

func run() -> void:
	forget()
	var game = launch()
	await physics_frame
	game.start_run(1)
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(game.state == "paused", "another window pauses the run")
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	check(game.state == "paused", "coming back does not resume by itself")
	game.resume_run()
	var at: float = game.x
	for frame in 30: await physics_frame
	check(game.state == "running" and game.x == at, "the city holds still right after a pause")
	for frame in 40: await physics_frame
	check(game.x > at, "then the run goes on")
	game.pause_run()
	game.resume_run()
	game.restart_run()
	check(game.hold_time == 0.0, "a new run starts at once")
	game.controls.device = "pad"
	game._controller_changed(0, false)
	check(game.state == "paused", "a controller that drops out pauses the run")
	game.start_run(1)
	game.controls.device = "key"
	game._controller_changed(0, false)
	check(game.state == "running", "an unused controller does not")
	game.show_menu()
	game.story.play_chapter(0)
	check(game.state == "story_scene", "the district opens on its scene")
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	var scene_time: float = game.story.stage.time
	for frame in 10: await process_frame
	check(game.state == "story_scene" and game.story.stage.time == scene_time, "a scene waits while the player is away")
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	for frame in 10: await process_frame
	check(game.story.stage.time > scene_time, "and carries on afterwards")
	game.store.path = PATH
	game.persist_records = true
	game.toggle_fullscreen()
	var saved := ConfigFile.new()
	check(game.store.save() and saved.load(game.store.path) == OK and game.fullscreen == false and saved.get_value("settings", "windowed") == true, "the display choice is saved")
	game.toggle_fullscreen()
	game.persist_records = false
	forget()
	game.queue_free()
	await process_frame
	await process_frame
	print("Window checks: %d failures" % failures)
	quit(1 if failures else 0)
