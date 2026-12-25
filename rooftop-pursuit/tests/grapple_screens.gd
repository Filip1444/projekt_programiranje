extends SceneTree
## Render the actual drill, input screen and ranked approach with the project wrapper.

func _initialize() -> void: call_deferred("run")

func capture(game, id: String) -> void:
	game.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var path := ProjectSettings.globalize_path("res://../artifacts/grapple-" + id + ".png")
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
	game.set_physics_process(false)
	game.sound_enabled = false
	game.motion_enabled = false
	game.controls.defaults()
	game.show_practice_menu()
	await capture(game, "practice")
	game.state = "controls"
	game.menu.refresh()
	await capture(game, "controls")
	game.start_run(1)
	game.reset(332211)
	game.state = "running"
	game.x = game.grapple.anchors[0].x - 515
	await capture(game, "approach")
	game.start_practice("grapple")
	var seen := {}
	for frame in 300:
		var hook = game.grapple
		game.simulate(1.0 / 60.0, hook.landing_eligible, false, true, not hook.can_release)
		var phase := ""
		if hook.can_release: phase = "release"
		elif hook.active and hook.angle > -0.3: phase = "swing"
		elif hook.completed > 0: phase = "landing"
		if phase.is_empty() or seen.has(phase): continue
		await capture(game, phase)
		seen[phase] = true
		if seen.size() == 3: break
	game.queue_free()
	await process_frame
	quit(0 if seen.size() == 3 else 1)
