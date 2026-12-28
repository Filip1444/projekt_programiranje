extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var runner = load("res://global/app/main.tscn").instantiate()
	runner.persist_records = false
	root.add_child(runner)
	runner.set_physics_process(false)
	runner.sound_enabled = false
	var full: float = jump_peak(runner, true)
	var tap: float = jump_peak(runner, false)
	var correct := full >= 120.0 and tap >= 52.0 and full - tap >= 28.0
	if not correct: push_error("FAIL: tap jumps must be shorter than holds while remaining usable.")
	correct = check_controls(runner) and correct
	correct = check_flow(runner) and correct
	correct = check_audio(runner) and correct
	print("Variable jump: hold %.1f px, tap %.1f px" % [full, tap])
	runner.show_menu()
	await create_timer(0.2).timeout
	runner.queue_free()
	await create_timer(0.1).timeout
	quit(0 if correct else 1)

func check_controls(runner) -> bool:
	var controls = runner.controls
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_A
	button.pressed = true
	runner.state = "ready"
	runner._input(button)
	var started: bool = runner.state == "running" and runner.jump_buffer > 0
	load("res://../DEBUG/tests/global/empty_district.gd").open(runner)
	var trigger := InputEventJoypadMotion.new()
	trigger.axis = JOY_AXIS_TRIGGER_RIGHT
	trigger.axis_value = 0.9
	runner._input(trigger)
	runner._input(trigger)
	var fired_once: bool = runner.gunplay.shots.size() == 1
	trigger.axis_value = 0.0
	runner._input(trigger)
	controls.capture_action = "jump"
	controls.capture_device = "key"
	var key := InputEventKey.new()
	key.keycode = KEY_F
	var rejected: bool = controls.bind_event(key, "key") and controls.capture_action == "jump"
	key.keycode = KEY_J
	var accepted: bool = controls.bind_event(key, "key") and controls.capture_action.is_empty()
	var saved := ConfigFile.new()
	controls.save(saved)
	controls.defaults()
	controls.restore(saved)
	var restored: bool = controls.action_for(key, "key") == "jump" and controls.caption("jump", "key") == "J"
	controls.defaults()
	if not (started and fired_once and rejected and accepted and restored):
		push_error("FAIL: controller start=%s, trigger edge=%s, duplicate rejection=%s, binding accepted=%s, binding restored=%s." % [started, fired_once, rejected, accepted, restored])
	runner.start_run(1)
	return started and fired_once and rejected and accepted and restored

func check_flow(runner) -> bool:
	var progress = runner.progress
	progress.reset_run()
	for step in 3: progress.add_style("VAULT", 100)
	var repeated: float = progress.score
	progress.reset_run()
	for label in ["VAULT", "WALL KICK", "LANDING ROLL"]: progress.add_style(label, 100)
	var correct: bool = progress.score > 300 and repeated < 300 and progress.combo == 3
	if not correct: push_error("FAIL: Flow must reward variety and reduce repeat payouts without breaking the chain.")
	return correct

func check_audio(runner) -> bool:
	runner.sound_enabled = true
	runner.music_enabled = true
	runner.controls.master_volume = 1.0
	runner.controls.music_volume = 1.0
	runner.controls.effects_volume = 1.0
	runner.state = "running"
	runner.lead = 250.0
	runner.progress.combo = 0
	runner._process(2.0)
	var calm: float = runner.city_audio.bass.volume_db
	runner.lead = 55.0
	runner.progress.combo = 16
	runner._process(2.0)
	var mixed: bool = runner.city_audio.bass.volume_db > calm + 20.0 and runner.city_audio.edge.volume_db > -30.0 and runner.city_audio.ambience.playing
	runner.controls.music_volume = 0.0
	runner._process(2.0)
	var muted: bool = not runner.music_player.playing and not runner.city_audio.bass.playing and runner.city_audio.ambience.playing
	runner.sound_enabled = false
	runner._process(2.0)
	if not mixed or not muted: push_error("FAIL: chase audio mix or independent music mute.")
	return mixed and muted

func jump_peak(runner, hold: bool) -> float:
	runner.start_run(1)
	runner.state = "running"
	runner.jump_buffer = 0.14
	var top: float = runner.y
	for tick in 32:
		runner.simulate(1.0 / 60.0, false, hold or tick == 0, true)
		top = minf(top, runner.y)
	return runner.FLOOR - top
