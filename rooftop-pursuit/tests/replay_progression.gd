extends SceneTree

var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, description: String) -> void:
	if ok: print("PASS: " + description)
	else:
		push_error("FAIL: " + description)
		failures += 1

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event)
	await process_frame
	event = InputEventKey.new()
	event.keycode = code
	root.push_input(event)
	await process_frame

func run() -> void:
	var progress = preload("res://progression.gd").new()
	check(progress.STYLES[0].name == "CYAN SIGNAL" and progress.STYLES[3].need == 6, "legacy cosmetic order and requirements remain")
	check(not progress.select_style(4), "mastery colors begin locked")
	check(progress.record_mastery("upper") and not progress.record_mastery("upper"), "mastery awards exactly once")
	check(not progress.record_mastery("unknown"), "unknown achievements cannot unlock cosmetics")
	check(progress.select_style(4), "upper-route mastery unlocks its cosmetic")
	progress.completed_total = 3
	progress.record_mastery("flow20")
	progress.record_mastery("dodge10")
	progress.record_mastery("combat30")
	var all_stats := {"distance": 500, "clean": 8, "routes": 3, "vaults": 3, "combo": 8, "rolls": 2, "kicks": 2, "dodges": 5}
	progress.reset_run(20261110, 0)
	progress.update_challenges(all_stats)
	check(progress.completed_total == 6, "fresh route challenges award permanent progress")
	progress.reset_run(20261110, 0)
	progress.update_challenges(all_stats)
	check(progress.completed_total == 6, "retrying the same seed cannot farm challenge rewards")
	check(progress.challenges.all(func(goal: Dictionary) -> bool: return goal.done), "previously rewarded challenges still show DONE when completed on retry")
	var build: Array = ["flow", "phase"]
	progress.record_build("normal", 1200, 76543, build)
	build.append("dodge")
	check(progress.best_builds.normal.upgrades == ["flow", "phase"], "recorded build owns a snapshot of temporary upgrades")
	progress.best_scores.normal = 1200
	progress.record_build("normal", 1100, 22, ["dodge"])
	progress.record_build("normal", 1200, 33, ["recovery"])
	check(progress.best_builds.normal.seed == 76543, "lower and tied scores preserve the winning build")
	progress.record_build("combat", 500, 99, ["piercing", "interrupt"])
	var config := ConfigFile.new()
	progress.save_to(config)
	var path := "user://replay-progression-test.cfg"
	check(config.save(path) == OK, "mastery and build metadata serialize to a real file")
	var loaded := ConfigFile.new()
	check(loaded.load(path) == OK, "saved profile reads from disk")
	var recovered = preload("res://progression.gd").new()
	recovered.restore(loaded)
	check(recovered.mastery == progress.mastery and recovered.selected_style == 4, "mastery unlocks and equipped color survive save/load")
	check(not recovered.record_mastery("upper"), "restored mastery cannot award twice")
	check(recovered.best_builds == progress.best_builds and recovered.best_scores.normal == 1200, "separate mode score, seed and upgrade records survive save/load")
	recovered.reset_run(20261110, 0)
	recovered.update_challenges(all_stats)
	check(recovered.completed_total == 6, "disk-restored challenge rewards cannot be farmed on the same seed")
	recovered.reset_run(20261111, 0)
	recovered.update_challenges(all_stats)
	check(recovered.completed_total == 9, "a distinct route seed can award fresh challenge rewards")
	for seed_value in 400:
		recovered.reset_run(30000000 + seed_value, 0)
		recovered.update_challenges(all_stats)
		recovered.reset_run(20261110, 0)
		recovered.update_challenges(all_stats)
	check(recovered.rewarded_challenges.size() == recovered.MAX_REWARDED, "reward history stops growing at its limit")
	check(recovered.completed_total == 1209, "a route that is still being replayed cannot be farmed after trimming")
	recovered.record_build("normal", 1500, 54321, ["recovery"])
	check(recovered.best_builds.normal.score == 1500 and recovered.best_builds.normal.seed == 54321, "a new record replaces the complete build metadata")
	recovered.reset_run(5, 0)
	check(recovered.mastery.size() == 4 and recovered.best_builds.size() == 2, "run reset retains mastery and record metadata")
	var legacy := ConfigFile.new()
	legacy.set_value("cosmetics", "challenges", 6)
	legacy.set_value("cosmetics", "style", 3)
	legacy.set_value("records", "style_scores", {"easy": 77})
	recovered.restore(legacy)
	check(recovered.selected_style == 3 and recovered.mastery.is_empty() and recovered.best_builds.is_empty() and recovered.best_scores.easy == 77, "legacy profiles load without new metadata")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	game.start_run(1)
	var route_seed: int = game.course_seed
	game.x = 12101
	game.director.update(0)
	check(game.state == "upgrade_select" and game.menu.navigation.size() == 2, "district transition exposes exactly two focused upgrade actions")
	var offered: Array = game.director.offers.duplicate()
	if offered.size() != 2:
		game.queue_free()
		await process_frame
		quit(1)
		return
	var frozen_x: float = game.x
	var frozen_clock: float = game.clock
	game.simulate(1.0, false)
	check(game.x == frozen_x and game.clock == frozen_clock, "upgrade choice freezes gameplay timers and movement")
	await process_frame
	await key(KEY_DOWN)
	await key(KEY_ENTER)
	check(game.state == "running" and game.director.upgrades == [offered[1]], "keyboard chooses the second temporary upgrade and resumes")
	game.state = "paused"
	game.menu.refresh()
	for button in game.menu.navigation:
		if button.text == "RETRY THIS ROUTE": button.grab_focus()
	await key(KEY_ENTER)
	check(game.state == "running" and game.course_seed == route_seed and game.difficulty == 1, "keyboard route retry preserves seed and difficulty")
	check(game.director.upgrades.is_empty(), "retry clears temporary upgrades")
	game.x = 12101
	game.director.update(0)
	check(game.director.offers == offered, "retry reproduces upgrade offers")
	game.queue_free()
	await process_frame
	await process_frame
	print("REPLAY PROGRESSION RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
