extends SceneTree

var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1
func arena(g) -> void:
	g.start_combat()
	g.obstacles.clear()
	g.gaps.clear()
	g.routes.clear()
	g.pickups.clear()
	g.course_cursor = 1e9
	g.gunplay.spawn_timer = 1000
func run() -> void:
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.set_physics_process(false)
	check(g.has_method("start_combat"), "separate combat mode exists")
	if not g.has_method("start_combat"):
		g.queue_free()
		await process_frame
		quit(1)
		return
	arena(g)
	g.lead = 0
	for i in 180: g.simulate(1.0 / 60, false)
	check(g.state == "running" and g.bullets.is_empty() and g.shot_warning == 0, "combat disables pursuit, capture, and trace gunfire")
	g.gunplay.targets.append({"x": g.x + 190, "y": g.y - 38, "warning": -1.0, "aim": 0.0})
	check(g.gunplay.fire() and not g.gunplay.fire(), "gun fires and enforces cooldown")
	for i in 20: g.simulate(1.0 / 60, false)
	check(g.gunplay.kills == 1 and g.gunplay.targets.is_empty() and g.progress.score >= 200, "swept bullet destroys drone and awards style")
	g.state = "paused"
	check(not g.gunplay.fire(), "paused gun cannot shoot")
	g.resume_run()
	var hp: int = g.gunplay.health
	g.take_hit("TEST", 65, 0.2)
	g.take_hit("TEST", 65, 0.2)
	check(g.gunplay.health == hp - 1, "damage invulnerability prevents duplicate health loss")
	g.phase_timer = 5
	g.gunplay.targets.append({"x": g.x + 5, "y": g.y - 38, "warning": -1.0, "aim": 0.0})
	g.simulate(0.01, false)
	check(g.gunplay.health == hp - 1, "Phase protects against combat drone collision")
	g.gunplay.kills = 6
	g.update_challenges()
	check(g.progress.challenges[2].done, "combat gets a drone destruction challenge")
	g.save_best()
	check(g.progress.best_scores.get("combat", 0) > 0, "combat has separate score records")
	arena(g)
	g.obstacles.append({"x": g.x + 15, "kind": "crate", "hit": false, "passed": false})
	g.simulate(0.01, false)
	check(g.gunplay.health == 2, "combat still requires dodging rooftop obstacles")
	arena(g)
	g.gunplay.targets.append({"x": g.x + 450, "y": g.y - 38, "warning": -1.0, "aim": 0.0})
	g.simulate(0.01, false)
	check(g.gunplay.targets[0].warning > 0, "incoming drones telegraph their fire")
	for i in 50: g.simulate(1.0 / 60, false)
	check(not g.gunplay.hostile_shots.is_empty(), "warning produces a forward hostile drone projectile")
	arena(g)
	g.gunplay.hostile_shots.append({"x": g.x + 40, "y": g.y - 38})
	for i in 8: g.simulate(1.0 / 60, false)
	check(g.gunplay.health == 2, "hostile projectile damages standing runner")
	arena(g)
	g.gunplay.hostile_shots.append({"x": g.x + 40, "y": g.y - 38})
	for i in 8: g.simulate(1.0 / 60, true)
	check(g.gunplay.health == 3, "sliding evades locked high drone shots")
	arena(g)
	g.gunplay.spawn_timer = 1.8
	for i in 1800:
		g.phase_timer = 2
		g.gunplay.fire()
		g.simulate(1.0 / 60, false)
	check(g.gunplay.targets.size() < 8 and g.gunplay.shots.size() < 12 and g.gunplay.hostile_shots.size() < 8 and g.gunplay.kills > 0, "long combat run spawns destructible drones and retires entities")
	arena(g)
	check(g.gunplay.health == 3 and g.gunplay.kills == 0 and g.gunplay.shots.is_empty(), "restart resets combat health, kills and shots")
	g.progress.best_scores.combat = 0
	for i in 3:
		g.gunplay.hurt_timer = 0
		g.take_hit("TEST", 65, 0.2)
	g.gunplay.targets.append({"x": g.x + 60, "y": g.y - 38, "warning": -1.0, "aim": 0.0})
	g.gunplay.shots.append({"x": g.x + 32, "y": g.y - 38})
	g.simulate(0.02, false)
	check(g.state == "dead", "three unprotected hits end combat run")
	check(g.gunplay.kills == 1 and g.progress.best_scores.combat == int(g.progress.score), "fatal frame finalizes score after simultaneous drone kill")
	g.start_run(2)
	check(not g.combat_mode, "pursuit selection leaves combat mode")
	g.queue_free()
	await process_frame
	await process_frame
	quit(0 if failures == 0 else 1)
