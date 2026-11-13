extends SceneTree

func _initialize() -> void: call_deferred("run")
func capture(g, name: String) -> void:
	g.queue_redraw()
	await create_timer(0.6).timeout
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../artifacts/" + name + ".png"))
	print("Captured " + name)
func run() -> void:
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.set_physics_process(false)
	g.motion_enabled = false
	g.menu.refresh()
	await capture(g, "combat-menu")
	for button in g.menu.screen.find_children("*", "Button", true, false):
		if button.text.begins_with("COMBAT"):
			button.pressed.emit()
			break
	assert(g.combat_mode and g.state == "running")
	g.x = 600
	g.clock = 1.5
	g.gunplay.targets.append({"x": g.x + 470, "y": g.y - 38, "warning": 0.5, "aim": g.y - 38})
	g.gunplay.targets.append({"x": g.x + 760, "y": g.y - 150, "warning": -1.0, "aim": 0.0})
	g.gunplay.fire()
	g.gunplay.shots.append({"x": g.x + 170, "y": g.y - 38})
	await capture(g, "combat-gameplay")
	g.slide = true
	await capture(g, "combat-slide")
	g.slide = false
	g.grounded = false
	g.y -= 110
	await capture(g, "combat-jump")
	g.state = "paused"
	g.menu.refresh()
	await capture(g, "combat-pause")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
