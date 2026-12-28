extends SceneTree

var failures := 0

func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func _initialize() -> void: call_deferred("run")

func run() -> void:
	test_old_save()
	await test_runners()
	quit(1 if failures else 0)

func test_runners() -> void:
	check(not DirAccess.dir_exists_absolute("res://global/assets/characters/signal") and not load("res://global/city/cyber_art.gd").new().animations.has("run"), "Signal's art is no longer loaded")
	var game = load("res://global/app/main.tscn").instantiate()
	game.persist_records = false
	root.add_child(game)
	game.sound_enabled = false
	game.set_physics_process(false)
	var art = game.runner_art
	var complete := true
	var everybody: Dictionary = art.SHEETS.merged(art.CREW)
	for id in everybody:
		var sheet: Image = everybody[id].get_image()
		for move in art.MOVES:
			for frame in art.MOVES[move][1]:
				if not sheet.get_region(Rect2i(art.region(move, frame))).get_used_rect().has_area(): complete = false
	check(complete, "every runner and all of Tether's crew have every animation frame")
	var valid := true
	for motion in [true, false]:
		game.motion_enabled = motion
		for action in ["", "rise", "apex", "fall", "wallrun", "vault", "kick", "roll", "armed", "armed_air", "land"]:
			for progress in [-1.0, 0.0, 0.5, 1.0]:
				var chosen: Array = art.pose(game, action, progress)
				if chosen[1] < 0 or chosen[1] >= art.MOVES[chosen[0]][1]: valid = false
	check(valid, "every action chooses a real frame, with and without motion")
	game.start_run(1)
	check(game.runner_id() == "vesper", "Vesper runs until the player picks someone else")
	game.free()
	await process_frame

## Challenges, trail colors, operation and daily records are gone from the game.
## A save that has them must still load, and must keep them in the file.
func test_old_save() -> void:
	var profile = load("res://global/run/progression.gd").new()
	var old := ConfigFile.new()
	old.set_value("cosmetics", "challenges", 7)
	old.set_value("records", "style_scores", {"normal": 2450, "combat": 900})
	old.set_value("operation", "progress", {"unlocked": 1, "medals": {"bronze": true}})
	old.set_value("daily", "history", {"2026-12-23": {"score": 4500, "medal": 3}})
	profile.restore(old)
	profile.save_to(old)
	check(profile.best_scores.normal == 2450, "an old save keeps its best scores")
	check(old.get_value("cosmetics", "challenges") == 7 and old.get_value("operation", "progress").medals.bronze and old.get_value("daily", "history").size() == 1 and old.get_value("records", "style_scores").combat == 900, "saving leaves the records of removed modes in the file")
