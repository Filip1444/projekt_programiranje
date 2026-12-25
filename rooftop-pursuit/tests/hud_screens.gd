extends SceneTree
## Inspect route symbols and the condensed HUD at normal and large text sizes.

func _initialize() -> void: call_deferred("run")

func capture(game, id: String) -> void:
	game.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var path := ProjectSettings.globalize_path("res://../artifacts/signal-" + id + ".png")
	if root.get_texture().get_image().save_png(path) != OK:
		push_error("Could not save " + path)
		quit(1)

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	if game.get_script() == null:
		quit(1)
		return
	game.persist_records = false
	root.add_child(game)
	game.motion_enabled = false
	game.sound_enabled = false
	game.set_physics_process(false)
	game.controls.defaults()
	game.show_menu()
	await capture(game, "home")
	game.show_operation_menu()
	await capture(game, "map")
	game.start_run(1)
	game.reset(332211)
	game.state = "running"
	game.x = game.routes[0].start - 154
	game.simulate(1.0 / 60, false)
	await capture(game, "route")
	game.x = game.grapple.anchors[0].x - 485
	await capture(game, "anchor")
	game.controls.hud_size = 1.2
	game.start_practice("courier")
	await capture(game, "lesson")
	game.start_operation()
	game.x = 766
	game.phase_charges = 1
	await capture(game, "uplink")
	game.start_operation(0, "freightline")
	await capture(game, "freight")
	game.start_run(2)
	game.x = game.routes[0].start + 130
	game.shot_warning = 0.6
	game.shot_y = game.FLOOR - 12
	game.shot_low = true
	game.phase_timer = 3.75
	await capture(game, "warning")
	game.queue_free()
	await process_frame
	quit()
