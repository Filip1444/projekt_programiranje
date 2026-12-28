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
	var game = load("res://global/app/main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.start_run(1)
	game.set_physics_process(false)
	game.state = "running"
	if "--capture" in OS.get_cmdline_user_args():
		game.x = 1230.0
		game.clock = 3.0
		game.queue_redraw()
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		var path := ProjectSettings.globalize_path("res://../DEBUG/artifacts/prototype.png")
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		check(root.get_texture().get_image().save_png(path) == OK, "save rendered screenshot")
	game.reset()
	game.state = "running"
	game.jump_buffer = 0.14
	game.simulate(1.0 / 60, false)
	check(game.y < game.FLOOR and game.vy < 0, "jump takes off")
	for i in 55: game.simulate(1.0 / 60, false)
	check(game.grounded, "jump lands on roof")
	game.reset()
	game.obstacles.assign([{"x": 1120.0, "kind": "beam", "hit": false, "passed": false}])
	game.x = 1122
	game.simulate(1.0 / 60, true)
	check(game.slide and game.stumble == 0, "slide clears overhead barrier")
	game.reset()
	var crate: Dictionary = game.obstacles.filter(func(o: Dictionary) -> bool: return o.kind == "crate")[0]
	# Isolate this collision: teleporting past earlier random hazards would
	# otherwise award clean-pass bonuses and distort the expected lead loss.
	game.obstacles.assign([crate])
	game.x = crate.x - 8
	game.simulate(1.0 / 60, false)
	check(game.stumble > 0 and game.lead < 220, "crate collision costs lead")
	game.reset()
	game.lead = 37
	game.simulate(1.0 / 60, false)
	check(game.state == "dead", "chaser captures player")
	game.reset()
	game.x = (game.gaps[0].x + game.gaps[0].y) * 0.5
	for i in 60:
		if game.state == "dead": break
		game.simulate(1.0 / 60, false)
	check(game.state == "dead", "missing gap ends run")
	game.reset()
	check(game.x == 100 and game.lead == game.DIFFICULTIES[game.difficulty].start and game.state == "ready", "restart resets run")
	game.state = "running"
	for frame in 3000:
		if game.state == "upgrade_select": game.director.choose_upgrade(game.director.offers[0])
		if game.state != "running": break
		var duck := false
		for obstacle in game.obstacles:
			var distance: float = obstacle.x - game.x
			if obstacle.kind == "crate" and distance > 80 and distance < 105 and game.grounded:
				game.jump_buffer = 0.14
			if obstacle.kind == "beam" and distance < 115 and distance > -110: duck = true
		for gap in game.gaps:
			var distance: float = gap.x - game.x
			if distance > 40 and distance < 65 and game.grounded: game.jump_buffer = 0.14
		game.simulate(1.0 / 60, duck)
	check(game.state == "running" and game.x > 16000, "endless route stays traversable (x=%.0f state=%s)" % [game.x, game.state])
	check(game.cleared > 10 and game.stumble == 0, "obstacles can be cleared without collision")
	print("SMOKE RESULT: %d failures" % failures)
	game.queue_free()
	await process_frame
	await process_frame
	quit(0 if failures == 0 else 1)
