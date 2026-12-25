extends SceneTree

const STEP := 1.0 / 60.0
var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, words: String) -> void:
	if ok: print("PASS: " + words)
	else:
		push_error("FAIL: " + words)
		failures += 1

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.set_physics_process(false)
	var parkour = game.get("parkour")
	check(parkour != null, "authored parkour is available through the normal runner")
	if parkour != null:
		test_drills(game)
		test_panel(game)
		test_fork(game)
		test_rail_notice(game)
		test_seed(game)
		if DisplayServer.get_name() != "headless": await capture(game)
	game.queue_free()
	await process_frame
	await process_frame
	quit(0 if failures == 0 else 1)

func test_drills(game) -> void:
	for id in ["billboard", "panel", "crane"]:
		game.start_practice(id)
		var crane_carried := false
		var jumped_from_crane := false
		for frame in 1100:
			if game.state != "running": break
			var duck := false
			for obstacle in game.obstacles:
				if obstacle.x - game.x < 130 and obstacle.x - game.x > -120: duck = true
			if id == "crane":
				for crane in game.parkour.cranes:
					if game.grounded and ((game.x > crane.x + 55 and game.x < crane.x + 70 and game.y > 500) or (game.x > crane.x + 330 and game.x < crane.x + 345 and game.y < 480)):
						game.jump_buffer = 0.14
			var on_crane: bool = not game.parkour.rider.is_empty() and game.grounded
			var old_y: float = game.y
			game.simulate(STEP, duck, id == "crane")
			if on_crane and game.grounded and game.y < old_y: crane_carried = true
			if on_crane and not game.grounded and game.vy < 0: jumped_from_crane = true
		check(game.state == "practice_result" and game.practice.success, id + " drill completes all three repetitions through the runner")
		if id == "crane": check(crane_carried and jumped_from_crane, "crane elevates a grounded rider and permits a jump from its deck")
	game.start_practice("billboard")
	game.x = 898.0
	game.simulate(STEP, false)
	check(game.state == "practice_result" and not game.practice.success, "standing under the billboard fails the drill")

func test_panel(game) -> void:
	game.start_practice("panel")
	game.x = 905
	game.stumble = 3
	game.simulate(STEP, false)
	game.phase_charges = 1
	game.activate_phase()
	game.state = "paused"
	for frame in 50: game.simulate(STEP, false)
	check(game.grounded and game.has_roof(game.x), "paused panel retains floor support")
	game.state = "running"
	for frame in 50: game.simulate(STEP, false)
	check(not game.has_roof(920) and game.y > game.FLOOR, "a lingering runner falls through the opened panel even while phased")
	game.restart_run()
	check(game.has_roof(920) and game.grounded, "retry restores the panel and initial motion state")

func test_seed(game) -> void:
	game.start_run(1)
	game.reset(332211)
	game.extend_course(50000)
	var signature: String = str(game.terrain_patterns) + str(game.parkour.panels) + str(game.parkour.cranes) + str(game.parkour.forks)
	check(not game.parkour.panels.is_empty() and not game.parkour.cranes.is_empty() and not game.parkour.forks.is_empty(), "seeded routes contain authored foundry, skybridge and fork patterns")
	game.reset(332211)
	game.extend_course(50000)
	check(signature == str(game.terrain_patterns) + str(game.parkour.panels) + str(game.parkour.cranes) + str(game.parkour.forks), "same seed rebuilds the exact pristine setpieces")
	game.x = 48000.0
	game.simulate(STEP, false)
	check(game.parkour.panels.size() + game.parkour.cranes.size() + game.parkour.forks.size() < 7, "parkour objects retire behind the runner")

func test_rail_notice(game) -> void:
	for held in [0, 1]:
		game.start_run(1)
		game.parkour.clear()
		game.parkour.add_fork(1000.0)
		var fork: Dictionary = game.parkour.forks[0]
		fork.touched = true
		fork.timer = 0.1
		game.phase_charges = held
		game.x = 1650.0
		game.y = 250.0
		game.vy = -300.0
		game.grounded = false
		game.notice = ""
		game.parkour.update(0.016, 1645.0)
		check(fork.scored and game.phase_charges == 1 and (game.notice == "PHASE +1") == (held == 0),
			"rail exit announces Phase only when a cell is granted (%d held)" % held)

func test_fork(game) -> void:
	for lane in ["ground", "upper", "rail", "missed rail"]:
		game.start_run(0)
		game.obstacles.clear()
		game.gaps.clear()
		game.routes.clear()
		game.pickups.clear()
		game.course_cursor = 1e9
		game.next_phase_spawn = 1e9
		game.parkour.clear()
		game.parkour.add_fork(700)
		var walked_off_rail := false
		var accelerated := false
		for frame in 340:
			if game.state != "running": break
			if lane != "ground" and game.grounded:
				if game.x > 715 and game.x < 735 and game.y > 500: game.jump_buffer = 0.14
				if lane == "upper" and game.x > 1070 and game.x < 1080: game.jump_buffer = 0.14
				if lane in ["rail", "missed rail"] and game.x > 1118 and game.x < 1128: game.jump_buffer = 0.14
				if lane == "rail" and game.x > 1340 and game.x < 1355 and game.y < 310: game.jump_buffer = 0.14
			var old_x: float = game.x
			game.simulate(STEP, false, lane != "ground", true)
			if game.x - old_x > game.SPEED * STEP * 1.1: accelerated = true
			if game.stumble > 0: walked_off_rail = true
		var fork: Dictionary = game.parkour.forks[0]
		if lane == "ground": check(game.state == "running" and game.routes_taken == 0 and not walked_off_rail, "ground walkthrough is clear and requires no jump")
		if lane == "upper": check(game.routes[0].upper_exit and not fork.touched and not walked_off_rail, "early jump reaches the upper route without touching the rail")
		if lane == "rail": check(fork.scored and game.phase_charges == 1 and accelerated and not walked_off_rail, "late jump followed by an immediate dismount earns a speed burst and Phase")
		if lane == "missed rail": check(fork.touched and not fork.scored and walked_off_rail, "walking off the energized rail causes a penalty without rewarding Phase")

func screenshot(game, filename: String) -> void:
	game.queue_redraw()
	await create_timer(0.35).timeout
	await process_frame
	await RenderingServer.frame_post_draw
	var path := ProjectSettings.globalize_path("res://../artifacts/parkour-" + filename + ".png")
	check(root.get_texture().get_image().save_png(path) == OK, "capture " + filename)

func capture(game) -> void:
	game.show_practice_menu()
	await screenshot(game, "drills")
	for id in ["billboard", "panel", "crane"]:
		game.start_practice(id)
		game.x = 690
		await screenshot(game, id)
	game.start_run(0)
	game.obstacles.clear()
	game.gaps.clear()
	game.routes.clear()
	game.pickups.clear()
	game.parkour.clear()
	game.parkour.add_fork(700)
	game.x = 550
	await screenshot(game, "fork")
