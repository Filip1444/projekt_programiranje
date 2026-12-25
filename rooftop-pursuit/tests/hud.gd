extends SceneTree

## Capture the actual text submitted by the game's normal draw callback.
## This uses the same rendering code for gameplay, warnings and map details.
class HudProbe extends "res://runner.gd":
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
	await test_combat(game)
	await test_practice(game)
	await test_grapple(game)
	await test_missions(game)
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
	game.pickups.clear()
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
	game.pickups.append({"pos": Vector2(260, 380), "taken": false})
	game.notice_time = 0.0
	var labels := await capture(game)
	var words := texts(labels)
	check("SCORE" in words and "LEAD" in words and "10 m" in words and "x1 FLOW" in words, "pursuit HUD shows score, lead, distance and Flow")
	check(labels.all(func(label: Dictionary) -> bool: return label.pos.y <= game.hud.HEIGHT), "quiet gameplay has no text labels across terrain, enemies or bottom control bar")
	check(not words.any(func(word: String) -> bool: return "GHOST" in word or "RARE CELL" in word) and game.controls.caption("phase") not in words, "empty ghost and unavailable Phase add no text")
	game.phase_charges = 1
	words = texts(await capture(game))
	check(game.controls.caption("phase") in words, "Phase binding appears only when a charge is ready")
	game.phase_charges = 0
	game.phase_timer = 3.2
	words = texts(await capture(game))
	check("3.2 s" in words and game.controls.caption("phase") not in words, "active Phase displays its remaining time")
	game.phase_timer = 0.0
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
	game.grapple.clear()
	game.shot_warning = 0.0
	var words := texts(await capture(game))
	check("JUMP" not in words and "SLIDE" not in words, "Hunted has no standing jump or slide instructions")
	game.shot_warning = 0.4
	game.shot_y = game.FLOOR - 12.0
	game.shot_low = true
	game.controls.contrast = true
	var labels := await capture(game)
	check(labels.any(func(label: Dictionary) -> bool: return label.text == "JUMP" and label.color == Color.WHITE), "low fire retains a high-contrast jump warning")
	game.shot_low = false
	words = texts(await capture(game))
	check("SLIDE" in words and "JUMP" not in words, "high fire retains the short slide warning")
	game.shot_warning = 0.0
	words = texts(await capture(game))
	check("JUMP" not in words and "SLIDE" not in words, "shot warning text disappears once the warning ends")
	game.controls.contrast = false

func test_combat(game: HudProbe) -> void:
	game.start_combat()
	game.grapple.clear()
	var words := texts(await capture(game))
	check("ARMOR" in words and "AMMO" in words and "SCORE" in words and "LEAD" not in words, "Combat HUD gives armor, ammunition and score")
	game.gunplay.ammo = 2
	game.gunplay.reload_timer = 0.5
	words = texts(await capture(game))
	check("RELOAD" in words and "AMMO" not in words, "Combat replaces the ammunition label during a reload")

func test_practice(game: HudProbe) -> void:
	game.start_practice("jump")
	var words := texts(await capture(game))
	check(game.practice.title() in words and "0 / 3" in words and words.count(game.practice.hint()) == 1, "practice renders its drill title, count and a single relevant hint")
	check("SCORE" not in words and "LEAD" not in words, "unranked practice has no ranked scoring or pursuit statistics")
	game.start_practice("courier")
	words = texts(await capture(game))
	check(game.practice.title() in words and words.count(game.practice.hint()) == 1, "First Delivery retains its guided tutorial hint")

func test_grapple(game: HudProbe) -> void:
	game.start_practice("grapple")
	game.x = game.grapple.anchors[0].x - 300.0
	var words := texts(await capture(game))
	check("HOLD  " + game.controls.caption("grapple") in words and game.practice.hint() not in words, "grapple gives a nearby binding cue without a duplicate instruction")
	for frame in 120:
		game.simulate(1.0 / 60.0, false, false, true, true)
		if game.grapple.active: break
	words = texts(await capture(game))
	check(game.grapple.active and "HOLD" in words and "RELEASE" not in words, "swing displays the hold cue before the release window")
	for frame in 120:
		game.simulate(1.0 / 60.0, false, false, true, true)
		if game.grapple.can_release: break
	words = texts(await capture(game))
	check(game.grapple.can_release and "RELEASE" in words and "HOLD" not in words, "release cue stays visible at the critical timing window")
	game.simulate(1.0 / 60.0, false, false, true, false)
	words = texts(await capture(game))
	check("RELEASE" not in words, "release cue disappears after detaching")

func test_missions(game: HudProbe) -> void:
	game.challenge_modes.start_daily("2026-12-23")
	game.clock = 12.34
	var words := texts(await capture(game))
	check("DAILY RUN" in words and "12.34 s" in words, "Daily retains gameplay timing")
	game.start_operation()
	words = texts(await capture(game))
	check(game.campaign.stage_name() in words and game.campaign.objective_text() in words, "operation retains its district and active objective")
