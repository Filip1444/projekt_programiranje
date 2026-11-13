extends SceneTree
func _initialize() -> void: call_deferred("run")
func capture(g, name: String) -> void:
	g.queue_redraw()
	await create_timer(0.3).timeout
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../artifacts/" + name + ".png"))
	print("Captured " + name)
func run() -> void:
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.motion_enabled = false
	g.set_physics_process(false)
	g.start_combat()
	g.gunplay.fire()
	g.gunplay.reload()
	await capture(g, "balance-reload")
	await capture(g, "balance-armed")
	g.progress.operation.unlocked = 3
	g.progress.operation.checkpoints["3"] = {"seed": 424244, "build": []}
	g.campaign.start(3)
	g.warden.hp = 8
	g.warden.begin_warning()
	g.warden.advance_cycle(1.7)
	await capture(g, "balance-crossfire")
	g.state = "paused"
	g.menu.refresh()
	g.menu.open_settings()
	await capture(g, "balance-settings")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
