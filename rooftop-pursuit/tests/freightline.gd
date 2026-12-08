extends SceneTree

var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.set_physics_process(false)
	game.show_operation_menu()
	var start_button := find_button(game.menu.screen)
	check(start_button != null, "Operation map makes Freightline playable")
	if start_button != null:
		start_button.pressed.emit()
		check(game.state == "running" and game.campaign.operation_id == "freightline", "Freightline launch starts the transport operation")
		var transport = game.campaign.transport
		var front: float = transport.front_x
		game.simulate(0.1, false)
		check(transport.front_x > front, "transport moves in world space")
		game.x = 3400.0
		game.campaign.update(0.016, Vector2(game.x, game.y - 32))
		check(transport.boss_active and not game.warden.active, "boarding reaches an independent transport boss")
		if "--capture" in OS.get_cmdline_user_args():
			transport.cycle = 2.6
			game.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var path := ProjectSettings.globalize_path("res://../artifacts/freightline-engine.png")
			check(root.get_texture().get_image().save_png(path) == OK, "saved the Freightline engine screenshot")
			transport.cycle = 0
		var hp: int = transport.health
		transport.hit_shot({}, Rect2(transport.front_x - 120, game.FLOOR - 42, 220, 8))
		check(transport.health == hp, "closed plating stops a shot")
		transport.cycle = 2.6
		for i in hp:
			game.gunplay.shots.append({"x": transport.front_x - 120, "y": game.FLOOR - 38})
			game.gunplay.update(0.14, Rect2(), true)
		game.campaign.update(0.016, Vector2(game.x, game.y - 32))
		check(game.state == "operation_result" and game.progress.freightline.wins == 1, "blaster fire during cooldown clears Freightline only once")
		game.campaign.retry()
		check(not transport.boss_active and transport.health == hp, "retry restores the transport and its approach")
		play_transport(game, true)
		check(game.campaign.victory_recorded and transport.cargo_dropped, "full Freightline run boards and defeats the engine using the cargo bridge")
		game.start_operation(0, "freightline")
		play_transport(game, false)
		check(game.campaign.victory_recorded and not transport.cargo_dropped, "full Freightline run can jump the cargo gap instead")
		game.start_operation()
		var course = game.campaign.course
		var laser: Dictionary = {}
		for hazard in course.hazards:
			if hazard.kind == "laser":
				laser = hazard
				break
		game.x = laser.x - 295
		game.gunplay.fire()
		game.simulate(0.13, false)
		check(laser.dead and not course.active_hazard(laser) and course.completed == 0, "blaster disables the laser switch without completing unrelated objectives")
		test_roles(game)
	game.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)

func test_roles(game) -> void:
	game.start_combat()
	game.gaps.clear()
	game.obstacles.clear()
	game.gunplay.spawn_timer = INF
	game.gunplay.add_target("sniper", game.x + 450, game.FLOOR - 38)
	game.gunplay.update(0.01, Rect2(), true)
	var sniper: Dictionary = game.gunplay.targets[0]
	check(sniper.warning >= 1.3 and sniper.aim == game.FLOOR - 38, "sniper locks a readable standing-height sightline before firing")
	game.gunplay.targets.clear()
	game.gunplay.add_target("lane_drone", game.x + 250, game.FLOOR - 38)
	game.gunplay.update(0.01, Rect2(), true)
	for step in 9: game.gunplay.update(0.09, Rect2(), true)
	check(game.gunplay.hostile_shots.size() == 1 and game.gunplay.hostile_shots[0].y == game.FLOOR - 9, "lane drone fires a low pulse that leaves a jump lane")
	game.gunplay.reset()
	game.gunplay.spawn_timer = INF
	game.gunplay.add_target("scout", game.x + 270, game.FLOOR - 38)
	game.gunplay.add_target("shield_support", game.x + 445, game.FLOOR - 38, 2.0)
	var scout: Dictionary = game.gunplay.targets[0]
	var source := Vector2(game.x + 180, game.FLOOR - 38)
	game.gunplay.shots.append({"x": source.x, "y": source.y})
	game.gunplay.update(0.08, Rect2(), true)
	check(not scout.get("dead", false) and game.gunplay.shots.is_empty(), "shield support intercepts shots aimed at a nearby ally")
	game.gunplay.targets[1].warning = 0.6
	game.gunplay.shots.append({"x": source.x, "y": source.y})
	game.gunplay.update(0.08, Rect2(), true)
	check(scout.get("dead", false), "shield support drops ally protection during its charge")

func play_transport(game, shoot_cargo: bool) -> void:
	var transport = game.campaign.transport
	for frame in 3600:
		if game.state != "running": return
		var duck := false
		var shoot := false
		if not transport.boss_active:
			shoot = shoot_cargo and game.x < 750.0
			for gap in game.gaps:
				if game.grounded and gap.x - game.x > 40 and gap.x - game.x < 64: game.jump_buffer = 0.14
			for obstacle in game.obstacles:
				if obstacle.x - game.x < 90 and obstacle.x - game.x > -112: duck = true
			for enemy in game.gunplay.targets:
				if game.x + 30 < enemy.x and game.x + 500 > enemy.x and game.grounded: shoot = true
		else:
			shoot = transport.cycle >= 2.45
			if transport.health <= 3 and transport.cycle >= 2.9 and transport.cycle < 3.75: duck = true
		for projectile in game.gunplay.hostile_shots:
			if projectile.x - game.x < 10 or projectile.x - game.x > 174: continue
			if projectile.y > game.FLOOR - 25:
				if game.grounded: game.jump_buffer = 0.14
			else: duck = true
		if shoot: game.gunplay.fire()
		elif game.gunplay.ammo < 3: game.gunplay.reload()
		game.simulate(1.0 / 60.0, duck)

func find_button(from: Node) -> Button:
	if from is Button and from.text == "BEGIN FREIGHTLINE": return from
	for child in from.get_children():
		var found := find_button(child)
		if found != null: return found
	return null
