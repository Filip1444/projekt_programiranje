extends SceneTree
func _initialize() -> void: call_deferred("run")
func capture(g, id: String) -> void:
	g.queue_redraw()
	await create_timer(0.25).timeout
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
	g.show_menu()
	await capture(g, "mastery-home")
	g.show_practice_menu()
	await capture(g, "practice-select")
	g.start_practice("upper")
	g.x = 715
	await capture(g, "practice-upper")
	g.practice.completed = 2
	g.practice.fail("MISSED THE ROOF.")
	await capture(g, "practice-result")
	g.start_run(1)
	var seed_value: int = g.course_seed
	# A real recorded airborne attempt gives the retry a visible reference.
	g.clock = 1.0
	g.x = 900
	g.y = 430
	g.grounded = false
	g.ghost.capture()
	g.clock = 2.0
	g.x = 1250
	g.y = 520
	g.grounded = true
	g.ghost.capture()
	g.retry_route()
	assert(g.course_seed == seed_value)
	g.clock = 1.25
	g.x = 800
	g.y = 520
	g.signals.update(Vector2(g.x, g.y - 32.5))
	await capture(g, "ghost-and-signals")
	g.end_run("CAUGHT", "Clean routes restore your lead.")
	await capture(g, "mastery-run-results")
	g.menu.open_settings()
	await capture(g, "ghost-settings")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
