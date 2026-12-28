extends SceneTree

const STEP := 1.0 / 60.0
var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, description: String) -> void:
	if ok: print("PASS: " + description)
	else:
		push_error("FAIL: " + description)
		failures += 1

func run() -> void:
	var game = load("res://global/app/main.tscn").instantiate()
	if game.get_script() == null:
		check(false, "runner script compiles")
		game.free()
		quit(1)
		return
	game.persist_records = false
	root.add_child(game)
	game.sound_enabled = false
	game.motion_enabled = false
	game.set_physics_process(false)
	var grapple = game.get("grapple")
	check(grapple != null and game.controls != null and is_instance_valid(game.menu), "grapple is available through the normal runner")
	if grapple != null and game.controls != null and is_instance_valid(game.menu):
		check_controls(game)
		for rate in [30, 60, 120]:
			test_swings(game, 1.0 / rate, rate)
		test_early_release(game)
		test_late_manual_release(game)
		test_late_release(game)
		test_let_go(game)
		test_pause_and_retry(game)
		test_input_and_damage(game)
		test_generation(game)
		test_endless_crossing(game)
		test_lower_lane_lead(game)
		test_wallkick_chain(game)
		test_mode_boundaries(game)
	game.queue_free()
	await process_frame
	await process_frame
	print("GRAPPLE RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func check_controls(game) -> void:
	var controls = game.controls
	controls.defaults()
	check(controls.ACTIONS.has("grapple"), "grapple is a remappable action")
	if not controls.ACTIONS.has("grapple"): return
	var defaults: Dictionary = controls.bindings.grapple.duplicate(true)
	check(KEY_Q in defaults.key and -MOUSE_BUTTON_RIGHT in defaults.key, "default grapple bindings include Q and right mouse")
	check(-1 - JOY_AXIS_TRIGGER_LEFT in defaults.pad, "left trigger is the default controller grapple binding")
	var event := InputEventKey.new()
	event.keycode = KEY_F
	controls.capture_action = "grapple"
	controls.capture_device = "key"
	controls.bind_event(event, "key")
	check(controls.capture_action == "grapple" and controls.bindings.grapple.key == defaults.key, "grapple rebinding rejects a key assigned to fire")
	event.keycode = KEY_G
	controls.bind_event(event, "key")
	check(controls.capture_action.is_empty() and controls.bindings.grapple.key == [KEY_G] and controls.action_for(event, "key") == "grapple", "grapple accepts a different available key")
	controls.defaults()
	var legacy_bindings: Dictionary = controls.bindings.duplicate(true)
	legacy_bindings.erase("grapple")
	legacy_bindings.jump.key = [KEY_Q]
	legacy_bindings.fire.key = [-MOUSE_BUTTON_RIGHT]
	legacy_bindings.phase.pad = [-1 - JOY_AXIS_TRIGGER_LEFT]
	var legacy := ConfigFile.new()
	legacy.set_value("controls", "bindings", legacy_bindings)
	controls.restore(legacy)
	var preserved := true
	for action in legacy_bindings:
		preserved = preserved and controls.bindings[action] == legacy_bindings[action]
	check(preserved, "legacy custom bindings survive collisions with the new grapple defaults")
	var unique := true
	for family in ["key", "pad"]:
		var used := {}
		for action in controls.ACTIONS:
			for code in controls.bindings[action][family]:
				if used.has(code): unique = false
				used[code] = true
	check(unique, "legacy migration never installs two actions on one input")
	var snapshot: Dictionary = controls.bindings.duplicate(true)
	var saved := ConfigFile.new()
	controls.save(saved)
	controls.restore(saved)
	check(snapshot == controls.bindings, "migrated controls survive a save and reload")
	controls.defaults()

func test_swings(game, dt: float, rate: int) -> void:
	load("res://../DEBUG/tests/global/empty_district.gd").open_swings(game)
	check(game.level.active and game.grapple.anchors.size() == 3, "a level starts with three fresh anchors (%d Hz)" % rate)
	if game.grapple.anchors.size() != 3: return
	var original_records := str(game.best_by_difficulty) + str(game.progress.best_scores)
	var saw_attach := false
	var saw_release := false
	var saw_lift := false
	var saw_launch := false
	var saw_forward := true
	var landed := 0
	var saw_roll := false
	var last_completed := 0
	var peak_speed := 0.0
	for frame in int(rate * 25):
		if game.state != "running" or game.x > 3910: break
		var attached: bool = game.grapple.active
		var ready: bool = game.grapple.can_release
		var hold := not ready if attached else wants_anchor(game)
		var previous_position := Vector2(game.x, game.y)
		game.simulate(dt, attached or not game.grounded, false, true, hold)
		if game.grapple.active:
			saw_attach = true
			saw_lift = saw_lift or game.y < game.FLOOR - 100
		if attached and ready and not game.grapple.active:
			saw_release = true
			saw_launch = saw_launch or game.vy < 0
		saw_forward = saw_forward and game.x >= previous_position.x - 0.1
		peak_speed = maxf(peak_speed, (game.x - previous_position.x) / dt)
		if game.grapple.completed > last_completed:
			if game.grounded and is_equal_approx(game.y, game.FLOOR - 100): landed += 1
			saw_roll = saw_roll or game.roll_timer > 0
			last_completed = game.grapple.completed
	check(saw_attach and saw_lift and saw_release and saw_launch, "hook lifts runner and timed release launches upward (%d Hz)" % rate)
	check(saw_forward and peak_speed > game.SPEED * 1.05, "swing preserves forward travel and gains momentum (%d Hz)" % rate)
	check(landed == 3 and game.grapple.completed == 3, "each real landing on an elevated deck counts once (%d Hz)" % rate)
	check(saw_roll, "holding slide after the launch chains a deck landing into a roll (%d Hz)" % rate)
	check(game.state == "running" and game.x > 3910, "three timed swings cross all three gaps (%d Hz), state=%s x=%.1f y=%.1f completed=%d" % [rate, game.state, game.x, game.y, game.grapple.completed])
	check(game.progress.score == 0 and original_records == str(game.best_by_difficulty) + str(game.progress.best_scores), "a level remains unranked (%d Hz)" % rate)

func wants_anchor(game) -> bool:
	for anchor in game.grapple.anchors:
		if not anchor.used and anchor.x - game.x > 0 and anchor.x - game.x <= 250:
			return true
	return false

func attach_first(game) -> bool:
	for frame in 600:
		if game.state != "running": return false
		game.simulate(STEP, false, false, true, true)
		if game.grapple.active: return true
	return false

func test_early_release(game) -> void:
	load("res://../DEBUG/tests/global/empty_district.gd").open_swings(game)
	game.simulate(STEP, false, false, true, true)
	check(not game.grapple.active, "holding beyond anchor range cannot pull the runner")
	var attached := attach_first(game)
	check(attached and not game.grapple.can_release, "hook attaches before the release window")
	if not attached: return
	var first_anchor: Dictionary = game.grapple.anchor
	game.simulate(STEP, false, false, true, false)
	check(not game.grapple.active, "letting go during the approach detaches the hook")
	for frame in 240:
		if game.state != "running" or game.x > first_anchor.x + 490: break
		game.simulate(STEP, false, false, true, false)
	check(game.grapple.completed == 0 and not first_anchor.scored, "premature release cannot award a successful crossing")

func test_late_release(game) -> void:
	load("res://../DEBUG/tests/global/empty_district.gd").open_swings(game)
	var attached := attach_first(game)
	check(attached, "runner attaches when holding too long")
	if not attached: return
	var first_anchor: Dictionary = game.grapple.anchor
	var auto_released := false
	for frame in 240:
		if game.state != "running" or game.x > first_anchor.x + 490: break
		game.simulate(STEP, false, false, true, true)
		if not game.grapple.active: auto_released = true
	check(auto_released, "holding through the release window eventually detaches the rope")
	check(not first_anchor.scored and game.grapple.completed == 0, "automatic release never awards a successful crossing")

func test_late_manual_release(game) -> void:
	load("res://../DEBUG/tests/global/empty_district.gd").open_swings(game)
	var attached := attach_first(game)
	check(attached, "runner attaches for a late manual release")
	if not attached: return
	var first_anchor: Dictionary = game.grapple.anchor
	var cue_time := 0.0
	var released_on_cue := false
	for frame in 240:
		if game.state != "running" or game.x > first_anchor.x + 490: break
		if game.grapple.can_release: cue_time += STEP
		var hold: bool = game.grapple.active and cue_time < 0.30
		if game.grapple.active and not hold: released_on_cue = game.grapple.can_release
		game.simulate(STEP, false, false, true, hold)
	check(released_on_cue and cue_time >= 0.30, "release cue allows at least 300 ms of reaction time")
	check(first_anchor.scored and game.grapple.completed == 1, "manual release after 300 ms of reaction time still lands and scores")

## One frame too early, the first good frame, and never.
func test_let_go(game) -> void:
	for way in ["early", "timed", "late"]:
		load("res://../DEBUG/tests/global/empty_district.gd").open_swings(game)
		if not attach_first(game):
			check(false, "runner attaches for a %s release" % way)
			continue
		var point: Dictionary = game.grapple.anchor
		check(not point.has("let_go"), "nothing is decided while the rope is held")
		var clicks: int = game.grapple.clicks
		var closed := 0
		var frames := 0
		while game.grapple.active and frames < 240:
			frames += 1
			var next: float = game.grapple.angle + game.grapple.angular_speed * STEP * 1.6
			var hold := true
			if way == "early": hold = next < game.grapple.RELEASE_ANGLE
			elif way == "timed": hold = not game.grapple.can_release
			game.simulate(STEP, false, false, true, hold)
			if game.grapple.active and (game.crossings.jaws(point, true) == 0) != game.grapple.can_release: closed += 1
		check(closed == 0, "the jaws are shut exactly while letting go counts (%d frames off)" % closed)
		check(point.get("let_go", "") == way, "a %s release is told apart: %s" % [way, point.get("let_go", "nothing")])
		check(game.grapple.clicks - clicks == (0 if way == "early" else 1), "the good moment clicks once, a release before it never does")
		var before: int = game.grapple.completed
		for frame in 200:
			if game.state != "running" or game.x > point.x + 520: break
			game.simulate(STEP, false, false, true, false)
			game.grapple.after_move()
		check(point.scored == (way == "timed") and game.grapple.completed - before == int(way == "timed"), "a %s release counts %s, however often the landing is looked at" % [way, "once" if way == "timed" else "for nothing"])

func test_pause_and_retry(game) -> void:
	load("res://../DEBUG/tests/global/empty_district.gd").open_swings(game)
	var attached := attach_first(game)
	check(attached, "runner can attach before pausing")
	if not attached: return
	var position := Vector2(game.x, game.y)
	var vertical_speed: float = game.vy
	var release_ready: bool = game.grapple.can_release
	game.handle_action("pause")
	game.simulate(1.0, false, false, true, false)
	check(game.state == "paused" and game.grapple.active and Vector2(game.x, game.y) == position and game.vy == vertical_speed and game.grapple.can_release == release_ready, "pause freezes rope motion and release state")
	game.handle_action("pause")
	game.simulate(STEP, false, false, true, false)
	check(game.state == "running" and not game.grapple.active, "releasing grapple while paused detaches when gameplay resumes")
	game.restart_run()
	check(not game.grapple.active and game.grapple.completed == 0, "retry clears the rope")

func test_input_and_damage(game) -> void:
	game.start_run(0)
	game.reset(332211)
	game.state = "running"
	game.extend_course(90000)
	if game.grapple.anchors.is_empty():
		check(false, "Endless has a grapple crossing for input testing")
		return
	var first: Dictionary = game.grapple.anchors[0]
	prepare_crossing(game, first)
	Input.action_press("runner_grapple")
	for frame in 100:
		if game.state != "running" or game.grapple.active: break
		game._physics_process(STEP)
	var attached: bool = game.grapple.active
	check(attached, "normal physics input polling attaches the grapple")
	Input.action_release("runner_grapple")
	if not attached: return
	game.take_hit("TEST DAMAGE", 0.0, 0.1)
	check(not game.grapple.active and game.grapple.completed == 0 and not first.scored, "taking damage interrupts the swing without a completion award")
	game.retry_route()
	check(not game.grapple.active and game.grapple.completed == 0, "route retry removes an interrupted swing")

func test_generation(game) -> void:
	game.start_run(1)
	game.reset(332211)
	game.extend_course(90000)
	var signature: String = str(game.grapple.anchors)
	var size: int = game.grapple.anchors.size()
	check(size > 0, "Endless generates authored grapple crossings")
	game.retry_route()
	game.extend_course(90000)
	check(str(game.grapple.anchors) == signature, "same seed regenerates identical fresh anchors")
	game.x = 88000.0
	game.simulate(STEP, false)
	check(game.grapple.anchors.size() < size and game.grapple.anchors.all(func(anchor: Dictionary) -> bool: return anchor.x + 475 > game.x - 1200), "old grapple anchors retire behind the runner")

func test_endless_crossing(game) -> void:
	game.start_run(0)
	game.reset(332211)
	game.state = "running"
	game.extend_course(90000)
	if game.grapple.anchors.is_empty():
		check(false, "Endless has a crossing to test")
		return
	var first: Dictionary = game.grapple.anchors[0]
	prepare_crossing(game, first)
	var gap_jumped := false
	for frame in 240:
		if game.state != "running" or game.x > first.x + 500: break
		for gap in game.gaps:
			var distance: float = gap.x - game.x
			if game.grounded and distance > 40 and distance < 65:
				game.jump_buffer = 0.14
				gap_jumped = true
		game.simulate(STEP, false)
	check(gap_jumped and game.state == "running" and game.x > first.x + 500 and game.stumble == 0 and not first.used and not first.scored, "ordinary jump clears the optional grapple crossing through the lower lane")
	game.reset(332211)
	game.state = "running"
	game.extend_course(90000)
	first = game.grapple.anchors[0]
	prepare_crossing(game, first)
	var award_frame := -1
	var extra_award := false
	for frame in 240:
		if game.state != "running" or game.x > first.x + 500: break
		var hold: bool = not game.grapple.can_release if game.grapple.active else wants_anchor(game)
		game.simulate(STEP, false, false, true, hold)
		if first.scored and award_frame < 0: award_frame = frame
		if game.grapple.completed > 1: extra_award = true
	check(award_frame >= 0 and first.scored and first.used and game.grapple.completed == 1 and not extra_award and game.progress.combo > 0, "clean ranked landing awards Flow once")

func prepare_crossing(game, anchor: Dictionary) -> void:
	game.x = anchor.x - 260.0
	game.y = game.FLOOR
	game.grounded = true
	game.vy = 0.0
	game.lead = game.DIFFICULTIES[game.difficulty].start
	# Keep the real terrain and generated crossing. Avoid unrelated upgrades
	# caused by advancing from the start to an already-generated district.
	game.director.district_index = int((game.x - 100.0) / game.director.LENGTH)

func test_lower_lane_lead(game) -> void:
	game.start_run(1)
	game.reset(332211)
	game.state = "running"
	game.extend_course(90000)
	if game.grapple.anchors.is_empty():
		check(false, "Normal has a grapple crossing for lead recovery")
		return
	var first: Dictionary = game.grapple.anchors[0]
	prepare_crossing(game, first)
	var exit_x: float = first.x + game.grapple.DECK_END
	for frame in 240:
		if game.state != "running" or game.x + game.SPEED * STEP > exit_x: break
		for gap in game.gaps:
			var distance: float = gap.x - game.x
			if game.grounded and distance > 40 and distance < 65:
				game.jump_buffer = 0.14
		game.simulate(STEP, false)
	check(game.state == "running" and game.x <= exit_x and game.x + game.SPEED * STEP > exit_x and game.stumble == 0, "Normal lower route reaches the deck exit without damage")
	# A depleted pursuit lead leaves enough headroom to see the full reward.
	game.lead = 100.0
	var score_before: float = game.progress.score
	var combo_before: int = game.progress.combo
	var position_before: float = game.x
	game.simulate(STEP, false)
	var expected_lead: float = 100.0 - STEP * game.DIFFICULTIES[1].pressure + 2.0 * game.DIFFICULTIES[1].reward
	check(is_equal_approx(game.lead, expected_lead), "clean lower route restores two ordinary clears of pursuit lead, expected %.2f got %.2f" % [expected_lead, game.lead])
	check(is_equal_approx(game.progress.score - score_before, (game.x - position_before) / 10.0) and game.progress.combo == combo_before and not first.scored, "lower-route recovery gives no extra style or grapple credit")
	var lead_before: float = game.lead
	game.simulate(STEP, false)
	check(game.lead < lead_before, "lower-route lead reward does not repeat on subsequent frames")
	# Revisit the same marker with damage registered inside the crossing.
	game.x = position_before
	game.lead = 100.0
	game.take_hit("TEST DAMAGE", 0.0, 0.0)
	game.simulate(STEP, false)
	check(is_equal_approx(game.lead, 100.0 - STEP * game.DIFFICULTIES[1].pressure), "a damaged crossing cannot claim the clean exit recovery")

func test_wallkick_chain(game) -> void:
	game.start_run(0)
	game.reset(332211)
	game.state = "running"
	game.extend_course(90000)
	if game.grapple.anchors.is_empty():
		check(false, "Endless has a grapple crossing for the wall kick chain")
		return
	var first: Dictionary = game.grapple.anchors[0]
	prepare_crossing(game, first)
	game.x = first.x + game.crossings.WALL_X - 80.0
	game.jump_buffer = 0.14
	var attached_after_kick := false
	for frame in 240:
		if game.state != "running" or game.x > first.x + 500: break
		if game.wallrun_timer > 0 and game.wallkicks == 0:
			game.jump_buffer = 0.14
		var hold: bool = not game.grapple.can_release if game.grapple.active else wants_anchor(game)
		game.simulate(STEP, false, true, true, hold)
		if game.wallkicks > 0 and game.grapple.active: attached_after_kick = true
	check(game.wallruns == 1 and game.wallkicks == 1 and attached_after_kick, "real wall run and wall kick chain directly into the grapple")
	check(first.scored and game.grapple.completed == 1, "wall-kick entry can still release onto and score the deck")

func test_mode_boundaries(game) -> void:
	game.start_run(1)
	game.extend_course(90000)
	check(not game.grapple.anchors.is_empty(), "Run has grapple crossings")
	load("res://../DEBUG/tests/global/empty_district.gd").open(game)
	check(game.grapple.anchors.is_empty() and not game.grapple.active, "a story level keeps its own movement layout")
