extends SceneTree

class Arena extends Node2D:
	var state := "running"
	var x := 100.0
	var y := 520.0
	var phase_timer := 0.0
	var gunplay
	var campaign
	func _init() -> void:
		gunplay = load("res://gunplay.gd").new(self)
		campaign = Sink.new(self)
	func take_hit(_label: String, _penalty: float, _duration: float) -> void: gunplay.damage()
class Sink extends RefCounted:
	var game
	var wins := 0
	func _init(g) -> void: game = g
	func boss_victory() -> void:
		if game.gunplay.health > 0: wins += 1
class UpgradedArena extends Arena:
	var director
	func _init() -> void:
		super()
		director = load("res://run_director.gd").new(self)
		director.upgrades.append("warden_core")

var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1
func step(b, seconds: float, body := Rect2(80, 330, 40, 70)) -> void:
	for i in int(ceil(seconds * 100)): b.update(0.01, body, false)
func hit(g, b) -> void:
	g.gunplay.shots.append({"x": 760.0, "y": 482.0})
	b.update(0.02, Rect2(80, 330, 40, 70), false)
func expose(b) -> void:
	for i in 1500:
		if b.vulnerable: return
		b.update(0.01, Rect2(80, 330, 40, 70), false)
func run() -> void:
	var g := Arena.new()
	root.add_child(g)
	var b = load("res://warden.gd").new(g)
	b.start()
	check(b.active and not b.vulnerable and b.phase == 1, "startup shields the mech")
	g.gunplay.shots.append({"x": 900.0, "y": 482.0})
	b.update(0.3, Rect2(80, 330, 40, 70), false)
	check(b.hp == 32 and g.gunplay.shots.is_empty(), "shield consumes swept player fire")
	expose(b)
	for i in 40: g.gunplay.shots.append({"x": 760.0, "y": 482.0})
	b.update(0.02, Rect2(80, 330, 40, 70), false)
	check(b.hp == 16 and b.phase == 2 and b.mode == "transform" and not b.vulnerable, "half health clamps rapid fire into a real shielded transformation")
	step(b, 1.0)
	check(b.mode == "transform" and b.projectiles.is_empty(), "transformation has no hostile overlap")
	step(b, 0.9)
	check(b.mode == "warning" and b.warning > 0.9 and b.projectiles.is_empty(), "overdrive starts with a fresh complete warning")
	var frozen: float = b.warning
	g.state = "paused"
	b.update(10, Rect2(80, 450, 40, 70), false)
	check(b.warning == frozen, "pause freezes overdrive")
	g.state = "running"
	var patterns := {}
	for i in 4000:
		b.update(0.01, Rect2(80, 492, 40, 28), false)
		patterns[b.pattern] = true
	check(patterns.has("high") and patterns.has("low") and patterns.has("ceiling") and patterns.has("slam"), "overdrive cycles distinct cannon, shockwave, ceiling and slam mechanics")
	g.gunplay.reset()
	b.start()
	b.projectiles.append({"x": 500.0, "y": 476.0})
	b.update(0.8, Rect2(80, 450, 40, 70), false)
	check(g.gunplay.health < 3 and b.projectiles.is_empty(), "hostile projectiles use swept collisions")
	g.gunplay.reset()
	b.start()
	b.projectiles.append({"x": 500.0, "y": 476.0})
	b.update(0.8, Rect2(80, 492, 40, 28), false)
	check(g.gunplay.health == 3, "slide clears high cannon without a dodge ability")
	b.projectiles.append({"x": 500.0, "y": 508.0})
	b.update(0.8, Rect2(80, 330, 40, 70), false)
	check(g.gunplay.health == 3, "jump clears ground shockwave without a dodge ability")
	b.start()
	b.projectiles.append({"x": 500.0, "y": 508.0})
	b.update(0.8, Rect2(80, 492, 40, 28), false)
	check(g.gunplay.health == 2, "ground shockwave punishes remaining in a slide")
	g.gunplay.reset()
	b.start()
	b.projectiles.append({"x": 500.0, "y": 416.0, "height": 64.0, "kind": "ceiling"})
	b.update(0.8, Rect2(80, 450, 40, 70), false)
	check(g.gunplay.health == 3, "ceiling pulse leaves standing clearance")
	b.projectiles.append({"x": 500.0, "y": 416.0, "height": 64.0, "kind": "ceiling"})
	b.update(0.8, Rect2(80, 375, 40, 70), false)
	check(g.gunplay.health == 2, "ceiling pulse punishes airborne body")
	g.gunplay.reset()
	b.start()
	b.projectiles.append({"x": 500.0, "y": 508.0, "height": 22.0, "kind": "slam"})
	b.update(0.8, Rect2(80, 330, 40, 70), false)
	check(g.gunplay.health == 3, "reactor slam has a jump escape")
	b.start()
	b.projectiles.append({"x": 500.0, "y": 476.0})
	b.update(0.8, Rect2(80, 450, 40, 70), true)
	check(g.gunplay.health == 3 and b.projectiles.is_empty(), "phase crossing consumes fire before protection expires")
	b.start()
	expose(b)
	b.hp = 1
	b.phase = 2
	hit(g, b)
	check(b.mode == "death" and b.active and g.campaign.wins == 0, "final hit displays death animation before victory")
	step(b, 1.5)
	step(b, 2)
	check(not b.active and b.phase == 2 and g.campaign.wins == 1, "exactly two phases and one delayed victory")
	g.gunplay.reset()
	b.start()
	expose(b)
	b.hp = 1
	b.phase = 2
	g.gunplay.health = 1
	g.gunplay.shots.append({"x": 900.0, "y": 482.0})
	b.projectiles.append({"x": 250.0, "y": 476.0})
	b.update(0.3, Rect2(80, 450, 40, 70), false)
	step(b, 2)
	check(g.gunplay.health == 0 and g.campaign.wins == 1, "fatal trade resolves damage and does not award another victory")
	var upgraded := UpgradedArena.new()
	root.add_child(upgraded)
	var upgraded_boss = load("res://warden.gd").new(upgraded)
	upgraded_boss.start()
	expose(upgraded_boss)
	hit(upgraded, upgraded_boss)
	check(upgraded_boss.hp == 30, "Core Breaker doubles exposed damage")
	upgraded_boss.hp = 17
	hit(upgraded, upgraded_boss)
	check(upgraded_boss.hp == 16 and upgraded_boss.mode == "transform", "Core Breaker cannot skip the transformation boundary")
	upgraded.queue_free()
	g.queue_free()
	await process_frame
	await no_upgrade_playthrough()
	print("WARDEN OVERHAUL RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func no_upgrade_playthrough() -> void:
	var runner = load("res://main.tscn").instantiate()
	root.add_child(runner)
	runner.persist_records = false
	runner.sound_enabled = false
	runner.motion_enabled = false
	runner.set_physics_process(false)
	runner.campaign.start(0)
	runner.campaign.stage = 3
	runner.campaign.saved_build.clear()
	runner.begin_operation_stage()
	var transformed := false
	var death_shown := false
	for frame in 12000:
		if runner.state == "operation_result": break
		transformed = transformed or runner.warden.mode == "transform"
		death_shown = death_shown or runner.warden.mode == "death"
		var duck: bool = runner.warden.pattern == "high"
		for shot in runner.warden.projectiles:
			var distance: float = shot.x - runner.x
			if shot.y == 508.0 and distance > 70 and distance < 210 and runner.grounded:
				runner.jump_buffer = 0.14
		runner.gunplay.fire()
		runner.simulate(1.0 / 60, duck, false)
	check(runner.campaign.victory_recorded and runner.gunplay.health == 3 and transformed and death_shown,
		"real movement, reloads and swept blaster shots beat both phases without upgrades or damage")
	print("No-upgrade Warden time: %.1fs / %d armor" % [runner.campaign.total_time, runner.gunplay.health])
	runner.queue_free()
	await process_frame
