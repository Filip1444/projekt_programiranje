extends SceneTree
var failures := 0
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var roster = load("res://character_roster.gd").new()
	check(roster.CHARACTERS.size() == 1 and roster.CHARACTERS[0].id == "original", "Signal is the only available runner")
	check(roster.select_character("original"), "original runner remains selectable")
	for id in ["biker", "punk", "cyborg", "missing"]:
		check(not roster.select_character(id) and roster.selected_id == "original", "removed runner rejected: " + id)
		var config := ConfigFile.new()
		config.set_value("profile", "character_id", id)
		var profile = load("res://progression.gd").new()
		profile.restore(config)
		check(profile.character_id == "original", "legacy profile falls back to Signal: " + id)
		profile.save_to(config)
		check(config.get_value("profile", "character_id") == "original", "migrated profile saves Signal: " + id)
	var art = load("res://cyber_art.gd").new()
	var canvas := Node2D.new()
	root.add_child(canvas)
	canvas.draw.connect(func():
		for action in ["", "wallrun", "vault", "kick", "roll", "armed", "armed_air", "land"]:
			check(art.draw_roster_character(canvas, Vector2(120, 120), 0.3, false, false, false, false, action, false, "original"), "Signal draws action: " + action)
		for id in ["biker", "punk", "cyborg"]:
			check(not art.draw_roster_character(canvas, Vector2.ZERO, 0.0, false, false, false, false, "", false, id), "removed model unavailable to renderer: " + id)
	)
	canvas.queue_redraw()
	await process_frame
	await process_frame
	canvas.queue_free()
	quit(1 if failures else 0)
