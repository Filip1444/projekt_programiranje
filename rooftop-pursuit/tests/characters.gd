extends SceneTree

var failures := 0

func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var roster_script = load("res://character_roster.gd") if ResourceLoader.exists("res://character_roster.gd") else null
	check(roster_script != null, "selectable character roster exists")
	if roster_script == null:
		quit(1)
		return
	var roster = roster_script.new()
	check(roster.CHARACTERS.size() >= 4, "original and three distinct downloaded runners available")
	check(roster.selected_id == "original", "existing runner remains the default")
	check(roster.select_character("cyborg") and roster.selected_id == "cyborg", "select downloaded character")
	check(not roster.select_character("missing") and roster.selected_id == "cyborg", "reject invalid character without changing selection")
	var config := ConfigFile.new()
	roster.save_to(config)
	var restored = roster_script.new()
	restored.restore(config)
	check(restored.selected_id == "cyborg", "selected character survives config round trip")
	config.set_value("profile", "character_id", "removed_asset")
	restored.restore(config)
	check(restored.selected_id == "original", "invalid saved character falls back safely")
	var art = load("res://cyber_art.gd").new()
	for id in ["biker", "punk", "cyborg"]:
		check(art.roster_animations.has(id), "downloaded model loaded: " + id)
		if not art.roster_animations.has(id): continue
		for pose in ["idle", "run", "jump", "slide", "hurt", "climb", "kick", "armed", "shoot"]:
			var frames: Array = art.roster_animations[id].get(pose, [])
			check(not frames.is_empty(), "%s supports %s" % [id, pose])
			var all_visible := true
			for frame in frames:
				if frame == null or frame.get_width() == 0 or not frame.get_image().get_used_rect().has_area(): all_visible = false
			check(all_visible, "%s / %s has visible authored frames" % [id, pose])
	var canvas := Node2D.new()
	root.add_child(canvas)
	check(not art.draw_roster_character(canvas, Vector2.ZERO, 0.0, false, false, false, false, "", false, "invalid"), "unknown model safely rejected before drawing")
	canvas.draw.connect(func():
		for id in ["original", "biker", "punk", "cyborg"]:
			for action in ["", "wallrun", "vault", "kick", "roll", "armed", "armed_air", "land"]:
				check(art.draw_roster_character(canvas, Vector2(120, 120), 0.3, false, false, false, false, action, false, id), "draw %s / %s" % [id, action])
	)
	canvas.queue_redraw()
	await process_frame
	await process_frame
	canvas.queue_free()
	quit(1 if failures else 0)
