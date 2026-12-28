extends SceneTree
## What happens after the last stumble, and the windows of the story menu.

const ART := preload("res://global/player/runner_art.gd")
var failures := 0
var game

func check(ok: bool, words: String) -> void:
	if ok: print("PASS: ", words)
	else:
		failures += 1
		push_error("FAIL: " + words)

func _initialize() -> void: call_deferred("run")

func open(at: int) -> void:
	game.story.play_chapter(at)
	game.story.launch()
	for frame in 40: game.simulate(1.0 / 60, false)

## The way a real press comes in: through the window, down and up, with a frame for the menu in between.
func send(event: InputEvent) -> void:
	for down in [true, false]:
		var one: InputEvent = event.duplicate()
		one.pressed = down
		root.push_input(one)
		await process_frame

func press(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	await send(event)

func pad(code: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = code
	await send(event)

func lose(wait: int = 40) -> void:
	open(0)
	game.story.failed("TEST")
	for frame in wait: game.defeat.update(1.0 / 60)

func menu_shown() -> bool: return is_instance_valid(game.menu.screen) and not game.menu.navigation.is_empty()

func run() -> void:
	game = load("res://global/app/main.tscn").instantiate()
	game.persist_records = false
	root.add_child(game)
	game.sound_enabled = false
	game.set_process(false)
	game.set_physics_process(false)
	game.story.completed = 7
	game.story.furthest = 7
	for at in 7:
		open(at)
		game.story.failed("TEST")
		check(game.state == "story_result" and game.defeat.playing() and not menu_shown(), "district %d: the runner goes down before any menu comes" % (at + 1))
		var last := -1
		var forward := true
		var seen := {}
		for frame in 60 * 4:
			if not game.defeat.playing(): break
			game.defeat.update(1.0 / 60)
			var pose: Array = game.defeat.pose()
			if pose[0] == "defeat":
				if pose[1] < last: forward = false
				last = pose[1]
				seen[last] = true
		check(forward and seen.size() == ART.MOVES.defeat[1] and menu_shown(), "all of it plays once, and then the menu is there")
	open(0)
	game.jump_buffer = 0.14
	for frame in 18: game.simulate(1.0 / 60, false)
	game.story.failed("TEST")
	check(game.defeat.pose()[0] == "hurt" and game.defeat.landed < 0, "somebody in the air falls first")
	for frame in 180: game.defeat.update(1.0 / 60)
	check(game.defeat.landed >= game.defeat.LASTS and is_equal_approx(game.defeat.y, game.FLOOR), "down to the roof, no further")
	open(0)
	game.story.failed("TEST")
	await press(KEY_SPACE)
	check(game.defeat.playing(), "a late jump does not skip it")
	for frame in 40: game.defeat.update(1.0 / 60)
	await press(KEY_SPACE)
	check(not game.defeat.playing() and menu_shown() and game.state == "story_result", "a press after that does, and presses no button")
	lose()
	await pad(JOY_BUTTON_B)
	check(game.state == "story_result" and menu_shown() and not game.defeat.playing(), "B only skips: it is Slide as well")
	await pad(JOY_BUTTON_B)
	check(game.state == "story_menu", "and leads out from the menu")
	lose()
	await press(KEY_ESCAPE)
	check(game.state == "story_menu", "Escape leads out at once")
	var kept: Array = game.controls.bindings.reload.key.duplicate()
	game.controls.bindings.reload.key = [-MOUSE_BUTTON_MIDDLE]
	lose(5)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_MIDDLE
	await send(click)
	check(game.state == "running", "Reload on a mouse button tries again too")
	game.controls.bindings.reload.key = kept
	lose(5)
	await press(KEY_R)
	check(game.state == "running" and not game.defeat.shown(), "trying again needs no wait")
	game.motion_enabled = false
	open(0)
	game.story.failed("TEST")
	check(menu_shown() and game.defeat.pose() == ["defeat", ART.MOVES.defeat[1] - 1], "without motion the menu comes at once, over the last picture")
	game.motion_enabled = true
	check(not game.defeat.playing(), "turning motion on again does not play it after all")

	# Stumbles count for whoever leaves and comes back.
	game.story.completed = 2
	game.story.saved_checkpoint = [1, 0]
	open(2)
	game.story.rank.hits = 3
	var tried: int = game.story.rank.retries
	game.story.failed("TEST")
	game.story.open_menu()
	open(2)
	check(game.story.rank.hits == 3 and game.story.rank.retries == tried + 1, "leaving after a defeat keeps its stumbles")
	game.story.completed = 7
	game.story.saved_checkpoint = [0, 0]

	# On a raised platform over a gap: down on the platform.
	open(0)
	game.gaps.append(Vector2(game.x - 100, game.x + 100))
	game.routes.append({"start": game.x - 700, "end": game.x + 400, "h1": 124.0, "h2": 124.0})
	game.y = game.FLOOR - 124
	game.story.failed("TEST")
	for frame in 200: game.defeat.update(1.0 / 60)
	check(not game.defeat.bottomless and is_equal_approx(game.defeat.y, game.FLOOR - 124), "whoever stands on a platform stays on it")
	game.start_run(1)
	for frame in 40: game.simulate(1.0 / 60, false)
	game.end_run("TEST", "TEST")
	check(game.state == "dead" and game.defeat.playing() and not menu_shown(), "the same in Run")

	# The seven windows.
	for done in [0, 3, 7]:
		game.show_menu()
		game.story.completed = done
		game.story.furthest = done
		game.menu.remembered_district = -1
		game.story.open_menu()
		var picker = game.menu.story_screens.picker
		var usable: Array = picker.buttons.filter(func(button: Button) -> bool: return not button.disabled)
		check(usable.size() == mini(done + 1, 7) and picker.chosen == mini(done, 6), "%d delivered: %d windows can be opened, and the next one is" % [done, usable.size()])
		check(picker.known(6) == (done == 7), "Switch stays a shape until the end")
		for button in usable:
			button.grab_focus()
			var at: int = picker.buttons.find(button)
			for step in 40: picker.animate(picker.time + 0.05)
			if picker.chosen != at or picker.windows[at].size.x < 500 or picker.windows[at].get_rect().get_center().distance_to(button.get_rect().get_center()) > 3: check(false, "window %d opens where its button is" % (at + 1))
		for with_pad in [false, true]:
			var go := func(way: String) -> void:
				if with_pad: await pad({"left": JOY_BUTTON_DPAD_LEFT, "right": JOY_BUTTON_DPAD_RIGHT, "up": JOY_BUTTON_DPAD_UP, "down": JOY_BUTTON_DPAD_DOWN}[way])
				else: await press({"left": KEY_LEFT, "right": KEY_RIGHT, "up": KEY_UP, "down": KEY_DOWN}[way])
			var last: Button = usable[-1]
			last.grab_focus()
			await go.call("right")
			var round_trip: bool = root.gui_get_focus_owner() == usable[0]
			last.grab_focus()
			await go.call("left")
			var open_one: Control = root.gui_get_focus_owner()
			await go.call("down")
			var below: bool = root.gui_get_focus_owner() == picker.back[0]
			await go.call("up")
			check(round_trip and below and open_one in usable and root.gui_get_focus_owner() == open_one, "%s: sideways through the windows, down to the words, and up to the same window" % ("controller" if with_pad else "keys"))
	print("DEFEAT RESULT: %d failures" % failures)
	game.free()
	quit(1 if failures else 0)
