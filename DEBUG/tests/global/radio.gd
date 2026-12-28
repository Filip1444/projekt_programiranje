extends SceneTree

var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, description: String) -> void:
	if ok: print("PASS: " + description)
	else:
		failures += 1
		push_error("FAIL: " + description)

func run() -> void:
	var game = load("res://global/app/main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = false
	game.set_physics_process(false)
	var radio = game.radio
	load("res://../DEBUG/tests/global/empty_district.gd").open(game)
	radio.receive("dispatch", "Two rows\nof words.")
	check(radio.speaker == "DISPATCH" and radio.portrait != null and radio.remaining > 0, "a call shows its speaker and portrait")
	var before: float = radio.remaining
	game.simulate(0.1, false)
	check(game.state == "running" and game.x > 100.0 and radio.remaining < before, "movement continues during a radio call")
	radio.receive("unknown", "Hello.")
	check(radio.speaker == "???", "Switch can call without a name")
	radio.receive("hush", "Hello.")
	check(radio.speaker == "HUSH" and radio.portrait != null, "runners can call too")
	radio.receive("hush", "hello", "panicked")
	check(radio.portrait.region.position.y == 4 * 48 and radio.portrait.atlas.get_size() == Vector2(192, 240), "a mood picks its own row of pictures")
	for frame in 400: radio.advance(1.0 / 60)
	check(radio.remaining == 0.0, "a call ends by itself")
	game.start_run(1)
	check(radio.message.is_empty(), "Run starts with a clear radio channel")
	game.queue_free()
	await process_frame
	await process_frame
	print("RADIO RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
