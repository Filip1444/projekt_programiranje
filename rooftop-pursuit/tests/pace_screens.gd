extends SceneTree

func _initialize() -> void: call_deferred("run")

func capture(game, filename: String) -> void:
	game.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../artifacts/" + filename + ".png"))

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	game.challenge_modes.start_daily("2026-12-18")
	game.x = 9100.0
	game.clock = 30.0
	game.challenge_modes.update_daily()
	game.restart_run()
	game.x = 9100.0
	game.clock = 29.0
	game.challenge_modes.update_daily()
	await capture(game, "daily-pace-results")
	quit()
