extends Node2D

const FLOOR := 520.0
const SPEED := 345.0
const GRAVITY := 1750.0
const JUMP := -690.0
const INK := Color("070b19")
const CREAM := Color("e4eeff")
const MINT := Color("3ef4f2")
const DIFFICULTIES := [
	{"id": "easy", "name": "EASY", "tag": "Find your flow", "start": 300.0, "cruise": 250.0, "pressure": 2.5, "catchup": 30.0, "reward": 14.0, "hit": 55.0, "stun": 0.55, "stumble": 85.0, "shoots": false},
	{"id": "normal", "name": "NORMAL", "tag": "Precision under pressure", "start": 220.0, "cruise": 160.0, "pressure": 6.5, "catchup": 45.0, "reward": 10.0, "hit": 68.0, "stun": 0.35, "stumble": 110.0, "shoots": false},
	{"id": "hunted", "name": "HUNTED", "tag": "Master the crossfire", "start": 205.0, "cruise": 135.0, "pressure": 8.0, "catchup": 55.0, "reward": 10.0, "hit": 80.0, "stun": 0.35, "stumble": 140.0, "shoots": true}
]
var difficulty := 1
var combat_mode := false
var gunplay = preload("res://gunplay.gd").new(self)
var director = preload("res://run_director.gd").new(self)
var practice = preload("res://practice_drills.gd").new(self)
var challenge_modes = preload("res://challenge_modes.gd").new(self)
var parkour = preload("res://parkour.gd").new(self)
var controls = preload("res://controls.gd").new()
var city_audio = preload("res://city_audio.gd").new(self)
var ghost = preload("res://run_ghost.gd").new(self)
var signals = preload("res://signal_trails.gd").new(self)
var campaign = preload("res://campaign.gd").new(self)
var warden = preload("res://warden.gd").new(self)
var operation_previous_difficulty := 1
var operation_has_origin := false
var run_best_distance := 0.0
var last_break_reason := "CLEAN RUN"
var best_clean_distance := 0.0
var clean_start_x := 100.0
var personal_best_passed := false
var terrain_patterns: Array[String] = []
var best_by_difficulty := {"easy": 0.0, "normal": 0.0, "hunted": 0.0}
var course_cursor := 0.0
var hazard_bag: Array[String] = []
var sound_enabled := true
var sounds := {}
var step_timer := 0.0
var audio_pool: Array[AudioStreamPlayer] = []
var art = preload("res://cyber_art.gd").new()
var menu: CanvasLayer
var logo: Texture2D
var font: Font = preload("res://assets/vendor/rajdhani/Rajdhani-SemiBold.ttf")
var x := 100.0
var y := FLOOR
var vy := 0.0
var lead := 290.0
var clock := 0.0
var slide := false
var grounded := true
var grace := 0.1
var jump_buffer := 0.0
var jump_can_cut := false
var stumble := 0.0
var flash := 0.0
var shake := 0.0
var state := "ready"
var message := ""
var cleared := 0
var trails: Array[Vector2] = []
var obstacles: Array[Dictionary] = []
var gaps: Array[Vector2] = []
var course_seed := 0
var course_random := RandomNumberGenerator.new()
var particles: Array[Dictionary] = []
var persist_records := true
var motion_enabled := true
var routes: Array[Dictionary] = []
var pickups: Array[Dictionary] = []
var routes_taken := 0
var vaults := 0
var wallruns := 0
var phase_collected := 0
var phase_charges := 0
var phase_timer := 0.0
var phase_pulse := 0.0
var phased_obstacles := 0
var next_phase_spawn := 0.0
var last_gap_reward := 0.0
var bullets: Array[Dictionary] = []
var fire_cooldown := 5.0
var shot_warning := 0.0
var shot_y := 0.0
var shot_low := false
var shots_fired := 0
var burst_remaining := 0
var shot_hits := 0
var shots_dodged := 0
var damage_grace := 0.0
var vault_timer := 0.0
var wallrun_timer := 0.0
var notice := ""
var notice_time := 0.0
var ambience := 0.0
var progress = preload("res://progression.gd").new()
var music_player: AudioStreamPlayer
var music_enabled := true
var rolls := 0
var wallkicks := 0
var near_misses := 0
var roll_timer := 0.0
var wallkick_timer := 0.0
var landing_squash := 0.0
var spark_timer := 0.0
var takeoff_y := FLOOR
var notice_priority := 0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var logo_source: Texture2D = load("res://assets/branding/night-velocity.png")
	var logo_frame := AtlasTexture.new()
	logo_frame.atlas = logo_source
	# Keep the wordmark and motion accents; exclude isolated alpha speckles
	# in the concept's broad outer padding when fitting the UI.
	logo_frame.region = Rect2(40, 150, 2100, 450)
	logo = logo_frame
	load_audio()
	var progress := ConfigFile.new()
	if progress.load("user://progress.cfg") == OK:
		best_by_difficulty.merge(progress.get_value("records", "difficulty_bests", {}), true)
		difficulty = clampi(progress.get_value("settings", "difficulty", 1), 0, 2)
		sound_enabled = progress.get_value("settings", "sound", true)
		motion_enabled = progress.get_value("settings", "motion", true)
		music_enabled = progress.get_value("settings", "music", true)
		ghost.enabled = progress.get_value("settings", "ghost", true)
	self.progress.restore(progress)
	controls.restore(progress)
	Input.joy_connection_changed.connect(_controller_changed)
	menu = preload("res://menu.gd").new(self)
	add_child(menu)
	reset()
	show_menu()

func load_audio() -> void:
	var base := "res://assets/vendor/"
	sounds = {
		"drone_down": load(base + "warped-city/warped city files/demo/assets/sounds/explosion.ogg"),
		"step": load(base + "impact-sounds/Audio/footstep_concrete_000.ogg"),
		"jump": load(base + "impact-sounds/Audio/impactSoft_medium_000.ogg"),
		"land": load(base + "impact-sounds/Audio/footstep_concrete_002.ogg"),
		"hit": load(base + "impact-sounds/Audio/impactPunch_medium_000.ogg"),
		"click": load(base + "ui-audio/Audio/click1.ogg"),
		"phase": load(base + "warped-city/warped city files/demo/assets/sounds/beam.ogg"),
		"pickup": load(base + "ui-audio/Audio/click3.ogg"),
		"lose": load(base + "music-jingles/Audio/8-Bit jingles/jingles_NES01.ogg")
	}
	for i in 6:
		var player := AudioStreamPlayer.new()
		add_child(player)
		audio_pool.append(player)
	var track: AudioStreamOggVorbis = load(base + "warped-city/warped city files/demo/assets/sounds/sci_fi_platformer02.ogg").duplicate()
	track.loop = true
	music_player = AudioStreamPlayer.new()
	music_player.stream = track
	music_player.volume_db = -25
	add_child(music_player)
	city_audio.setup(track)

func play_sound(key: String) -> void:
	if not sound_enabled or not sounds.has(key) or controls.effects_volume * controls.master_volume <= 0.0: return
	for player in audio_pool:
		if not player.playing:
			player.stream = sounds[key]
			player.volume_db = (-17 if key == "step" else -11) + linear_to_db(maxf(0.0001, controls.effects_volume * controls.master_volume))
			player.play()
			return

func toggle_sound() -> void:
	sound_enabled = not sound_enabled
	if not sound_enabled:
		for player in audio_pool: player.stop()
	save_progress()
	menu.refresh()

func toggle_music() -> void:
	music_enabled = not music_enabled
	if not music_enabled: music_player.stop()
	save_progress()
	menu.refresh()

