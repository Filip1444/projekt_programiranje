extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1
func arena(g) -> void:
	load("res://../DEBUG/tests/global/empty_district.gd").open(g)
func tick(g, seconds: float) -> void:
	for i in int(ceil(seconds * 100)): g.simulate(0.01, false)
func key(g, code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	g._unhandled_key_input(event)
func run() -> void:
	var g = load("res://global/app/main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.set_physics_process(false)
	arena(g)
	g.gunplay.fire()
	tick(g, 0.20)
	check(not g.gunplay.fire(), "holding fire cannot bypass slower shot interval")
	arena(g)
	for i in g.gunplay.magazine:
		check(g.gunplay.fire(), "magazine round %d fires" % (i + 1))
		tick(g, g.gunplay.interval + 0.01)
	check(g.gunplay.ammo == 0 and g.gunplay.reload_timer > 0 and not g.gunplay.fire(), "empty magazine automatically reloads and blocks firing")
	var frozen: float = g.gunplay.reload_timer
	g.state = "paused"
	tick(g, 2)
	check(g.gunplay.reload_timer == frozen, "pause freezes reload progress")
	g.resume_run()
	tick(g, 1.6)
	check(g.gunplay.ammo == g.gunplay.magazine and g.gunplay.fire(), "completed reload restores magazine and firing")
	var old_x: float = g.x
	key(g, KEY_R)
	check(g.x == old_x and g.gunplay.ammo == g.gunplay.magazine - 1 and g.gunplay.reload_timer > 0, "R reloads partial magazine without restarting the level")
	check(not g.gunplay.reload(), "repeated reload input does not restart progress")
	tick(g, 1.6)
	check(not g.gunplay.reload(), "full magazine cannot waste reload")
	arena(g)
	key(g, KEY_CTRL)
	g.gunplay.hostile_shots.append({"x": g.x + 20, "y": g.y - 38})
	tick(g, 0.02)
	check(g.district_course.strikes == 2, "Ctrl no longer grants dodge immunity")
	g.take_hit("TEST", 0, 0.1)
	check(g.district_course.strikes == 2, "post-hit grace still prevents stacked damage")
	arena(g)
	check(g.gunplay.ammo == g.gunplay.magazine and g.gunplay.reload_timer == 0, "restart restores magazine and clears reload")
	g.queue_free()
	await process_frame
	await process_frame
	print("COMBAT BALANCE RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
