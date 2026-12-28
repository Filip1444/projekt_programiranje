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

## No button may reach into another one, or its underline crosses the text.
func apart(game, name: String) -> void:
	game.menu.refresh()
	var clear := true
	var buttons: Array = game.menu.navigation
	for a in buttons.size():
		for b in range(a + 1, buttons.size()):
			if buttons[a].get_parent() == buttons[b].get_parent() and buttons[a].get_rect().intersects(buttons[b].get_rect()):
				clear = false
				print("  overlap: %s / %s" % [buttons[a].text, buttons[b].text])
	check(clear, "buttons keep apart: " + name)

func pad(button: JoyButton) -> void:
	for down in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		root.push_input(event)
		await process_frame

func focused() -> String:
	var button := root.gui_get_focus_owner()
	return button.text if button != null else "nothing"

## An empty profile and nothing but a controller: start, pause, fail, go back, go on.
func controller_only(game) -> void:
	game.story.begin_new()
	game.story.furthest = 0
	game.story.completed = 0
	game.show_menu()
	await process_frame
	await pad(JOY_BUTTON_A)
	check(game.state == "story_menu" and focused() != "nothing", "a controller finds Story, with something in focus: %s" % focused())
	await pad(JOY_BUTTON_A)
	check(game.state == "story_scene", "and starts it: %s" % game.state)
	for press in 60:
		if game.state != "story_scene": break
		await pad(JOY_BUTTON_A)
	check(game.state == "running" and game.controls.device == "pad", "A reads through the scene into the level")
	await pad(JOY_BUTTON_START)
	check(game.state == "paused" and focused() == "RESUME", "Start pauses, on Resume: %s" % focused())
	var hint: String = game.district_course.hint()
	check("Space" not in hint and "Shift" not in hint and "Ctrl" not in hint, "the hint names buttons, not keys: " + hint)
	for step in 12:
		if focused().begins_with("SETTINGS"): break
		await pad(JOY_BUTTON_DPAD_DOWN)
	await pad(JOY_BUTTON_A)
	check(game.state == "settings", "settings open from the pause")
	await pad(JOY_BUTTON_B)
	check(game.state == "paused" and focused() != "nothing", "and B goes back, with something in focus: %s" % focused())
	game.resume_run()
	game.story.failed("TEST")
	await process_frame
	check(focused().begins_with("RETRY"), "failing puts Retry first: %s" % focused())
	await pad(JOY_BUTTON_A)
	check(game.state == "running", "one press and the run goes on")
	game.story.failed("TEST")
	await process_frame
	await pad(JOY_BUTTON_B)
	check(game.state == "story_menu", "B leaves for the story menu")
	await pad(JOY_BUTTON_A)
	check(game.state in ["running", "story_scene"], "and A continues: %s" % game.state)
	game.controls.device = "key"
	game.show_menu()
	await process_frame

func run() -> void:
	var game = load("res://global/app/main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	game.show_menu()
	await process_frame
	await controller_only(game)
	await key(KEY_DOWN)
	check(root.gui_get_focus_owner().text.begins_with("RUN"), "Down moves from Story to Run")
	await key(KEY_UP)
	await key(KEY_UP)
	check(root.gui_get_focus_owner().text == "QUIT", "Up wraps to Quit")
	await key(KEY_UP)
	await key(KEY_ENTER)
	check(game.state == "settings", "Enter opens the focused menu action")
	await key(KEY_DOWN)
	check(root.gui_get_focus_owner().text.begins_with("MUSIC"), "settings navigation follows reading order")
	var was_enabled: bool = game.music_enabled
	await key(KEY_ENTER)
	check(game.music_enabled != was_enabled and root.gui_get_focus_owner().text.begins_with("MUSIC"), "toggling Music preserves keyboard focus")
	await key(KEY_ESCAPE)
	check(game.menu.navigation.map(func(item: Button) -> String: return item.text) == ["STORY", "RUN", "SETTINGS", "QUIT"], "the main menu is Story, Run, Settings and Quit")
	game.story.furthest = 1
	game.menu.open_run()
	await process_frame
	check(root.gui_get_focus_owner().text.begins_with("RUN "), "Run opens on the last difficulty")
	game.menu.navigation[0].grab_focus()
	await key(KEY_DOWN)
	check(root.gui_get_focus_owner().text == "RUN EASY", "keyboard navigation skips locked runners")
	await key(KEY_ESCAPE)
	check(game.state == "menu", "Escape returns from Run")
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
	for state in ["menu", "difficulty_select", "settings", "controls", "accessibility", "credits", "story_menu", "story_reset", "black_file"]:
		game.show_menu()
		game.state = state
		apart(game, state)
	game.story.completed = 7
	game.story.play_chapter(6)
	game.story.show_end()
	apart(game, "story_end")
	for at in [0, 6]:
		game.story.play_chapter(at)
		game.story.launch()
		game.story.complete()
		game.story.show_rank()
		apart(game, "story_rank %d" % at)
	game.show_menu()
	game.story.completed = 0
	for checkpoint in [0, 2]:
		for state in ["paused", "story_result"]:
			game.story.play_chapter(0)
			game.story.launch()
			game.story.checkpoint = checkpoint
			game.state = state
			await process_frame
			apart(game, "story %s, checkpoint %d" % [state, checkpoint])
			if checkpoint == 2 and "--shots" in OS.get_cmdline_user_args():
				for button in game.menu.navigation:
					if button.text == "RESTART CHAPTER": button.grab_focus()
				for wait in 2: await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../DEBUG/artifacts/menu-%s.png" % state))
	game.start_run(0)
	game.message = "CAUGHT|The pursuit caught up."
	for state in ["paused", "dead"]:
		game.state = state
		apart(game, "run " + state)
	game.queue_free()
	await process_frame
	await process_frame
	print("MENU NAVIGATION RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
