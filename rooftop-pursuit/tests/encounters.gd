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
	g.gunplay.spawn_timer = 1000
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
func sequence(g) -> Array:
	g.course_seed = 123456
	g.gunplay.reset()
	var result := []
	for i in 18:
		g.gunplay.targets.clear()
		g.gunplay.spawn_timer = 0
		g.gunplay.update(0, Rect2(), true)
		result.append(g.gunplay.targets.duplicate(true))
	return result
func run() -> void:
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.set_physics_process(false)
	g.start_combat()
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
	g.grounded = false
	g.gunplay.targets.append(target(g, "scout", 0.5))
	var before: float = g.progress.score
	shoot(g)
	check(g.progress.score - before == 400, "airborne charging kill awards base, movement and interrupt score")
	clear_arena(g)
	g.slide = true
	g.gunplay.targets.append(target(g, "scout", 0))
	before = g.progress.score
	shoot(g)
	check(g.progress.score - before == 300, "sliding kill awards movement score")
	clear_arena(g)
	var first := sequence(g)
	for i in 100: g.course_random.randf()
	var second := sequence(g)
	check(first == second, "encounters repeat independently of terrain RNG consumption")
	var kinds := {}
	var paired := false
	for encounter in first:
		for drone in encounter: kinds[drone.get("kind", "legacy")] = true
		if encounter.size() == 2: paired = true
	check(kinds.has("scout") and kinds.has("shield") and kinds.has("heavy") and paired, "seeded encounters include scout pairs, shields and heavies")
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
	clear_arena(g)
	for i in 500:
		g.gunplay.spawn_timer = 0
		g.gunplay.update(0.01, Rect2(), true)
	check(g.gunplay.targets.size() <= 6 and g.gunplay.hostile_shots.size() <= 6, "dense encounter requests keep bounded enemy and projectile counts")
	if g.get("director") != null:
		clear_arena(g)
		g.director.upgrades.assign(["piercing", "interrupt"])
		g.gunplay.targets.append(target(g, "shield", 0))
		shoot(g)
		check(g.gunplay.kills == 0 and g.gunplay.shots.is_empty(), "piercing preserves shield timing and stops at closed armor")
		clear_arena(g)
		var heavy := target(g, "heavy", 0.5)
		g.gunplay.targets.append(heavy)
		shoot(g)
		g.gunplay.update(0.01, Rect2(), true)
		check(heavy.hp == 2, "penetrating shot cannot damage the same heavy twice")
		clear_arena(g)
		g.gunplay.targets.append(target(g, "scout", 0.5))
		var other := target(g, "scout", 0.5)
		other.x += 55
		g.gunplay.targets.append(other)
		before = g.progress.score
		g.gunplay.shots.append({"x":g.x + 170, "y":g.y - 38})
		g.gunplay.update(0.10, Rect2(), true)
		check(g.gunplay.kills == 2 and g.progress.score - before == 900, "piercing destroys two charging scouts and interrupt upgrade rewards both")
	# Regressions for Combat's EDGE RUNNER upgrade: a hostile shot must finish
	# crossing the whole runner before it can pay one clean dodge reward.
	var body := Rect2(g.x - 18, g.y - 60, 36, 60)
	g.director.upgrades.clear()
	clear_arena(g)
	var dodges_before: int = g.shots_dodged
	var misses_before: int = g.near_misses
	before = g.progress.score
	var late_drone := target(g, "scout", 0.01)
	late_drone.x = g.x - 50
	g.gunplay.targets.append(late_drone)
	g.gunplay.update(0.02, body, false)
	check(g.gunplay.hostile_shots.is_empty() and g.progress.score == before and g.shots_dodged == dodges_before, "deferred drone behind runner cannot fire or pay instant dodge")
	clear_arena(g)
	g.gunplay.hostile_shots.append({"x":g.x - 50, "y":body.position.y - 20})
	g.gunplay.update(0.02, body, false)
	check(g.progress.score == before and g.shots_dodged == dodges_before and g.near_misses == misses_before, "hostile shot created behind runner cannot earn clean passage score")
	clear_arena(g)
	g.gunplay.hostile_shots.append({"x":g.x + 50, "y":body.position.y - 20})
	g.gunplay.update(0.10, body, false)
	check(g.shots_dodged == dodges_before, "hostile shot pays no dodge until fully behind runner")
	g.gunplay.update(0.10, body, false)
	check(g.shots_dodged == dodges_before + 1 and g.near_misses == misses_before + 1 and g.progress.score - before == 150, "clean close hostile shot awards Combat near miss")
	g.gunplay.update(0.10, body, false)
	check(g.shots_dodged == dodges_before + 1 and g.progress.score - before == 150, "passing hostile shot cannot award dodge twice")
	clear_arena(g)
	dodges_before = g.shots_dodged
	misses_before = g.near_misses
	before = g.progress.score
	g.gunplay.hostile_shots.append({"x":g.x + 50, "y":body.position.y - 35})
	g.gunplay.update(0.20, body, false)
	check(g.shots_dodged == dodges_before + 1 and g.near_misses == misses_before and g.progress.score - before == 80, "wide hostile shot awards ordinary Combat dodge")
	clear_arena(g)
	g.director.upgrades.assign(["dodge"])
	dodges_before = g.shots_dodged
	misses_before = g.near_misses
	before = g.progress.score
	g.gunplay.hostile_shots.append({"x":g.x + 50, "y":body.position.y - 35})
	g.gunplay.update(0.20, body, false)
	check(g.shots_dodged == dodges_before + 1 and g.near_misses == misses_before + 1 and g.progress.score - before == 250, "EDGE RUNNER widens Combat near miss window and adds 100 style")
	clear_arena(g)
	dodges_before = g.shots_dodged
	before = g.progress.score
	g.gunplay.hostile_shots.append({"x":g.x + 50, "y":body.get_center().y})
	g.gunplay.update(0.20, body, false)
	check(g.shots_dodged == dodges_before and g.progress.score == before and g.gunplay.hostile_shots.is_empty(), "hostile hit retires shot without awarding a dodge")
	clear_arena(g)
	dodges_before = g.shots_dodged
	misses_before = g.near_misses
	before = g.progress.score
	g.gunplay.hostile_shots.append({"x":g.x + 50, "y":body.position.y - 20})
	g.gunplay.update(0.10, body, true)
	g.gunplay.update(0.10, body, false)
	check(g.shots_dodged == dodges_before and g.near_misses == misses_before and g.progress.score == before, "Phase overlapping shot passage cannot earn clean dodge after expiry")
	g.gunplay.update(0.20, body, false)
	check(g.gunplay.hostile_shots.is_empty(), "unspent hostile shots retire after passing behind runner")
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
		var path := ProjectSettings.globalize_path("res://../artifacts/encounters.png")
		check(root.get_texture().get_image().save_png(path) == OK, "save distinct combat encounter visual")
	g.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)

