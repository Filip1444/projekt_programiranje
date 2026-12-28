extends SceneTree

## Capture the actual text submitted by the game's normal draw callback.
## This uses the same rendering code for gameplay, warnings and map details.
class HudProbe extends "res://global/player/runner.gd":
	var drawn_labels: Array[Dictionary] = []

	func _draw() -> void:
		drawn_labels.clear()
		super._draw()

	func text_at(words: String, pos: Vector2, size: int, color: Color = CREAM) -> void:
		drawn_labels.append({"text": words, "pos": pos, "size": size, "color": color})
		super.text_at(words, pos, size, color)

var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func capture(game: HudProbe) -> Array[Dictionary]:
	game.queue_redraw()
	await process_frame
	await process_frame
	return game.drawn_labels.duplicate(true)

func texts(labels: Array[Dictionary]) -> Array[String]:
	var result: Array[String] = []
	for label in labels: result.append(label.text)
	return result

func run() -> void:
	var game := HudProbe.new()
	game.persist_records = false
	root.add_child(game)
	game.set_physics_process(false)
	game.motion_enabled = false
	game.sound_enabled = false
	game.controls.defaults()
	await test_pursuit(game)
	await test_hunted(game)
	await test_grapple(game)
	await test_story(game)
	game.queue_free()
	await process_frame
	await process_frame
	print("HUD RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func test_pursuit(game: HudProbe) -> void:
	game.start_run(1)
	game.obstacles.clear()
	game.gaps.clear()
	game.routes.clear()
	game.parkour.clear()
	game.grapple.clear()
	game.ghost.playback.clear()
	game.ghost.enabled = true
	# All these objects are within drawing range at once. Route marking and
	# hazard shapes should communicate them without permanent instruction text.
	game.obstacles.append({"x": 180.0, "kind": "crate", "hit": false, "passed": false})
	game.obstacles.append({"x": 300.0, "kind": "beam", "hit": false, "passed": false})
	game.parkour.add_billboard(440)
	game.parkour.add_panel(550)
	game.parkour.add_crane(600, true)
	game.parkour.add_fork(700)
	game.crossings.add_anchor(970)
	game.notice_time = 0.0
	check(game.hud.titled(), "a run opens with the name of the district")
	game.hud.clear()
	game.cues.learned = {"jump": true, "slide": true}
	var labels := await capture(game)
	var words := texts(labels)
	check(words.size() == 2 and "x1" in words, "pursuit HUD is the score and the multiplier, and nothing else: %s" % [words])
	check(not words.any(func(word: String) -> bool: return word.ends_with(" m") or word == "LEAD"), "and no metres")
	check(labels.all(func(label: Dictionary) -> bool: return label.pos.y > game.hud.CORNER), "quiet gameplay keeps every word in the bottom corners")
	check(not words.any(func(word: String) -> bool: return "GHOST" in word or "RARE CELL" in word) and game.controls.caption("phase") not in words, "empty ghost and another runner's ability add no text")
	game.roster.chosen = "hush"
	for state in [[0.0, 0.0], [1.2, 12.0], [0.0, 7.4]]:
		game.entangled_time = state[0]
		game.entangle_wait = state[1]
		words = texts(await capture(game))
		check(words.size() == 2, "Entanglement is an icon and a bar, ready, active or resting: %s" % [words])
	game.entangle_wait = 0.0
	game.roster.chosen = "vesper"
	game.ghost.playback = [{"time": 0.1, "x": 110.0, "y": game.FLOOR, "slide": false, "grounded": true},
		{"time": 1.0, "x": 400.0, "y": game.FLOOR, "slide": false, "grounded": true}]
	game.clock = 0.0
	words = texts(await capture(game))
	check(not words.any(func(word: String) -> bool: return "GHOST" in word), "ghost pace stays hidden before the first recorded pose")
	game.clock = 0.5
	words = texts(await capture(game))
	check(game.ghost.pace_text() in words, "active route ghost retains its live pace comparison")
	game.clock = 2.0
	words = texts(await capture(game))
	check(not words.any(func(word: String) -> bool: return "GHOST" in word), "finished ghost leaves no stale HUD text")

func test_hunted(game: HudProbe) -> void:
	game.start_run(2)
	game.hud.clear()
	game.grapple.clear()
	for low in [true, false]:
		game.shot_warning = 0.4
		game.shot_y = game.FLOOR - (12.0 if low else 45.0)
		game.shot_low = low
		var words := texts(await capture(game))
		check("JUMP" not in words and "SLIDE" not in words, "a shot is a line to read, not an order")
	game.shot_warning = 0.0

func test_grapple(game: HudProbe) -> void:
	game.story.furthest = 0
	game.cues.learned.clear()
	load("res://../DEBUG/tests/global/empty_district.gd").open(game)
	game.story.index = 0
	game.story.furthest = 0
	game.crossings.add_anchor(900.0, true)
	game.x = 600.0
	var key: String = game.controls.caption("grapple").get_slice(" / ", 0)
	check(key in texts(await capture(game)), "the first anchor shows its key")
	for frame in 120:
		game.simulate(1.0 / 60.0, false, false, true, true)
		if game.grapple.can_release: break
	var words := texts(await capture(game))
	check(game.grapple.can_release and words == ["0 / 0"], "the swing is a ring without a word: %s" % [words])
	game.simulate(1.0 / 60.0, false, false, true, false)
	game.crossings.add_anchor(game.x + 400, true)
	check(key not in texts(await capture(game)), "and the next anchor shows nothing")
	# Somebody who let go at the wrong time sees the key held down, and coming up at the right moment.
	game.cues.miss("letgo")
	check(key not in texts(await capture(game)), "the way there is known already")
	game.grapple.anchors.clear()  # Jumping past that one would count as missing it.
	game.crossings.add_anchor(2000.0, true)
	game.x = 1700.0
	game.y = game.FLOOR
	game.vy = 0.0
	game.grapple.cancel()
	for frame in 200:
		game.simulate(1.0 / 60.0, false, false, true, true)
		if game.grapple.active and game.grapple.angle > 0: break
	check(key in texts(await capture(game)) and game.cues.held(), "the key stays down while the rope swings")
	for frame in 60:
		if game.grapple.can_release: break
		game.simulate(1.0 / 60.0, false, false, true, true)
	check(key in texts(await capture(game)) and not game.cues.held(), "and comes up when it is time")
	game.simulate(1.0 / 60.0, false, false, true, false)
	check(game.cues.known("letgo"), "doing it once is enough")
	for part in ["letgo", "deck"]:
		game.cues.miss(part)
		game.story.active = false
		check(game.cues.known(part), "what went wrong in Story is not explained in Run: " + part)
		game.story.active = true
		check(not game.cues.known(part), "Story still remembers it: " + part)
		game.cues.learn(part)

func enter(game: HudProbe, slot: int, section: int) -> void:
	game.story.completed = slot
	game.story.pending_scene = false
	game.story.saved_checkpoint = [0, 0]
	game.story.play_chapter(slot)
	game.story.saved_checkpoint = [section, 0]
	game.story.play_chapter(slot)
	game.story.launch()
	game.story.called.assign(range(game.story.chapter().calls.size()))
	game.radio.clear()

func test_story(game: HudProbe) -> void:
	for slot in 7:
		enter(game, slot, 0)
		var level = game.district_course
		var name: String = game.story.chapter().title
		check(game.hud.titled() and game.hud.card_big == level.title(), "%s names its first section" % name)
		game.hud.advance(3.0)
		var labels := await capture(game)
		var words := texts(labels)
		check(not game.hud.titled() and level.title() not in words, "and the name leaves again")
		var keys := ["jump", "slide", "fire", "phase", "grapple"].map(func(id: String) -> String: return game.controls.caption(id).get_slice(" / ", 0))
		var written := words.filter(func(word: String) -> bool: return word not in keys)
		check(written.size() == 1, "the count is all that is written: %s" % [words])
		check(not level.shows_health(), "there is no health bar without a boss")
		enter(game, slot, level.boss_section())
		level = game.district_course
		check(level.shows_health() == (level.mode != "away"), "%s's boss has a health bar" % name)
		game.hud.clear()
		for frame in 60: game.hud.advance(1.0 / 60)
		var bar: Array = level.armor_bar()
		check(is_equal_approx(game.hud.health, bar[1]) and bar[1] == bar[2], "it fills up to %d" % bar[2])
		words = texts(await capture(game))
		check("0 / %d" % level.door_total() not in words, "and the objective makes way for the fight")
		level.armor -= 1
		game.hud.advance(1.0 / 60)
		check(game.hud.health == bar[1] - 1 and game.hud.trail > game.hud.health, "a hit leaves it at once and the light follows")
		for frame in 200: game.hud.advance(1.0 / 60)
		check(game.hud.trail == game.hud.health, "until it catches up")
	# The bar never says what to do, so a quiet boss stays quiet.
	game.controls.hud_size = 1.2
	for slot in 7:
		enter(game, slot, 0)
		game.hud.advance(3.0)
		var wide := 0.0
		for label in await capture(game):
			var end: float = label.pos.x + game.font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.size).x
			wide = maxf(wide, end)
			if label.pos.x < 0: wide = INF
		check(wide <= 1280, "large text fits the screen in %s" % game.story.chapter().title)
	game.controls.hud_size = 1.0
