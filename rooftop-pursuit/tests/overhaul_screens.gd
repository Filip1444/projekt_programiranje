extends SceneTree
func _initialize() -> void: call_deferred("run")
func capture(g, id: String) -> void:
	g.queue_redraw()
	await create_timer(0.35).timeout
	await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../artifacts/overhaul-" + id + ".png")) == OK)
	print("Captured overhaul-" + id)
func stage(g, index: int) -> void:
	g.progress.operation.unlocked = 3
	for i in range(1, 4):
		g.progress.operation.checkpoints[str(i)] = {"seed": 424244 + i, "build": []}
	g.campaign.start(index)
func run() -> void:
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.motion_enabled = false
	g.set_physics_process(false)
	g.progress.select_character("cyborg")
	g.menu.open_characters()
	await capture(g, "roster")
	g.show_menu()
	await capture(g, "home")
	g.show_operation_menu()
	await capture(g, "operation-map")
	stage(g, 0)
	g.x = 950
	await capture(g, "signal-ward")
	stage(g, 1)
	g.x = 2850
	g.campaign.course.elapsed = 2.5
	await capture(g, "foundry")
	stage(g, 2)
	g.x = 1000
	await capture(g, "skybridge")
	for id in ["biker", "punk", "cyborg"]:
		g.progress.select_character(id)
		g.gunplay.fire()
		await capture(g, "armed-" + id)
	stage(g, 3)
	g.motion_enabled = true
	g.warden.advance_cycle(0.7)
	await capture(g, "warden-siege")
	g.warden.hp = 17
	g.warden.mode = "exposed"
	g.warden.vulnerable = true
	g.warden.timer = 2.0
	g.gunplay.shots.append({"x": g.x + 650, "y": 482.0})
	g.warden.update(0.01, Rect2(g.x - 13, 455, 26, 65), false)
	g.warden.advance_cycle(0.5)
	await capture(g, "warden-transform")
	g.warden.advance_cycle(1.4)
	await capture(g, "warden-overdrive")
	g.warden.hp = 1
	g.warden.mode = "exposed"
	g.warden.vulnerable = true
	g.warden.timer = 2.0
	g.gunplay.shots.append({"x": g.x + 650, "y": 482.0})
	g.warden.update(0.01, Rect2(g.x - 13, 455, 26, 65), false)
	g.warden.advance_cycle(0.4)
	await capture(g, "warden-shutdown")
	g.state = "paused"
	g.menu.open_settings()
	await capture(g, "settings")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
