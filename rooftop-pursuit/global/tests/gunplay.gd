extends SceneTree

var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1
func arena(g) -> void:
	load("res://global/tests/empty_district.gd").open(g)
func run() -> void:
	var g = load("res://global/main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.set_physics_process(false)
	arena(g)
	g.lead = 0
	for i in 180: g.simulate(1.0 / 60, false)
	check(g.state == "running" and g.bullets.is_empty() and g.shot_warning == 0, "a story level has no pursuit, capture or trace gunfire")
	g.gunplay.targets.append({"x": g.x + 190, "y": g.y - 38, "warning": -1.0, "aim": 0.0})
	check(g.gunplay.fire() and not g.gunplay.fire(), "gun fires and enforces cooldown")
	for i in 20: g.simulate(1.0 / 60, false)
	check(g.gunplay.kills == 1 and g.gunplay.targets.is_empty(), "swept bullet destroys the drone")
	g.state = "paused"
	check(not g.gunplay.fire(), "paused gun cannot shoot")
	g.resume_run()
	var hp: int = g.district_course.strikes
	g.take_hit("TEST", 65, 0.2)
	g.take_hit("TEST", 65, 0.2)
	check(g.district_course.strikes == hp - 1, "damage invulnerability prevents duplicate health loss")
	g.entangled_time = 5
	g.gunplay.targets.append({"x": g.x + 5, "y": g.y - 38, "warning": -1.0, "aim": 0.0})
	g.simulate(0.01, false)
	check(g.district_course.strikes == hp - 1, "Entanglement protects against drone collision")
	arena(g)
	g.y -= 110
	g.grounded = false
	g.gunplay.add_target("scout", g.x + 400, g.FLOOR - 38, 0, true)
	g.gunplay.update(0.01, Rect2(g.x, 0, 1, 1), false)
	check(g.gunplay.targets[0].warning > 0 and g.gunplay.targets[0].aim == g.gunplay.targets[0].y, "a drone aims along its own barrel while the runner is in the air")
	arena(g)
	g.obstacles.append({"x": g.x + 15, "kind": "crate", "hit": false, "passed": false})
	g.simulate(0.01, false)
	check(g.district_course.strikes == 2, "an armed runner still has to dodge obstacles")
	arena(g)
	g.gunplay.targets.append({"x": g.x + 450, "y": g.y - 38, "warning": -1.0, "aim": 0.0})
	g.simulate(0.01, false)
	check(g.gunplay.targets[0].warning > 0, "incoming drones telegraph their fire")
	for i in 50: g.simulate(1.0 / 60, false)
	check(not g.gunplay.hostile_shots.is_empty(), "warning produces a forward hostile drone projectile")
	arena(g)
	g.gunplay.hostile_shots.append({"x": g.x + 40, "y": g.y - 38})
	for i in 8: g.simulate(1.0 / 60, false)
	check(g.district_course.strikes == 2, "hostile projectile damages standing runner")
	arena(g)
	g.gunplay.hostile_shots.append({"x": g.x + 40, "y": g.y - 38})
	for i in 8: g.simulate(1.0 / 60, true)
	check(g.district_course.strikes == 3, "sliding evades locked high drone shots")
	arena(g)
	for i in 1800:
		g.entangled_time = 2
		if i % 90 == 0: g.gunplay.add_target(["scout", "heavy"][i / 90 % 2], g.x + 850, g.y - 38)
		g.gunplay.fire()
		g.simulate(1.0 / 60, false)
	check(g.gunplay.targets.size() < 8 and g.gunplay.shots.size() < 12 and g.gunplay.hostile_shots.size() < 8 and g.gunplay.kills > 0, "a long armed run destroys drones and retires entities")
	arena(g)
	check(g.district_course.strikes == 3 and g.gunplay.kills == 0 and g.gunplay.shots.is_empty(), "a new level resets stumbles, kills and shots")
	for i in 3:
		g.district_course.hurt_time = 0
		g.take_hit("TEST", 65, 0.2)
	g.gunplay.targets.append({"x": g.x + 60, "y": g.y - 38, "warning": -1.0, "aim": 0.0})
	g.gunplay.shots.append({"x": g.x + 32, "y": g.y - 38})
	g.simulate(0.02, false)
	check(g.state == "story_result", "three unprotected hits end the level")
	check(g.gunplay.kills == 1 and g.progress.score == 0, "a drone still falls on the last frame, without a score")
	g.start_run(2)
	check(not g.combat_mode, "Run is never armed")
	g.queue_free()
	await process_frame
	await process_frame
	quit(0 if failures == 0 else 1)