func save_progress() -> void:
	if not persist_records: return
	var progress := ConfigFile.new()
	progress.load("user://progress.cfg")
	progress.set_value("records", "difficulty_bests", best_by_difficulty)
	progress.set_value("settings", "difficulty", practice.previous_difficulty if practice.active else (operation_previous_difficulty if campaign.active and operation_has_origin else difficulty))
	if challenge_modes.daily_active:
		progress.set_value("settings", "difficulty", challenge_modes.previous_difficulty)
	progress.set_value("settings", "sound", sound_enabled)
	progress.set_value("settings", "motion", motion_enabled)
	progress.set_value("settings", "music", music_enabled)
	progress.set_value("settings", "ghost", ghost.enabled)
	controls.save(progress)
	self.progress.save_to(progress)
	progress.save("user://progress.cfg")

func show_menu() -> void:
	controls.stop_rumble()
	if state in ["running", "paused", "upgrade_select"]: save_best()
	if practice.active: difficulty = practice.previous_difficulty
	practice.active = false
	leave_operation()
	state = "menu"
	for player in audio_pool: player.stop()
	menu.refresh()
	queue_redraw()

func start_run(index: int) -> void:
	if state in ["running", "paused", "upgrade_select"]: save_best()
	leave_operation()
	practice.active = false
	state = "ready"
	combat_mode = false
	difficulty = clampi(index, 0, 2)
	restart_run()
	save_progress()

func start_combat() -> void:
	if state in ["running", "paused", "upgrade_select"]: save_best()
	leave_operation()
	if practice.active: difficulty = practice.previous_difficulty
	practice.active = false
	state = "ready"
	combat_mode = true
	restart_run()

func mode_name() -> String:
	if challenge_modes.daily_active: return "DAILY / " + challenge_modes.daily_date
	if campaign.active: return "OPERATION / " + campaign.stage_name()
	return "COMBAT" if combat_mode else DIFFICULTIES[difficulty].name

func current_record_id() -> String:
	if challenge_modes.daily_active: return "daily:" + challenge_modes.daily_date
	if campaign.active: return "freightline" if campaign.operation_id == "freightline" else "operation"
	return "combat" if combat_mode else DIFFICULTIES[difficulty].id

func best_for(index: int) -> float:
	return float(best_by_difficulty.get(DIFFICULTIES[index].id, 0.0))

func score_best_for(index: int) -> int:
	return int(progress.best_scores.get(DIFFICULTIES[index].id, 0))

func restart_run() -> void:
	if challenge_modes.daily_active:
		challenge_modes.start_daily()
		return
	if campaign.active:
		campaign.retry()
		return
	if state in ["running", "paused", "upgrade_select"]: save_best()
	reset(practice.seed_value if practice.active else 0)
	state = "running"
	menu.refresh()

func resume_run() -> void:
	state = "running"
	menu.refresh()

func _exit_tree() -> void:
	if state in ["running", "paused", "upgrade_select"]: save_best()
	for player in audio_pool:
		player.stop()
		player.stream = null
	if is_instance_valid(music_player):
		music_player.stop()
		music_player.stream = null
	city_audio.stop()

func reset(seed_override: int = 0) -> void:
	warden.reset()
	gunplay.reset()
	x = 100.0
	y = FLOOR
	vy = 0.0
	lead = DIFFICULTIES[difficulty].start
	clock = 0.0
	stumble = 0.0
	flash = 0.0
	shake = 0.0
	slide = false
	grounded = true
	grace = 0.1
	jump_buffer = 0.0
	jump_can_cut = false
	controls.slide_latched = false
	cleared = 0
	step_timer = 0
	phase_charges = 0
	phase_timer = 0
	phase_pulse = 0
	phased_obstacles = 0
	fire_cooldown = 5
	shot_warning = 0
	shots_fired = 0
	burst_remaining = 0
	shot_hits = 0
	shots_dodged = 0
	damage_grace = 0
	last_gap_reward = 0
	bullets.clear()
	vault_timer = 0
	wallrun_timer = 0
	routes_taken = 0
	vaults = 0
	wallruns = 0
	phase_collected = 0
	notice_time = 0
	notice_priority = 0
	rolls = 0
	wallkicks = 0
	near_misses = 0
	roll_timer = 0
	wallkick_timer = 0
	landing_squash = 0
	spark_timer = 0
	takeoff_y = FLOOR
	last_break_reason = "CLEAN RUN"
	best_clean_distance = 0
	clean_start_x = 100
	personal_best_passed = false
	var record_id := current_record_id()
	run_best_distance = float(best_by_difficulty.get(record_id, 0))
	if campaign.active: run_best_distance = 0
	routes.clear()
	pickups.clear()
	trails.clear()
	particles.clear()
	generate_course(seed_override)
	director.reset(course_seed)
	gunplay.reset()
	progress.reset_run(course_seed, difficulty)
	if combat_mode:
		progress.challenges[2] = {"id": "kills", "name": "Destroy 6 drones", "target": 6, "value": 0, "done": false}
	if practice.active: practice.setup()
	signals.reset()
	ghost.reset(course_seed, "%s:%d" % [record_id, campaign.stage] if campaign.active else record_id)
	state = "ready"
	if is_instance_valid(menu): menu.refresh()
	queue_redraw()

func retry_route() -> void:
	if campaign.active:
		campaign.retry()
		return
	if state in ["running", "paused", "upgrade_select"]: save_best()
	var replay_seed := course_seed
	reset(replay_seed)
	state = "running"
	menu.refresh()

func show_practice_menu() -> void:
	if state in ["running", "paused", "upgrade_select"]: save_best()
	leave_operation()
	if practice.active: difficulty = practice.previous_difficulty
	practice.active = false
	state = "practice_select"
	menu.refresh()

func start_practice(id: String) -> void:
	if not practice.NAMES.has(id): return
	if state in ["running", "paused", "upgrade_select"]: save_best()
	leave_operation()
	if not practice.active: practice.previous_difficulty = difficulty
	practice.active = true
	practice.id = id
	combat_mode = false
	difficulty = 0
	reset(practice.seed_value)
	state = "running"
	menu.refresh()

func leave_operation() -> void:
	challenge_modes.exit_run()
	if campaign.active:
		campaign.leave()
		if operation_has_origin: difficulty = operation_previous_difficulty
		combat_mode = false
	operation_has_origin = false
	warden.reset()

func show_operation_menu() -> void:
	if state in ["running", "paused", "upgrade_select"]: save_best()
	if practice.active: difficulty = practice.previous_difficulty
	practice.active = false
	leave_operation()
	state = "operation_map"
	menu.refresh()

func start_operation(stage_index: int = 0, operation_id: String = "blackout") -> void:
	if state in ["running", "paused", "upgrade_select"]: save_best()
	challenge_modes.exit_run()
	challenge_modes.start_contract(operation_id)
	if practice.active: difficulty = practice.previous_difficulty
	practice.active = false
	campaign.start(stage_index, operation_id)

func begin_operation_stage() -> void:
	if not operation_has_origin:
		operation_previous_difficulty = practice.previous_difficulty if practice.active else difficulty
		operation_has_origin = true
	practice.active = false
	combat_mode = campaign.stage == 3 or campaign.operation_id == "freightline"
	difficulty = 1
	reset(campaign.seed_for_stage())
	state = "running"
	campaign.setup_stage()
	menu.refresh()
	queue_redraw()

func toggle_ghost() -> void:
	ghost.enabled = not ghost.enabled
	save_progress()
	menu.refresh()

func next_milestone() -> int:
	# A visible, reachable target beyond the best distance captured at run start.
	return int((floorf(maxf(run_best_distance, x / 10.0) / 250.0) + 1) * 250)

func generate_course(seed_override: int = 0) -> void:
	# Generate ahead, then retire old geometry as the endless run advances.
	var previous_seed := course_seed
	if seed_override > 0: course_seed = seed_override
	else:
		course_random.randomize()
		course_seed = course_random.randi_range(1, 2147483646)
		if course_seed == previous_seed: course_seed += 1
	course_random.seed = course_seed
	parkour.clear()
	obstacles.clear()
	gaps.clear()
	course_cursor = course_random.randf_range(650.0, 850.0)
	next_phase_spawn = course_random.randf_range(4200, 6000)
	hazard_bag.clear()
	terrain_patterns.clear()
	generate_branch(course_cursor)
	course_cursor += 1250.0
	extend_course(3500.0)

