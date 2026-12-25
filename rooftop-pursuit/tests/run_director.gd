extends SceneTree

var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func run() -> void:
	var g = load("res://main.tscn").instantiate()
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
	check(g.state == "upgrade_select" and g.director.offers.size() == 2, "district transition offers two run upgrades")
	var before: float = g.x
	var timer: float = g.entangled_time
	g.simulate(1, false)
	check(g.x == before and g.entangled_time == timer, "upgrade choice freezes all simulation timers")
	var id: String = g.director.offers[0]
	check(not g.director.choose_upgrade("invalid") and g.state == "upgrade_select", "unoffered upgrade cannot be selected")
	check(g.director.choose_upgrade(id) and g.state == "running" and g.director.has_upgrade(id), "offered upgrade resumes the run")
	check(not g.director.choose_upgrade(id), "upgrade cannot be collected twice")
	g.director.upgrades.assign(["flow", "vault", "recovery", "dodge"])
	g.x = 24101
	g.director.update(0.01)
	check(g.state == "running", "full build continues district transitions without an empty choice")
	g.award_style("TEST", 100)
	check(g.progress.combo_time == 8, "Flow upgrade extends the combo window")
	var slowed: Array[float] = []
	for upgrades in [[], ["footing"]]:
		g.director.upgrades.assign(upgrades)
		g.stumble = 0
		g.take_hit("TEST", 0, 0.5)
		slowed.append(g.stumble)
	check(slowed[1] < slowed[0] * 0.7, "Sure Footing shortens a stumble")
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
	check(g.next_milestone() > 0, "run has a concrete next personal milestone")
	g.award_style("CLEAN", 100)
	g.take_hit("OBSTACLE HIT", 20, 0.1)
	check(g.last_break_reason == "OBSTACLE HIT", "results remember the combo-breaking action")
	var phases := {}
	for position in [100.0, 2500.0, 7500.0, 11000.0]: phases[g.director.phase_name(position)] = true
	check(phases.size() == 3, "district has recovery, technical and pressure rhythms")
	var useful := true
	for seed_value in 20:
		g.start_run(seed_value % 2)
		for district in range(1, 5):
			g.x = 100 + district * g.director.LENGTH + 1
			g.director.update(0)
			useful = useful and g.state == "upgrade_select" and g.director.offers.size() == 2 and "dodge" not in g.director.offers
			if g.director.offers.is_empty(): break
			g.director.choose_upgrade(g.director.offers[0])
		useful = useful and g.director.upgrades.size() == 4
	check(useful, "Easy and Normal always offer useful choices through all four upgrade slots")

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
