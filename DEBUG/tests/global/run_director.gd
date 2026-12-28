extends SceneTree

var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func run() -> void:
	var g = load("res://global/app/main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.motion_enabled = false
	g.set_physics_process(false)
	if g.get("director") == null:
		check(false, "runs have a district director")
		g.queue_free()
		await process_frame
		quit(1)
		return
	g.start_run(1)
	var seed_value: int = g.course_seed
	g.extend_course(50000)
	var original := str(g.obstacles) + str(g.gaps) + str(g.routes)
	for i in 80: g.course_random.randf()
	g.director.upgrades.append("flow")
	g.retry_route()
	g.extend_course(50000)
	check(g.course_seed == seed_value and original == str(g.obstacles) + str(g.gaps) + str(g.routes), "retry regenerates identical long terrain despite consumed RNG")
	check(g.director.upgrades.is_empty() and g.progress.score == 0, "retry resets upgrades and runtime score")
	g.entangled_time = 3
	g.x = 12101
	g.director.update(0.01)
	check(g.state == "upgrade_select" and g.director.offers.size() == 3, "district transition offers three run upgrades")
	var before: float = g.x
	var timer: float = g.entangled_time
	g.simulate(1, false)
	check(g.x == before and g.entangled_time == timer, "upgrade choice freezes all simulation timers")
	var id: String = g.director.offers[0]
	check(not g.director.choose_upgrade("invalid") and g.state == "upgrade_select", "unoffered upgrade cannot be selected")
	check(g.director.choose_upgrade(id) and g.state == "running" and g.director.has_upgrade(id), "offered upgrade resumes the run")
	check(not g.director.choose_upgrade(id), "upgrade cannot be collected twice")
	g.director.upgrades.assign(["jump", "shield", "line", "breaker", "magnet", "flow", "recovery", "stunt"])
	g.x = 24101
	g.director.update(0.01)
	check(g.state == "running", "full build continues district transitions without an empty choice")
	upgrade_checks(g)
	g.start_run(2)
	check(g.director.upgrades.is_empty(), "fresh run removes temporary power")
	g.state = "dead"
	g.x = 12101
	g.director.update(1)
	check(g.state == "dead", "fatal runs never open a district choice")
	gameplay_checks(g)
	attack_checks(g)
	g.queue_free()
	await process_frame
	await process_frame
	print("RUN DIRECTOR RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func gameplay_checks(g) -> void:
	g.start_run(0)
	g.award_style("CLEAN", 100)
	g.take_hit("OBSTACLE HIT", 20, 0.1)
	check(g.last_break_reason == "OBSTACLE HIT", "results remember the combo-breaking action")
	var phases := {}
	for position in [100.0, 2500.0, 7500.0, 11000.0]: phases[g.director.phase_name(position)] = true
	check(phases.size() == 3, "district has recovery, technical and pressure rhythms")
	var useful := true
	for seed_value in 20:
		g.start_run(seed_value % 2)
		for district in range(1, 8):
			g.x = 100 + district * g.director.LENGTH + 1
			g.director.update(0)
			useful = useful and g.state == "upgrade_select" and g.director.offers.size() == mini(3, 9 - district) and "dodge" not in g.director.offers
			if g.director.offers.is_empty(): break
			g.director.choose_upgrade(g.director.offers[0])
		useful = useful and g.director.upgrades.size() == 7
	check(useful, "Easy and Normal always offer useful choices in every district until one upgrade is left")

## An empty roof with these upgrades installed.
func roof(g, upgrades: Array) -> void:
	g.start_run(1)
	g.obstacles.clear()
	g.gaps.clear()
	g.routes.clear()
	g.parkour.clear()
	g.grapple.clear()
	g.course_cursor = 1e9
	g.x = 1000
	g.lead = 150
	g.director.upgrades.assign(upgrades)
	g.director.recharge()

func step(g, frames: int, slide: bool = false) -> void:
	for frame in frames: g.simulate(1.0 / 60, slide)

func upgrade_checks(g) -> void:
	var heights: Array[float] = []
	for upgrades in [[], ["jump"]]:
		roof(g, upgrades)
		var top: float = g.y
		for press in 3:
			g.jump_buffer = 0.14
			for frame in 15:
				step(g, 1)
				top = minf(top, g.y)
		heights.append(g.FLOOR - top)
	check(heights[1] > heights[0] + 80 and heights[1] < 300, "Double Jump gives one extra jump in the air, not two (%.0f, %.0f)" % heights)
	step(g, 90)
	check(g.grounded and g.director.air_ready, "landing brings the extra jump back")
	roof(g, ["jump"])
	g.y = g.FLOOR - 20
	g.vy = 400
	g.grounded = false
	g.grace = 0
	g.jump_buffer = 0.14
	step(g, 1)
	check(g.director.air_ready and g.vy > 0, "a jump pressed just before landing waits for the roof")

	roof(g, ["shield"])
	g.take_hit("TEST", 50, 0.5)
	check(g.stumble == 0 and g.lead == 150, "Shield blocks a hit completely")
	g.take_hit("TEST", 50, 0.5)
	check(g.stumble > 0 and g.lead == 100, "Shield is used up by one hit")

	roof(g, ["line"])
	g.gaps.append(Vector2(1000, 1180))
	for frame in 90:
		if g.director.saves > 0: break
		step(g, 1)
	check(g.director.saves == 1 and g.y < g.FLOOR, "Lifeline pulls the runner out of a fall")
	step(g, 60)
	check(g.state == "running" and g.grounded and g.y == g.FLOOR, "a rescued runner lands past the gap")
	g.gaps.append(Vector2(g.x, g.x + 400))
	step(g, 90)
	check(g.state == "dead", "Lifeline saves only one fall in a district")
	roof(g, ["shield", "line", "breaker", "magnet", "flow", "recovery", "stunt"])
	g.director.shield_ready = false
	g.director.line_ready = false
	g.x = 12101
	g.director.update(0)
	check(g.director.shield_ready and g.director.line_ready, "a new district recharges Shield and Lifeline")

	for upgrades in [[], ["breaker"]]:
		roof(g, upgrades)
		g.obstacles.append({"x": 1100.0, "kind": "crate", "hit": false, "passed": false})
		step(g, 40, true)
		var smashed: bool = g.obstacles[0].get("smashed", false)
		check(smashed == (upgrades.size() == 1) and (g.last_break_reason == "CLEAN RUN") == smashed, "sliding into a crate %s" % ("smashes it with Breaker" if smashed else "still hurts without Breaker"))

	for upgrades in [[], ["magnet"]]:
		roof(g, upgrades)
		g.signals.reset()
		g.signals._add_group("test", [Vector2(1200, g.FLOOR - 200), Vector2(1240, g.FLOOR - 200)])
		step(g, 60)
		check(g.signals.collected == upgrades.size() * 2 and g.signals.completed == upgrades.size(), "%d signals out of reach are collected with %s" % [g.signals.collected, upgrades])

	roof(g, ["flow"])
	for move in 40: g.award_style("TEST", 100)
	check(g.progress.combo_time == 9 and g.progress.multiplier() == 8, "Overflow lasts longer and climbs to x8")
	roof(g, [])
	for move in 40: g.award_style("TEST", 100)
	check(g.progress.combo_time == 6 and g.progress.multiplier() == 5, "Flow stops at x5 without Overflow")
	var earned: Array[float] = []
	for upgrades in [[], ["stunt"]]:
		roof(g, upgrades)
		g.award_style("VAULT", 85)
		earned.append(g.progress.score)
	check(earned[1] == earned[0] * 3, "Showoff triples a vault")
	var pushed: Array[float] = []
	for upgrades in [[], ["recovery"]]:
		roof(g, upgrades)
		g.reward_flow()
		pushed.append(g.lead - 150)
	check(pushed[1] == pushed[0] * 2, "Second Wind doubles the lead from a clean move")
	roof(g, ["dodge"])
	g.director.slow_time()
	g.advance_run(1.0 / 60, false)
	check(g.tempo < 0.6, "Slow Motion slows time after a near miss")
	for frame in 60: g.advance_run(1.0 / 60, false)
	check(g.tempo >= 1.0, "Slow Motion ends within a second")

func attack_checks(g) -> void:
	g.start_run(2)
	g.obstacles.clear()
	g.gaps.clear()
	g.routes.clear()
	g.course_cursor = 1e9
	g.x = 7500
	g.entangled_time = 20
	g.fire_cooldown = 0.01
	for frame in 600: g.simulate(1.0 / 60, false)
	check(g.shots_fired == 3 and g.director.phase_name() == "RECOVERY", "Hunted pressure fires a finite three-shot sweep followed by recovery")
	var fired: int = g.shots_fired
	for frame in 60: g.simulate(1.0 / 60, false)
	check(g.shots_fired == fired, "recovery stops new pursuit attacks")
