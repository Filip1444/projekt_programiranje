extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1
func check_no_selector(g, label: String) -> void:
	var found := false
	for button in g.menu.navigation:
		if button.text == "RUNNER MODELS" or button.has_meta("character_id"): found = true
	check(not found, label)
func run() -> void:
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.set_physics_process(false)
	g.show_menu()
	check_no_selector(g, "main menu has no runner selector")
	g.menu.open_profile()
	check_no_selector(g, "profile has no runner selector")
	g.start_combat()
	g.state = "paused"
	var old_x: float = g.x
	g.menu.open_profile()
	g._physics_process(2)
	check(g.state == "profile" and g.x == old_x, "profile still freezes paused gameplay")
	g.menu.go_back()
	check(g.state == "paused", "profile returns to pause screen")
	check(g.progress.character_id == "original", "gameplay uses Signal")
	g.queue_free()
	await process_frame
	await process_frame
	print("ROSTER UI RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
