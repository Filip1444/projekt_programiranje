extends SceneTree
## Captures the story menu, scenes and each runner in play. Needs a window.

func _initialize() -> void: call_deferred("run")

func capture(game, id: String) -> void:
	game.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../DEBUG/artifacts/story-" + id + ".png"))

func run() -> void:
	var game = load("res://global/app/main.tscn").instantiate()
	game.persist_records = false
	root.add_child(game)
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	var story = game.story
	await capture(game, "home")
	story.completed = 3
	story.open_menu()
	await capture(game, "menu")
	story.completed = 7
	for shot in [[0, "before", 1], [0, "after", 0], [0, "after", 7], [1, "after", 4], [3, "after", 5], [3, "after", 7], [4, "after", 6], [5, "before", 0], [6, "before", 0], [6, "after", 5]]:
		story.play_chapter(shot[0])
		story.scene = shot[1]
		story.beat = shot[2]
		game.menu.refresh()
		await capture(game, "scene-%d-%s-%d" % [shot[0] + 1, shot[1], shot[2]])
	for at in 7:
		story.play_chapter(at)
		story.finish_scene()
		if at == 1:
			for frame in 420:
				for obstacle in game.obstacles:
					if obstacle.x - game.x > 80 and obstacle.x - game.x < 105 and game.grounded: game.jump_buffer = 0.14
				game.simulate(1.0 / 60, false, false, false, game.x > 2050 and not game.grapple.can_release)
				if game.grapple.active and game.grapple.angle > 0.0: break
		else:
			for frame in 40: game.simulate(1.0 / 60, at == 3 and frame > 20, false)
		await capture(game, "play-%d" % (at + 1))
	game.state = "paused"
	game.menu.refresh()
	await capture(game, "paused")
	story.failed("SIGNAL LOST")
	await capture(game, "failed")
	# Ranks: one of each on the menu, then the screen itself.
	story.completed = 7
	story.black_file = true
	for at in 7: story.rank.best[story.CHAPTERS.DISTRICTS[at]] = [5, 4, 3, 2, 1, 0, 5][at]
	story.open_menu()
	await capture(game, "ranks")
	for shot in [[1, 7, 0, 0], [4, 6, 2, 1], [5, 3, 11, 6]]:
		story.play_chapter(shot[0])
		story.launch()
		game.district_course.delivered = shot[1]
		story.rank.hits = shot[2]
		story.rank.retries = shot[3]
		story.complete()
		await capture(game, "rank-%d" % (shot[0] + 1))
	story.rank.result = {"found": 7}
	story.play_chapter(6)
	story.launch()
	story.complete()
	story.show_end()
	await capture(game, "end")
	game.free()
	quit()
