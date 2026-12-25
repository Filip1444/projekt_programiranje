extends SceneTree

# Offline, deterministic gameplay capture. Never writes the player's profile.
const FPS := 60
const TOTAL_FRAMES := 33 * FPS
var game
var overlay
var frame := 0
var segment := -1
var checking := false
var recorded_kills := 0
var recorded_dodges := 0
var recorded_routes := 0
var failed := false

class TrailerOverlay extends Node2D:
	var recorder
	var bold: Font = preload("res://assets/vendor/rajdhani/Rajdhani-Bold.ttf")
	var regular: Font = preload("res://assets/vendor/rajdhani/Rajdhani-SemiBold.ttf")
	func words(value: String, at: Vector2, size: int, color: Color = Color("e4eeff")) -> void:
		draw_string(bold, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
	func centered(value: String, y: float, size: int, color: Color = Color("e4eeff")) -> void:
		var width := bold.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		words(value, Vector2((1280 - width) * 0.5, y), size, color)
	func _draw() -> void:
		if recorder.game == null: return
		var t: float = recorder.frame / 60.0
		var card: bool = recorder.segment in [0, 4]
		if card:
			draw_rect(Rect2(0, 0, 1280, 720), Color(0.015, 0.02, 0.06, 0.85))
			for i in 12:
				var px := fposmod(i * 137 + t * 45, 1400) - 80
				draw_line(Vector2(px, 0), Vector2(px - 220, 720), Color(0.24, 0.96, 0.95, 0.05), 1)
			var scale := 1.0 + sin(t * 0.8) * 0.012
			var width := 900 * scale
			draw_texture_rect(recorder.game.logo, Rect2((1280 - width) / 2, 225, width, width * 450 / 2100), false)
			draw_line(Vector2(290, 475), Vector2(990, 475), Color("ff4fa3"), 2)
			centered("RUN THE NIGHT." if recorder.segment == 0 else "PARKOUR. PURSUIT. FIREPOWER.", 450, 32, Color("3ef4f2"))
			centered("A CYBERPUNK ROOFTOP RUNNER" if recorder.segment == 0 else "BREAKLINE  //  GAMEPLAY PROTOTYPE", 521, 20, Color("91a8c6"))
			centered("IN-ENGINE FOOTAGE", 655, 15, Color("64829e"))
		else:
			var titles := ["", "FIND YOUR FLOW", "STAY AHEAD OF THE TRACE", "FIGHT YOUR WAY THROUGH"]
			var details := ["", "High routes. Wall runs. One clean move into the next.", "Hunted mode. Read the warning. Dodge the shot.", "Combat mode. No pursuer. Your blaster. Incoming drones."]
			draw_rect(Rect2(0, 645, 1280, 75), Color("070b19"))
			draw_rect(Rect2(35, 660, 4, 44), Color("ff4fa3") if recorder.segment == 3 else Color("3ef4f2"))
			words(titles[recorder.segment], Vector2(52, 675), 26)
			draw_string(regular, Vector2(52, 702), details[recorder.segment], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("91a8c6"))
			words("0%d / 03" % recorder.segment, Vector2(1155, 681), 21, Color("3ef4f2"))
		# Quick black fades keep mode changes intentional without masking action.
		var cuts := [0.0, 3.0, 11.0, 19.0, 29.0, 33.0]
		var opacity := 0.0
		for cut in cuts: opacity = maxf(opacity, 1.0 - absf(t - cut) / (0.5 if cut in [0.0, 33.0] else 0.12))
		if opacity > 0: draw_rect(Rect2(0, 0, 1280, 720), Color(0.01, 0.015, 0.04, opacity))

func _initialize() -> void: call_deferred("setup")

func setup() -> void:
	checking = "--check" in OS.get_cmdline_user_args()
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.persist_records = false
	game.sound_enabled = not checking
	game.music_enabled = false
	game.motion_enabled = true
	game.progress.completed_total = 3
	game.progress.selected_style = 0
	game.set_physics_process(false)
	game.set_process_unhandled_key_input(false)
	var layer := CanvasLayer.new()
	layer.layer = 30
	root.add_child(layer)
	overlay = TrailerOverlay.new()
	overlay.recorder = self
	layer.add_child(overlay)
	if checking:
		for i in TOTAL_FRAMES:
			step()
			if failed: break
		finish()

func _process(_delta: float) -> bool:
	if game == null or checking: return false
	if frame >= TOTAL_FRAMES:
		finish()
		return false
	step()
	return false

func prepare_course(mode: int) -> void:
	if mode == 3: game.start_combat()
	else: game.start_run(2 if mode == 2 else 0)
	game.menu.hide()
	game.obstacles.clear()
	game.gaps.clear()
	game.routes.clear()
	game.first_branch = true
	game.pickups.clear()
	game.course_cursor = 1e9
	game.course_random.seed = 90112026
	game.clock = 0
	if mode == 1:
		game.x = 450
		game.generate_branch(600)
		game.obstacles.append({"x": 1920.0, "kind": "beam", "hit": false, "passed": false})
		game.obstacles.append({"x": 2480.0, "kind": "crate", "hit": false, "passed": false})
		game.gaps.append(Vector2(2960, 3120))
	else:
		game.obstacles.append({"x": 1100.0, "kind": "crate", "hit": false, "passed": false})
		game.obstacles.append({"x": 1680.0, "kind": "beam", "hit": false, "passed": false})
		game.gaps.append(Vector2(2800, 2960) if mode == 2 else Vector2(2250, 2410))
		game.obstacles.append({"x": 2850.0, "kind": "crate", "hit": false, "passed": false})
		game.fire_cooldown = 0.4
		if mode == 3:
			game.gunplay.spawn_timer = 2.4
			game.gunplay.targets.append({"x": 790.0, "y": 482.0, "warning": -1.0, "aim": 0.0})
	game.queue_redraw()

func drive() -> void:
	var duck := false
	for route in game.routes:
		if game.x > route.start + 12 and game.x < route.start + 36 and game.grounded and game.y > 500: game.jump_buffer = 0.14
		if game.x > route.start + 365 and game.x < route.start + 390 and game.grounded and game.y < 450: game.jump_buffer = 0.14
	for obstacle in game.obstacles:
		var distance: float = obstacle.x - game.x
		if distance > 80 and distance < 105 and game.grounded and game.y > 500 and obstacle.kind == "crate": game.jump_buffer = 0.14
		if distance < 115 and distance > -110 and obstacle.kind == "beam": duck = true
	for gap in game.gaps:
		var distance: float = gap.x - game.x
		if distance > 40 and distance < 65 and game.grounded and game.y > 500: game.jump_buffer = 0.14
	if segment == 2:
		if game.shot_warning > 0 and not game.shot_low: duck = true
		if game.shot_warning > 0 and game.shot_warning < 0.16 and game.shot_low and game.grounded: game.jump_buffer = 0.14
		for bullet in game.bullets:
			if not bullet.passed and bullet.x < game.x + 30 and bullet.y < game.y - 26: duck = true
	if segment == 3:
		game.gunplay.fire()
		for shot in game.gunplay.hostile_shots:
			if shot.x > game.x and shot.x - game.x < 180 and shot.y < game.y - 26: duck = true
	game.simulate(1.0 / 60, duck, true)
	if game.state == "dead":
		failed = true
		push_error("Capture failed: segment %d frame %d, x=%.0f y=%.0f lead=%.0f: %s" % [segment, frame, game.x, game.y, game.lead, game.message])
		quit(1)

func step() -> void:
	var next := 0 if frame < 180 else (1 if frame < 660 else (2 if frame < 1140 else (3 if frame < 1740 else 4)))
	if next != segment:
		if segment == 1: recorded_routes = game.routes_taken
		if segment == 2: recorded_dodges = game.shots_dodged
		if segment == 3: recorded_kills = game.gunplay.kills
		segment = next
		if segment in [1, 2, 3]: prepare_course(segment)
		else:
			game.state = "menu"
			game.menu.hide()
		print("Capture segment %d" % segment)
	if segment in [1, 2, 3]: drive()
	game.queue_redraw()
	overlay.queue_redraw()
	frame += 1

func finish() -> void:
	print("CAPTURE COMPLETE: %d frames / routes=%d / dodges=%d / kills=%d" % [frame, recorded_routes, recorded_dodges, recorded_kills])
	var passed: bool = not failed and recorded_routes > 0 and recorded_dodges >= 2 and recorded_kills >= 3
	if not passed: push_error("Capture did not demonstrate enough gameplay actions")
	game.queue_free()
	game = null
	quit(0 if passed else 1)
