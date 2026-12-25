extends SceneTree

var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, description: String) -> void:
	if ok: print("PASS: " + description)
	else:
		failures += 1
		push_error("FAIL: " + description)

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.set_physics_process(false)
	var radio = game.get("radio")
	check(radio != null, "runner has a radio channel for mission characters")
	if radio != null:
		game.start_practice("courier")
		check(radio.speaker == "DISPATCH" and radio.portrait != null, "First Delivery opens with a dispatcher portrait")
		if "--capture" in OS.get_cmdline_user_args(): await capture(game, "radio-dispatch")
		game.simulate(0.1, false)
		check(game.state == "running" and game.x > 100.0 and radio.remaining > 0, "movement continues during a radio call")
		game.practice.completed = 4
		game.x = game.practice.opening.FINISH_X + 1
		game.practice.opening.update(0.01)
		check(game.state == "practice_result" and radio.debrief and radio.speaker == "DISPATCH", "delivery result retains the dispatcher reply")
		check(has_radio_reply(game), "the delivery result shows the received line and portrait")
		game.start_operation(0, "freightline")
		check(game.state == "running" and radio.speaker == "SWITCH" and radio.portrait != null and not radio.debrief, "Freightline opens with its own rail contact")
		if "--capture" in OS.get_cmdline_user_args(): await capture(game, "radio-switch")
		game.x = game.campaign.transport.BOARDING_X + 1
		game.campaign.update(0.01, Vector2(game.x, game.y - 32))
		check(radio.message.contains("core"), "boarding cues the rail contact's engine call")
		game.campaign.transport.health = 0
		game.campaign.update(0.01, Vector2(game.x, game.y - 32))
		check(game.state == "operation_result" and radio.debrief and radio.speaker == "SWITCH", "Freightline victory keeps the extraction reply available")
		check(has_radio_reply(game), "the Freightline result shows the received line and portrait")
		game.start_run(1)
		check(radio.message.is_empty() and not radio.debrief, "ordinary Pursuit starts with a clear radio channel")
	game.queue_free()
	await process_frame
	await process_frame
	print("RADIO RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func capture(game, name: String) -> void:
	game.queue_redraw()
	await create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	var path := ProjectSettings.globalize_path("res://../artifacts/" + name + ".png")
	check(root.get_texture().get_image().save_png(path) == OK, "saved " + name)

func has_radio_reply(game) -> bool:
	var found_line := false
	var found_portrait := false
	for label in game.menu.screen.find_children("*", "Label", true, false):
		if label.text == game.radio.message: found_line = true
	for rect in game.menu.screen.find_children("*", "TextureRect", true, false):
		if rect.texture == game.radio.portrait: found_portrait = true
	return found_line and found_portrait
