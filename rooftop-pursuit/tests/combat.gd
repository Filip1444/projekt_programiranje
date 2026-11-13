extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func arena(game, difficulty: int) -> void:
	game.start_run(difficulty)
	game.obstacles.clear()
	game.gaps.clear()
	game.routes.clear()
	game.pickups.clear()
	game.course_cursor = 10000000

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	if not game.has_method("start_run"):
		check(false, "endless difficulties and phase replace levels and EMP")
		game.queue_free()
		await process_frame
		quit(1)
		return
	check(not game.has_method("start_level") and not game.has_method("activate_emp"), "levels and EMP APIs are removed")
	var remaining_lead: Array[float] = []
	for index in 3:
		arena(game, index)
		game.lead = game.DIFFICULTIES[index].cruise
		game.obstacles.append({"x": 110.0, "kind": "crate", "hit": false, "passed": false})
		game.simulate(1.0 / 60, false)
		remaining_lead.append(game.lead)
	check(remaining_lead[0] > remaining_lead[1] and remaining_lead[1] > remaining_lead[2], "harder difficulties leave less room for mistakes")
	arena(game, 1)
	game.phase_charges = 1
	check(game.activate_phase() and game.phase_timer == 5, "stored Phase charge activates for five seconds")
	check(game.phase_charges == 0 and not game.activate_phase(), "phase consumes a stored charge and rejects reuse")
	game.obstacles.append({"x": 115.0, "kind": "crate", "hit": false, "passed": false})
	var initial_drone: float = game.x - game.lead
	for frame in 60: game.simulate(1.0 / 60, false)
	check(game.stumble == 0 and game.phased_obstacles == 1, "active Phase passes through an obstacle without slowing")
	check(game.x - game.lead > initial_drone, "Phase does not freeze the drone")
	for frame in 245: game.simulate(1.0 / 60, false)
	check(game.phase_timer == 0, "Phase expires after five seconds")
	game.obstacles.append({"x": game.x + 10, "kind": "crate", "hit": false, "passed": false})
	game.simulate(1.0 / 60, false)
	check(game.stumble > 0, "new obstacles collide normally after Phase expires")
	arena(game, 1)
	game.phase_charges = 1
	game.activate_phase()
	game.bullets.append({"x": game.x - 20, "y": game.FLOOR - 45, "passed": false})
	for frame in 12: game.simulate(1.0 / 60, false)
	check(game.shot_hits == 0, "Phase also lets shots pass through the player")
	arena(game, 0)
	game.phase_charges = 1
	game.activate_phase()
	game.gaps.append(Vector2(100, 500))
	for frame in 60:
		if game.state == "dead": break
		game.simulate(1.0 / 60, false)
	check(game.state == "dead", "Phase keeps gaps dangerous")
	for index in 2:
		arena(game, index)
		for frame in 600: game.simulate(1.0 / 60, false)
		check(game.shots_fired == 0, "difficulty %d does not fire projectiles" % index)
	arena(game, 2)
	game.fire_cooldown = 0.01
	game.simulate(1.0 / 60, false)
	check(game.shot_warning > 0 and game.bullets.is_empty(), "Hunted gives a visible warning before firing")
	for frame in 90:
		game.simulate(1.0 / 60, false)
		if game.shots_fired > 0: break
	check(game.shots_fired == 1 and not game.bullets.is_empty(), "Hunted fires a real projectile after the warning")
	for frame in 30: game.simulate(1.0 / 60, false)
	check(game.shot_hits == 1, "standing in a shot costs lead")
	arena(game, 2)
	game.fire_cooldown = 100
	game.bullets.append({"x": game.x - 85, "y": game.FLOOR - 45, "passed": false})
	for frame in 35: game.simulate(1.0 / 60, true)
	check(game.shot_hits == 0 and game.shots_dodged == 1, "sliding avoids a high shot")
	arena(game, 2)
	game.fire_cooldown = 100
	game.bullets.append({"x": game.x - 85, "y": game.FLOOR - 13, "passed": false})
	game.jump_buffer = 0.14
	for frame in 35: game.simulate(1.0 / 60, false)
	check(game.shot_hits == 0 and game.shots_dodged == 1, "jumping avoids a low shot")
	arena(game, 2)
	game.fire_cooldown = 100
	game.bullets.append({"x": game.x - 85, "y": game.FLOOR - 13, "passed": false})
	for frame in 35: game.simulate(1.0 / 60, true)
	check(game.shot_hits == 1, "sliding does not dodge a low shot")
	arena(game, 2)
	game.shots_fired = 1
	# Exercise attack fairness in a technical stretch; recovery intentionally suppresses shots.
	game.x = 2500
	game.fire_cooldown = 0.01
	game.obstacles.append({"x": game.x + 365, "kind": "beam", "hit": false, "passed": false})
	game.simulate(1.0 / 60, false)
	check(game.shot_warning > 0 and not game.shot_low, "drone avoids forcing a low-shot jump into an overhead barrier")
	arena(game, 1)
	game.phase_charges = 1
	game.activate_phase()
	game.phase_timer = 0.01
	game.obstacles.append({"x": 110.0, "kind": "crate", "hit": false, "passed": false})
	for frame in 5: game.simulate(1.0 / 60, false)
	check(game.phase_timer == 0 and game.stumble == 0, "Phase expiry inside an obstacle does not cause an unfair materialization hit")
	game.start_run(0)
	game.extend_course(50000)
	check(game.pickups.size() > 0 and game.pickups.size() <= 5, "phase cells are rare rather than attached to every route")
	var separated := true
	for i in range(1, game.pickups.size()):
		if game.pickups[i].pos.x - game.pickups[i - 1].pos.x < 9000: separated = false
	check(separated, "phase spawn opportunities are at least 900 metres apart")
	game.phase_charges = 1
	game.restart_run()
	check(game.phase_charges == 0 and game.phase_timer == 0 and game.bullets.is_empty(), "restart resets phase and combat state")
	game.state = "menu"
	game.best_by_difficulty = {"easy": 0.0, "normal": 0.0, "hunted": 0.0}
	game.start_run(0)
	game.x = 5000
	game.start_run(2)
	game.x = 1000
	game.save_best()
	check(game.best_for(0) == 500 and game.best_for(2) == 100 and game.best_for(1) == 0, "difficulty records are separate and saved before switching")
	game.queue_free()
	await process_frame
	await process_frame
	print("COMBAT RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
