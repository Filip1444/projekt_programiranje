extends SceneTree

const PATH := "user://story-progress-test.cfg"
var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, description: String) -> void:
	if ok: print("PASS: " + description)
	else:
		push_error("FAIL: " + description)
		failures += 1

func clean() -> void:
	for suffix in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(PATH + suffix): DirAccess.remove_absolute(PATH + suffix)

func launch():
	var game = load("res://global/app/main.tscn").instantiate()
	game.store.path = PATH
	root.add_child(game)
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	return game

func close(game) -> void:
	game.persist_records = false
	game.free()

func key(code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		root.push_input(event)
		await process_frame

func reopen(game):
	close(game)
	return launch()

## Quits in every place a player can, opens the game again and goes on from there.
func interruptions() -> void:
	clean()
	var game = launch()
	var story = game.story
	# The first checkpoint of a district, the boss, and what comes after the boss.
	for want in [["lowline", 1, 2], ["span", 3, 5], ["blackout", 4, 6], ["blackout", 7, 6], ["archive", 7, 3]]:
		var at: int = story.CHAPTERS.index_of(want[0])
		story.completed = at
		story.saved_checkpoint = [0, 0]
		story.rank.forget()
		story.play_chapter(at)
		story.finish_scene()
		story.rank.hits = 2
		story.reach_checkpoint(want[1], want[2])
		game = reopen(game)
		story = game.story
		story.resume()
		story.finish_scene()
		var level = game.district_course
		var right: bool = story.completed == at and level.delivered == want[2] and story.rank.hits == 2 and story.rank.retries == 1 and game.state == "running"
		match want[1]:
			1: right = right and level.section == 1 and not level.in_boss()
			3: right = right and level.in_boss() and level.armor == level.boss_armor and level.strikes == 3
			4: right = right and level.in_boss() and level.second and level.armor == level.SECOND
			7: right = right and level.last != null and not level.in_boss()
		check(right, "%s, quit at checkpoint %d: back there with %d found, 2 hits and the one retry it costs" % [want[0], want[1], want[2]])
		game = reopen(game)
		story = game.story
		check(story.rank.kept == [2, 1], "and quitting again does not take the retry back")
	# The rank screen of an ordinary district.
	story.completed = 1
	story.furthest = 1
	story.play_chapter(1)
	story.finish_scene()
	story.complete()
	var earned: int = story.rank.best_of("span")
	game = reopen(game)
	story = game.story
	story.resume()
	check(story.scene == "after" and story.index == 1 and story.rank.best_of("span") == earned, "quit on the rank: the closing scene is still to come, and the rank is kept")
	story.finish_scene()
	game = reopen(game)
	story = game.story
	check(not story.pending_scene and story.completed == 2, "and it comes only once")
	# The end of the chapter, quit in each part of it.
	for part in ["after", "end", "roof", "rank"]:
		story.completed = 6
		story.pending_scene = false
		story.play_chapter(6)
		story.finish_scene()
		story.complete()
		if part != "after": story.finish_scene()
		if part in ["roof", "rank"]: story.leave_end()
		if part == "rank": story.finish_scene()
		game = reopen(game)
		story = game.story
		check(story.finished() and story.pending_scene == (part != "rank") and story.rank.best_of("blackout") >= 0, "the ending, quit in \"%s\", is finished and its rank kept" % part)
		if part == "rank": check(story.play_chapter(6) and story.replaying, "and it can be played again")
		else:
			story.resume()
			story.finish_scene()
			story.leave_end()
			var reached: bool = story.scene == "roof"
			story.finish_scene()
			check(reached and not story.pending_scene and game.state == "story_menu", "and the rest of it can still be seen")
	# The Black File: all seven names, and it stays.
	for found in [3, 7]:
		story.black_file = false
		story.completed = 4
		story.play_chapter(4)
		story.finish_scene()
		game.district_course.delivered = found
		story.complete()
		game = reopen(game)
		story = game.story
		check(story.completed == 5 and story.black_file == (found == 7), "%d of 7 names: the story goes on, and the file is %s" % [found, "kept" if found == 7 else "not"])
		story.resume()
		var usual: int = story.chapter().after.size()
		check(story.scene == "after" and story.parcels == found and story.lines().size() == usual + (2 if found == 7 else 0), "and the closing scene still knows about the %d" % found)
		# The same district once more, before that scene was ever watched.
		if found == 7:
			story.play_chapter(4)
			story.finish_scene()
			game.district_course.delivered = 1
			story.complete()
			game = reopen(game)
			story = game.story
			story.resume()
			check(story.parcels == 1 and story.black_file and story.lines().size() == usual, "run again with one, it is about the one, and the badge stays")
			story.pending_parcels = -1
			game.save_progress()
			game = reopen(game)
			story = game.story
			story.resume()
			check(story.parcels == -1 and story.lines().size() == usual + 2, "a save from before that keeps the lines of the complete file")
	# A worse replay, left half way, and one finished.
	story.completed = 5
	story.furthest = 5
	story.saved_checkpoint = [2, 4]
	story.rank.kept = [1, 0]
	story.rank.best["lowline"] = 5
	game.save_progress()
	story.play_chapter(0)
	story.finish_scene()
	game.district_course._reach(1)
	story.open_menu()
	game = reopen(game)
	story = game.story
	check(story.completed == 5 and story.saved_checkpoint == [2, 4] and story.rank.kept == [1, 0], "leaving a replay half way keeps the place in the story")
	story.play_chapter(0)
	story.finish_scene()
	story.rank.hits = 9
	story.complete()
	game = reopen(game)
	story = game.story
	check(story.completed == 5 and story.saved_checkpoint == [2, 4] and story.rank.best_of("lowline") == 5 and story.black_file, "and a worse one leaves the best rank alone")
	# Starting over.
	game.progress.best_scores.normal = 1234
	story.begin_new()
	game = reopen(game)
	story = game.story
	check(story.completed == 0 and story.saved_checkpoint == [0, 0] and story.furthest == 5 and story.black_file and story.rank.best_of("lowline") == 5 and game.progress.best_scores.normal == 1234 and game.roster.unlocked("cinder"), "START OVER clears the districts and keeps the ranks, runners, records and the Black File")
	# A ruined profile beside a good backup.
	story.completed = 4
	game.save_progress()
	game.save_progress()
	close(game)
	var broken := FileAccess.open(PATH, FileAccess.WRITE)
	broken.store_string("[story]\ncompleted=")
	broken.close()
	game = launch()
	check(game.story.completed == 4 and game.story.black_file, "a ruined profile comes back from its backup")
	game.save_progress()
	close(game)
	game = launch()
	check(game.story.completed == 4, "and saving on top of it loses nothing")
	close(game)

func run() -> void:
	clean()
	var legacy := ConfigFile.new()
	legacy.set_value("records", "style_scores", {"normal": 4})
	legacy.save(PATH)
	var game = launch()
	var story = game.story
	var last: int = story.CHAPTERS.LIST.size() - 1
	check(story.completed == 0 and not story.pending_scene and game.progress.best_scores.normal == 4, "a save from before the story keeps its progress and starts at chapter one")
	check(not story.play_chapter(1) and not story.play_chapter(-1) and not story.play_chapter(99) and not story.active, "locked and unknown chapters cannot start")

	# Text has to fit the radio card and the dialogue box.
	var fits := true
	for level in story.CHAPTERS.LIST:
		for call in level.calls:
			var rows: PackedStringArray = call.line.split("\n")
			if rows.size() > 2: fits = false
			for row in rows:
				if game.font.get_string_size(row, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x > 337:
					fits = false
					print("  too wide: ", row)
		for spoken in level.before + level.after + level.get("roof", []):
			if game.font.get_multiline_string_size(spoken[1], HORIZONTAL_ALIGNMENT_LEFT, 960, 28).y > 80:
				fits = false
				print("  too long: ", spoken[1])
	var named := false
	var kept := true
	for level in story.CHAPTERS.LIST:
		var voices: Array = level.before.map(func(spoken: Array) -> String: return spoken[0])
		voices.append_array(level.calls.map(func(call: Dictionary) -> String: return call.who))
		voices.append_array(level.after.map(func(spoken: Array) -> String: return spoken[0]))
		for voice in voices:
			if voice == "switch": named = true
			elif voice == "unknown" and named: kept = false
		if named != (story.CHAPTERS.index_of(level.id) >= 3): kept = false
	# The voices stay apart, and every mood exists.
	var sounds := {"hush": true, "vesper": true, "parity": true, "cinder": true}
	var moods := {}
	for level in story.CHAPTERS.LIST:
		var finale: bool = level.id == "blackout"
		var said: Array = level.before + level.calls.map(func(call: Dictionary) -> Array: return [call.who, call.line, call.get("mood", "calm")]) + ([] if finale else level.after)
		for spoken in said + (level.after if finale else []): moods[spoken[2] if spoken.size() > 2 else "calm"] = true
		for spoken in said:
			var words: String = spoken[1]
			match spoken[0]:
				"hush": if words != words.to_lower() or words.ends_with("."): sounds.hush = false
				"vesper": if words.ends_with(".") and not words.ends_with("..."): sounds.vesper = false
				"parity": if not words.ends_with(".") or "'" in words or "!" in words: sounds.parity = false
				"cinder": if spoken.size() < 3 and not words.ends_with("!") and level.id != "foundry": sounds.cinder = false
	check(sounds.values().all(func(kept_voice: bool) -> bool: return kept_voice), "Hush, Vesper, Parity and Cinder keep their own way of talking %s" % sounds)
	check(moods.size() == 5 and moods.keys().all(func(mood: String) -> bool: return mood in load("res://global/story/portraits.gd").MOODS), "every mood is used, and none is misspelled")
	check(kept, "Switch stays unnamed until the end of the Foundry")
	check(fits, "every radio call and scene line fits its panel")

	# Win chapter one, then quit in the middle of its closing scene.
	game.difficulty = 2
	story.play_chapter(0)
	check(game.state == "story_scene" and story.scene == "before", "a chapter opens with its scene")
	await key(KEY_ENTER)
	check(story.beat == 1, "Enter moves to the next line")
	story.finish_scene()
	check(game.state == "running" and game.district() != null and story.runner() == "vesper", "the scene leads into the level")
	game.level.fail("TEST")
	check(game.state == "story_result" and story.completed == 0, "failing offers a retry without progress")
	story.failed("AGAIN")
	check(story.title == "TEST", "a second failure in the same frame is ignored")
	game.handle_action("reload")
	check(game.state == "running" and game.level.completed == 0 and game.x == 100.0, "retry restarts the level without replaying the scene")
	game.district_course._reach(2)
	check(story.checkpoint == 2, "a new section is a checkpoint")
	close(game)
	game = launch()
	story = game.story
	story.resume()
	story.finish_scene()
	check(game.district_course.section == 2 and game.x == game.district_course.sections[2] and story.called.size() > 0, "the checkpoint survives a restart, without repeating old radio calls")
	story.restart_chapter()
	check(game.district_course.section == 0 and game.x == 100.0 and story.saved_checkpoint == [0, 0], "restarting the chapter clears its checkpoint")
	story.complete()
	story.complete()
	check(story.completed == 1 and story.pending_scene and game.state == "story_rank", "finishing unlocks exactly one chapter and shows its rank")
	story.leave_rank()
	check(game.state == "story_scene" and story.scene == "after", "the closing scene follows the rank")
	close(game)
	game = launch()
	story = game.story
	check(story.completed == 1 and story.pending_scene and game.difficulty == 2, "progress, the unwatched scene and the chosen difficulty survive a restart")
	story.resume()
	check(game.state == "story_scene" and story.scene == "after" and story.index == 0, "Continue returns to the unwatched scene")
	story.finish_scene()
	check(not story.pending_scene and story.index == 1 and story.scene == "before", "then moves on to the next chapter")
	game.handle_action("pause", true)
	check(game.state == "story_menu" and not story.active, "Escape leaves a scene for the story menu")

	# The story must not touch the records of Run.
	var records := var_to_str([game.best_by_difficulty, game.progress.best_scores])
	story.play_chapter(0)
	check(story.replaying, "a finished chapter opens as a replay")
	story.finish_scene()
	story.complete()
	story.leave_rank()
	story.finish_scene()
	check(story.completed == 1 and game.state == "story_menu", "a replay leaves the main story where it was")
	for at in range(1, last + 1):
		story.completed = at
		story.play_chapter(at)
		story.finish_scene()
		check(game.state == "running" and story.objectives_done() == 0, "%s starts clean" % story.chapter().id)
		match story.chapter().id:
			"ward", "signal_ward": check(game.entangle_ready(), "Hush can entangle")
			"foundry":
				var level = game.district_course
				var wall: Dictionary = level.barricades[0]
				game.x = wall.x - 200
				check(game.combat_mode and not wall.broken and level.shot_at(level.scrap_rect(wall)) and wall.broken, "Cinder breaks a scrap wall with one shot")
			"skybridge":
				check(not game.district_course.take_hit() and game.district_course.strikes == 3, "Parity's plating absorbs the first hit")
				game.district_course.hurt_time = 0
				check(game.district_course.take_hit() and game.district_course.strikes == 2, "the second hit counts")
				story.retry()
				check(story.plating and game.district_course.strikes == 3, "retry restores the plating")
				game.district_course.fail("SIGNAL LOST")
				check(game.state == "story_result", "a failure stays in the story")
				story.retry()
			"blackout": check(game.runner_id() == "switch" and not game.can_entangle(), "Switch starts as Switch")
		story.complete()
	check(story.finished(), "the last chapter finishes the story")
	check(var_to_str([game.best_by_difficulty, game.progress.best_scores]) == records, "the story never changes the records of Run")
	story.finish_scene()
	check(game.state == "story_end" and story.finished(), "the last scene leads to the title")
	var said: Array = game.menu.screen.find_children("*", "Label", true, false).filter(func(label: Label) -> bool: return not label.text.is_empty())
	check(said.is_empty() and game.menu.navigation.all(func(button: Button) -> bool: return button.text.is_empty()), "with nothing else written on it")
	await key(KEY_ENTER)
	check(game.state == "story_end" and story.ending.since < 2.0, "an early press does not skip it")
	story.ending.update(9.0)
	check(game.state == "story_scene" and story.scene == "roof" and story.pending_scene, "it goes on by itself to the runners on their roof")
	story.finish_scene()
	check(game.state == "story_rank" and not story.pending_scene, "and then to the rank")
	story.open_menu()
	check(game.state == "story_menu" and not story.active, "and from there to the story menu")

	# Leaving for Run clears every trace of the story.
	story.play_chapter(5)
	story.finish_scene()
	game.start_run(1)
	check(not story.active and not story.plating and not game.combat_mode and game.state == "running" and game.current_record_id() == "normal", "Run starts without story state")
	game.show_menu()

	story.completed = 3
	story.open_menu()
	await process_frame
	var locked: Array = game.menu.navigation.filter(func(button: Button) -> bool: return button.disabled)
	check(locked.size() == last - 3, "the menu locks only the chapters ahead")
	game.state = "story_reset"
	game.menu.refresh()
	await process_frame
	await key(KEY_ENTER)
	check(story.completed == 3, "the reset screen defaults to keeping progress")
	story.begin_new()
	check(story.completed == 0 and story.index == 0 and game.state == "story_scene", "starting over goes back to chapter one")
	close(game)

	# A save that finished the story before the third objectives: every district is locked
	# again, the runners are kept, and it only happens once.
	clean()
	var old := ConfigFile.new()
	old.set_value("story", "version", 1)
	old.set_value("story", "completed", 7)
	old.set_value("story", "furthest", 7)
	old.save(PATH)
	game = launch()
	check(game.story.completed == 0 and not game.story.play_chapter(6) and game.story.unlocked(0), "a story finished in an older version starts at district one, with the last one locked")
	check(game.roster.unlocked("parity") and game.roster.unlocked("cinder") and game.story.finished_before == 7, "its runners stay unlocked")
	game.story.play_chapter(0)
	game.story.finish_scene()
	game.story.complete()
	close(game)
	game = launch()
	check(game.story.completed == 1 and game.story.unlocked(1) and not game.story.unlocked(2), "and progress after that is kept")
	close(game)

	for bad in [["x", true], [-4, "yes"], [99, 3], [0, true]]:
		var config := ConfigFile.new()
		config.set_value("story", "version", 2)
		config.set_value("story", "completed", bad[0])
		config.set_value("story", "pending_scene", bad[1])
		clean()
		config.save(PATH)
		game = launch()
		check(game.story.completed in [0, last + 1] and not game.story.pending_scene, "a damaged story entry %s loads safely" % [bad])
		close(game)
	interruptions()
	clean()
	await process_frame
	await process_frame
	print("STORY PROGRESS RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
