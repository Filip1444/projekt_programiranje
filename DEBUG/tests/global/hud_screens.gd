extends SceneTree
## Pictures of everything the HUD shows, at normal and large text size, in DEBUG/artifacts/hud/.
## Run it in a window.

var game

func _initialize() -> void: call_deferred("run")

func capture(id: String) -> void:
	game.queue_redraw()
	for wait in 2: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../DEBUG/artifacts/hud/%s.png" % id))

func enter(slot: int, section: int) -> void:
	game.story.completed = slot
	game.story.pending_scene = false
	game.story.saved_checkpoint = [0, 0]
	game.story.play_chapter(slot)
	game.story.saved_checkpoint = [section, 0]
	game.story.play_chapter(slot)
	game.story.launch()
	game.story.opening = 0.0
	game.radio.clear()

func play(seconds: float) -> void:
	for step in int(seconds * 60):
		game.district_course.strikes = 3
		game.damage_grace = 1.0
		game.simulate(1.0 / 60, false)
		if game.state != "running": return

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../DEBUG/artifacts/hud"))
	game = load("res://global/app/main.tscn").instantiate()
	game.persist_records = false
	root.add_child(game)
	game.sound_enabled = false
	game.set_physics_process(false)
	game.controls.defaults()
	for size in [1.0, 1.2]:
		game.controls.hud_size = size
		var end := "-large" if size > 1 else ""
		game.roster.chosen = "vesper"
		game.start_run(1)
		game.reset(332211)
		game.state = "running"
		game.hud.title("DISTRICT 1", game.director.district_name())
		play_run(0.9)
		await capture("run-title" + end)
		play_run(1.6)
		for i in 5: game.award_style("CLEAN MOVE", 100)
		await capture("run" + end)
		game.roster.chosen = "hush"
		await capture("run-hush" + end)
		for slot in 7:
			var id: String = game.story.chapters()[slot].id if game.story.has_method("chapters") else str(slot)
			enter(slot, 0)
			play(0.8)
			await capture("%s-1title%s" % [id, end])
			enter(slot, 0)
			game.hud.card_age = game.hud.CARD
			play(0.6)
			await capture("%s-2lane%s" % [id, end])
			enter(slot, 1)
			enter(slot, game.district_course.boss_section())
			game.hud.card_age = game.hud.CARD
			var level = game.district_course
			for step in 600:
				if level.shows_health() and game.hud.bar_age > 1.0: break
				play(1.0 / 60 + 0.001)
			level.armor -= 1
			play(0.3)
			await capture("%s-3boss%s" % [id, end])
			game.radio.clear()
			enter(slot, level.boss_section())
			level = game.district_course
			level.begin_last()
			play(3.5)
			await capture("%s-4last%s" % [id, end])
	game.queue_free()
	await process_frame
	quit()

func play_run(seconds: float) -> void:
	for step in int(seconds * 60): game.simulate(1.0 / 60, false)
