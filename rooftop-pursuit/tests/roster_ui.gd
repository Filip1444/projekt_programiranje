extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1
func run() -> void:
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.set_physics_process(false)
	var legacy := ConfigFile.new()
	legacy.set_value("profile", "character_id", "nova")
	legacy.set_value("profile", "nova_unlocked", true)
	legacy.set_value("cosmetics", "challenges", 6)
	legacy.set_value("cosmetics", "style", 3)
	g.progress.restore(legacy)
	g.show_menu()
	check(not g.menu.navigation.any(func(button: Button) -> bool: return "ROSTER" in button.text or "NOVA" in button.text), "main menu contains no retired roster or race navigation")
	check(g.menu.screen.find_children("*", "Label", true, false).any(func(label: Label) -> bool: return label.text == "SIGNAL"), "main menu identifies the only runner as Signal")
	for text in ["RUN", "COMBAT", "PRACTICE", "OPERATION MAP", "FIRST DELIVERY", "DAILY RUN"]:
		check(g.menu.navigation.any(func(button: Button) -> bool: return button.text == text), "main menu retains " + text)
	g.menu.open_profile()
	check(not g.menu.navigation.any(func(button: Button) -> bool: return button.has_meta("character_id") or "ROSTER" in button.text or "NOVA" in button.text), "profile contains no model selection")
	var hot_circuit: Button = null
	for button in g.menu.navigation:
		if button.text.begins_with("HOT CIRCUIT"): hot_circuit = button
	check(hot_circuit != null and not hot_circuit.disabled and g.progress.selected_style == 3, "legacy profile retains unlocked trail choices and equipped style")
	if hot_circuit != null: hot_circuit.pressed.emit()
	check(g.progress.selected_style == 1, "trail selection remains functional")
	g.show_practice_menu()
	check(not g.practice.NAMES.has("rival") and not g.menu.navigation.any(func(button: Button) -> bool: return "NOVA" in button.text or "RACE" in button.text), "retired race is absent from practice")
	var old_seed: int = g.course_seed
	g.start_practice("rival")
	check(g.state == "practice_select" and g.course_seed == old_seed and not g.practice.active, "requesting a retired race cannot launch or change the current course")
	g.start_combat()
	g.state = "paused"
	var old_x: float = g.x
	g.menu.open_profile()
	g._physics_process(2)
	check(g.state == "profile" and g.x == old_x, "profile still freezes paused gameplay")
	g.menu.go_back()
	check(g.state == "paused", "profile returns to pause screen")
	var saved := ConfigFile.new()
	g.progress.save_to(saved)
	check(saved.get_value("profile", "character_id") == "original" and saved.get_value("cosmetics", "style") == 1, "gameplay saves Signal with the newly equipped trail")
	g.queue_free()
	await process_frame
	await process_frame
	print("ROSTER UI RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
