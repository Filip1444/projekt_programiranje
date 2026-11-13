extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, words: String) -> void:
	if ok: print("PASS: " + words)
	else:
		push_error("FAIL: " + words)
		failures += 1
func run() -> void:
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.motion_enabled = false
	g.set_physics_process(false)
	if g.get("campaign") == null:
		check(false, "Blackout Operation is integrated")
		g.queue_free()
		await process_frame
		quit(1)
		return
	g.progress.operation.unlocked = 0
	g.progress.operation.checkpoints = {}
	g.difficulty = 2
	g.campaign.start(0)
	check(g.campaign.active and g.state == "running" and g.combat_mode and g.difficulty == 1, "operation starts mixed parkour and combat separately from endless")
	check(g.campaign.relay_ready, "operation places an upper-route relay")
	var seed_value: int = g.course_seed
	var normal_record: float = g.best_for(1)
	g.x = g.campaign.relay_pos.x - 4
	g.y = g.campaign.relay_pos.y + 32.5
	g.grounded = true
	g.simulate(0.01, false)
	check(g.campaign.course.completed == 1 and not g.campaign.relay_taken, "real movement collects one of three uplinks")
	for item in g.campaign.course.objectives: g.campaign.course.complete(item)
	g.x = 12099
	g.y = g.FLOOR
	g.grounded = true
	g.lead = 180
	g.simulate(0.01, false)
	check(g.state == "operation_break" and int(g.progress.operation.unlocked) >= 1, "relay plus extraction unlocks and freezes at next checkpoint")
	check(g.campaign.offers.size() == 2, "checkpoint offers two build choices")
	var pending_offers: Array = g.campaign.offers.duplicate()
	var saved_profile := ConfigFile.new()
	g.progress.save_to(saved_profile)
	var pending_path := ProjectSettings.globalize_path("res://../artifacts/operation-pending-roundtrip.cfg")
	check(saved_profile.save(pending_path) == OK, "pending operation checkpoint writes a real profile")
	var loaded_profile := ConfigFile.new()
	loaded_profile.load(pending_path)
	g.show_operation_menu()
	var restored_progress = preload("res://progression.gd").new()
	restored_progress.restore(loaded_profile)
	g.progress = restored_progress
	g.start_operation(1)
	check(g.state == "operation_break" and g.campaign.offers == pending_offers and g.campaign.stage == 0, "disk-restored checkpoint resumes its pending choice before launch")
	var before: float = g.x
	g._physics_process(1)
	check(g.x == before, "checkpoint intermission freezes physics")
	g.campaign.choose_upgrade(g.campaign.offers[0])
	check(g.campaign.stage == 1 and g.state == "running" and g.director.upgrades.size() == 1, "upgrade advances to next district with preserved build")
	var second_seed: int = g.course_seed
	g.phase_charges = 1
	g.phase_timer = 3
	g.campaign.retry()
	check(g.course_seed == second_seed and g.phase_timer == 0 and g.phase_charges == 0 and g.director.upgrades.size() == 1, "checkpoint retry restores seed/build and clears runtime ability state")
	check(not g.campaign.full_run or g.campaign.retries > 0, "retry disqualifies pristine medal run")
	var operation_score: int = g.progress.best_scores.get("operation", 0)
	g.progress.score = 999999
	g.save_best()
	check(g.progress.best_scores.get("operation", 0) == operation_score, "retried stages cannot replace clean operation score records")
	check(g.best_for(1) == normal_record, "operation does not save an endless Normal record")
	g.show_menu()
	check(not g.campaign.active and not g.warden.active and g.difficulty == 2, "main menu leaves operation and restores previous difficulty")
	g.campaign.start(0)
	g.x = 12101
	g.y = g.FLOOR
	g.grounded = true
	g.lead = 37
	g.simulate(0.01, false)
	check(g.state == "operation_result" and not g.campaign.relay_taken, "fatal frame and missing relay cannot clear a district")
	g.progress.operation.unlocked = 3
	g.progress.operation.checkpoints["3"] = {"seed": 424244, "base_seed": 424242, "build": [], "full_run": false, "total_time": 0.0, "damage_events": 0, "retries": 0, "score": 0.0}
	g.campaign.start(3)
	check(g.combat_mode and g.warden.active and g.gunplay.health == 3 and g.gaps.is_empty(), "boss checkpoint equips blaster and clears arena hazards")
	var warning: float = g.warden.warning
	g.state = "paused"
	g.menu.open_settings()
	g._physics_process(1)
	check(g.warden.warning == warning, "Settings freezes boss warning and gameplay")
	g.menu.go_back()
	g.resume_run()
	g.gunplay.health = 1
	g.take_hit("BOSS HIT", 0, 0.1)
	g.simulate(0.01, false)
	check(g.state == "operation_result", "boss armor depletion uses operation retry results")
	g.campaign.retry()
	check(g.warden.hp == g.warden.max_hp and g.gunplay.health == 3, "boss retry restores health on both sides")
	g.start_combat()
	check(not g.campaign.active and not g.warden.active and g.combat_mode, "ordinary Combat fully exits operation")
	g.campaign.start(0)
	g.start_practice("jump")
	check(not g.campaign.active and g.practice.active, "practice remains isolated from operation")
	g.queue_free()
	await process_frame
	await process_frame
	print("OPERATION INTEGRATION RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
