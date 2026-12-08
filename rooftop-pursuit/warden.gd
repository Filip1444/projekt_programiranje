extends RefCounted

# Two health phases. Every attack has a fixed, visible escape lane; overdrive
# chains attacks only after the previous projectile has cleared the runner.
const WARNING_TIME := 1.3
const TRANSFORM_TIME := 1.8
const DEATH_TIME := 1.2
const CORE_Y := 472.0
const HIGH_Y := 476.0
const LOW_Y := 508.0
const SHOT_SPEED := 720.0
var game: Node2D
var active := false
var max_hp := 32
var hp := 32
var phase := 1
var vulnerable := false
var warning := 0.0
var projectiles: Array[Dictionary] = []
var aim_y := HIGH_Y
var pattern := "high"
var cycle := 0
var mode := "idle"
var timer := 0.0
var remaining := 0
var previous_x := 0.0
var lane_switches := 0
var animation_time := 0.0
var hurt_timer := 0.0
var combo_left := 0
var victory_allowed := false
var art

func _init(owner_game: Node2D) -> void:
	game = owner_game
	art = load("res://warden_art.gd").new()

func reset() -> void:
	active = false
	hp = max_hp
	phase = 1
	vulnerable = false
	warning = 0
	projectiles.clear()
	cycle = 0
	mode = "idle"
	timer = 0
	remaining = 0
	lane_switches = 0
	combo_left = 0
	pattern = "high"
	aim_y = HIGH_Y
	animation_time = 0
	hurt_timer = 0
	victory_allowed = false
	previous_x = float(game.x) + 650

func start() -> void:
	reset()
	active = true
	begin_warning()
	_sound("land")

func _sound(key: String) -> void:
	if game.has_method("play_sound"): game.play_sound(key)

func begin_warning() -> void:
	if phase == 1:
		pattern = ["high", "low", "ceiling"][cycle % 3]
		combo_left = 0
	else:
		pattern = "high" if cycle % 2 == 0 else "ceiling"
		combo_left = 1
	_arm_warning()

func _arm_warning() -> void:
	aim_y = LOW_Y if pattern in ["low", "slam"] else (416.0 if pattern == "ceiling" else HIGH_Y)
	warning = WARNING_TIME if phase == 1 else 1.15
	mode = "warning"
	vulnerable = false
	remaining = (3 if phase == 1 else 4) if pattern == "high" else 1

func _transform() -> void:
	phase = 2
	mode = "transform"
	timer = TRANSFORM_TIME
	animation_time = 0
	warning = 0
	vulnerable = false
	projectiles.clear()
	cycle = 0
	combo_left = 0
	_sound("drone_down")

func advance_cycle(dt: float) -> void:
	# Emitted shots carry only their actual remaining travel time this frame.
	var left := dt
	while left > 0 and active:
		var tick := minf(left, 0.01)
		left -= tick
		animation_time += tick
		hurt_timer = maxf(0, hurt_timer - tick)
		if mode == "death":
			timer -= tick
			if timer <= 0:
				active = false
				projectiles.clear()
				if victory_allowed: game.campaign.boss_victory()
		elif mode == "transform":
			timer -= tick
			if timer <= 0:
				begin_warning()
		elif mode == "warning":
			warning = maxf(0, warning - tick)
			if warning <= 0:
				mode = "burst"
				timer = 0
		elif mode == "burst":
			timer -= tick
			if timer <= 0:
				var height := 10.0
				if pattern == "ceiling": height = 64.0
				if pattern == "slam": height = 22.0
				projectiles.append({"x": float(game.x) + 570, "y": aim_y, "height": height,
					"kind": pattern, "speed": (820.0 if phase == 2 else SHOT_SPEED) if pattern == "high" else 640.0,
					"travel_time": left})
				_sound("phase" if pattern in ["high", "ceiling"] else "hit")
				remaining -= 1
				timer = 0.24
				if remaining <= 0:
					mode = "settle"
					timer = 1.05
		elif mode == "settle":
			timer -= tick
			if timer <= 0:
				if combo_left > 0:
					combo_left -= 1
					pattern = "low" if pattern == "high" else "slam"
					_arm_warning()
				else:
					mode = "exposed"
					vulnerable = true
					timer = 2.4
		elif mode == "exposed":
			timer -= tick
			if timer <= 0:
				cycle += 1
				begin_warning()

