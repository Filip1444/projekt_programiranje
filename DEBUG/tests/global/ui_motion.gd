extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func run() -> void:
	var game = load("res://global/app/main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.motion_enabled = true
	game.show_menu()
	var panels: Array[Node] = game.menu.screen.find_children("*", "Panel", true, false)
	var panel: Panel = panels[0]
	check(panel.scale.x < 1 and panel.modulate.a < 1, "menu starts an entrance animation")
	await create_timer(0.5).timeout
	check(panel.scale.is_equal_approx(Vector2.ONE) and is_equal_approx(panel.modulate.a, 1), "menu settles at a stable readable size")
	var button: Button = game.menu.first_button
	button.mouse_entered.emit()
	await create_timer(0.3).timeout
	check(button.scale.x > 1.01, "hover and keyboard focus highlight buttons with motion")
	button.button_down.emit()
	await create_timer(0.13).timeout
	check(button.scale.x < 1, "pressing a button gives tactile feedback")
	game.menu.open_settings()
	for item in game.menu.screen.find_children("*", "Button", true, false):
		if item.text.begins_with("MOTION"):
			item.pressed.emit()
			break
	check(not game.motion_enabled and game.state == "settings", "reduced motion can be selected without leaving Settings")
	panel = game.menu.screen.find_children("*", "Panel", true, false)[0]
	check(panel.scale == Vector2.ONE and panel.modulate.a == 1, "reduced motion removes menu entrances")
	button = game.menu.first_button
	button.mouse_entered.emit()
	await create_timer(0.3).timeout
	check(button.scale == Vector2.ONE, "reduced motion keeps hovered buttons steady")
	game.queue_free()
	await process_frame
	await process_frame
	print("UI MOTION RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
