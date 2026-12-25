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
	var game = load("res://main.tscn").instantiate()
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
	legacy.set_value("cosmetics", "challenges", 6)
	legacy.save(PATH)
	var game = launch()
	check(game.best_by_difficulty.normal == 900.0 and game.progress.completed_total == 6, "an unmarked older profile still loads")
	game.progress.completed_total = 7
	game.progress.mastery = {"warden": true}
	game.save_progress()
	check(game.store.is_complete(PATH) and FileAccess.file_exists(PATH + ".bak"), "the first save marks the profile and backs up the older one")
	game.save_progress()
	check(game.store.is_complete(PATH + ".bak") and not FileAccess.file_exists(PATH + ".tmp"), "repeated saves keep a complete backup and no temporary file")
	close(game)

	# Cut the profile short everywhere. None of these may lose an unlock.
	var good := FileAccess.get_file_as_string(PATH)
	var backup := FileAccess.get_file_as_string(PATH + ".bak")
	game = launch()
	var kept := true
	for length in range(0, good.strip_edges().length(), 7):
		put(PATH, good.substr(0, length))
		var config: ConfigFile = game.store.read()
		if config.get_value("cosmetics", "challenges", 0) != 7 or not config.get_value("cosmetics", "mastery", {}).has("warden"): kept = false
	check(kept, "a profile cut short at any point is recovered from the backup")
	put(PATH, good.substr(0, int(good.length() * 0.6)))
	close(game)
	game = launch()
	check(game.progress.completed_total == 7 and game.progress.mastery.has("warden"), "the game starts with the recovered progress")
	game.save_progress()
	check(game.store.is_complete(PATH) and FileAccess.get_file_as_string(PATH + ".bak") == backup, "saving after recovery never replaces the backup with the damaged file")
	# The process stopped between the two renames.
	DirAccess.remove_absolute(PATH)
	check(game.store.read().get_value("cosmetics", "challenges", 0) == 7, "a missing profile falls back to the backup")
	# A write that fails must leave the current profile alone.
	game.save_progress()
	var before := FileAccess.get_file_as_string(PATH)
	DirAccess.make_dir_absolute(PATH + ".tmp")
	game.progress.completed_total = 8
	check(not game.store.save() and FileAccess.get_file_as_string(PATH) == before, "a failed write leaves the existing profile unchanged")
	DirAccess.remove_absolute(PATH + ".tmp")

	# Modes with a fixed difficulty keep the player's own choice.
	game.start_run(2)
	game.challenge_modes.start_daily("2026-12-07")
	game.save_progress()
	check(game.store.read().get_value("settings", "difficulty") == 2, "Daily Run does not overwrite the chosen difficulty")
	game.start_practice("jump")
	game.save_progress()
	check(game.store.read().get_value("settings", "difficulty") == 2, "practice does not overwrite the chosen difficulty")
	game.start_operation()
	game.save_progress()
	check(game.store.read().get_value("settings", "difficulty") == 2, "an operation does not overwrite the chosen difficulty")
	close(game)
	clean()
	await process_frame
	await process_frame
	print("SAVE STORE RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
