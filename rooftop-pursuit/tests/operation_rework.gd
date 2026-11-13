extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func shoot(g, item: Dictionary) -> void:
	var shot := {"x": float(item.x) + 10, "y": g.FLOOR - 38}
	g.campaign.course.hit_shot(shot, Rect2(float(item.x) - 40, g.FLOOR - 42, 68, 8))

func run() -> void:
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.motion_enabled = false
	g.set_physics_process(false)
	g.campaign.start()
	var course = g.campaign.course
	var layout := var_to_str([g.obstacles, g.routes, g.gaps, course.hazards, course.objectives])
	check(g.combat_mode and g.gunplay.health == 3 and course.objectives.size() == 3, "Signal Ward equips blaster and three uplinks")
	check(g.routes.size() == 3 and g.gaps.size() == 3 and course.hazards.size() == 6, "authored rooftop and street lanes have real gaps and machinery")
	var first: Dictionary = course.objectives[0]
	var lower: Vector2 = course.objective_pos(first)
	g.x = lower.x
	g.y = g.FLOOR
	g.campaign.update(0.01, lower - Vector2(60, 0))
	check(first.done and course.completed == 1, "street lane links uplink")
	var second: Dictionary = course.objectives[1]
	var upper: Vector2 = course.objective_pos(second, true)
	g.x = upper.x
	g.y = upper.y + 32
	g.campaign.update(0.01, upper - Vector2(60, 0))
	check(second.done and course.completed == 2, "upper rooftop lane links alternate uplink")
	var score: float = g.progress.score
	g.campaign.update(0.01, upper)
	check(course.completed == 2 and g.progress.score == score, "repeated objective crossings cannot farm score or progress")
	var clock: float = course.elapsed
	g.state = "paused"
	g.campaign.update(5, upper)
	check(course.elapsed == clock, "pause freezes machinery phase and objectives")
	g.campaign.retry()
	check(var_to_str([g.obstacles, g.routes, g.gaps, course.hazards, course.objectives]) == layout, "retry restores identical authored course and fresh objective state")
	# Reach Foundry through the real checkpoint/build transition.
	for item in course.objectives: course.complete(item)
	g.x = 12101
	g.campaign.update(0.01, Vector2(12090, 488))
	g.campaign.choose_upgrade(g.campaign.offers[0])
	check(course.objectives.all(func(item): return item.kind == "power"), "Foundry changes objective to shootable power units")
	var power: Dictionary = course.objectives[0]
	shoot(g, power)
	check(power.hp == 1 and not power.done, "power unit absorbs first swept bullet")
	shoot(g, power)
	check(power.done and course.completed == 1, "second bullet destroys power unit")
	check(not course.active_hazard(course.hazards[0]) and not course.active_hazard(course.hazards[1]), "power cut disables linked crusher and laser")
	var crusher: Dictionary = course.hazards[2]
	course.elapsed = 2.5 - float(crusher.offset)
	g.x = crusher.x + 10
	g.y = g.FLOOR
	g.gunplay.hurt_timer = 0
	var health: int = g.gunplay.health
	course.update(0, Rect2(g.x - 13, g.FLOOR - 25, 26, 25), false, Vector2(g.x, g.y - 32))
	check(g.gunplay.health == health, "active crusher leaves a physically safe crouch lane")
	course.update(0, Rect2(g.x - 13, g.FLOOR - 65, 26, 65), false, Vector2(g.x, g.y - 32))
	check(g.gunplay.health == health - 1 and crusher.hit, "standing in active crusher causes one armor hit")
	for item in course.objectives: course.complete(item)
	g.x = 12101
	g.campaign.update(0.01, Vector2(12090, 488))
	g.campaign.choose_upgrade(g.campaign.offers[0])
	check(course.objectives.filter(func(item): return item.kind == "key").size() == 2 and course.objectives.filter(func(item): return item.kind == "sentry").size() == 2, "Skybridge mixes compulsory upper keys with shootable sentries")
	check(course.objectives.filter(func(item): return item.kind == "key").all(func(item): return item.upper), "bridge keys require reachable upper platforms")
	course.build_stage(1)
	g.x = 1000
	g.y = g.FLOOR
	g.gunplay.targets.append({"x": 3200.0, "y": 482.0, "kind": "heavy", "hp": 3, "warning": -1.0})
	g.gunplay.shots.append({"x": 3000.0, "y": 482.0})
	g.gunplay.update(0.2, Rect2(), false)
	check(course.objectives[0].hp == 1 and g.gunplay.targets[0].hp == 3, "power unit in front consumes shot before drone behind it")
	course.build_stage(1)
	g.gunplay.targets.append({"x": 3020.0, "y": 482.0, "kind": "heavy", "hp": 3, "warning": -1.0})
	g.gunplay.shots.append({"x": 2950.0, "y": 482.0})
	g.gunplay.update(0.2, Rect2(), false)
	check(course.objectives[0].hp == 2 and g.gunplay.targets[0].hp == 2, "drone in front consumes shot before power unit behind it")
	g.queue_free()
	await process_frame
	await process_frame
	print("OPERATION REWORK RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
