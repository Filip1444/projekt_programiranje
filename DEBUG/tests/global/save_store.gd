extends SceneTree

const PATH := "user://save-store-test.cfg"
var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, description: String) -> void:
	if ok: print("PASS: " + description)
	else:
		push_error("FAIL: " + description)
		failures += 1

func clean() -> void:
	for suffix in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(PATH + suffix): DirAccess.remove_absolute(PATH + suffix)

func put(file: String, text: String) -> void:
	var handle := FileAccess.open(file, FileAccess.WRITE)
	handle.store_string(text)
	handle.close()

func launch():
	var game = load("res://global/app/main.tscn").instantiate()
	game.store.path = PATH
	root.add_child(game)
	game.sound_enabled = false
	game.set_physics_process(false)
	return game

func close(game) -> void:
	game.persist_records = false
	game.free()

func run() -> void:
	clean()
	# A profile from before completion markers existed.
	var legacy := ConfigFile.new()
	legacy.set_value("records", "difficulty_bests", {"normal": 900.0})
	legacy.set_value("records", "style_scores", {"normal": 6})
	legacy.save(PATH)
	var game = launch()
	check(game.best_by_difficulty.normal == 900.0 and game.progress.best_scores.normal == 6, "an unmarked older profile still loads")
	game.progress.best_scores.normal = 7
	game.save_progress()
	check(game.store.is_complete(PATH) and FileAccess.file_exists(PATH + ".bak"), "the first save marks the profile and backs up the older one")
	game.save_progress()
	check(game.store.is_complete(PATH + ".bak") and not FileAccess.file_exists(PATH + ".tmp"), "repeated saves keep a complete backup and no temporary file")
	close(game)

	# Cut the profile short everywhere. None of these may lose a record.
	var good := FileAccess.get_file_as_string(PATH)
	var backup := FileAccess.get_file_as_string(PATH + ".bak")
	game = launch()
	var kept := true
	for length in range(0, good.strip_edges().length(), 7):
		put(PATH, good.substr(0, length))
		var config: ConfigFile = game.store.read()
		if config.get_value("records", "style_scores", {}).get("normal") != 7: kept = false
	check(kept, "a profile cut short at any point is recovered from the backup")
	put(PATH, good.substr(0, int(good.length() * 0.6)))
	close(game)
	game = launch()
	check(game.progress.best_scores.normal == 7, "the game starts with the recovered progress")
	game.save_progress()
	check(game.store.is_complete(PATH) and FileAccess.get_file_as_string(PATH + ".bak") == backup, "saving after recovery never replaces the backup with the damaged file")
	# The process stopped between the two renames.
	DirAccess.remove_absolute(PATH)
	check(game.store.read().get_value("records", "style_scores", {}).get("normal") == 7, "a missing profile falls back to the backup")
	# A write that fails must leave the current profile alone.
	game.save_progress()
	var before := FileAccess.get_file_as_string(PATH)
	DirAccess.make_dir_absolute(PATH + ".tmp")
	game.progress.best_scores.normal = 8
	check(not game.store.save() and FileAccess.get_file_as_string(PATH) == before, "a failed write leaves the existing profile unchanged")
	DirAccess.remove_absolute(PATH + ".tmp")

	# Story levels keep the player's own choice.
	game.start_run(2)
	game.story.play_chapter(0)
	game.story.launch()
	game.save_progress()
	check(game.store.read().get_value("settings", "difficulty") == 2, "a story level does not overwrite the chosen difficulty")

	# What somebody chose for their eyes and hands holds through retries and the next start.
	var chosen := {"flash_strength": 0.25, "hud_size": 1.2, "effects_volume": 0.5, "use_shake": false, "contrast": true, "toggle_slide": true}
	game.motion_enabled = false
	for id in chosen: game.controls.set(id, chosen[id])
	var held := func(g) -> bool: return not g.motion_enabled and chosen.keys().all(func(id: String) -> bool: return g.controls.get(id) == chosen[id])
	for time in 3:
		game.story.failed("TEST")
		game.story.retry()
	check(game.state == "running" and held.call(game), "retries leave motion, flash, shake, contrast and slide settings alone")
	game.save_progress()
	close(game)
	game = launch()
	check(held.call(game), "and so does starting the game again")
	close(game)
	clean()
	await process_frame
	await process_frame
	print("SAVE STORE RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