func generate_branch(at_x: float, triple_fork: bool = false) -> void:
	var h1 := 124.0 if routes.is_empty() or triple_fork else float([104, 114, 124][course_random.randi_range(0, 2)])
	var h2 := 124.0 if routes.is_empty() or triple_fork else float([104, 114, 124][course_random.randi_range(0, 2)])
	routes.append({"start": at_x, "end": at_x + 1100, "entered": false, "wallrun": false, "h1": h1, "h2": h2, "resolved": false, "clean": true, "upper_exit": false, "fork": triple_fork})
	if not triple_fork:
		obstacles.append({"x": at_x + 260, "kind": "crate", "hit": false, "passed": false})
		gaps.append(Vector2(at_x + 620, at_x + 780))
	if at_x >= next_phase_spawn:
		pickups.append({"pos": Vector2(at_x + 800, FLOOR - h2 - 28), "taken": false})
		next_phase_spawn = at_x + course_random.randf_range(9500, 13500)

func raised_platforms() -> Array[Rect2]:
	var platforms: Array[Rect2] = []
	for route in routes:
		platforms.append(Rect2(route.start + 90, FLOOR - route.h1, 340, 16))
		platforms.append(Rect2(route.start + 565, FLOOR - route.h2, 375, 16))
	platforms.append_array(parkour.fixed_platforms())
	return platforms

func announce(words: String, priority: int = 0) -> void:
	if notice_time > 0.25 and notice_priority > priority: return
	notice = words
	notice_time = 1.8
	notice_priority = priority

func award_style(label: String, points: int) -> void:
	if practice.active: return
	if director.has_upgrade("vault") and label in ["VAULT", "WALL KICK"]: points += 100
	if director.has_upgrade("route") and label == "HIGH ROUTE COMPLETE": points += 150
	progress.add_style(label, points)
	if director.has_upgrade("flow"): progress.combo_time = 8.0
	if not challenge_modes.daily_active and progress.combo >= 20 and progress.record_mastery("flow20"): save_progress()

func update_challenges() -> void:
	if practice.active or challenge_modes.daily_active: return
	var completed: Array[String] = progress.update_challenges({"distance": int(maxf(0, x - 100) / 10), "clean": cleared, "combo": progress.best_combo, "routes": routes_taken, "vaults": vaults, "rolls": rolls, "kicks": wallkicks, "dodges": shots_dodged, "kills": gunplay.kills})
	if not completed.is_empty():
		announce("CHALLENGE COMPLETE  //  " + completed[0].to_upper())
		play_sound("pickup")
		save_progress()
	var changed := false
	if shots_dodged >= 10: changed = progress.record_mastery("dodge10") or changed
	if combat_mode and gunplay.kills >= 30: changed = progress.record_mastery("combat30") or changed
	if changed:
		announce("MASTERY UNLOCK  /  NEW TRAIL IN PROFILE", 2)
		save_progress()

func activate_phase() -> bool:
	if state != "running" or phase_charges == 0 or phase_timer > 0: return false
	if campaign.active: challenge_modes.contract_phase()
	phase_charges -= 1
	phase_timer = 6.0 if director.has_upgrade("phase") else 5.0
	phase_pulse = 0.6
	announce("PHASE ACTIVE  //  OBSTACLES + SHOTS PASS THROUGH")
	play_sound("phase")
	controls.rumble(0.18)
	return true

func extend_course(until: float) -> void:
	# Shuffle authored rhythms, retaining the physical recovery distance between actions.
	while course_cursor < until:
		var offset := fposmod(maxf(0, course_cursor - 100), director.LENGTH)
		if course_cursor > 11000 and (offset > 11000 or offset < 650):
			course_cursor += 800
			continue
		var phase: String = director.phase_name(course_cursor)
		if not campaign.active and not practice.active:
			var setpiece: Dictionary = parkour.setpiece(course_cursor)
			if not setpiece.is_empty():
				terrain_patterns.append(setpiece.name)
				if terrain_patterns.size() > 16: terrain_patterns.pop_front()
				course_cursor += float(setpiece.length)
				continue
		if hazard_bag.is_empty():
			hazard_bag.assign(["HURDLES", "SWITCHBACK", "SKYLINE", "ROOFTOP SPLIT"])
			for i in range(hazard_bag.size() - 1, 0, -1):
				var j := course_random.randi_range(0, i)
				var swap := hazard_bag[i]
				hazard_bag[i] = hazard_bag[j]
				hazard_bag[j] = swap
		var pattern: String = hazard_bag.pop_back()
		terrain_patterns.append(pattern)
		if terrain_patterns.size() > 16: terrain_patterns.pop_front()
		if pattern == "ROOFTOP SPLIT" and offset < 9600:
			generate_branch(course_cursor)
			course_cursor += 1250
			continue
		var sequence: Array = ["crate", "beam"] if pattern == "HURDLES" else (["beam", "gap"] if pattern == "SWITCHBACK" else ["gap", "crate"])
		if phase == "RECOVERY": sequence = ["crate"]
		for kind in sequence:
			if kind == "gap":
				var width := course_random.randf_range(135.0, 155.0) if difficulty == 0 and not combat_mode else course_random.randf_range(165.0, 190.0)
				gaps.append(Vector2(course_cursor, course_cursor + width))
				course_cursor += width
			else:
				obstacles.append({"x": course_cursor, "kind": kind, "hit": false, "passed": false})
			var spacing := 460.0 if phase == "RECOVERY" else (360.0 if difficulty == 0 and not combat_mode else (320.0 if phase == "PRESSURE" else 350.0))
			if phase != "RECOVERY" and (difficulty > 0 or combat_mode): spacing = maxf(300, spacing - mini(4, campaign.stage if campaign.active else int(course_cursor / director.LENGTH)) * 5)
			course_cursor += spacing + course_random.randf_range(0, 70)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var action: String = controls.action_for(event, "key")
	handle_action(action, event.keycode == KEY_ESCAPE, event.keycode == KEY_ENTER)

func _controller_changed(id: int, connected: bool) -> void:
	if connected: return
	for axis in controls.active_axes.keys():
		if axis.x == id: controls.active_axes.erase(axis)
	if Input.get_connected_joypads().is_empty():
		controls.device = "key"
		controls.slide_latched = false
		if is_instance_valid(menu): menu.update_device_hint()

func _input(event: InputEvent) -> void:
	var pad := event is InputEventJoypadButton or event is InputEventJoypadMotion
	var family := "pad" if pad else "key"
	if event is InputEventJoypadMotion:
		var id := Vector2i(event.device, event.axis)
		var direction := int(signf(event.axis_value)) if absf(event.axis_value) > 0.55 else 0
		if controls.active_axes.get(id, 0) == direction: return
		controls.active_axes[id] = direction
		if direction == 0: return
	elif not (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton) or not event.is_pressed() or event.is_echo():
		return
	if controls.device != family:
		controls.device = family
		if is_instance_valid(menu):
			if state == "settings": menu.refresh()
			else: menu.update_device_hint()
	if not controls.capture_action.is_empty():
		controls.bind_event(event, family)
		save_progress()
		menu.refresh()
		get_viewport().set_input_as_handled()
		return
	if state == "accessibility":
		var volume_direction := 0
		if event is InputEventKey and event.keycode in [KEY_LEFT, KEY_RIGHT]:
			volume_direction = -1 if event.keycode == KEY_LEFT else 1
		elif event is InputEventJoypadButton and event.button_index in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]:
			volume_direction = -1 if event.button_index == JOY_BUTTON_DPAD_LEFT else 1
		elif event is InputEventJoypadMotion and event.axis == JOY_AXIS_LEFT_X:
			volume_direction = -1 if event.axis_value < 0 else 1
		if volume_direction != 0 and menu.adjust_volume(volume_direction):
			get_viewport().set_input_as_handled()
			return
	if pad:
		var code: int = controls.event_code(event)
		if state not in ["running", "ready"]:
			if event is InputEventJoypadButton and code == JOY_BUTTON_A:
				var focused := get_viewport().gui_get_focus_owner()
				if focused is Button and not focused.disabled: focused.pressed.emit()
				elif state == "dead": restart_run()
			elif event is InputEventJoypadButton and code == JOY_BUTTON_B:
				handle_action("pause", true)
			elif event is InputEventJoypadButton and code in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]:
				menu.move_focus(-1 if code in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_LEFT] else 1)
			elif event is InputEventJoypadMotion and event.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
				menu.move_focus(-1 if event.axis_value < 0 else 1)
			else:
				handle_action(controls.action_for(event, family))
		else:
			handle_action(controls.action_for(event, family))
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and state in ["running", "ready"]:
		handle_action(controls.action_for(event, family))

