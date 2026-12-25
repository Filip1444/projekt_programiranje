extends SceneTree

var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func run() -> void:
	if not ResourceLoader.exists("res://run_ghost.gd"):
		check(false, "personal route ghost module exists")
		quit(1)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.persist_records = false
	g.sound_enabled = false
	g.set_physics_process(false)
	var ghost = load("res://run_ghost.gd").new(g)
	g.state = "running"
	g.clock = 0.0
	g.x = 100.0
	g.y = 520.0
	ghost.reset(42, "normal")
	ghost.capture()
	g.clock = 0.1
	g.x = 200.0
	g.y = 460.0
	g.grounded = false
	ghost.capture()
	g.clock = 0.2
	g.x = 300.0
	g.slide = true
	ghost.capture()
	ghost.finish()
	g.clock = 0.0
	g.x = 100.0
	ghost.reset(42, "normal")
	check(ghost.playback.size() == 3, "exact route retry loads finished attempt")
	var pose: Dictionary = ghost.pose_at(0.05)
	g.clock = 0.05
	g.x = 170.0
	check(ghost.pace_text() == "GHOST / 2.0 m AHEAD", "pace reports lead in world metres")
	g.x = 130.0
	check(ghost.pace_text() == "GHOST / 2.0 m BEHIND", "pace distinguishes a deficit")
	g.x = 150.0
	check(ghost.pace_text() == "GHOST / LEVEL", "equal positions show level pace")
	ghost.enabled = false
	check(ghost.pace_text() == "GHOST / OFF", "disabled ghost hides pace comparison")
	ghost.enabled = true
	g.clock = 0.3
	check(ghost.pace_text() == "GHOST / FINISHED", "pace stops at the recorded lifetime")
	check(is_equal_approx(pose.get("x", -1), 150.0) and is_equal_approx(pose.get("y", -1), 490.0), "replay interpolates world positions using run time")
	check(ghost.pose_at(0.2).get("slide", false) and not ghost.pose_at(0.1).get("grounded", true), "replay retains slide and airborne pose")
	check(ghost.pose_at(-0.01).is_empty() and ghost.pose_at(0.21).is_empty(), "ghost hides outside recorded lifetime")
	g.state = "paused"
	ghost.capture()
	check(ghost.samples.is_empty(), "paused clock never records a sample")
	g.state = "running"
	g.clock = 0.0
	g.x = 100.0
	ghost.capture()
	g.clock = 0.05
	g.x = 150.0
	ghost.capture()
	ghost.finish()
	ghost.reset(42, "normal")
	check(ghost.pose_at(0.2).get("x", 0) == 300.0, "shorter retry preserves best distance")
	ghost.reset(42, "hunted")
	check(ghost.playback.is_empty(), "difficulty separates ghosts")
	ghost.reset(43, "normal")
	check(ghost.playback.is_empty(), "seed separates ghosts")
	g.clock = 0.0
	g.x = 100.0
	ghost.capture()
	g.clock = 0.17
	g.x = 777.0
	ghost.capture()
	# Integration resets player state before module reset: metadata must survive.
	g.clock = 0.0
	g.x = 100.0
	ghost.reset(44, "normal")
	ghost.reset(43, "normal")
	check(ghost.pose_at(0.17).get("x", 0) == 777.0, "reset snapshots previous key and captured distance after player reset")
	ghost.reset(70, "normal")
	g.clock = 0.0
	g.x = 100.0
	ghost.capture()
	g.clock = 0.03
	g.x = 111.0
	ghost.capture()
	check(ghost.samples.size() == 1, "high frequency frames do not grow sample storage")
	ghost.finish()
	ghost.reset(70, "normal")
	check(ghost.pose_at(0.03).get("x", 0) == 111.0, "finish retains final frame between sampling intervals")
	ghost.reset(80, "normal")
	for i in range(50000):
		g.clock = i * 0.101
		g.x = 100.0 + i * 34.0
		ghost.capture()
	check(ghost.samples.size() <= 3600, "long attempts bound sample memory")
	ghost.finish()
	ghost.reset(80, "normal")
	check(ghost.pose_at(0.0).get("x", -1) == 100.0 and ghost.pose_at(5049.899).get("x", -1) > 1600000, "bounded long ghost retains beginning and ending of attempt")
	for seed_value in range(100, 109):
		g.clock = 0.0
		g.x = 100.0
		ghost.reset(seed_value, "normal")
		ghost.capture()
		g.clock = 0.1
		g.x = 200.0
		ghost.capture()
		ghost.finish()
	ghost.reset(80, "normal")
	check(ghost.playback.is_empty(), "only latest eight route ghosts remain in session")
	# Modules must not mutate physics, collisions or scoring while queried.
	var before := Vector3(g.x, g.y, g.progress.score)
	ghost.pose_at(0.0)
	ghost.enabled = false
	ghost.draw(0.0)
	check(Vector3(g.x, g.y, g.progress.score) == before, "ghost never changes movement or score")
	if g.get("practice") != null:
		g.practice.active = true
		ghost.reset(999, "normal")
		ghost.capture()
		check(ghost.samples.is_empty(), "practice does not record ghost rewards")
		g.practice.active = false
		ghost.reset(900, "normal")
		g.clock = 0.0
		g.x = 100.0
		ghost.capture()
		g.clock = 0.1
		g.x = 555.0
		ghost.capture()
		g.practice.active = true
		ghost.reset(901, "normal")
		g.practice.active = false
		ghost.reset(900, "normal")
		check(ghost.pose_at(0.1).get("x", 0) == 555.0, "entering practice preserves previously captured ordinary attempt")
		g.practice.active = false
	ghost = null
	g.queue_free()
	await process_frame
	print("ROUTE GHOST RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)


