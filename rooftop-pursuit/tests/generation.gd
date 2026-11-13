extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.set_physics_process(false)
	var layouts := {}
	for i in 12:
		game.reset()
		layouts[str(game.gaps) + str(game.obstacles)] = true
	if layouts.size() != 12:
		push_error("FAIL: each new run must generate a fresh course; got %d distinct layouts from 12 runs" % layouts.size())
		quit(1)
		return
	print("PASS: 12 new runs generate 12 distinct courses")
	var before := str(game.gaps) + str(game.obstacles)
	var restart := InputEventKey.new()
	restart.pressed = true
	restart.keycode = KEY_R
	game._unhandled_key_input(restart)
	if game.state != "running" or before == str(game.gaps) + str(game.obstacles):
		push_error("FAIL: R must start a new run with a newly generated course")
		quit(1)
		return
	print("PASS: R starts a new run and regenerates the course")
	# Play real courses, rather than merely checking generator coordinates.
	for i in 100:
		game.start_run(i % 2)
		var clean := true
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
			if game.stumble > 0: clean = false
		if game.state != "running" or game.x < 16000 or not clean:
			push_error("FAIL: generated course %d not cleanly traversable at x=%.0f (%s)" % [i, game.x, game.state])
			quit(1)
			return
	print("PASS: 100 random endless segments traversed without hitting an obstacle")
	game.queue_free()
	await process_frame
	await process_frame
	quit(0)
