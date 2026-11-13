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
	check(g.progress.has_method("select_character") and g.menu.has_method("open_characters"), "model selection integrates profile and menu")
	if not g.progress.has_method("select_character") or not g.menu.has_method("open_characters"):
		g.queue_free()
		await process_frame
		quit(1)
		return
	check(g.progress.select_character("cyborg") and not g.progress.select_character("unknown") and g.progress.character_id == "cyborg", "valid model selects and invalid id preserves choice")
	var config := ConfigFile.new()
	g.progress.save_to(config)
	var profile = load("res://progression.gd").new()
	profile.restore(config)
	check(profile.character_id == "cyborg", "character choice survives profile roundtrip")
	config.set_value("profile", "character_id", "missing")
	profile.restore(config)
	check(profile.character_id == "original", "unknown saved model safely falls back to original")
	g.start_combat()
	g.state = "paused"
	var old_x: float = g.x
	g.menu.open_characters()
	g._physics_process(2)
	check(g.state == "characters" and g.x == old_x, "roster freezes paused gameplay")
	var choices := 0
	for button in g.menu.navigation:
		if button.has_meta("character_id"): choices += 1
	check(choices == 4 and g.menu.first_button.get_meta("character_id", "") == "cyborg", "four keyboard model choices focus equipped runner")
	g.menu.equip_character("biker")
	check(g.progress.character_id == "biker" and g.x == old_x and g.state == "characters", "equipping model preserves active run")
	g.menu.go_back()
	check(g.state == "paused", "roster returns to originating pause screen")
	g.queue_free()
	await process_frame
	await process_frame
	print("ROSTER UI RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
