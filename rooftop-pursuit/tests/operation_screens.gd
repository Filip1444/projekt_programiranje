extends SceneTree
func _initialize() -> void: call_deferred("run")
func capture(g, id: String) -> void:
	g.queue_redraw()
	await create_timer(0.3).timeout
	await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../artifacts/" + id + ".png")) == OK)
	print("Captured " + id)
func run() -> void:
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.motion_enabled = false
	g.set_physics_process(false)
	g.progress.operation = {"unlocked": 0, "medals": {}, "wins": 0, "best_time": 0.0, "checkpoints": {}}
	g.show_menu()
	await capture(g, "operation-home")
	g.show_operation_menu()
	await capture(g, "operation-map-locked")
	g.start_operation(0)
	g.x = g.campaign.relay_pos.x - 240
	await capture(g, "operation-relay")
	for item in g.campaign.course.objectives: g.campaign.course.complete(item)
	g.x = 12101
	g.campaign.update(0, Vector2(g.x, g.y - 32.5))
	await capture(g, "operation-checkpoint")
	for stage in 3:
		var choice: String = g.campaign.offers[0]
		if "warden_core" in g.campaign.offers: choice = "warden_core"
		g.campaign.choose_upgrade(choice)
		if g.campaign.stage < 3:
			for item in g.campaign.course.objectives: g.campaign.course.complete(item)
			g.x = 12101
			g.campaign.update(0, Vector2(g.x, g.y - 32.5))
	await capture(g, "warden-high-warning")
	g.warden.hp = 12
	g.warden.phase = 2
	g.warden.warning = 0
	g.warden.mode = "exposed"
	g.warden.vulnerable = true
	g.warden.timer = 2.7
	await capture(g, "warden-core-exposed")
	g.warden.hp = 6
	g.warden.cycle = 3
	g.warden.begin_warning()
	await capture(g, "warden-final-phase")
	g.warden.active = false
	g.warden.hp = 0
	g.campaign.total_time = 123.4
	g.campaign.boss_victory()
	await capture(g, "operation-victory")
	g.show_operation_menu()
	await capture(g, "operation-map-cleared")
	g.menu.open_profile()
	await capture(g, "warden-cosmetic")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
