extends SceneTree

# generation_normal.gd runs the same checks at the next difficulty in parallel.
var run_difficulty := 0

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://global/app/main.tscn").instantiate()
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
	# These seeds used to change when the runner was a few pixels out of step.
	for seed_value in [609763, 7919, 15838]:
		var courses := {}
		for start in [100.0, 101.4, 102.9, 104.3]:
			game.difficulty = 1
			game.reset(seed_value)
			var heights := ""
			var at_x: float = start
			while at_x < 36000.0:
				var known: int = game.routes.size()
				game.extend_course(at_x + 3500.0)
				for index in range(known, game.routes.size()): heights += str([game.routes[index].start, game.routes[index].h1, game.routes[index].h2])
				game.routes = game.routes.filter(func(route: Dictionary) -> bool: return route.end > at_x - 1200)
				at_x += 5.75
			courses[heights + str(game.course_cursor)] = true
		if courses.size() != 1:
			push_error("FAIL: seed %d built %d different courses" % [seed_value, courses.size()])
			quit(1)
			return
	print("PASS: a seed builds one course regardless of the runner's exact position")
	# Play real courses, rather than merely checking generator coordinates.
	for i in 50:
		game.start_run(run_difficulty)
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
			if game.stumble > 0 or game.director.saves > 0: clean = false
		if game.state != "running" or game.x < 16000 or not clean:
			push_error("FAIL: generated course %d not cleanly traversable at x=%.0f (%s)" % [i, game.x, game.state])
			quit(1)
			return
	print("PASS: 50 random endless segments traversed at difficulty %d without hitting an obstacle" % run_difficulty)
	game.queue_free()
	await process_frame
	await process_frame
	quit(0)
