extends SceneTree

func _initialize() -> void: call_deferred("run")
func capture(g, filename: String) -> void:
	g.queue_redraw()
	await create_timer(0.3).timeout
	await process_frame
	await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../DEBUG/artifacts/" + filename + ".png"))
	assert(result == OK)
	print("Captured " + filename)

func run() -> void:
	var g = load("res://global/app/main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.motion_enabled = false
	g.set_physics_process(false)
	g.show_menu()
	await capture(g, "replay-home")
	g.state = "difficulty_select"
	g.menu.refresh()
	await capture(g, "replay-difficulties")
	g.start_run(2)
	g.x = 12101
	g.director.update(0)
	await capture(g, "district-upgrades")
	g.director.upgrades.assign(["flow", "stunt", "recovery", "dodge", "shield", "line"])
	g.director.recharge()
	g.director.line_ready = false
	g.director.offers.assign(["jump", "magnet", "breaker"])
	g.menu.refresh()
	await capture(g, "district-upgrades-late")
	g.director.choose_upgrade(g.director.offers[0])
	g.extend_course(16000)
	g.x = 13700
	g.lead = 130
	g.run_best_distance = 1390
	await capture(g, "district-gameplay")
	g.director.upgrades.assign(["flow", "stunt", "recovery", "dodge", "shield", "line", "jump"])
	g.progress.score = 123456
	g.progress.best_combo = 37
	g.last_break_reason = "LOW SHOT / JUMP BEFORE THE SHOT REACHES YOU"
	g.state = "paused"
	g.menu.refresh()
	await capture(g, "replay-pause")
	g.end_run("CAUGHT", "The pursuit caught up. Clean moves restore your lead.")
	await capture(g, "replay-results")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
