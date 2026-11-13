extends SceneTree

var failures := 0

func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func centre(game) -> Vector2:
	return Vector2(game.x, game.y - (12.5 if game.slide else 32.5))

func run() -> void:
	if not ResourceLoader.exists("res://signal_trails.gd"):
		check(false, "signal trail module exists")
		quit(1)
		return
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.set_physics_process(false)
	game.start_run(0)
	game.routes.clear()
	game.gaps.assign([Vector2(1000, 1180)])
	game.x = 100
	game.y = game.FLOOR
	var signals = load("res://signal_trails.gd").new(game)
	var rng_state: int = game.course_random.state
	signals.update(centre(game))
	check(signals.tokens.size() == 3, "one viable ordinary gap has a three-token arc")
	check(game.course_random.state == rng_state, "placement consumes no terrain random values")
	var positions: Array = signals.tokens.map(func(t): return t.pos)
	signals.reset()
	signals.update(centre(game))
	check(signals.tokens.map(func(t): return t.pos) == positions, "retry reproduces the exact seeded geometry marks")
	game.progress.reset_run(123, 0)
	game.slide = false
	for pos in positions:
		game.x = pos.x + 35
		game.y = pos.y + 32.5
		signals.update(Vector2(pos.x - 35, pos.y))
		if signals.collected == 1:
			check(game.progress.feedback.contains("SIGNAL") and game.progress.feedback_time > 0, "individual pickup provides visible score feedback")
	check(signals.collected == 3 and signals.completed == 1 and signals.streak == 1, "swept airborne pickup completes a whole group")
	check(game.progress.combo == 1 and game.progress.score == 225, "tokens award 25 direct score and exactly one 150-point Flow action")
	signals.update(centre(game))
	check(game.progress.score == 225, "collected tokens cannot reward again")
	game.gaps.append(Vector2(1500, 1680))
	game.x = 1300
	game.y = game.FLOOR
	signals.update(centre(game))
	game.x = 1800
	signals.update(Vector2(1800, 487.5))
	check(signals.streak == 0 and signals.completed == 1, "missing a group breaks only trail streak")
	game.gaps.clear()
	game.routes.assign([{"start": 2000.0, "end": 3100.0, "h1": 124.0, "h2": 104.0}])
	game.x = 1900
	signals.update(centre(game))
	var upper: Array = signals.tokens.filter(func(t): return t.pos.x >= 2000)
	check(upper.size() == 6 and upper[0].pos.y < 396 and upper[3].pos.y < 416, "both upper platforms offer reachable marks above their surface")
	# A sliding body must not collect a mark above its real collision height.
	signals.reset()
	game.routes.clear()
	game.gaps.assign([Vector2(1000, 1180)])
	game.x = 100
	game.slide = true
	game.y = game.FLOOR
	signals.update(centre(game))
	var target: Vector2 = signals.tokens[0].pos
	game.x = target.x + 35
	game.y = target.y + 45
	signals.update(Vector2(target.x - 35, game.y - 12.5))
	check(signals.collected == 0, "sliding sweep uses the short body, not a standing-height sweep")
	game.y = target.y + 12.5
	signals.update(Vector2(target.x - 35, target.y))
	check(signals.collected == 1, "sliding body sweeps can collect low marks")
	game.state = "paused"
	var before: int = signals.collected
	game.x = 1180
	game.y = positions[2].y + 12.5
	signals.update(positions[2])
	check(signals.collected == before, "paused state cannot collect")
	game.state = "running"
	if game.get("practice") != null:
		game.practice.active = true
		signals.reset()
		signals.update(centre(game))
		check(signals.tokens.is_empty(), "practice generates no rewards or collectible marks")
		game.practice.active = false
	game.slide = false
	game.y = game.FLOOR
	for chunk in 250:
		game.x = 3000 + chunk * 1500
		game.gaps.assign([Vector2(game.x + 300, game.x + 480)])
		game.routes.clear()
		signals.update(centre(game))
	check(signals.tokens.size() <= 9 and signals.seen_ids.size() <= 3, "long runs retire token and identity memory")
	# A stale geometry record cannot resurrect a retired group behind the runner.
	game.gaps.append(Vector2(1000, 1180))
	signals.update(centre(game))
	check(signals.tokens.size() <= 9, "stale retired geometry does not regenerate old groups")
	# Verify the designed arc with real runner movement and collision resolution.
	game.reset(24680)
	game.state = "running"
	game.obstacles.clear()
	game.pickups.clear()
	game.routes.clear()
	game.gaps.assign([Vector2(1000, 1180)])
	game.course_cursor = 1000000
	game.x = 960
	game.y = game.FLOOR
	game.vy = 0
	game.grounded = true
	game.slide = false
	game.lead = 10000
	game.jump_buffer = 0.14
	signals.reset()
	for frame in 100:
		var previous := centre(game)
		game.simulate(1.0 / 120.0, false)
		signals.update(previous)
	check(signals.collected == 3 and signals.completed == 1 and game.state == "running", "real physics can collect the full ordinary gap arc and survive")
	# The actual deterministic course supplies sparse marks across both lanes.
	game.reset(24680)
	game.state = "running"
	signals.reset()
	rng_state = game.course_random.state
	signals.update(centre(game))
	var course_marks: Array = signals.tokens.map(func(t): return t.pos)
	check(course_marks.size() >= 6 and course_marks.size() <= 60, "real generated course has bounded useful trail density")
	check(game.course_random.state == rng_state, "real course generation state remains untouched")
	game.reset(24680)
	game.state = "running"
	signals.reset()
	signals.update(centre(game))
	check(signals.tokens.map(func(t): return t.pos) == course_marks, "real seeded retry reproduces every mark")
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