func handle_action(action: String, back: bool = false, confirm: bool = false) -> void:
	if state in ["settings", "credits", "profile", "controls", "accessibility"]:
		if back: menu.go_back()
		return
	if action == "menu" and state not in ["menu", "difficulty_select"]:
		show_menu()
		return
	if state in ["menu", "difficulty_select", "practice_select"]:
		if back: show_menu()
		return
	if state == "operation_map":
		if back: show_menu()
		return
	if state == "contract_select":
		if back: show_operation_menu()
		return
	if state == "daily_briefing":
		if back: show_menu()
		return
	if state == "daily_result":
		if back: challenge_modes.open_daily()
		elif action == "reload": restart_run()
		return
	if state in ["operation_break", "operation_result"]:
		if back: show_operation_menu()
		elif action == "reload": campaign.retry()
		return
	if state == "practice_result":
		if back:
			if practice.is_opening(): show_menu()
			else: show_practice_menu()
		elif action == "reload": restart_run()
		return
	if state == "upgrade_select": return
	if action == "fire" and state == "running":
		gunplay.fire()
	if action == "reload":
		if combat_mode and state == "running": gunplay.reload()
		elif not combat_mode or state in ["ready", "dead"]: restart_run()
	if action == "phase":
		if not activate_phase() and state == "running":
			announce("PHASE ALREADY ACTIVE" if phase_timer > 0 else "NO PHASE CHARGE  //  RARE CELLS ON HIGH ROUTES")
	if action == "pause":
		if state == "running":
			state = "paused"
			controls.stop_rumble()
			for player in audio_pool: player.stop()
			menu.refresh()
		elif state == "paused": resume_run()
	if action == "jump":
		if state == "ready": state = "running"
		if state == "running": jump_buffer = 0.14
	if action == "slide" and controls.toggle_slide and state == "running":
		controls.slide_latched = not controls.slide_latched
	if confirm and state in ["ready", "dead"]:
		restart_run()
	queue_redraw()

func has_roof(at_x: float) -> bool:
	for gap in gaps:
		if at_x > gap.x and at_x < gap.y: return false
	return not parkour.panel_open(at_x)

func slide_lock_at(at_x: float) -> bool:
	for obstacle in obstacles:
		if obstacle.kind == "beam" and at_x > obstacle.x - 110 and at_x < obstacle.x + 200: return true
	return false

func _physics_process(delta: float) -> void:
	if state == "running":
		simulate(delta, controls.slide_latched if controls.toggle_slide else controls.held("slide"), controls.held("jump"), true)
		if controls.held("fire"): gunplay.fire()
	queue_redraw()

func _process(delta: float) -> void:
	if motion_enabled and state in ["menu", "difficulty_select", "settings", "credits", "profile", "practice_select", "operation_map"]: ambience += delta
	if is_instance_valid(music_player):
		var target_pitch := 0.98 if director.phase_name() == "RECOVERY" else (1.035 if director.phase_name() == "PRESSURE" else 1.0)
		music_player.pitch_scale = lerpf(music_player.pitch_scale, target_pitch, minf(1, delta))
		var music_level: float = controls.music_volume * controls.master_volume
		if sound_enabled and music_enabled and music_level > 0.0:
			if not music_player.playing: music_player.play()
			var volume := (-21.0 if state == "running" else -26.0) + linear_to_db(music_level)
			music_player.volume_db = lerpf(music_player.volume_db, volume, minf(1, delta * 2))
		elif music_player.playing: music_player.stop()
		city_audio.mix(delta, music_player, city_district(), linear_to_db(maxf(0.0001, music_level)))

func city_district() -> int:
	if not campaign.active: return director.district_index
	return 1 if campaign.operation_id == "freightline" else campaign.stage

