extends SceneTree

var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1
func arena(g) -> void:
	load("res://../DEBUG/tests/global/empty_district.gd").open(g)
## One blast at drones [distance, height off the roof, kind]. Which are left, by what they can still take.
func blast(g, drones: Array, chapter: int = 3) -> Array:
	load("res://../DEBUG/tests/global/empty_district.gd").open(g, chapter)
	for drone in drones: g.gunplay.add_target(drone[2], g.x + drone[0], g.FLOOR - drone[1], 99, true)
	g.gunplay.fire()
	var left := {}
	for i in 40:
		g.gunplay.update(1.0 / 60, Rect2(g.x, 0, 1, 1), true)
	for target in g.gunplay.targets: left[target.id] = target.hp
	return range(drones.size()).map(func(k: int) -> int: return left.get(k, 0))

## Cinder's gun: fewer shells, wider and stronger up close.
func shotgun(g) -> void:
	check(blast(g, [[200, 38, "heavy"]], 5) == [2] and g.gunplay.magazine == 6, "a pistol round takes one of a heavy drone's three")
	arena(g)
	check(g.gunplay.shotgun() and g.gunplay.ammo == 4 and g.gunplay.magazine == 4, "Cinder carries four shells")
	check(g.gunplay.fire() and g.gunplay.cooldown > 0.4, "and needs longer between them")
	check(blast(g, [[200, 38, "heavy"]]) == [0], "up close one blast is enough for a heavy drone")
	check(blast(g, [[480, 38, "heavy"]]) == [1] and blast(g, [[650, 38, "heavy"]]) == [2], "further away it loses its force")
	check(blast(g, [[740, 38, "scout"]]) == [1] and g.gunplay.shots.is_empty() and blast(g, [[740, 38, "scout"]], 5) == [0], "and beyond its range there is nothing left of it, while a pistol round flies on")
	check(blast(g, [[180, 38, "scout"], [240, 38, "scout"], [300, 38, "scout"], [330, 38, "scout"]]) == [0, 0, 0, 1], "it goes through three small ones, not four")
	check(blast(g, [[300, 74, "scout"]]) == [0] and blast(g, [[60, 74, "scout"]]) == [1], "it spreads, so near misses count only at a distance")
	check(blast(g, [[200, 38, "shield"], [260, 38, "scout"]]) == [1, 1], "a shield still stops all of it")

func run() -> void:
	var g = load("res://global/app/main.tscn").instantiate()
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
	shotgun(g)
	g.start_run(2)
	check(not g.combat_mode, "Run is never armed")
	g.queue_free()
	await process_frame
	await process_frame
	quit(0 if failures == 0 else 1)
