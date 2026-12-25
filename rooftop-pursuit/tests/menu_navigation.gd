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
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	game.show_menu()
	await process_frame
	await key(KEY_DOWN)
	check(root.gui_get_focus_owner().text.begins_with("QUICK RUN"), "Down moves from Run to Quick Run")
	await key(KEY_UP)
	await key(KEY_UP)
	check(root.gui_get_focus_owner().text == "SETTINGS", "Up wraps to Settings")
	await key(KEY_ENTER)
	check(game.state == "settings", "Enter opens the focused menu action")
	await key(KEY_DOWN)
	check(root.gui_get_focus_owner().text.begins_with("MUSIC"), "settings navigation follows reading order")
	var was_enabled: bool = game.music_enabled
	await key(KEY_ENTER)
	check(game.music_enabled != was_enabled and root.gui_get_focus_owner().text.begins_with("MUSIC"), "toggling Music preserves keyboard focus")
	await key(KEY_ESCAPE)
	game.progress.completed_total = 6
	game.progress.selected_style = 3
	game.menu.open_profile()
	await process_frame
	check(root.gui_get_focus_owner().text.begins_with("GHOST VIOLET"), "profile initially focuses the equipped trail")
	game.menu.go_back()
	game.progress.completed_total = 0
	game.progress.selected_style = 0
	game.menu.open_profile()
	await process_frame
	await key(KEY_DOWN)
	check(root.gui_get_focus_owner().text == "BACK", "keyboard navigation skips locked trail colors")
	await key(KEY_ENTER)
	check(game.state == "menu", "keyboard Back returns from profile")
	game.menu.open_settings()
	game.state = "controls"
	game.menu.refresh()
	for button in game.menu.navigation:
		if button.has_meta("focus_id") and button.get_meta("focus_id") == "binding:phase:key": button.grab_focus()
	await key(KEY_ENTER)
	check(game.controls.capture_action == "phase", "Enter starts capturing the focused binding")
	await key(KEY_K)
	check(game.controls.caption("phase", "key") == "K" and root.gui_get_focus_owner().get_meta("focus_id", "") == "binding:phase:key", "a changed binding keeps keyboard focus")
	game.controls.defaults()
	game.queue_free()
	await process_frame
	await process_frame
	print("MENU NAVIGATION RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
