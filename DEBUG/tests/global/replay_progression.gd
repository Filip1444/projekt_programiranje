extends SceneTree

var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, description: String) -> void:
	if ok: print("PASS: " + description)
	else:
		push_error("FAIL: " + description)
		failures += 1

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event)
	await process_frame
	event = InputEventKey.new()
	event.keycode = code
	root.push_input(event)
	await process_frame

func run() -> void:
	var game = load("res://global/app/main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	game.start_run(1)
	var route_seed: int = game.course_seed
	game.x = 12101
	game.director.update(0)
	check(game.state == "upgrade_select" and game.menu.navigation.size() == 3, "district transition exposes exactly three focused upgrade actions")
	var offered: Array = game.director.offers.duplicate()
	if offered.size() != 3:
		game.queue_free()
		await process_frame
		quit(1)
		return
	var frozen_x: float = game.x
	var frozen_clock: float = game.clock
	game.simulate(1.0, false)
	check(game.x == frozen_x and game.clock == frozen_clock, "upgrade choice freezes gameplay timers and movement")
	await process_frame
	await key(KEY_DOWN)
	await key(KEY_ENTER)
	check(game.state == "running" and game.director.upgrades == [offered[1]], "keyboard chooses the second temporary upgrade and resumes")
	game.state = "paused"
	game.menu.refresh()
	for button in game.menu.navigation:
		if button.text == "RETRY THIS ROUTE": button.grab_focus()
	await key(KEY_ENTER)
	check(game.state == "running" and game.course_seed == route_seed and game.difficulty == 1, "keyboard route retry preserves seed and difficulty")
	check(game.director.upgrades.is_empty(), "retry clears temporary upgrades")
	game.x = 12101
	game.director.update(0)
	check(game.director.offers == offered, "retry reproduces upgrade offers")
	game.queue_free()
	await process_frame
	await process_frame
	print("REPLAY PROGRESSION RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
