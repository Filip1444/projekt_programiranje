extends SceneTree
## The way in: loading, the title, any key, the menu, and the title bar.

var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, what: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + what)
	if not ok: failures += 1

func key(code: Key, down := true) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	root.push_input(event)

## Escape leads out of everything, through the real window, and does nothing on the first screen.
func escape(boot) -> void:
	var game = boot.game
	game.show_menu()
	for frame in 2: await process_frame
	var screen: Control = game.menu.screen
	key(KEY_ESCAPE)
	await process_frame
	check(game.state == "menu" and game.menu.screen == screen, "on the main menu it changes nothing")
	var stuck: Array[String] = []
	for from in ["difficulty_select", "story_menu", "settings", "credits", "controls", "accessibility", "ready", "running", "paused", "dead", "upgrade_select", "level", "level paused", "story_result", "before"]:
		for rebound in [false, true]:
			game.show_menu()
			if from in ["level", "level paused", "story_result", "before"]:
				game.story.play_chapter(0)
				if from != "before": game.story.launch()
				if from == "level paused": game.pause_run()
				if from == "story_result": game.story.failed("TEST")
			elif from in ["ready", "running", "paused", "dead", "upgrade_select"]:
				game.start_run(0)
				if from == "dead": game.message = "TEST|TEST"
				game.state = from
			elif from == "settings": game.menu.open_settings()
			else: game.state = from
			game.menu.refresh()
			await process_frame
			var before: String = game.state
			var was: Array = game.controls.bindings.pause.key.duplicate()
			if rebound: game.controls.bindings.pause.key = [KEY_P]
			key(KEY_ESCAPE)
			await process_frame
			if game.state == before: stuck.append(from + (", Pause on another key" if rebound else ""))
			game.controls.bindings.pause.key = was
	check(stuck.is_empty(), "Escape leads out of every other screen %s" % [stuck])
	game.show_menu()
	for frame in 2: await process_frame

