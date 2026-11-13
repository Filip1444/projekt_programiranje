extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.motion_enabled = false
	g.set_physics_process(false)
	var clears := 0
	for attempt in 4:
		g.campaign.start(0)
		for frame in 24000:
			if g.state == "operation_result": break
			if g.state == "operation_break":
				var choice: String = g.campaign.offers[0]
				if "warden_core" in g.campaign.offers: choice = "warden_core"
				elif "flow" in g.campaign.offers: choice = "flow"
				g.campaign.choose_upgrade(choice)
			var duck := false
			if g.campaign.stage < 3:
				var shoot: bool = not g.gunplay.targets.is_empty()
				for item in g.campaign.course.objectives:
					if item.kind in ["power", "sentry"] and not item.done and item.x - g.x > 0 and item.x - g.x < 700: shoot = true
				for item in g.campaign.course.hazards:
					if item.kind == "barricade" and not item.dead and item.x - g.x > 0 and item.x - g.x < 600: shoot = true
				if shoot: g.gunplay.fire()
				elif g.gunplay.ammo < 6: g.gunplay.reload()
				for route in g.routes:
					if g.x > route.start + 12 and g.x < route.start + 36 and g.grounded and g.y > 500: g.jump_buffer = 0.14
					if g.x > route.start + 365 and g.x < route.start + 390 and g.grounded and g.y < 450: g.jump_buffer = 0.14
				for obstacle in g.obstacles:
					var distance: float = obstacle.x - g.x
					if obstacle.kind == "crate" and distance > 80 and distance < 105 and g.grounded and g.y > 500: g.jump_buffer = 0.14
					if obstacle.kind == "beam" and distance < 115 and distance > -110: duck = true
				for gap in g.gaps:
					var distance: float = gap.x - g.x
					if distance > 40 and distance < 65 and g.grounded: g.jump_buffer = 0.14
				for hazard in g.campaign.course.hazards:
					var distance: float = hazard.x - g.x
					if hazard.kind != "barricade" and distance < 150 and distance > -100: duck = true
				# Incoming drones lock a standing-height shot: crouch once their warning starts.
				for target in g.gunplay.targets:
					if target.warning >= 0 and target.x - g.x < 650: duck = true
			else:
				duck = g.warden.pattern == "high"
				for shot in g.warden.projectiles:
					var distance: float = shot.x - g.x
					if shot.y == g.warden.LOW_Y and distance > 70 and distance < 210 and g.grounded:
						g.jump_buffer = 0.14
				g.gunplay.fire()
			g.simulate(1.0 / 60, duck, g.campaign.stage < 3)
		if g.campaign.victory_recorded and g.state == "operation_result":
			clears += 1
			print("PASS: real operation %d clears mixed objectives and Warden / %.1fs / %d hits" % [attempt, g.campaign.total_time, g.campaign.damage_events])
		else:
			push_error("FAIL: operation %d stalled/died in stage%d at x%.0f: %s / %s / HP%d" % [attempt, g.campaign.stage, g.x, g.state, g.campaign.result_title, g.gunplay.health])
			print("OBJECTIVE DEBUG: ", g.campaign.course.objectives)
	g.queue_free()
	await process_frame
	await process_frame
	print("OPERATION PLAYTHROUGH RESULT: %d / 4 complete" % clears)
	quit(0 if clears == 4 else 1)