func simulate(dt: float, holding_slide: bool, holding_jump: bool = false, variable_jump: bool = false) -> void:
	if state not in ["running", "ready"]: return
	var previous_centre := Vector2(x, y - (12.5 if slide else 32.5))
	extend_course(x + 3500.0)
	obstacles = obstacles.filter(func(o: Dictionary) -> bool: return o.x > x - 1200)
	gaps = gaps.filter(func(g: Vector2) -> bool: return g.y > x - 1200)
	if not practice.active: routes = routes.filter(func(r: Dictionary) -> bool: return r.end > x - 1200)
	pickups = pickups.filter(func(p: Dictionary) -> bool: return p.pos.x > x - 1200)
	parkour.advance(dt)
	clock += dt
	var had_flow: bool = progress.combo > 0
	progress.tick(dt)
	if had_flow and progress.combo == 0: last_break_reason = "FLOW EXPIRED / KEEP CHAINING MOVES"
	roll_timer = maxf(0, roll_timer - dt)
	wallkick_timer = maxf(0, wallkick_timer - dt)
	landing_squash = maxf(0, landing_squash - dt)
	spark_timer = maxf(0, spark_timer - dt)
	var phase_active := phase_timer > 0
	phase_timer = maxf(0, phase_timer - dt)
	phase_pulse = maxf(0, phase_pulse - dt)
	damage_grace = maxf(0, damage_grace - dt)
	vault_timer = maxf(0, vault_timer - dt)
	wallrun_timer = maxf(0, wallrun_timer - dt)
	notice_time = maxf(0, notice_time - dt)
	jump_buffer = maxf(0.0, jump_buffer - dt)
	stumble = maxf(0.0, stumble - dt)
	flash = maxf(0.0, flash - dt)
	shake = maxf(0.0, shake - dt * 20)
	slide = (holding_slide or roll_timer > 0) and grounded
	var was_grounded := grounded
	if grounded: grace = 0.10
	else: grace = maxf(0.0, grace - dt)
	if jump_buffer > 0 and wallrun_timer > 0 and not grounded:
		vy = -640
		jump_can_cut = false
		wallrun_timer = 0
		wallkick_timer = 0.28
		jump_buffer = 0
		wallkicks += 1
		award_style("WALL KICK", 125)
		announce("WALL KICK  //  KEEP CLIMBING")
	if jump_buffer > 0 and grace > 0:
		takeoff_y = y
		roll_timer = 0
		vy = JUMP
		jump_can_cut = variable_jump
		if y >= FLOOR - 2:
			for obstacle in obstacles:
				var distance: float = obstacle.x - x
				if obstacle.kind == "crate" and distance > 0 and distance < 85 and not obstacle.hit:
					obstacle["vaulted"] = true
					vy = -520
					jump_can_cut = false
					vault_timer = 0.42
					vaults += 1
					award_style("VAULT", 85)
					announce("VAULT  //  FLOW KEPT")
					break
		grounded = false
		grace = 0
		jump_buffer = 0
		slide = false
		burst(Vector2(x, y), 6)
		play_sound("jump")
	elif jump_can_cut and (not holding_jump or vy >= -460):
		if not holding_jump: vy = maxf(vy, -460.0)
		jump_can_cut = false
	for route in routes:
		var wall: float = route.start + 90
		if holding_jump and not grounded and not route.wallrun and x > wall - 32 and x < wall + 12 and y > FLOOR - 119 and y < FLOOR - 12:
			wallrun_timer = 0.24
			jump_can_cut = false
			vy = minf(vy, -480)
			route.wallrun = true
			wallruns += 1
			award_style("WALL RUN", 100)
			announce("WALL RUN  //  GO HIGH")
	var old_y := y
	var old_x := x
	var pace := 0.40 if stumble > 0 else (1.28 if parkour.rail_boost > 0 else 1.0)
	x += SPEED * pace * dt
	progress.score += (x - old_x) / 10.0
	vy += (500.0 if wallrun_timer > 0 else GRAVITY) * dt
	y += vy * dt
	grounded = false
	var landing_y := FLOOR if has_roof(x) else INF
	for platform in raised_platforms():
		if x >= platform.position.x and x <= platform.end.x and old_y <= platform.position.y + 1 and y >= platform.position.y:
			landing_y = minf(landing_y, platform.position.y)
	landing_y = parkour.crane_landing(old_y, landing_y)
	if (old_y <= landing_y + 1 or not parkour.rider.is_empty()) and y >= landing_y:
		y = landing_y
		if vy > 200:
			burst(Vector2(x, y), 8, progress.color())
			play_sound("land")
		if vy > 450:
			landing_squash = 0.12
			if vy > 600: controls.rumble(0.075)
			if motion_enabled: shake = maxf(shake, 1.5)
		if holding_slide and vy > 550 and landing_y > takeoff_y + 70:
			roll_timer = 0.36
			slide = true
			rolls += 1
			award_style("LANDING ROLL", 75)
			announce("SOFT LANDING  //  FLOW KEPT")
		vy = 0
		grounded = true
	if was_grounded and not grounded: takeoff_y = old_y
	if slide and grounded and spark_timer == 0:
		burst(Vector2(x - 10, y - 3), 2, progress.color())
		spark_timer = 0.12
	step_timer -= dt
	if grounded and not slide and step_timer <= 0:
		play_sound("step")
		step_timer = 0.23
	var profile: Dictionary = DIFFICULTIES[difficulty]
	if not combat_mode and not practice.active: lead -= dt * (profile.stumble if stumble > 0 else (profile.catchup if lead > profile.cruise else profile.pressure))
	var body := Rect2(x - 13, y - (25.0 if slide else 65.0), 26, 25.0 if slide else 65.0)
	for obstacle in obstacles:
		var ox: float = obstacle.x
		var billboard: bool = obstacle.get("billboard", false)
		var rect := Rect2(ox, FLOOR - 53, 48, 53) if obstacle.kind == "crate" else Rect2(ox, FLOOR - (166 if billboard else 122), 94, 132 if billboard else 88)
		if billboard and slide and grounded and y == FLOOR and x >= ox and x <= ox + 94:
			obstacle["slid_through"] = true
		if phase_active and body.intersects(rect) and not obstacle.get("phased", false):
			obstacle["phased"] = true
			phased_obstacles += 1
		if not obstacle.hit and not obstacle.get("vaulted", false) and not obstacle.get("phased", false) and body.intersects(rect):
			obstacle.hit = true
			var reason := "BILLBOARD  //  SLIDE THROUGH" if billboard else ("OBSTACLE HIT" if combat_mode else "OBSTACLE HIT  //  DRONE CLOSING")
			take_hit(reason, profile.hit, 0.3 if combat_mode else profile.stun)
		if not obstacle.passed and x > ox + 100:
			obstacle.passed = true
			if not obstacle.hit and not obstacle.get("phased", false) and (not billboard or obstacle.get("slid_through", false)):
				cleared += 1
				if billboard: parkour.award("BILLBOARD SLIDE", 125)
				else:
					reward_flow()
					if not obstacle.get("vaulted", false): award_style("CLEAN CLEAR", 75)
	parkour.update(dt, old_x)
	for gap in gaps:
		if gap.y > last_gap_reward and x > gap.y + 16 and y <= FLOOR:
			last_gap_reward = gap.y
			reward_flow()
			award_style("GAP CLEAR", 100)
	for route in routes:
		if not route.entered and x > route.start + 90 and x < route.start + 940 and grounded and y < FLOOR - 100:
			route.entered = true
			routes_taken += 1
			award_style("HIGH ROUTE", 125)
			announce("HIGH ROUTE  //  KEEP YOUR FLOW")
	for route in routes:
		if x > route.start + 565 and x < route.start + 940 and grounded and y < FLOOR - 100:
			route["upper_exit"] = true
		if x > route.end and not route.get("resolved", false):
			route["resolved"] = true
			if route.entered and route.get("upper_exit", false) and route.get("clean", true) and y <= FLOOR:
				award_style("HIGH ROUTE COMPLETE", 300)
				if not practice.active and not challenge_modes.daily_active and progress.record_mastery("upper"): save_progress()
				announce("HIGH ROUTE CLEAN  /  +%d BASE STYLE" % (450 if director.has_upgrade("route") else 300))
			elif not route.entered and not combat_mode:
				lead = minf(DIFFICULTIES[difficulty].start, lead + 7)
				if route.get("fork", false): reward_flow()
	for pickup in pickups:
		if not pickup.taken and phase_charges == 0 and Vector2(x, y - 32).distance_to(pickup.pos) < 29:
			pickup.taken = true
			phase_charges = 1
			phase_collected += 1
			play_sound("pickup")
			announce("PHASE STORED  //  %s FOR %d SECONDS" % [controls.caption("phase"), 6 if director.has_upgrade("phase") else 5])
	if combat_mode: gunplay.update(dt, body, phase_active)
	elif not practice.active: update_combat(dt, body, phase_active)
	signals.update(previous_centre)
	update_challenges()
	ghost.capture()
	trails.append(Vector2(x, y))
	if trails.size() > 180: trails.pop_front()
	for p in particles:
		p.pos += p.vel * dt
		p.vel.y += 800 * dt
		p.life -= dt
	particles = particles.filter(func(p: Dictionary) -> bool: return p.life > 0)
	if state == "dead": return
	if practice.active:
		progress.score = 0
		practice.update(dt)
		return
	if combat_mode and gunplay.health <= 0: end_run("SIGNAL LOST", "Three hits. Shoot incoming drones and keep your route clear.")
	elif not combat_mode and lead < 38: end_run("CAUGHT", "The pursuit caught up. Clean moves restore your lead.")
	elif y > 850: end_run("LOST BELOW", "Watch the roof edges. Jump just before the gap.")
	if challenge_modes.daily_active:
		challenge_modes.update_daily()
		return
	if state == "running" and campaign.active:
		if warden.active: warden.update(dt, body, phase_active)
		if state == "running" and combat_mode and gunplay.health <= 0:
			end_run("SIGNAL LOST", "Three armor hits. Retry the Warden checkpoint.")
		if state == "running": campaign.update(dt, previous_centre, phase_active)
		return
	if state in ["running", "ready"]:
		best_clean_distance = maxf(best_clean_distance, x - clean_start_x)
		if not personal_best_passed and run_best_distance > 0 and x / 10.0 > run_best_distance:
			personal_best_passed = true
			announce("PERSONAL BEST PASSED  /  KEEP GOING", 2)
		director.update(dt)

func reward_flow(clears_for_lead: int = 1) -> void:
	var profile: Dictionary = DIFFICULTIES[difficulty]
	lead = minf(profile.start, lead + clears_for_lead * profile.reward + (5.0 if director.has_upgrade("recovery") else 0.0))

