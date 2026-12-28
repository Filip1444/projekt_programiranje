extends SceneTree
## The living backdrop, the flood and the end screen. Run with "-- --shots" (and a
## window) for screenshots in DEBUG/artifacts/life/.

var failures := 0
var game

func _initialize() -> void: call_deferred("run")

func check(ok: bool, words: String) -> void:
	if ok: print("PASS: " + words)
	else:
		push_error("FAIL: " + words)
		failures += 1

func enter(slot: int, at: float) -> void:
	game.story.completed = slot
	game.story.pending_scene = false
	game.story.saved_checkpoint = [0, 0]
	game.story.play_chapter(slot)
	game.story.saved_checkpoint = [game.district_course.section_at(at), 0]
	game.story.play_chapter(slot)
	game.story.launch()
	game.x = at

func frame(name: String = "") -> void:
	game.radio.clear()
	game.queue_redraw()
	for wait in 2: await process_frame
	if name.is_empty() or "--shots" not in OS.get_cmdline_user_args(): return
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../DEBUG/artifacts/life"))
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../DEBUG/artifacts/life/s-%s.png" % name))

func run() -> void:
	game = load("res://global/app/main.tscn").instantiate()
	game.persist_records = false
	root.add_child(game)
	game.sound_enabled = false
	game.set_physics_process(false)
	var LIFE = load("res://global/city/city_life.gd")
	var street: Image = game.art.textures.near.get_image()
	if street.is_compressed(): street.decompress()
	var standing := true
	for roof in LIFE.PLACES.run.roofs:
		for x in [roof[0] + 3, (roof[0] + roof[1]) / 2, roof[1] - 3]: standing = standing and street.get_pixel(x, roof[2] + 1).a > 0.5 and street.get_pixel(x, roof[2] - 16).a < 0.5
	check(standing, "people in the endless city stand on its roofs")
	check(game.art.NEAR_SIZE == Vector2(street.get_size() * 2) and LIFE.PLACES.run.wide == game.art.NEAR_SIZE.x, "the endless street repeats at its own width")
	var own := true
	for name in ["far", "mid", "near", "roof", "ledge", "crate", "duct", "billboard"]: own = own and game.art.textures[name].resource_path.begins_with(game.art.CITY)
	check(own, "the endless city is drawn only with Breakline's own art")
	for slot in 7:
		enter(slot, 700)
		var level = game.district_course
		var life = level.life
		check(life.place == LIFE.PLACES[game.story.chapter().id], "%s has its own street life" % game.story.chapter().title)
		var image: Image = level.sprites.near.get_image()
		if image.is_compressed(): image.decompress()
		var grounded := true
		for roof in life.place.roofs:
			for x in [roof[0] + 3, (roof[0] + roof[1]) / 2]:
				var under := false
				for y in range(roof[2] - 1, roof[2] + 3): under = under or image.get_pixel(x, y).a > 0.5
				if not under: print("  nothing under ", roof, " at ", x)
				grounded = grounded and under
		check(grounded, "and everybody in it stands on a roof")
		for fall in life.place.falls:
			var foot: Vector2 = life.stand(fall[0])
			var on_screen: float = foot.x - (fall[0] - 340) * LIFE.NEAR
			if on_screen < 420 or on_screen > 1250: check(false, "landmark at %d stands at %d" % [fall[0], on_screen])
		for motion in [true, false]:
			game.motion_enabled = motion
			for at in [life.place.falls[0][0] - 200, life.place.falls[0][0] + 330.0, life.place.falls[0][0] + 700]:
				enter(slot, at)
				game.clock = 7.3
				await frame("%s-%d" % [game.story.chapter().id, at - life.place.falls[0][0]] if motion else "")
		game.motion_enabled = true
	# Scenery only: with and without it, a run goes the same way.
	var ends := []
	for contrast in [false, true]:
		game.controls.contrast = contrast
		enter(0, 18000)
		for step in 200: game.simulate(1.0 / 60, false)
		await frame()
		ends.append([game.x, game.y, game.district_course.strikes])
	game.controls.contrast = false
	check(ends[0] == ends[1], "nothing in the background touches the run")
	# The flood arrives once, and passes the runner before the first obstacle.
	enter(0, 18000)
	var flood: Dictionary = game.district_course.pieces.list.filter(func(p: Dictionary) -> bool: return p.kind == "flood")[0]
	var pieces = game.district_course.pieces
	game.x = flood.from - 380
	check(pieces.bore_x(flood) > game.x + 1000 and pieces._depth(flood, game.x + 300) == 0, "the flood's front starts off screen, with dry roof before it")
	game.x = flood.from + 200
	check(pieces.bore_x(flood) < game.x and pieces._depth(flood, game.x + 200) > 0.9, "and it has passed before anything has to be jumped")
	# The second flood ends in a hole: everything pours down it, the roof before stays dry.
	enter(0, 30700)
	flood = game.district_course.pieces.list.filter(func(p: Dictionary) -> bool: return p.kind == "flood")[0]
	pieces = game.district_course.pieces
	var dry := true
	for step in 60:
		game.x = 30500 + step * 25
		for at in range(29800, 31340, 20): dry = dry and pieces._depth(flood, at) == 0
	check(dry and pieces.brink(flood) == 31340, "no water reaches the roof on the near side of the hole")
	game.x = 30560
	check(pieces.bore_x(flood) > game.x + 940, "the wave starts off screen")
	game.x = 30800
	check(pieces.bore_x(flood) <= 31340, "and is over the edge before the jump")
	game.x = 31500
	check(pieces._depth(flood, 31350) > 0.9, "and it goes over the edge at full height")
	for want in [[18330.0, "flood0"], [18520.0, "flood1"], [19150.0, "flood2"], [20250.0, "flood3"], [30725.0, "flood7"], [30775.0, "flood8"], [30820.0, "flood9"], [30870.0, "flood10"], [30940.0, "flood11"], [30740.0, "flood6"], [31060.0, "flood4"], [31420.0, "flood5"]]:
		enter(0, want[0] - 120)
		game.obstacles = game.obstacles.filter(func(o: Dictionary) -> bool: return o.x > game.x)
		while game.x < want[0] and game.state == "running": game.simulate(1.0 / 60, false)
		await frame(want[1])
	# The end screen.
	game.story.completed = 7
	game.story.play_chapter(6)
	game.story.play_scene("after")
	game.story.finish_scene()
	check(game.state == "story_end", "skipping the last scene still shows the title")
	for part in [[0.6, ""], [1.32, "end0"], [5.0, "end1"]]:
		game.story.ending.since = part[0]
		await frame(part[1])
	game.story.ending.update(0.1)
	game.motion_enabled = false
	await frame("end-still")
	game.motion_enabled = true
	game.story.completed = 1
	game.story.play_chapter(0)
	game.story.play_scene("after")
	game.story.finish_scene()
	check(game.state == "story_menu", "replaying an earlier chapter does not")
	game.show_menu()
	game.start_run(0)
	for step in 90: game.simulate(1.0 / 60, false)
	await frame("run")
	game.queue_free()
	await process_frame
	await process_frame
	print("LIFE RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
