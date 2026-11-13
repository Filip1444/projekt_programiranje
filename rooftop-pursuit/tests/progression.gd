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
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	if not game.has_method("award_style"):
		check(false, "flow, challenges, cosmetics and movement polish exist")
		game.queue_free()
		await process_frame
		quit(1)
		return
	game.start_run(0)
	for i in 4: game.award_style("CLEAN MOVE", 100)
	check(game.progress.combo == 4 and game.progress.multiplier() == 2, "chained clean moves raise the multiplier")
	var score: float = game.progress.score
	game.take_hit("TEST HIT", 1, 0.01)
	check(game.progress.combo == 0 and game.progress.score == score, "a mistake breaks flow without deleting earned score")
	game.award_style("CLEAN MOVE", 100)
	game.progress.tick(7)
	check(game.progress.combo == 0, "idle flow expires")
	game.progress.completed_total = 0
	check(not game.progress.select_style(1), "cosmetics stay locked until earned")
	var stats := {"distance": 1000, "clean": 20, "combo": 20, "routes": 10, "vaults": 10, "rolls": 10, "kicks": 10, "dodges": 10}
	game.progress.update_challenges(stats)
	check(game.progress.completed_total == 3, "completing the three run challenges awards unlock progress")
	game.progress.update_challenges(stats)
	check(game.progress.completed_total == 3, "a challenge cannot reward completion twice")
	check(game.progress.select_style(1), "earned trail color can be equipped")
	game.progress.best_scores.easy = 1234
	var saved := ConfigFile.new()
	game.progress.save_to(saved)
	var path := ProjectSettings.globalize_path("res://../artifacts/progression-roundtrip.cfg")
	check(saved.save(path) == OK, "progress can be serialized to disk")
	var loaded := ConfigFile.new()
	check(loaded.load(path) == OK, "saved progress can be read back")
	var recovered = preload("res://progression.gd").new()
	recovered.restore(loaded)
	check(recovered.completed_total == 3 and recovered.selected_style == 1 and recovered.best_scores.easy == 1234, "unlock, equipped color, and score records survive a save/load round trip")
	game.save_best()
	game.restart_run()
	check(game.progress.combo == 0 and game.progress.score == 0 and game.progress.completed_total == 3 and game.progress.selected_style == 1, "restart resets run scoring but keeps cosmetic progress")
	game.obstacles.clear()
	game.gaps.clear()
	game.routes.clear()
	game.course_cursor = 10000000
	game.y = game.FLOOR - 20
	game.takeoff_y = game.FLOOR - 124
	game.vy = 650
	game.grounded = false
	for frame in 6: game.simulate(1.0 / 60, true)
	check(game.rolls == 1 and game.roll_timer > 0 and game.slide, "holding slide on a raised-route landing performs a roll")
	game.restart_run()
	game.y = 460
	game.grounded = false
	game.wallrun_timer = 0.2
	game.jump_buffer = 0.14
	game.simulate(1.0 / 60, false)
	check(game.wallkicks == 1 and game.vy < -600, "a second jump during a wall run kicks off the wall")
	game.start_run(2)
	game.obstacles.clear()
	game.gaps.clear()
	game.routes.clear()
	game.course_cursor = 10000000
	game.fire_cooldown = 100
	game.bullets.append({"x": game.x - 85, "y": game.FLOOR - 31, "passed": false})
	for frame in 35: game.simulate(1.0 / 60, true)
	check(game.near_misses == 1 and game.shot_hits == 0 and game.progress.score > 0, "a close shot dodge earns near-miss feedback and style points")
	game.start_run(0)
	game.extend_course(30000)
	var heights := {}
	for route in game.routes:
		heights[route.h1] = true
		heights[route.h2] = true
	check(heights.size() > 1, "generated raised routes vary their heights")
	check(game.music_player != null and game.music_player.stream != null, "cyberpunk soundtrack is available")
	game.queue_free()
	await process_frame
	await process_frame
	print("PROGRESSION RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
