extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func capture(game, filename: String) -> void:
	game.queue_redraw()
	await create_timer(0.6).timeout
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var path := ProjectSettings.globalize_path("res://../artifacts/" + filename + ".png")
	root.get_texture().get_image().save_png(path)
	print("Captured " + filename)

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.persist_records = false
	game.sound_enabled = false
	await capture(game, "main-menu")
	game.start_practice("courier")
	await capture(game, "expansion-first-delivery")
	game.x = 4190.0
	game.lead = 120.0
	game.practice.completed = 4
	game.practice.opening.pursuit_active = true
	await capture(game, "expansion-first-delivery-pursuit")
	game.challenge_modes.open_daily()
	await capture(game, "expansion-daily-run")
	game.challenge_modes.open_contracts(0, "blackout")
	await capture(game, "expansion-operation-contracts")
	game.show_menu()
	game.menu.open_profile()
	await capture(game, "runner-profile")
	game.progress.completed_total = 3
	game.menu.refresh()
	for item in game.menu.screen.find_children("*", "Button", true, false):
		if item.text.begins_with("HOT CIRCUIT"):
			item.pressed.emit()
			break
	assert(game.progress.selected_style == 1)
	await capture(game, "unlocked-trails")
	game.menu.go_back()
	game.menu.open_settings()
	await capture(game, "settings-menu")
	game.state = "controls"
	game.menu.refresh()
	await capture(game, "expansion-controls")
	game.state = "accessibility"
	game.menu.refresh()
	await capture(game, "expansion-accessibility")
	game.menu.go_back()
	for item in game.menu.screen.find_children("*", "Button", true, false):
		if item.text.begins_with("CREDITS"):
			item.pressed.emit()
			break
	await capture(game, "credits-page")
	game.show_menu()
	# Exercise real button connections, including difficulty selection.
	game.menu.first_button.pressed.emit()
	assert(game.state == "difficulty_select")
	await capture(game, "difficulty-select")
	var selected: int = game.difficulty
	game.menu.first_button.pressed.emit()
	assert(game.state == "running" and game.difficulty == selected)
	game.x = game.obstacles[0].x - 165
	game.clock = 2.5
	await capture(game, "endless-gameplay")
	var route: Dictionary = game.routes[0]
	game.x = route.start + 280
	game.y = game.FLOOR - 124
	game.grounded = true
	for frame in 8: game.simulate(1.0 / 60, false)
	await capture(game, "high-route")
	for i in 8: game.award_style("CLEAN MOVE", 100)
	await capture(game, "flow-combo")
	game.y = game.FLOOR
	game.slide = true
	await capture(game, "slide-gameplay")
	game.state = "paused"
	game.menu.refresh()
	await capture(game, "pause-menu")
	game.menu.first_button.pressed.emit()
	assert(game.state == "running")
	game.start_run(2)
	game.fire_cooldown = 0.01
	game.simulate(1.0 / 60, false)
	await capture(game, "hunted-warning")
	for frame in 90:
		game.simulate(1.0 / 60, false)
		if game.shots_fired > 0: break
	await capture(game, "hunted-shot")
	game.x = 2400
	game.obstacles.clear()
	game.gaps.clear()
	game.bullets.clear()
	game.shots_fired = 1
	game.shot_warning = 0.0
	game.fire_cooldown = 0.01
	game.simulate(1.0 / 60, false)
	assert(game.shot_low)
	await capture(game, "hunted-low-warning")
	game.phase_charges = 1
	game.activate_phase()
	for frame in 15: game.simulate(1.0 / 60, false)
	await capture(game, "phase-active")
	game.end_run("SIGNAL LOST.", "The rooftops are waiting. Make your next run count.")
	await capture(game, "results-menu")
	game.progress.completed_total = 0
	game.progress.selected_style = 0
	game.menu.open_profile()
	await capture(game, "locked-trails")
	game.queue_free()
	await process_frame
	await process_frame
	quit()
