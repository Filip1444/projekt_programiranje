extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func button(game, prefix: String) -> Button:
	for item in game.menu.screen.find_children("*", "Button", true, false):
		if item.text.begins_with(prefix): return item
	return null

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.set_physics_process(false)
	check(not ProjectSettings.get_setting("application/boot_splash/show_image", true), "Godot boot image is disabled")
	var settings := button(game, "SETTINGS")
	check(settings != null, "main menu exposes Settings")
	if settings == null:
		game.queue_free()
		await process_frame
		quit(1)
		return
	for label in game.menu.screen.find_children("*", "Label", true, false):
		check(not "Kenney" in label.text and not "CC0" in label.text, "attribution is absent from main menu")
	settings.pressed.emit()
	check(game.state == "settings", "Settings opens")
	var credits := button(game, "CREDITS")
	check(credits != null, "Settings contains Credits page")
	credits.pressed.emit()
	check(game.state == "credits", "Credits page opens")
	check(not game.menu.screen.find_children("*", "RichTextLabel", true, false).is_empty(), "Credits contains license and author details")
	var escape := InputEventKey.new()
	escape.pressed = true
	escape.keycode = KEY_ESCAPE
	game._unhandled_key_input(escape)
	check(game.state == "settings", "Escape returns from Credits to Settings")
	game._unhandled_key_input(escape)
	check(game.state == "menu", "Escape returns from Settings to main menu")
	button(game, "CHALLENGES").pressed.emit()
	check(game.state == "profile", "challenges and cosmetics open from the main menu")
	button(game, "SETTINGS").pressed.emit()
	game._unhandled_key_input(escape)
	check(game.state == "profile", "Settings returns to the profile that opened it")
	game._unhandled_key_input(escape)
	check(game.state == "menu", "profile returns to the main menu")
	game.start_run(0)
	game._unhandled_key_input(escape)
	var distance: float = game.x
	game.phase_timer = 3.0
	button(game, "CHALLENGES").pressed.emit()
	game._physics_process(2.0)
	check(game.x == distance and game.phase_timer == 3.0, "profile keeps a paused run and its ability timer frozen")
	game._unhandled_key_input(escape)
	check(game.state == "paused", "profile returns to the paused run")
	button(game, "SETTINGS").pressed.emit()
	game._physics_process(2.0)
	check(game.x == distance, "settings opened during pause keeps run frozen")
	game._unhandled_key_input(escape)
	check(game.state == "paused", "Settings returns to paused run")
	game.queue_free()
	await process_frame
	await process_frame
	print("THEME RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
