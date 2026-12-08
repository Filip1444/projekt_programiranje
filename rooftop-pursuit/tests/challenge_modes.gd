extends SceneTree

var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, description: String) -> void:
	if ok: print("PASS: " + description)
	else:
		push_error("FAIL: " + description)
		failures += 1

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	var modes = game.get("challenge_modes")
	check(modes != null, "daily and contract modes are installed")
	if modes != null:
		check_opening(game)
		check_daily(game, modes)
		check_contract(game, modes)
	game.queue_free()
	await process_frame
	await process_frame
	print("CHALLENGE MODES RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func check_opening(game) -> void:
	game.start_practice("courier")
	check(game.state == "running" and game.practice.id == "courier", "courier opening starts from its normal launch action")
	var saw_pursuit := false
	for frame in 1100:
		if game.state != "running": break
		if game.practice.opening.get("pursuit_active") == true: saw_pursuit = true
		if game.grounded and ((game.x > 585 and game.x < 600) or (game.x > 1870 and game.x < 1885) or (game.x > 4395 and game.x < 4410)):
			game.handle_action("jump")
		if game.phase_charges > 0 and game.x > 3420: game.handle_action("phase")
		game.simulate(1.0 / 60.0, game.x > 1140 and game.x < 1380, true, true)
	check(game.state == "practice_result" and game.practice.success and game.practice.completed == 4,
		"one real run clears the gap, slides, wall runs and phases to extraction")
	check(saw_pursuit and game.last_gap_reward > 4500.0, "the opening ends with a live chase across a second gap")

func check_daily(game, modes) -> void:
	var ordinary_records := str(game.best_by_difficulty) + str(game.progress.best_scores) + str(game.progress.mastery)
	modes.open_daily()
	check(game.state == "daily_briefing", "daily briefing opens from its menu action")
	modes.start_daily("2026-12-07")
	var first_seed: int = game.course_seed
	var first_course := str(game.gaps) + str(game.obstacles)
	game.end_run("LOST BELOW", "Course retired.")
	check(game.state == "daily_result" and modes.record_for("2026-12-07").medal == 0, "failed Daily run saves its own score without a finish medal")
	game.restart_run()
	check(game.course_seed == first_seed and str(game.gaps) + str(game.obstacles) == first_course, "retry reproduces the same day's terrain")
	for frame in 1900:
		if game.state != "running": break
		var duck := false
		for obstacle in game.obstacles:
			var distance: float = obstacle.x - game.x
			if obstacle.kind == "beam" and distance < 110 and distance > -110: duck = true
			if obstacle.kind == "crate" and distance > 37 and distance < 60 and game.grounded: game.handle_action("jump")
		for gap in game.parkour.visible_gaps(game.gaps):
			var distance: float = gap.x - game.x
			if distance > 32 and distance < 50 and game.grounded: game.handle_action("jump")
		game.simulate(1.0 / 60.0, duck, true, true)
	check(game.state == "daily_result" and modes.daily_medal >= 1, "the seeded Daily course is playable through its finish line")
	game.restart_run()
	game.progress.score = 5000
	game.x = modes.DAILY_FINISH_X + 1
	modes.update_daily()
	check(modes.record_for("2026-12-07").medal == 3, "daily finish with target score earns a gold medal")
	modes.start_daily("2026-12-08")
	check(game.course_seed != first_seed and modes.record_for("2026-12-08").medal == 0, "new date has a new seed and its own record")
	check(ordinary_records == str(game.best_by_difficulty) + str(game.progress.best_scores) + str(game.progress.mastery), "daily leaves ordinary records and mastery intact")
	var save := ConfigFile.new()
	game.progress.save_to(save)
	game.progress.daily_history.clear()
	game.progress.restore(save)
	check(modes.record_for("2026-12-07").medal == 3, "daily medal history survives a config round trip")

func check_contract(game, modes) -> void:
	modes.open_contracts(0, "blackout")
	check(game.state == "contract_select", "operation contracts can be browsed before launch")
	modes.accept_contract("untouched")
	check(game.campaign.active and modes.contract_id == "untouched", "accepting a contract launches its operation with the rules active")
	var expected: int = game.progress.completed_total + 1
	game.take_hit("OBSTACLE HIT", 10, 0.1)
	game.campaign.stage = 3
	game.campaign.boss_victory()
	check(game.progress.completed_total == expected - 1, "a breached contract cannot claim a reward")
	modes.open_contracts(0, "blackout")
	modes.accept_contract("untouched")
	game.campaign.stage = 3
	game.campaign.boss_victory()
	game.campaign.boss_victory()
	check(game.progress.completed_total == expected, "clean contract credits the profile once")
	modes.open_contracts(0, "blackout")
	modes.accept_contract("untouched")
	game.campaign.stage = 3
	game.campaign.boss_victory()
	check(game.progress.completed_total == expected, "repeating a completed contract cannot farm its reward")
	modes.open_contracts(0, "freightline")
	modes.accept_contract("no_phase")
	game.activate_phase()
	check(modes.contract_breach == "PHASE USED", "using a stored Phase cell breaks the No Phase contract")
	modes.open_contracts(0, "freightline")
	modes.accept_contract("no_phase")
	game.campaign.retry()
	check(modes.contract_breach == "CHECKPOINT RETRIED", "retrying keeps the selected restriction and forfeits its reward")
	modes.open_contracts(0, "freightline")
	modes.accept_contract("limited_ammo")
	var fired: bool = game.gunplay.fire()
	var blocked: bool = not game.gunplay.fire()
	check(fired and blocked and modes.get("shots_used") == 1, "limited ammunition counts real shots and ignores blocked fire")
	for round_index in 24:
		game.gunplay.cooldown = 0.0
		game.gunplay.reload_timer = 0.0
		game.gunplay.ammo = 2
		game.gunplay.fire()
	check(modes.contract_breach == "SHOT LIMIT EXCEEDED", "exceeding the shot limit forfeits the contract")