func click(at: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = at
	event.global_position = at
	event.pressed = down
	root.push_input(event)

func point(at: Vector2) -> void:
	var move := InputEventMouseMotion.new()
	move.position = at
	move.global_position = at
	root.push_input(move)
	for i in 3: await process_frame

func open() -> Node:
	var boot = load("res://global/app/boot.tscn").instantiate()
	root.add_child(boot)
	return boot

func until(done: Callable) -> bool:
	var from := Time.get_ticks_msec()
	while not done.call():
		if Time.get_ticks_msec() - from > 20000: return false
		await process_frame
	return true

func run() -> void:
	check(ProjectSettings.get_setting("application/run/main_scene") == "res://global/app/boot.tscn" and ProjectSettings.get_setting("display/window/size/mode") == 3, "the program opens on the loading screen, in fullscreen")
	root.size = Vector2i(1280, 750)
	var boot = open()
	check(boot.game == null and boot.opening.visible and boot.opening.title < 0, "loading comes first")
	check(await until(func() -> bool: return boot.opening.title >= 0), "then the title")
	var game = boot.game
	game.persist_records = false
	game.sound_enabled = false
	check(game.state == "menu" and not game.menu.visible, "with only the city of the menu behind it")
	key(KEY_ALT)
	check(boot.opening.leaving < 0, "Alt alone does not start")
	key(KEY_ENTER)
	key(KEY_ENTER, false)
	check(game.state == "menu" and boot.inside.gui_disable_input, "the key that starts does not press a button as well")
	check(await until(func() -> bool: return not boot.opening.visible) and game.menu.visible and game.state == "menu", "any key goes on to the menu")
	check(game.menu.first_button.has_focus(), "with STORY ready to choose")
	key(KEY_DOWN)
	key(KEY_DOWN, false)
	key(KEY_ENTER)
	key(KEY_ENTER, false)
	check(game.state == "difficulty_select", "keys reach the game: " + game.state)
	key(KEY_ESCAPE)
	check(game.state == "menu", "and so does Escape")
	if not game.fullscreen: game.toggle_fullscreen()
	await point(Vector2(600, 400))
	check(not boot.bar.visible and boot.world.position.y < 20, "nothing lies over the game in fullscreen")
	await point(Vector2(600, 0))
	check(boot.bar.visible and boot.world.position.y < 20, "the bar comes out at the top of the screen")
	await point(Vector2(600, 400))
	check(not boot.bar.visible, "and goes away again")
	game.toggle_fullscreen()
	var story: Button = game.menu.first_button
	await create_timer(0.5).timeout
	var at: Vector2 = boot.world.position + story.get_global_rect().get_center() * boot.world.size.x / 1280.0
	await point(at)
	click(at, true)
	click(at, false)
	check(game.state == "story_menu", "the mouse hits what it points at: " + game.state)
	check(boot.bar.framed and boot.bar.visible and boot.world.position.y >= boot.bar.size.y, "in a window the bar is above the game, not over it")
	check(absf(boot.world.size.x / boot.world.size.y - 16.0 / 9) < 0.01 and boot.inside.get_visible_rect().size == Vector2(1280, 720), "the game keeps its shape")
	var heard: Array[String] = []
	boot.bar.minimized.disconnect(boot.bar.minimized.get_connections()[0].callable)
	boot.bar.closed.disconnect(boot.close)
	boot.bar.minimized.connect(func() -> void: heard.append("minimize"))
	boot.bar.closed.connect(func() -> void: heard.append("close"))
	var full: bool = game.fullscreen
	for index in [0, 2, 1]:
		var middle: Vector2 = boot.bar.position + boot.bar.button_rect(index).get_center()
		click(middle, true)
		click(middle, false)
	check(heard == ["minimize", "close"] and game.fullscreen != full, "each button does its own thing %s" % [heard])
	game.toggle_fullscreen()
	click(boot.bar.button_rect(2).get_center(), true)
	click(Vector2(200, boot.bar.size.y / 2), false)
	check(heard.size() == 2, "letting go somewhere else closes nothing")
	# During a run the pointer is hidden, so it must not be able to press anything out here.
	game.set_process(false)
	game.set_physics_process(false)
	game.combat_mode = true
	game.state = "running"
	for frame in 2: await process_frame
	var ammo: int = game.gunplay.ammo
	var at_close: Vector2 = boot.bar.button_rect(2).get_center()
	await point(at_close)
	click(at_close, true)
	click(at_close, false)
	check(heard.size() == 2, "a shot over the close button does not close the game")
	check(game.gunplay.ammo == ammo - 1, "it is still a shot: %d of %d" % [game.gunplay.ammo, ammo])
	check(boot.grips.all(func(grip: Control) -> bool: return grip.mouse_filter == Control.MOUSE_FILTER_IGNORE), "nor does it take hold of the window's edge")
	game.state = "menu"
	for frame in 2: await process_frame
	click(at_close, true)
	click(at_close, false)
	check(heard.size() == 3, "outside a run the button works again")
	await escape(boot)
	boot.queue_free()
	await process_frame
	await process_frame
	boot = open()
	var was_framed: bool = boot.framed
	key(KEY_F11)
	check(boot.game == null and boot.framed != was_framed, "F11 works while the game is loading")
	key(KEY_SPACE)
	check(await until(func() -> bool: return boot.game != null and boot.game.menu.visible), "a key pressed while loading skips the title")
	check(boot.framed != was_framed and boot.game.fullscreen != boot.framed, "and the game that opens agrees")
	var saved := ConfigFile.new()
	check(saved.load(boot.game.store.path) == OK and saved.get_value("settings", "windowed") == not boot.game.fullscreen, "and the choice is already saved")
	boot.game.toggle_fullscreen()  # As it was before.
	boot.game.persist_records = false
	boot.queue_free()
	await create_timer(0.4).timeout  # The music has to let go of its files.
	print("BOOT RESULT: %d failures" % failures)
	quit(1 if failures else 0)
