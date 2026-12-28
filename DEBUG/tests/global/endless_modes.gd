extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func drive(game, seconds: float, climbing: bool = false) -> Array[String]:
	var hits: Array[String] = []
	for frame in int(seconds * 60):
		if game.state == "upgrade_select": game.director.choose_upgrade(game.director.offers[0])
		if game.state != "running": break
		var duck := false
		for obstacle in game.obstacles:
			var distance: float = obstacle.x - game.x
			if obstacle.kind == "crate" and distance > 80 and distance < 105 and game.grounded: game.jump_buffer = 0.14
			if obstacle.kind == "beam" and distance < 115 and distance > -110: duck = true
		for gap in game.gaps:
			var distance: float = gap.x - game.x
			if distance > 40 and distance < 65 and game.grounded: game.jump_buffer = 0.14
		var before: float = game.stumble
		var saved: int = game.director.saves
		if climbing: game.advance_run(1.0 / 60, duck)
		else: game.simulate(1.0 / 60, duck)
		if game.stumble > before or game.director.saves > saved:
			hits.append("x=%.1f y=%.1f lead=%.1f slide=%s cause=%s" % [game.x, game.y, game.lead, duck, game.last_break_reason])
	return hits

func failure_detail(game, hits: Array[String]) -> String:
	var nearby: Array[Dictionary] = []
	for obstacle in game.obstacles:
		if absf(obstacle.x - game.x) < 450: nearby.append(obstacle)
	return "seed=%d x=%.1f y=%.1f lead=%.1f state=%s result=%s hits=%s obstacles=%s gaps=%s" % [game.course_seed, game.x, game.y, game.lead, game.state, game.message, hits, nearby, game.gaps]

func run() -> void:
	var game = load("res://global/app/main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.persist_records = false
	game.sound_enabled = false
	game.motion_enabled = false
	check(game.state == "menu", "game opens on main menu")
	for button in game.menu.navigation:
		if button.text == "RUN":
			button.pressed.emit()
			break
	check(game.state == "difficulty_select", "Run opens difficulty selection")
	var runs := 0
	for item in game.menu.screen.find_children("*", "Button", true, false):
		if item.text.begins_with("RUN "): runs += 1
		check(not "LEVEL" in item.text, "menu has no level controls")
	check(runs == 3, "three endless difficulties are selectable")
	for difficulty in 2:
		game.start_run(difficulty)
		var hits := drive(game, 150)
		var sustained: bool = game.state == "running" and game.x > 45000
		check(sustained, "clean play sustains a long endless run on difficulty %d" % difficulty + ("" if sustained else " " + failure_detail(game, hits)))
		check(game.lead > 38 and game.lead < game.DIFFICULTIES[difficulty].start, "drone remains in active pursuit")
		check(game.obstacles.size() < 25 and game.gaps.size() < 12 and game.routes.size() < 8, "endless retires old terrain")
		check(game.course_cursor > game.x + 2000, "endless keeps terrain ahead")
	var seeds: Array[int] = [2, 25, 50, 73]
	var scan := OS.get_cmdline_user_args()
	if scan.size() == 2:
		seeds.assign(range(int(scan[0]), int(scan[1])))
	for seed_value in seeds:
		game.start_run(1)
		game.reset(seed_value)
		game.state = "running"
		var hits := drive(game, 150)
		var survived: bool = game.state == "running" and game.x > 45000 and hits.is_empty()
		if not survived:
			check(false, failure_detail(game, hits))
			break
	if failures == 0: print("PASS: %d fixed Normal seeds sustain a clean ground run through Blackout" % seeds.size())
	for difficulty in 3:
		game.start_run(difficulty)
		check(game.tempo_at(100) == 1.0, "a run starts at normal speed on difficulty %d" % difficulty)
		var climbs := true
		for district in 40:
			if game.tempo_at(100 + (district + 1) * 12000.0) <= game.tempo_at(100 + district * 12000.0): climbs = false
		check(climbs, "speed never stops climbing on difficulty %d" % difficulty)
	game.start_run(1)
	game.reset(25)
	game.state = "running"
	var fast_hits := drive(game, 210, true)
	check(game.state == "running" and game.tempo > 2.0 and fast_hits.is_empty(), "the course stays clean at twice the speed (x%.2f)" % game.tempo + ("" if fast_hits.is_empty() else " " + failure_detail(game, fast_hits)))
	game.start_run(1)
	check(game.tempo == 1.0, "a new run starts slow again")
	game.start_run(0)
	game.director.district_index = 5  # No upgrade screen in the way.
	game.x = 60100
	game.entangled_time = 2.0
	var from_x: float = game.x
	game.advance_run(1.0 / 60, false)
	check(game.x - from_x > game.SPEED / 60 * 1.35, "the runner covers more ground per second later on")
	check(is_equal_approx(game.entangled_time, 2.0 - 1.0 / 60), "Entanglement still lasts two real seconds")
	load("res://../DEBUG/tests/global/empty_district.gd").open(game)
	game.x = 60100
	check(game.tempo_at(game.x) == 1.0 and game.tempo == 1.0, "story levels keep their own speed")
	game.show_menu()
	game.start_run(2)
	check(game.difficulty == 2 and game.state == "running", "Hunted starts an armed endless run")
	var before: float = game.x
	game.state = "paused"
	game._physics_process(1)
	check(game.x == before, "pause freezes movement")
	game.x = 2500
	game.restart_run()
	check(game.best_for(2) >= 250, "restart preserves difficulty record")
	game.show_menu()
	check(game.state == "menu", "return to menu works")
	game.queue_free()
	await process_frame
	await process_frame
	print("ENDLESS MODES RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
