extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func drive_upper(game, duration: float) -> void:
	for frame in int(duration * 60):
		if game.state == "upgrade_select": game.director.choose_upgrade(game.director.offers[0])
		if game.state != "running": break
		var duck := false
		for route in game.routes:
			if game.x > route.start + 12 and game.x < route.start + 36 and game.grounded and game.y > 500: game.jump_buffer = 0.14
			if game.x > route.start + 365 and game.x < route.start + 390 and game.grounded and game.y < 450: game.jump_buffer = 0.14
		for obstacle in game.obstacles:
			var d: float = obstacle.x - game.x
			if d > 80 and d < 105 and game.grounded and game.y > 500 and obstacle.kind == "crate": game.jump_buffer = 0.14
			if d < 115 and d > -110 and obstacle.kind == "beam": duck = true
		for gap in game.gaps:
			var d: float = gap.x - game.x
			if d > 40 and d < 65 and game.grounded and game.y > 500: game.jump_buffer = 0.14
		game.simulate(1.0 / 60, duck, true)

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	game.start_run(0)
	check(not game.routes.is_empty() and game.pickups.is_empty(), "raised routes remain but no free pickup spawns at the start")
	drive_upper(game, 150)
	check(game.state == "running" and game.x > 45000 and game.routes_taken > 0, "high routes remain traversable in long endless runs")
	check(game.progress.mastery.get("upper", false), "clean upper-route traversal awards permanent movement mastery")
	check(game.routes.size() < 8 and game.pickups.size() < 4, "old routes and rare cells are retired")
	game.start_run(0)
	var crate: Dictionary = game.obstacles[0]
	game.x = crate.x - 55
	game.jump_buffer = 0.14
	for frame in 30: game.simulate(1.0 / 60, false)
	check(game.vaults > 0 and not crate.hit, "nearby crate vault works")
	game.start_run(0)
	var route: Dictionary = game.routes[0]
	game.x = route.start + 65
	game.y = 470
	game.grounded = false
	game.vy = -100
	game.simulate(1.0 / 60, false, true)
	check(game.wallruns > 0 and game.vy < -300, "held jump wall-run still works")
	game.start_run(0)
	game.extend_course(20000)
	var cell: Dictionary = game.pickups[0]
	game.x = cell.pos.x - 6
	game.y = game.FLOOR - 124
	game.grounded = true
	game.simulate(1.0 / 60, false)
	check(game.phase_charges == 1 and cell.taken, "rare upper-route Phase cell is collected and stored")
	var passed := 0
	for attempt in 30:
		game.start_run(attempt % 2)
		drive_upper(game, 40)
		if game.state == "running" and game.x > 13000: passed += 1
	check(passed == 30, "30 random high-route endless segments remain playable")
	game.queue_free()
	await process_frame
	await process_frame
	print("ROUTES RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
