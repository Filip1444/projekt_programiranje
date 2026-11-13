extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, words: String) -> void:
	if ok: print("PASS: " + words)
	else:
		push_error("FAIL: " + words)
		failures += 1
func run() -> void:
	var workspace := ProjectSettings.globalize_path("res://..").simplify_path().replace("\\", "/").trim_suffix("/") + "/"
	check(OS.get_user_data_dir().replace("\\", "/").begins_with(workspace), "engine user data stays inside workspace")
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.motion_enabled = false
	g.set_physics_process(false)
	if g.get("practice") == null:
		check(false, "practice drills are available")
		g.queue_free()
		await process_frame
		quit(1)
		return
	var records: String = str(g.best_by_difficulty) + str(g.progress.best_scores)
	var total: int = g.progress.completed_total
	var mastery := str(g.progress.mastery)
	for drill in ["jump", "slide", "upper"]:
		g.start_practice(drill)
		for frame in 1000:
			if g.state != "running": break
			var duck := false
			for gap in g.gaps:
				var distance: float = gap.x - g.x
				if distance > 40 and distance < 65 and g.grounded and g.y > 500: g.jump_buffer = 0.14
			for route in g.routes:
				if g.x > route.start + 12 and g.x < route.start + 36 and g.grounded and g.y > 500: g.jump_buffer = 0.14
				if g.x > route.start + 365 and g.x < route.start + 390 and g.grounded and g.y < 450: g.jump_buffer = 0.14
			for obstacle in g.obstacles:
				var distance: float = obstacle.x - g.x
				if obstacle.kind == "beam" and distance < 115 and distance > -110: duck = true
			g.simulate(1.0 / 60, duck, drill == "upper")
		check(g.state == "practice_result" and g.practice.success and g.practice.completed == 3, drill + " drill completes through real physics")
		g.save_best()
	check(records == str(g.best_by_difficulty) + str(g.progress.best_scores), "practice cannot alter ranked records")
	check(g.progress.score == 0 and g.progress.completed_total == total and str(g.progress.mastery) == mastery, "practice cannot farm score, challenges or cosmetics")
	g.start_practice("slide")
	g.x = 900
	g.simulate(0.01, false)
	check(g.state == "practice_result" and not g.practice.success, "failed drill stops and explains the missed action")
	g.restart_run()
	check(g.practice.active and g.practice.id == "slide" and g.x == 100 and g.state == "running", "retry remains in the selected drill")
	g.state = "paused"
	g.menu.open_settings()
	g.menu.go_back()
	check(g.state == "paused" and g.practice.active, "settings preserve paused drill origin")
	g.start_run(1)
	check(not g.practice.active and not g.routes.is_empty(), "ordinary Pursuit exits practice and restores generated terrain")
	g.start_practice("jump")
	g.start_combat()
	check(not g.practice.active and g.combat_mode, "Combat exits practice")
	g.start_run(1)
	g.obstacles.clear()
	g.gaps.clear()
	g.routes.clear()
	g.course_cursor = 1e9
	g.progress.combo = 7
	g.progress.best_combo = 7
	g.progress.combo_time = 6
	g.progress.challenges[2] = {"id": "combo", "name": "Chain 8 clean moves", "target": 8, "value": 7, "done": false}
	g.signals.tokens.assign([{"pos": Vector2(g.x, g.y - 32.5), "group": "last", "taken": false}])
	g.signals.groups["last"] = {"remaining": 1, "end": g.x, "resolved": false}
	g.signals.seen_ids["last"] = g.x
	g.lead = 37
	g.simulate(0.01, false)
	check(g.state == "dead" and g.progress.challenges[2].done, "fatal-frame signal completion still awards its earned Flow challenge")
	g.queue_free()
	await process_frame
	await process_frame
	print("PRACTICE RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
