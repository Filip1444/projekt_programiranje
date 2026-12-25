extends SceneTree
## Scripted player inputs and selected starting positions for the overview recording.

const FPS := 60
const STEP := 1.0 / FPS
const CUTS := [
	["intro", 3, "BREAKLINE", "Gameplay overview"],
	["opening", 4, "FIRST DELIVERY", "Learn to jump, slide, wall-run and Phase on a courier job."],
	["scanner", 5, "PHASE & PURSUIT", "Pass through the scanner. Outrun the Trace drone to the drop."],
	["difficulty", 3, "ENDLESS PURSUIT", "Easy, Normal and Hunted each keep their own records."],
	["fork", 5, "THREE WAYS ACROSS", "Take the street, chain the upper roofs, or jump for the live rail."],
	["flow", 5, "FLOW & SIGNAL TRAILS", "Chain different moves and collect complete Signal trails."],
	["hunted", 5, "HUNTED", "Read the warning. Jump low fire or slide under high fire."],
	["practice", 3, "PRACTICE", "Six drills use the same movement as the ranked modes."],
	["billboard", 3, "SIGNAL WARD", "Slide under the billboard before the low passage closes in."],
	["panel", 3, "THE FOUNDRY", "Keep moving across a rooftop panel as it gives way."],
	["crane", 4, "SKYBRIDGE", "Ride the crane platform and jump onto the upper landing."],
	["upgrade", 3, "DISTRICT UPGRADES", "Choose temporary upgrades as you push deeper into the city."],
	["combat", 6, "COMBAT", "Fire and reload on the move. Watch for snipers and shield support."],
	["map", 3, "OPERATIONS", "Run a three-district sabotage mission or board an armored freight train."],
	["uplink", 4, "BLACKOUT / SIGNAL WARD", "Reach the rooftop uplinks or blast through the street barricades."],
	["power", 4, "BLACKOUT / THE FOUNDRY", "Shoot the power units to disable the machinery ahead."],
	["keys", 4, "BLACKOUT / SKYBRIDGE", "Collect bridge keys on the upper route and take down the sentries."],
	["warden", 5, "WARDEN MK-IV", "Read the attack lane and fire when the coolant vent opens."],
	["overdrive", 4, "WARDEN / OVERDRIVE", "Half health triggers an armor purge and tougher attack patterns."],
	["cargo", 4, "FREIGHTLINE RUSH", "Shoot the cargo latch for a bridge, or jump the coupler."],
	["engine", 6, "ARMORED ENGINE", "Dodge pulses and sweeps. Fire when the moving engine opens its core."],
	["contracts", 4, "OPTIONAL CONTRACTS", "Clear an operation untouched, without Phase, or within a shot limit."],
	["daily", 4, "DAILY RUN", "Race a shared daily route and earn a medal for your score."],
	["retry", 4, "ROUTE GHOST", "Retry the same seed and race your previous attempt."],
	["profile", 3, "CHALLENGES & STYLE", "Complete challenges and mastery goals to unlock new trail colors."],
	["controls", 3, "CONTROLS", "Rebind keyboard, mouse and controller inputs."],
	["accessibility", 4, "ACCESSIBILITY", "Adjust audio, HUD text, contrast, shake, flashes and slide input."],
	["end", 4, "BREAKLINE", "Parkour through the city after dark."],
]

var game
var overlay: Node2D
var cut := 0
var tick := 0
var checking := false
var results := {}

