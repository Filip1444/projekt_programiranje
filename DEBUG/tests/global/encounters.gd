extends SceneTree

var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1
func clear_arena(g) -> void:
	g.gunplay.reset()
	g.grounded = true
	g.slide = false
	g.gaps.clear()
	g.obstacles.clear()
	g.progress.break_combo()
func target(g, kind: String, warning: float = -1.0) -> Dictionary:
	return {"x":g.x + 200, "y":g.y - 38, "kind":kind, "warning":warning, "aim":g.y - 38, "hp":3 if kind == "heavy" else 1}
func shoot(g, y_offset: float = -38) -> void:
	g.gunplay.shots.append({"x":g.x + 170, "y":g.y + y_offset})
	g.gunplay.update(0.04, Rect2(), true)
func run() -> void:
	var g = load("res://global/app/main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.set_physics_process(false)
	load("res://../DEBUG/tests/global/empty_district.gd").open(g)
	clear_arena(g)
	g.gunplay.targets.append(target(g, "shield", 0))
	shoot(g)
	check(g.gunplay.kills == 0 and g.gunplay.targets.size() == 1 and g.gunplay.shots.is_empty(), "closed shield absorbs ordinary shot")
	var fx: Variant = g.gunplay.get("fx")
	check(fx != null and fx.cues.any(func(cue): return cue.kind == "blocked"), "shield deflection has its own contact cue")
	g.gunplay.targets.clear()
	g.gunplay.targets.append(target(g, "shield", 0.5))
	shoot(g)
	check(g.gunplay.kills == 1, "charging shield exposes its weak window")
	clear_arena(g)
	g.gunplay.targets.append(target(g, "heavy"))
	shoot(g)
	shoot(g)
	check(g.gunplay.kills == 0 and g.gunplay.targets.size() == 1, "heavy survives two ordinary hits")
	check(fx != null and fx.cues.any(func(cue): return cue.kind == "impact"), "armor damage produces an impact cue before destruction")
	shoot(g)
	check(g.gunplay.kills == 1, "third hit destroys heavy")
	clear_arena(g)
	g.gunplay.targets.append(target(g, "heavy"))
	g.gunplay.update(0.01, Rect2(), true)
	check(g.gunplay.targets[0].warning >= 1.2, "heavy provides a slower firing telegraph")
	clear_arena(g)
	g.gunplay.targets.append(target(g, "shield"))
	g.gunplay.update(0.01, Rect2(), true)
	check(fx != null and fx.cues.any(func(cue): return cue.kind == "offline"), "shield charging transition produces an offline cue")
	clear_arena(g)
	g.gunplay.targets.append(target(g, "scout", 0.01))
	g.gaps.append(Vector2(g.x + 30, g.x + 450))
	g.gunplay.update(0.02, Rect2(), true)
	check(g.gunplay.hostile_shots.is_empty(), "firing waits while a nearby gap demands a jump")
	clear_arena(g)
	g.gunplay.targets.append(target(g, "scout", 0.01))
	var paired_target := target(g, "scout", 0.01)
	paired_target.x += 165
	g.gunplay.targets.append(paired_target)
	g.gunplay.update(0.02, Rect2(), true)
	check(g.gunplay.hostile_shots.size() == 1, "paired scouts cannot fire simultaneously")
	g.gunplay.update(0.30, Rect2(), true)
	check(g.gunplay.hostile_shots.size() == 1, "paired attacks retain a dodge interval")
	g.gunplay.update(0.26, Rect2(), true)
	check(g.gunplay.targets[1].warning == 0 and not g.gunplay.hostile_shots.is_empty(), "second scout fires after the stagger interval")
	var body := Rect2(g.x - 18, g.y - 60, 36, 60)
	clear_arena(g)
	var late_drone := target(g, "scout", 0.01)
	late_drone.x = g.x - 50
	g.gunplay.targets.append(late_drone)
	g.gunplay.update(0.02, body, false)
	check(g.gunplay.hostile_shots.is_empty(), "a drone behind the runner cannot fire")
	clear_arena(g)
	g.gunplay.hostile_shots.append({"x": g.x + 50, "y": body.get_center().y})
	g.gunplay.update(0.20, body, false)
	check(g.gunplay.hostile_shots.is_empty() and g.district_course.strikes == 2, "a hit uses up the shot and costs one stumble")
	clear_arena(g)
	g.gunplay.hostile_shots.append({"x": g.x + 50, "y": body.position.y - 20})
	for frame in 4: g.gunplay.update(0.10, body, false)
	check(g.gunplay.hostile_shots.is_empty() and g.district_course.strikes == 2, "missed shots retire behind the runner")
	if "--capture" in OS.get_cmdline_user_args():
		clear_arena(g)
		g.routes.clear()
		g.notice_time = 0.0
		g.gunplay.targets.assign([
			target(g, "shield", 0.0),
			target(g, "shield", 0.6),
			target(g, "lane_drone", 0.55),
		])
		g.gunplay.targets[1].x += 215
		g.gunplay.targets[2].x += 430
		g.gunplay.targets[2].aim = g.FLOOR - 9
		g.gunplay.fx.add("blocked", Vector2(g.x + 168, g.FLOOR - 38))
		g.gunplay.fx.add("offline", Vector2(g.x + 393, g.FLOOR - 38))
		g.queue_redraw()
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		var path := ProjectSettings.globalize_path("res://../DEBUG/artifacts/encounters.png")
		check(root.get_texture().get_image().save_png(path) == OK, "save distinct combat encounter visual")
	g.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)

