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
		check_timing(game, modes)
		check_medal_score(game, modes)
		check_daily_ghost(game, modes)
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

func check_timing(game, modes) -> void:
	modes.start_daily("2026-12-18")
	game.x = 6100.0
	game.clock = 20.0
	modes.update_daily()
	check(modes.splits == [10.0, 20.0], "crossing multiple gates interpolates each cumulative split")
	game.state = "paused"
	game.simulate(1.0, false)
	check(game.clock == 20.0, "pausing excludes elapsed time from daily timing")
	game.state = "running"
	game.x = 9100.0
	game.clock = 30.0
	modes.update_daily()
	check(modes.record_for("2026-12-18").best_time == 30.0, "completed route records exact finish time")
	game.restart_run()
	check(modes.splits.is_empty() and modes.reference_splits == [10.0, 20.0, 30.0], "retry clears splits and keeps the previous PB for comparison")
	game.x = 9100.0
	game.clock = 40.0
	modes.update_daily()
	check(modes.record_for("2026-12-18").best_time == 30.0, "slower completion preserves the fastest finish")
	game.restart_run()
	game.x = 3100.0
	game.clock = 5.0
	modes.update_daily()
	game.end_run("LOST", "Timing test")
	check(modes.record_for("2026-12-18").best_time == 30.0, "failed attempt cannot replace a finish record")
	var config := ConfigFile.new()
	game.progress.save_to(config)
	game.progress.restore(config)
	check(modes.record_for("2026-12-18").splits == [10.0, 20.0, 30.0], "PB splits survive save and restore")
	config.set_value("daily", "history", {"legacy": {"score": 100}, "bad": {"best_time": 30.0, "splits": [10.0, NAN, 30.0]}})
	game.progress.restore(config)
	check(modes.record_for("legacy").best_time == 0.0 and modes.record_for("bad").splits.is_empty(), "legacy and corrupt timing fields restore safely")

func check_medal_score(game, modes) -> void:
	modes.start_daily("2026-12-20")
	game.progress.score = 1000
	game.x = modes.DAILY_FINISH_X + 1
	modes.update_daily()
	modes.start_daily("2026-12-20")
	game.progress.score = 5000
	game.end_run("LOST BELOW", "Medal test")
	var record: Dictionary = modes.record_for("2026-12-20")
	check(record.medal == 1 and record.score == 5000 and modes.medal_score(record) == 1000, "a failed run raises the best score without attaching it to the medal")
	var config := ConfigFile.new()
	game.progress.save_to(config)
	game.progress.restore(config)
	check(modes.medal_score(modes.record_for("2026-12-20")) == 1000, "the medal score survives a config round trip")
	check(modes.medal_score({"score": 5000, "medal": 1}) == 0 and modes.medal_score({"score": 4500, "medal": 3}) == 4500, "older records show a score only when it matches the medal")

func record_ghost_attempt(game, modes, duration: float, end_x: float, cleared: bool, sliding: bool = false) -> void:
	modes.start_daily("2026-12-22")
	game.ghost.capture()
	game.clock = duration
	game.x = end_x
	game.slide = sliding
	game.ghost.capture()
	if cleared: modes.update_daily()
	else: game.end_run("LOST", "Daily ghost test")
	game.restart_run()

func check_daily_ghost(game, modes) -> void:
	record_ghost_attempt(game, modes, 50.0, 9500.0, false)
	check(game.ghost.playback.back().time == 50.0, "daily uses best distance before any successful finish")
	record_ghost_attempt(game, modes, 30.0, 9200.0, true)
	check(game.ghost.playback.back().time == 30.0, "first completed Daily replaces a farther failed ghost")
	record_ghost_attempt(game, modes, 40.0, 9300.0, true)
	check(game.ghost.playback.back().time == 30.0, "slower Daily cannot replace the ghost by travelling farther")
	record_ghost_attempt(game, modes, 29.8, 9100.0, true)
	check(game.ghost.playback.back().time == 30.0, "daily ghost compares interpolated finish times rather than last frame times")
	record_ghost_attempt(game, modes, 29.0, 9100.0, true)
	check(game.ghost.playback.back().time == 29.0, "faster Daily replaces the ghost despite shorter recorded distance")
	record_ghost_attempt(game, modes, 20.0, 9500.0, false)
	check(game.ghost.playback.back().time == 29.0, "failed Daily preserves the fastest completed ghost")
	record_ghost_attempt(game, modes, 29.0, 9100.0, true, true)
	check(not game.ghost.playback.back().slide, "equal finish time keeps the existing ghost")
	check(modes.record_for("2026-12-22").best_time == 29.0, "ghost selection agrees with the Daily time record")
	modes.start_daily("2026-12-23")
	check(game.ghost.playback.is_empty(), "another Daily date has no unrelated ghost")
	modes.start_daily("2026-12-22")
	check(game.ghost.playback.back().time == 29.0, "returning to a Daily date restores its fastest ghost")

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