func update(dt: float, body: Rect2, phasing: bool) -> void:
	if not active or game.state != "running" or dt <= 0: return
	advance_cycle(dt)
	if not active: return
	var dying_now := false
	var boss_x := float(game.x) + 650
	var core := Rect2(boss_x - 65, 405, 130, 110)
	for shot in game.gunplay.shots:
		if shot.get("spent", false): continue
		var before: float = float(shot.x) - 1250 * dt + boss_x - previous_x
		var sweep := Rect2(minf(before, shot.x) - 9, float(shot.y) - 4, absf(float(shot.x) - before) + 18, 8)
		if sweep.intersects(core):
			shot.spent = true
			if vulnerable:
				var director = game.get("director")
				var damage := 2 if director != null and director.has_upgrade("warden_core") else 1
				hp = maxi(16 if phase == 1 else 0, hp - damage)
				hurt_timer = 0.12
				if hp == 16 and phase == 1:
					_transform()
				elif hp == 0:
					vulnerable = false
					mode = "death"
					timer = DEATH_TIME
					animation_time = 0
					warning = 0
					dying_now = true
					_sound("drone_down")
					break
	game.gunplay.shots = game.gunplay.shots.filter(func(s: Dictionary) -> bool: return not s.get("spent", false))
	previous_x = boss_x
	# Preserve real hostile sweeps on the killing frame before arming delayed victory.
	for shot in projectiles:
		var before: float = shot.x
		var travel_time: float = shot.get("travel_time", dt)
		shot.erase("travel_time")
		shot.x -= float(shot.get("speed", SHOT_SPEED)) * travel_time
		var height: float = shot.get("height", 10.0)
		var sweep := Rect2(float(shot.x) - 14, float(shot.y) - height * 0.5, before - float(shot.x) + 28, height)
		if sweep.intersects(body):
			shot.spent = true
			if not phasing:
				var label := "WARDEN // STAY LOW" if shot.get("kind", "") == "ceiling" else ("WARDEN // JUMP" if float(shot.y) >= 500 else "WARDEN // SLIDE")
				game.take_hit(label, 0, 0.18)
	projectiles = projectiles.filter(func(s: Dictionary) -> bool: return not s.get("spent", false) and s.x > game.x - 120)
	if dying_now:
		victory_allowed = game.gunplay.health > 0 and game.state == "running"
		projectiles.clear()

func health_fraction() -> float: return clampf(float(hp) / max_hp, 0, 1)

func attack_label() -> String:
	if not active: return "WARDEN OFFLINE"
	if mode == "death": return "REACTOR FAILURE // WARDEN DOWN"
	if mode == "transform": return "ARMOR PURGE // OVERDRIVE IN %.1fs" % timer
	if vulnerable: return "COOLANT VENT OPEN // FIRE"
	var label: String = {"high": "CANNON BURST // SLIDE", "low": "GROUND SHOCKWAVE // JUMP", "ceiling": "CEILING PULSE // STAY GROUNDED", "slam": "REACTOR SLAM // JUMP"}[pattern]
	return ("OVERDRIVE / " if phase == 2 else "") + label

func draw(camera: float) -> void:
	if not active: return
	var pos := Vector2(float(game.x) + 650 - camera, 520)
	var cyan := Color("75e9ff")
	var gold := Color("ffcf72")
	var tint := Color("ff76ab") if phase == 2 else gold
	var reduced: bool = game.get("motion_enabled") == false
	art.draw(game, pos, mode, phase, animation_time, hurt_timer, warning, reduced)
	if mode != "death":
		# Shield/core effects are layered around the downloaded mech, not armor.
		if not vulnerable:
			game.draw_arc(pos + Vector2(0, -100), 104, PI * 0.60, PI * 1.40, 24, Color(cyan, 0.6), 3)
		else:
			game.draw_arc(pos + Vector2(0, -100), 100, 0, TAU * clampf(timer / 2.4, 0, 1), 32, Color(gold, 0.65), 2)
	if warning > 0:
		var warning_tint := Color.WHITE if game.controls.contrast else tint
		var height := 64.0 if pattern == "ceiling" else (22.0 if pattern == "slam" else 12.0)
		game.draw_rect(Rect2(0, aim_y - height * 0.5, maxf(0, pos.x - 80), height), Color(tint, 0.16))
		game.draw_line(Vector2(0, aim_y), Vector2(pos.x - 80, aim_y), Color(warning_tint, 0.8), 2)
		game.text_at("LOCKED %.1fs" % warning, pos + Vector2(-100, -245), 16, warning_tint)
	for shot in projectiles:
		var height: float = shot.get("height", 10.0)
		var shot_pos := Vector2(float(shot.x) - camera, float(shot.y))
		game.draw_rect(Rect2(shot_pos - Vector2(18, height * 0.5), Vector2(36, height)), Color(tint, 0.35))
		game.draw_line(shot_pos - Vector2(15, 0), shot_pos + Vector2(15, 0), cyan if shot.y == HIGH_Y else tint, 7)
		if shot.get("kind", "") in ["low", "slam"]:
			game.draw_texture_rect(art.blasts[posmod(int(animation_time * 16), 6)], Rect2(shot_pos - Vector2(28, 28), Vector2(56, 42)), false, tint)
	game.draw_rect(Rect2(440, 138, 400, 13), Color("152340"))
	game.draw_rect(Rect2(440, 138, 400 * health_fraction(), 13), tint)
	game.draw_line(Vector2(640, 138), Vector2(640, 151), Color("142039"), 3)
	game.hud_text("WARDEN MK-IV // %s // %d/%d" % ["OVERDRIVE" if phase == 2 else "SIEGE", hp, max_hp], Vector2(440, 128), 18, tint)
	game.hud_text(attack_label(), Vector2(440, 175), 16, tint)