func take_hit(words: String, penalty: float, duration: float) -> void:
	if practice.active:
		practice.fail(words)
		return
	if combat_mode and not gunplay.damage(): return
	if campaign.active: campaign.notify_damage()
	last_break_reason = words
	best_clean_distance = maxf(best_clean_distance, x - clean_start_x)
	clean_start_x = x
	for route in routes:
		if x >= route.start and x <= route.end: route["clean"] = false
	progress.break_combo(words)
	if not combat_mode: lead -= penalty
	stumble = maxf(stumble, duration)
	flash = 0.23
	shake = 7 if motion_enabled else 0
	burst(Vector2(x, y - 25), 13)
	announce(words, 2)
	play_sound("hit")
	controls.rumble(0.13)

func update_combat(dt: float, body: Rect2, phase_active: bool) -> void:
	if DIFFICULTIES[difficulty].shoots:
		if shot_warning > 0:
			shot_warning = maxf(0, shot_warning - dt)
			if shot_warning <= 0:
				bullets.append({"x": x - lead + 30, "y": shot_y, "passed": false})
				shots_fired += 1
				burst_remaining = maxi(0, burst_remaining - 1)
				fire_cooldown = 1.2 if burst_remaining > 0 else maxf(2.8, 3.8 - director.district_index * 0.15)
				play_sound("phase")
		else:
			if director.phase_name() == "RECOVERY" and shots_fired > 0:
				fire_cooldown = maxf(fire_cooldown, 1.2)
				burst_remaining = 0
			else: fire_cooldown -= dt
			if fire_cooldown <= 0:
				if director.phase_name() == "PRESSURE" and burst_remaining == 0:
					burst_remaining = 3
					announce("TRACE SWEEP  /  THREE LOCKED SHOTS", 3)
				shot_low = shots_fired % 2 == 1
				# Do not demand a jump at the same moment the lower lane
				# demands a slide. High shots permit either evasive action.
				if shot_low:
					var impact_x: float = x + SPEED * (0.9 + maxf(0, lead - 30) / (920 - SPEED))
					shot_low = not slide_lock_at(impact_x)
				shot_y = y - (13.0 if shot_low else 45.0)
				shot_warning = 0.9
				announce("LOW SHOT LOCK  //  JUMP" if shot_low else "HIGH SHOT LOCK  //  SLIDE OR JUMP", 2)
	for bullet in bullets:
		var previous_x: float = bullet.x
		bullet.x += 920.0 * dt
		var swept := Rect2(previous_x - 12, bullet.y - 4, bullet.x - previous_x + 24, 8)
		if not bullet.passed and not phase_active and damage_grace == 0 and swept.intersects(body):
			bullet.passed = true
			shot_hits += 1
			damage_grace = 0.6
			take_hit("SHOT HIT  //  DRONE CLOSING", 45, 0.18)
		elif not bullet.passed and bullet.x > x + 40:
			bullet.passed = true
			shots_dodged += 1
			if not phase_active:
				var edge_distance: float = minf(absf(bullet.y - body.position.y), absf(bullet.y - body.end.y))
				if edge_distance < (42 if director.has_upgrade("dodge") else 28):
					near_misses += 1
					award_style("NEAR MISS", 150 + (100 if director.has_upgrade("dodge") else 0))
					burst(Vector2(x - 12, bullet.y), 12, progress.color())
					announce("NEAR MISS  //  +STYLE")
				else: award_style("SHOT DODGE", 80)
	bullets = bullets.filter(func(b: Dictionary) -> bool: return b.x > x - 800 and b.x < x + 1600)

func save_best() -> void:
	if practice.active or challenge_modes.daily_active: return
	ghost.finish()
	if campaign.active and (not campaign.full_run or campaign.retries > 0): return
	var id := current_record_id()
	var distance: float = 3600.0 if campaign.active and campaign.stage == 3 else (campaign.stage * 1200.0 + x / 10.0 if campaign.active else x / 10.0)
	best_by_difficulty[id] = maxf(float(best_by_difficulty.get(id, 0)), distance)
	progress.record_build(id, int(progress.score), campaign.base_seed if campaign.active else course_seed, director.upgrades)
	progress.best_scores[id] = maxi(int(progress.best_scores.get(id, 0)), int(progress.score))
	save_progress()

func end_run(reason: String, detail: String) -> void:
	if challenge_modes.daily_active:
		challenge_modes.finish_daily(false, reason, detail)
		return
	if practice.active:
		practice.fail(reason)
		return
	if campaign.active:
		if campaign.operation_id == "freightline":
			detail = "Retry Freightline and watch the attack lanes." if reason == "SIGNAL LOST" else "Jump between cars or shoot the suspended cargo to bridge the first gap."
		campaign.fail(reason, detail)
		return
	best_clean_distance = maxf(best_clean_distance, x - clean_start_x)
	if reason in ["CAUGHT", "LOST BELOW"] and last_break_reason == "CLEAN RUN": last_break_reason = reason
	state = "dead"
	message = reason + "|" + detail
	play_sound("lose")
	save_best()
	menu.refresh()

func burst(pos: Vector2, count: int, tint: Color = CREAM) -> void:
	for i in count:
		particles.append({"pos": pos, "vel": Vector2(-40 - i * 14, -30 - (i % 4) * 30), "life": 0.35 + (i % 3) * 0.06, "color": tint})

