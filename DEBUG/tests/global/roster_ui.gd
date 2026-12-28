extends SceneTree
## Choosing a runner for Run: who is unlocked, when, and what is remembered.

const PATH := "user://roster-test.cfg"
var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func clean() -> void:
	for suffix in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(PATH + suffix): DirAccess.remove_absolute(PATH + suffix)

func launch():
	var game = load("res://global/app/main.tscn").instantiate()
	game.store.path = PATH
	root.add_child(game)
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	return game

func close(game) -> void:
	game.persist_records = false
	game.free()

func picks(game) -> Dictionary:
	game.show_menu()
	game.menu.open_run()
	var found := {}
	for button in game.menu.navigation:
		var id: String = button.get_meta("focus_id", "")
		if id.begins_with("runner:"): found[id.trim_prefix("runner:")] = button
	return found

func open(game) -> Array:
	var buttons := picks(game)
	return buttons.keys().filter(func(id: String) -> bool: return not buttons[id].disabled)

func beat(game, at: int) -> void:
	game.story.play_chapter(at)
	game.story.finish_scene()
	game.story.complete()
	if game.state == "story_rank": game.story.leave_rank()

func words(game) -> Array:
	return game.menu.screen.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)

func run() -> void:
	clean()
	var game = launch()
	check(game.menu.navigation.map(func(button: Button) -> String: return button.text) == ["STORY", "RUN", "SETTINGS", "QUIT"], "the main menu has only Story, Run, Settings and Quit")
	check(open(game) == ["vesper"] and picks(game).size() == 5, "a new player has Vesper and sees four locked runners")
	check(not game.roster.choose("tether") and game.runner_id() == "vesper", "a locked runner cannot be chosen")
	var expected := [["vesper"], ["vesper", "tether"], ["vesper", "tether", "hush"], ["vesper", "tether", "hush", "cinder"], ["vesper", "tether", "hush", "cinder"], ["vesper", "tether", "hush", "cinder", "parity"], ["vesper", "tether", "hush", "cinder", "parity"]]
	for at in 7:
		beat(game, at)
		var joined: String = ["", "TETHER", "HUSH", "CINDER", "", "PARITY", ""][at]
		var told: bool = words(game).any(func(text: String) -> bool: return "UNLOCKED FOR RUN" in text and (joined.is_empty() or joined in text))
		check(told == not joined.is_empty(), "chapter %d %s" % [at + 1, "announces " + joined if not joined.is_empty() else "announces nobody"])
		check(open(game) == expected[at], "after chapter %d: %s" % [at + 1, expected[at]])
	check(not picks(game).has("switch") and not game.roster.choose("switch") and not game.roster.unlocked("switch"), "Switch is not playable, even after the last chapter")
	var hush: Button = picks(game).hush
	hush.grab_focus()
	hush.pressed.emit()
	check(game.roster.chosen == "hush" and game.state == "difficulty_select" and root.gui_get_focus_owner().get_meta("focus_id") == "runner:hush", "choosing a runner stays on the screen and keeps focus")
	game.start_run(1)
	check(game.runner_id() == "hush" and game.runner_color() == game.runner_art.COLORS.hush, "the chosen runner runs")
	game.simulate(1.0 / 60, false)
	game.queue_redraw()
	await process_frame
	game.story.play_chapter(0)
	check(game.runner_id() == "vesper", "story chapters keep their own runner")
	game.story.begin_new()
	check(game.story.completed == 0 and open(game).size() == 5 and game.roster.chosen == "hush", "starting the story over keeps the runners")
	game.save_progress()
	close(game)
	game = launch()
	check(game.roster.chosen == "hush" and open(game).size() == 5, "the choice and the runners survive a restart")
	close(game)
	# A finished story from before runners could be chosen, and damaged entries.
	for entry in [[7, "switch"], [7, 4], [2, "parity"], [0, "nova"]]:
		clean()
		var config := ConfigFile.new()
		config.set_value("story", "completed", entry[0])
		config.set_value("profile", "runner", entry[1])
		config.save(PATH)
		game = launch()
		check(game.roster.chosen == "vesper" and open(game).size() == {7: 5, 2: 2, 0: 1}[entry[0]], "%s loads safely as Vesper" % [entry])
		close(game)
	clean()
	await process_frame
	await process_frame
	print("ROSTER UI RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