class Titles extends Node2D:
	var capture
	var bold := preload("res://assets/vendor/rajdhani/Rajdhani-Bold.ttf")
	var body := preload("res://assets/vendor/rajdhani/Rajdhani-SemiBold.ttf")
	func centered(font: Font, value: String, y: float, size: int, color: Color) -> void:
		var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		draw_string(font, Vector2((1280 - width) / 2.0, y), value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
	func _draw() -> void:
		if capture.game == null or capture.cut >= capture.CUTS.size(): return
		var item: Array = capture.CUTS[capture.cut]
		var time: float = capture.tick * capture.STEP
		var mint := Color("71f4f3")
		if item[0] in ["intro", "end"]:
			draw_rect(Rect2(0, 0, 1280, 720), Color(0.018, 0.024, 0.065, 0.82))
			draw_texture_rect(capture.game.logo, Rect2(161, 225, 958, 205), false)
			draw_line(Vector2(351, 461), Vector2(929, 461), Color("ff4fa3"), 2)
			centered(bold, item[2] if item[0] == "end" else "GAMEPLAY OVERVIEW", 504, 31, mint)
			centered(body, "MUSIC: SCI_FI_PLATFORMER02 BY PASCAL BELISLE / THETOADZ" if item[0] == "end" else "PARKOUR  /  PURSUIT  /  OPERATIONS", 554, 17, Color("b4c6de"))
		else:
			draw_rect(Rect2(0, 645, 1280, 75), Color("071020"))
			draw_rect(Rect2(34, 660, 4, 43), mint)
			draw_string(bold, Vector2(52, 677), item[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 25, mint)
			draw_string(body, Vector2(52, 701), item[3], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("e4eeff"))
		if item[0] in ["intro", "end"]:
			var fade := clampf(1.0 - minf(time, item[1] - time) / 0.38, 0.0, 1.0)
			draw_rect(Rect2(0, 0, 1280, 720), Color(0.012, 0.018, 0.04, fade))

func _initialize() -> void: call_deferred("setup")

func setup() -> void:
	checking = "--check" in OS.get_cmdline_user_args()
	game = load("res://main.tscn").instantiate()
	game.persist_records = false
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process_input(false)
	game.set_process_unhandled_key_input(false)
	game.sound_enabled = not checking
	game.music_enabled = false
	game.motion_enabled = true
	game.controls.defaults()
	game.controls.toggle_slide = false
	game.controls.effects_volume = 0.85
	game.controls.master_volume = 1.0
	game.controls.hud_size = 1.0
	game.controls.contrast = false
	var layer := CanvasLayer.new()
	layer.layer = 30
	root.add_child(layer)
	overlay = Titles.new()
	overlay.capture = self
	layer.add_child(overlay)
	enter(CUTS[0][0])
	if checking:
		while advance(): pass

func _process(_delta: float) -> bool:
	if game != null and not checking: advance()
	return false

func advance() -> bool:
	var id: String = CUTS[cut][0]
	if game.state == "running": drive(id)
	game.queue_redraw()
	overlay.queue_redraw()
	tick += 1
	if tick < CUTS[cut][1] * FPS: return true
	if id in ["scanner", "fork", "billboard", "panel", "crane", "combat", "uplink", "power", "keys", "cargo", "engine", "retry", "daily"]:
		results[id] = report(id)
	print("CUT %02d %s / %s" % [cut + 1, id, results.get(id, game.state)])
	cut += 1
	tick = 0
	if cut < CUTS.size():
		enter(CUTS[cut][0])
		return true
	var missing: Array = results.keys().filter(func(key): return not results[key])
	if not missing.is_empty(): push_error("Overview missing action: " + str(missing))
	game.queue_free()
	game = null
	quit(0 if missing.is_empty() else 1)
	return false

func staged_run(difficulty: int, armed: bool = false) -> void:
	if armed: game.start_combat()
	else: game.start_run(difficulty)
	game.reset(332211)
	game.state = "running"
	game.gaps.clear()
	game.obstacles.clear()
	game.routes.clear()
	game.first_branch = true
	game.pickups.clear()
	game.parkour.clear()
	game.course_cursor = INF
	game.next_phase_spawn = INF
	game.gunplay.spawn_timer = INF
	game.signals.reset()

func checkpoint(index: int) -> void:
	game.progress.operation.unlocked = 3
	game.progress.operation.checkpoints[str(index)] = {"seed": 332211 + index, "build": []}
	game.start_operation(index)

func enter(id: String) -> void:
	match id:
		"intro", "end":
			game.show_menu()
			game.menu.hide()
		"opening", "scanner":
			game.start_practice("courier")
			game.x = 265.0 if id == "opening" else 2980.0
			if id == "scanner": game.practice.completed = 3
		"difficulty":
			game.show_menu()
			game.state = "difficulty_select"
			game.menu.refresh()
		"fork", "flow", "hunted", "combat", "retry":
			staged_run(2 if id == "hunted" else 0, id == "combat")
			if id == "fork":
				game.parkour.add_fork(700)
				game.x = 350.0
			elif id == "flow":
				game.generate_branch(700)
				game.x = 475.0
				game.gaps.append(Vector2(1690, 1840))
				game.obstacles.append({"kind": "crate", "x": 2100.0, "hit": false, "passed": false})
			elif id == "hunted":
				game.x = 2300.0
				game.fire_cooldown = 0.25
			elif id == "combat":
				game.gunplay.add_target("sniper", 630.0, game.FLOOR - 38.0, 0, true)
				game.gunplay.add_target("lane_drone", 1050.0, game.FLOOR - 38.0, 0, true)
				game.gunplay.add_target("scout", 1530.0, game.FLOOR - 38.0, 0, true)
				game.gunplay.add_target("shield_support", 1690.0, game.FLOOR - 38.0, 0, true)
			else:
				var seed_value: int = game.course_seed
				for i in 300: game.simulate(STEP, false, true)
				game.ghost.finish()
				game.reset(seed_value)
				game.state = "running"
		"practice":
			game.show_practice_menu()
		"billboard", "panel", "crane":
			game.start_practice(id)
			game.x = 580.0
		"upgrade":
			game.start_run(1)
			game.x = 12112.0
			game.director.update(STEP)
		"map":
			game.show_operation_menu()
		"uplink", "power", "keys", "warden", "overdrive":
			var stage: int = ["uplink", "power", "keys", "warden"].find(id)
			checkpoint(maxi(0, stage) if id != "overdrive" else 3)
			if id == "uplink": game.x = 730.0
			if id == "power": game.x = 2450.0
			if id == "keys": game.x = 820.0
			if id == "overdrive":
				game.warden.hp = 16
				game.warden._transform()
		"cargo", "engine":
			game.start_operation(0, "freightline")
			game.x = 350.0 if id == "cargo" else 3360.0
		"contracts":
			game.challenge_modes.open_contracts(0, "blackout")
		"daily":
			game.challenge_modes.start_daily("2026-12-08")
			game.x = game.challenge_modes.DAILY_FINISH_X - 810.0
			game.progress.score = 2490
			game.extend_course(game.x + 2000)
		"profile":
			game.show_menu()
			game.progress.completed_total = 6
			game.progress.mastery.merge({"upper": true, "warden": true})
			game.menu.open_profile()
		"controls", "accessibility":
			game.show_menu()
			game.menu.open_settings()
			game.state = id
			game.menu.refresh()
	if not id in ["intro", "end"]: game.menu.show()

func jump_between(start: float, finish: float) -> bool:
	return game.grounded and game.x > start and game.x < finish

func drive(id: String) -> void:
	var duck := false
	var fire := false
	var jump := false
	for obstacle in game.obstacles:
		var distance: float = obstacle.x - game.x
		if obstacle.kind == "beam" and distance < 110 and distance > -110: duck = true
		if obstacle.kind == "crate" and distance > 43 and distance < 65 and game.grounded: jump = true
	for gap in game.gaps:
		var distance: float = gap.x - game.x
		if distance > 42 and distance < 65 and game.grounded: jump = true
	if id in ["flow", "uplink", "keys"]:
		for route in game.routes:
			if jump_between(route.start + 14, route.start + 35) and game.y > 500: jump = true
			if jump_between(route.start + 368, route.start + 389) and game.y < 450: jump = true
	if id == "fork":
		jump = (jump_between(715, 735) and game.y > 500) or jump_between(1118, 1128) or (jump_between(1340, 1355) and game.y < 310)
	if id == "crane":
		for crane in game.parkour.cranes:
			if jump_between(crane.x + 55, crane.x + 70) and game.y > 500: jump = true
			if jump_between(crane.x + 330, crane.x + 345) and game.y < 480: jump = true
	if id == "opening" and jump_between(1870, 1885): jump = true
	if id == "scanner":
		if game.phase_charges > 0 and game.x > 3420: game.activate_phase()
		if game.practice.completed == 3: duck = false
	if id == "hunted":
		if game.shot_warning > 0 and not game.shot_low: duck = true
		for shot in game.bullets:
			if shot.passed: continue
			if shot.y > game.FLOOR - 25 and game.x - shot.x < 130 and game.grounded: jump = true
			elif shot.y < game.FLOOR - 25: duck = true
	if id in ["combat", "engine"]:
		for shot in game.gunplay.hostile_shots:
			var distance: float = shot.x - game.x
			if distance > 10 and distance < 174:
				if shot.y > game.FLOOR - 25 and game.grounded: jump = true
				elif shot.y < game.FLOOR - 25: duck = true
	if id in ["combat", "cargo", "power"]: fire = true
	if id in ["warden", "overdrive"]:
		fire = game.warden.vulnerable
		duck = game.warden.pattern == "high"
		for shot in game.warden.projectiles:
			if shot.y == game.warden.LOW_Y and shot.x - game.x > 66 and shot.x - game.x < 196 and game.grounded: jump = true
	if id == "engine":
		var transport = game.campaign.transport
		fire = transport.boss_active and transport.cycle >= 2.45
		if transport.health <= 3 and transport.cycle >= 2.9 and transport.cycle < 3.75: duck = true
	if fire: game.gunplay.fire()
	elif game.combat_mode and game.gunplay.ammo < 3: game.gunplay.reload()
	if jump: game.jump_buffer = 0.14
	game.simulate(STEP, duck, true, true)

func report(id: String) -> bool:
	match id:
		"scanner": return game.practice.opening.pursuit_active
		"fork": return not game.parkour.forks.is_empty() and game.parkour.forks[0].scored
		"billboard": return game.cleared > 0
		"panel": return game.parkour.completed_drill("panel") > 0
		"crane": return game.parkour.completed_drill("crane") > 0
		"combat": return game.gunplay.kills > 0
		"uplink", "power", "keys": return game.campaign.course.completed > 0
		"cargo": return game.campaign.transport.cargo_dropped
		"engine": return game.campaign.transport.health < game.campaign.transport.ARMOR
		"retry": return not game.ghost.playback.is_empty()
		"daily": return game.state == "daily_result" and game.challenge_modes.daily_medal > 0
	return true