func text_at(words: String, pos: Vector2, size: int, color: Color = CREAM) -> void:
	draw_string(font, pos, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func hud_text(words: String, pos: Vector2, size: int, color: Color = CREAM) -> void:
	text_at(words, pos, roundi(size * controls.hud_size), color)

func _draw() -> void:
	var camera := x - 340.0
	draw_set_transform(Vector2(sin(clock * 110) * shake, cos(clock * 91) * shake) if controls.use_shake else Vector2.ZERO)
	var area := city_district()
	var skyline_tint: Color = director.TINTS[area % director.TINTS.size()]
	art.skyline(self, camera + ambience * 18 if state in ["menu", "difficulty_select", "settings", "credits", "profile", "practice_select", "operation_map"] else camera, course_seed, skyline_tint, area, clock, motion_enabled)
	if state in ["menu", "difficulty_select", "settings", "credits", "profile", "practice_select", "operation_map", "controls", "accessibility", "contract_select", "daily_briefing"]:
		draw_set_transform(Vector2.ZERO)
		return
	if campaign.active and campaign.operation_id == "freightline":
		campaign.transport.draw_deck(camera)
	else:
		var start := minf(-1000, x - 1600)
		for gap in parkour.visible_gaps(gaps):
			art.roof(self, start - camera, gap.x - start, camera)
			start = gap.y
		art.roof(self, start - camera, x + 2000 - start, camera)
	for platform in raised_platforms():
		var px := platform.position.x - camera
		if px + platform.size.x < 0 or px > 1280: continue
		art.sprite(self, "36", Rect2(px, platform.position.y, platform.size.x, 16))
		draw_line(Vector2(px, platform.position.y), Vector2(px + platform.size.x, platform.position.y), Color("ff4fa3"), 3)
		draw_line(Vector2(px, platform.position.y + 16), Vector2(px + platform.size.x, platform.position.y + 16), Color("6c3478"), 2)
	for route in routes:
		var rx: float = route.start - camera
		if rx > 1400 or rx < -1200: continue
		draw_line(Vector2(rx + 90, FLOOR), Vector2(rx + 90, FLOOR - route.h1), Color("ff4fa3"), 4)
		var triple_fork: bool = route.get("fork", false)
		if not practice.is_opening():
			text_at("HOLD JUMP AT THE WALL" if practice.active else "HIGH: HOLD JUMP  /  +%d CLEAN" % (450 if director.has_upgrade("route") else 300), Vector2(rx - 130, FLOOR - 55), 14, MINT)
		if not practice.active:
			var ground_label := "GROUND: CLEAR WALKWAY" if triple_fork else ("LOW: SAFER PATH" if combat_mode else "LOW: RECOVER LEAD")
			text_at(ground_label, Vector2(rx - 130, FLOOR + 65), 13, Color("91a8c6"))
		text_at("UPPER ROOFS" if triple_fork else "HIGH ROUTE", Vector2(rx + 140, FLOOR - route.h1 - 23), 18, Color("ff8cc8"))
		text_at("UPPER  /  JUMP EARLY" if triple_fork else "JUMP", Vector2(rx + (300 if triple_fork else 380), FLOOR - route.h1 + 33), 15)
	parkour.draw(camera)
	for pickup in pickups:
		if pickup.taken: continue
		var pos: Vector2 = pickup.pos - Vector2(camera, 0)
		if pos.x < -80 or pos.x > 1360: continue
		var bob := sin(clock * 4 + pickup.pos.x) * 4 if motion_enabled else 0.0
		draw_circle(pos, 25, Color(0.24, 0.95, 0.95, 0.10))
		art.sprite(self, "phase", Rect2(pos + Vector2(-17, -17 + bob), Vector2(34, 34)))
		text_at("PHASE", pos + Vector2(-18, -30), 15, MINT)
	for gap in gaps:
		var gx := gap.x - camera
		if gx > -220 and gx < 1400:
			draw_line(Vector2(gx - 60, FLOOR - 3), Vector2(gx - 12, FLOOR - 3), Color.WHITE if controls.contrast else MINT, 7 if controls.contrast else 4)
			text_at("GAP", Vector2(gx - 61, FLOOR + 40), 12)
	for obstacle in obstacles:
		var ox: float = obstacle.x - camera
		if ox < -120 or ox > 1400: continue
		if obstacle.get("billboard", false):
			parkour.draw_billboard(ox)
			continue
		if controls.contrast: draw_rect(Rect2(ox - 3, FLOOR - (56 if obstacle.kind == "crate" else 125), 54 if obstacle.kind == "crate" else 100, 59 if obstacle.kind == "crate" else 94), Color.WHITE)
		if obstacle.kind == "crate":
			art.sprite(self, "58", Rect2(ox, FLOOR - 53, 48, 53))
			draw_rect(Rect2(ox, FLOOR - 53, 48, 53), Color("ff4fa3"), false, 1)
			text_at("JUMP", Vector2(ox, FLOOR + 40), 12)
		else:
			art.sprite(self, "60", Rect2(ox, FLOOR - 122, 94, 88))
			draw_rect(Rect2(ox, FLOOR - 122, 94, 88), Color("ff4fa3"), false, 1)
			art.sprite(self, "36", Rect2(ox, FLOOR - 43, 94, 9), Color("f3bf75"))
			text_at("SLIDE", Vector2(ox + 20, FLOOR + 40), 12)
	var cx := x - lead
	var cy := FLOOR
	for point in trails:
		if point.x >= cx:
			cy = minf(point.y, FLOOR + 25)
			break
	var enemy_slide := false
	for obstacle in obstacles:
		if obstacle.kind == "beam" and cx > obstacle.x - 20 and cx < obstacle.x + 114: enemy_slide = true
	var courier_chase: bool = practice.is_opening() and practice.opening.pursuit_active
	if not combat_mode and (not practice.active or courier_chase):
		art.character(self, Vector2(cx - camera, cy), clock - 0.12, enemy_slide, cy < FLOOR - 5, true, false, state in ["menu", "difficulty_select", "settings", "credits", "profile", "practice_select", "operation_map"])
		text_at("ARMED DRONE" if DIFFICULTIES[difficulty].shoots else "TRACE DRONE", Vector2(cx - camera - 32, cy - 90), 13, Color("ff4fa3"))
	if shot_warning > 0:
		var warning_color := Color.WHITE if controls.contrast else Color(1, 0.25, 0.5, 0.65)
		for i in range(0, 520, 24):
			draw_line(Vector2(cx - camera + 32 + i, shot_y), Vector2(cx - camera + 44 + i, shot_y), warning_color, 3 if controls.contrast else 2)
		text_at("LOW SHOT / JUMP" if shot_low else "HIGH SHOT / SLIDE", Vector2(380, shot_y - 14), 18, Color.WHITE if controls.contrast else Color("ff8cc8"))
	for bullet in bullets:
		var pos := Vector2(bullet.x - camera, bullet.y)
		draw_line(pos - Vector2(25, 0), pos, Color("ff2c6d"), 8)
		draw_line(pos - Vector2(20, 0), pos, Color("fff0fa"), 2)
	if phase_timer > 0:
		draw_circle(Vector2(340, y - 32), 43, Color(0.24, 0.96, 0.95, 0.1))
	if motion_enabled and state == "running":
		for i in range(maxi(0, trails.size() - 12), trails.size() - 1):
			var alpha := float(i - maxi(0, trails.size() - 12) + 1) / 12.0 * 0.7
			draw_line(trails[i] - Vector2(camera, 14), trails[i + 1] - Vector2(camera, 14), Color(progress.color(), alpha), 3)
	signals.draw(camera)
	ghost.draw(camera)
	campaign.draw(camera)
	if warden.active: warden.draw(camera)
	var action := "wallrun" if wallrun_timer > 0 else ("kick" if wallkick_timer > 0 else ("vault" if vault_timer > 0 else ("roll" if roll_timer > 0 else ("land" if landing_squash > 0 else ""))))
	if combat_mode and action == "" and not slide and gunplay.cooldown > 0.1: action = "armed" if grounded else "armed_air"
	var pose_progress := -1.0
	match action:
		"wallrun": pose_progress = 1.0 - wallrun_timer / 0.24
		"kick": pose_progress = 1.0 - wallkick_timer / 0.28
		"vault": pose_progress = 1.0 - vault_timer / 0.42
		"roll": pose_progress = 1.0 - roll_timer / 0.36
		"land": pose_progress = 1.0 - landing_squash / 0.12
		"armed", "armed_air": pose_progress = clampf((0.32 - gunplay.cooldown) / 0.22, 0, 1)
	var camera_offset := Vector2(sin(clock * 110) * shake, cos(clock * 91) * shake) if controls.use_shake else Vector2.ZERO
	art.draw_original_character(self, Vector2(340, y), clock, slide, not grounded, stumble > 0, false, action, phase_timer > 0, pose_progress, motion_enabled, camera_offset)
	if combat_mode: gunplay.draw(camera)
	if phase_pulse > 0 and motion_enabled:
		draw_arc(Vector2(340, y - 32), 35 + (0.6 - phase_pulse) * 60, 0, TAU, 40, Color(0.24, 0.96, 0.95, phase_pulse), 3)
	for p in particles: draw_circle(Vector2(p.pos.x - camera, p.pos.y), 2, Color(p.get("color", CREAM), minf(1, p.life * 2)))
	draw_set_transform(Vector2.ZERO)
	if state in ["menu", "difficulty_select", "settings", "credits", "profile", "paused", "dead", "upgrade_select", "practice_result", "operation_result", "operation_break", "operation_map"]: return
	if practice.is_opening(): practice.opening.draw(camera)
	if challenge_modes.daily_active:
		var finish_x: float = challenge_modes.DAILY_FINISH_X - camera
		if finish_x > 0 and finish_x < 1280:
			draw_line(Vector2(finish_x, 220), Vector2(finish_x, FLOOR), MINT, 3)
			text_at("DAILY FINISH", Vector2(clampf(finish_x - 60, 15, 1140), 208), 17, MINT)
	var marker_x := run_best_distance * 10.0 - camera
	if run_best_distance > 0 and marker_x > 0 and marker_x < 1280:
		for mark_y in range(180, 635, 22): draw_line(Vector2(marker_x, mark_y), Vector2(marker_x, mark_y + 10), Color("ffbe51"), 2)
		text_at("PERSONAL BEST  /  %d m" % int(run_best_distance), Vector2(clampf(marker_x - 85, 15, 1000), 176), 15, Color("ffbe51"))
	draw_rect(Rect2(0, 0, 1280, 105), INK)
	draw_texture_rect(logo, Rect2(35, 8, 255, 49), false)
	var route_name: String = "PRACTICE / " + practice.title() if practice.active else (mode_name() if campaign.active else "ENDLESS / " + mode_name())
	var aboard_freight: bool = campaign.active and campaign.operation_id == "freightline"
	if practice.is_opening(): route_name = "COURIER / FIRST DELIVERY"
	if challenge_modes.daily_active: route_name = mode_name()
	hud_text(route_name, Vector2(40, 74), 13, MINT)
	var route_status := "%02d / %s / %s" % [director.district_index + 1, director.district_name(), director.phase_name()]
	var route_progress: float = fposmod(maxf(0, x - 100), director.LENGTH) / director.LENGTH
	if practice.active: route_status = "UNRANKED / SAME MOVEMENT PHYSICS"
	if aboard_freight:
		route_status = "ENGINE FIGHT" if campaign.transport.boss_active else "FREIGHT CAR APPROACH"
		route_progress = clampf((x - 100) / (campaign.transport.BOARDING_X - 100.0), 0.0, 1.0)
	hud_text(route_status, Vector2(40, 96), 12, director.tint())
	draw_line(Vector2(0, 104), Vector2(1280 * route_progress, 104), director.tint(), 2)
	draw_rect(Rect2(340, 15, 235, 66), Color("101a30"))
	draw_rect(Rect2(340, 15, 235, 66), MINT if phase_charges > 0 or phase_timer > 0 else Color("284864"), false, 1)
	hud_text("PHASE  //  %.1f s" % phase_timer if phase_timer > 0 else "PHASE  //  " + controls.caption("phase"), Vector2(353, 37), 18, MINT)
	art.sprite(self, "phase", Rect2(353, 47, 24, 24), Color.WHITE if phase_charges > 0 or phase_timer > 0 else Color("334b66"))
	text_at("INTANGIBLE" if phase_timer > 0 else ("%d CHARGE%s STORED" % [phase_charges, "S" if phase_charges > 1 else ""] if phase_charges > 0 else "RARE CELL / HIGH ROUTE"), Vector2(386, 64), 13, CREAM if phase_charges > 0 else Color("91a8c6"))
	if phase_timer > 0: draw_rect(Rect2(340, 77, 235 * phase_timer / (6.0 if director.has_upgrade("phase") else 5.0), 4), MINT)
	var goal_status: String = "KIT %d/4  /  NEXT GOAL %d m" % [director.upgrades.size(), next_milestone()]
	if practice.active: goal_status = "THREE CLEAN REPETITIONS TO FINISH"
	if practice.is_opening(): goal_status = "DELIVERY / " + practice.opening.STEPS[practice.completed]
	if challenge_modes.daily_active: goal_status = "FINISH AT 900 m"
	elif campaign.active:
		if aboard_freight:
			goal_status = "ENGINE CORE %d / %d" % [campaign.transport.health, campaign.transport.ARMOR] if campaign.transport.boss_active else "CARGO BRIDGE OPEN" if campaign.transport.cargo_dropped else "REACH THE ENGINE"
		else:
			goal_status = "WARDEN / CORE %s" % ("EXPOSED" if warden.vulnerable else "SHIELDED") if campaign.stage == 3 else "OBJECTIVES %d/%d / STAGE %d OF 4" % [campaign.course.completed, campaign.course.objectives.size(), campaign.stage + 1]
	hud_text(goal_status, Vector2(605, 96), 12, director.tint())
	hud_text("SCORE %d   /   x%d FLOW" % [int(progress.score), progress.multiplier()], Vector2(605, 35), 20, progress.color())
	draw_rect(Rect2(605, 45, 210, 4), Color("28364e"))
	if progress.combo > 0: draw_rect(Rect2(605, 45, 210 * progress.combo_time / (8.0 if director.has_upgrade("flow") else 6.0), 4), progress.color())
	var flow_feedback: String = progress.feedback if progress.feedback_time > 0 else ("CHAIN CLEAN MOVES" if progress.combo == 0 else "%d MOVES / %d TYPES" % [progress.combo, progress.varied_moves])
	var feedback_size := roundi(14 * controls.hud_size)
	draw_string(font, Vector2(605, 69), flow_feedback, HORIZONTAL_ALIGNMENT_LEFT, 240, feedback_size, Color("91a8c6"))
	hud_text("DISTANCE", Vector2(855, 31), 12, Color("94aaa5"))
	var distance_text := "%d m" % int((x - 100) / 10 if challenge_modes.daily_active else x / 10)
	hud_text(distance_text, Vector2(855, 64), 25)
	var survival_label := "ARMOR" if combat_mode else "LEAD"
	var survival_value := "%d / 3" % gunplay.health if combat_mode else "%02d m" % int(maxf(0, lead) / 10)
	if practice.active and not courier_chase:
		survival_label = "SKILLS" if practice.is_opening() else "DRILL"
		survival_value = "%d / %d" % [practice.completed, 4 if practice.is_opening() else 3]
	hud_text(survival_label, Vector2(1100, 31), 12, Color("94aaa5"))
	hud_text(survival_value, Vector2(1100, 64), 25, MINT if (gunplay.health > 1 if combat_mode else lead > 130) else Color("f18b67"))
	draw_rect(Rect2(0, 645, 1280, 75), INK)
	var hints := "%s  Jump     %s  Slide     %s  Phase" % [controls.caption("jump"), controls.caption("slide"), controls.caption("phase")]
	if combat_mode: hints += "     %s  Fire     %s  Reload" % [controls.caption("fire"), controls.caption("reload")]
	hud_text(hints, Vector2(40, 677), 16)
	hud_text(controls.caption("pause") + "  Pause", Vector2(1070, 677), 14, Color("94aaa5"))
	var goal: Dictionary = progress.challenges[0]
	for challenge in progress.challenges:
		if not challenge.done:
			goal = challenge
			break
	var objective: String = campaign.objective_text() if campaign.active else (practice.hint() if practice.active else "CHALLENGE: %s  %d/%d" % [goal.name, goal.value, goal.target])
	if challenge_modes.daily_active: objective = "BRONZE  Finish     SILVER  %d pts     GOLD  %d pts" % [challenge_modes.SILVER_SCORE, challenge_modes.GOLD_SCORE]
	hud_text(objective, Vector2(40, 702), 13, MINT if goal.done or practice.is_opening() else Color("91a8c6"))
	if campaign.active and not challenge_modes.contract_id.is_empty():
		text_at(challenge_modes.contract_status(), Vector2(690, 702), 13, Color("ffbe51"))
	if not practice.active:
		if not aboard_freight: text_at("SIGNALS %d / CHAINS %d" % [signals.collected, signals.completed], Vector2(855, 96), 12, Color("ffbe51"))
		text_at("GHOST / %s" % ("RACING" if ghost.enabled and not ghost.playback.is_empty() else "READY ON RETRY"), Vector2(1100, 702), 12, Color("91a8c6"))
	if notice_time > 0 and not warden.active:
		var width := font.get_string_size(notice, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 38
		draw_rect(Rect2((1280 - width) / 2, 121, width, 39), Color(0.025, 0.04, 0.09, minf(0.93, notice_time)))
		text_at(notice, Vector2((1280 - width) / 2 + 19, 147), 21, Color(MINT, minf(1.0, notice_time)))
	if flash > 0 and controls.flash_strength > 0: draw_rect(Rect2(0, 105, 1280, 540), Color(0.95, 0.3, 0.15, flash * 0.5 * controls.flash_strength))
