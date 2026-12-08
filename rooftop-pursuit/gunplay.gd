extends RefCounted

const MAGAZINE_SIZE := 6
const FIRE_INTERVAL := 0.32
const RELOAD_TIME := 1.5

var game: Node2D
var ammo := MAGAZINE_SIZE
var reload_timer := 0.0
var health := 3
var kills := 0
var cooldown := 0.0
var hurt_timer := 0.0
var muzzle := 0.0
var spawn_timer := 1.8
var targets: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var hostile_shots: Array[Dictionary] = []
var explosions: Array[Dictionary] = []
var encounter_random := RandomNumberGenerator.new()
var encounter_seeded := false
var next_target_id := 0
var attack_spacing := 0.0

func _init(owner_game: Node2D) -> void: game = owner_game

func reset() -> void:
	ammo = MAGAZINE_SIZE
	reload_timer = 0
	health = 3
	kills = 0
	cooldown = 0
	hurt_timer = 0
	muzzle = 0
	spawn_timer = 1.8
	targets.clear()
	shots.clear()
	hostile_shots.clear()
	explosions.clear()
	encounter_seeded = false
	next_target_id = 0
	attack_spacing = 0

func has_upgrade(id: String) -> bool:
	var director = game.get("director")
	return director != null and director.has_upgrade(id)

func add_target(kind: String, at_x: float, at_y: float, delay: float = 0.0, anchored: bool = false) -> void:
	targets.append({"id": next_target_id, "kind": kind, "hp": 3 if kind == "heavy" else 1,
		"x": at_x, "y": at_y, "warning": -1.0, "aim": 0.0, "delay": delay, "anchored": anchored})
	next_target_id += 1

func spawn_encounter() -> void:
	if targets.size() >= 5: return
	var campaign = game.get("campaign")
	if campaign != null and campaign.active:
		if campaign.operation_id != "blackout" or campaign.stage != 2: return
		# Leave mandatory bridge-key approaches free of random body blocks.
		for objective in campaign.course.objectives:
			if objective.kind == "key" and absf(float(objective.x) - float(game.x)) < 900: return
	if not encounter_seeded:
		encounter_random.seed = int(game.course_seed) ^ 0x4E434E54
		encounter_seeded = true
	var kind: String = ["scout", "shield", "heavy"][encounter_random.randi_range(0, 2)]
	if (campaign == null or not campaign.active) and game.clock >= 24 and next_target_id % 3 == 2:
		kind = ["sniper", "lane_drone", "shield_support"][encounter_random.randi_range(0, 2)]
		if kind == "shield_support" and targets.size() < 4:
			add_target("scout", game.x + 850, game.FLOOR - 38)
			add_target(kind, game.x + 1045, game.FLOOR - 38, 0.25)
			return
	for i in (2 if kind == "scout" else 1):
		add_target(kind, game.x + 850 + i * 165, game.y - 38, i * 0.55)

func jump_required() -> bool:
	# A locked high shot invites a slide. Defer it when the route requires airtime.
	for gap in game.gaps:
		if gap.y > game.x - 120 and gap.x < game.x + 850: return true
	return false

func attack_lane_blocked(target: Dictionary) -> bool:
	var kind: String = target.get("kind", "scout")
	if kind == "lane_drone":
		var impact_x: float = game.x + maxf(0, float(target.x) - 24.0 - float(game.x)) * game.SPEED / (game.SPEED + 580.0)
		return game.slide_lock_at(impact_x)
	if kind == "sniper":
		var impact_x: float = game.x + maxf(0, float(target.x) - 24.0 - float(game.x)) * game.SPEED / (game.SPEED + 920.0)
		for gap in game.gaps:
			if impact_x > gap.x - 65 and impact_x < gap.y + 35: return true
		return false
	return jump_required()

func target_rect(target: Dictionary) -> Rect2:
	var kind: String = target.get("kind", "scout")
	var size := Vector2(72, 58) if kind == "heavy" else (Vector2(36, 52) if kind == "sniper" else Vector2(60, 48))
	return Rect2(Vector2(target.x, target.y) - size * 0.5, size)

func protecting_support(target: Dictionary) -> Dictionary:
	if target.get("kind") == "shield_support": return {}
	for support in targets:
		if support.get("kind") != "shield_support" or support.get("dead", false) or support.warning >= 0: continue
		if absf(float(support.x) - float(target.x)) <= 245 and absf(float(support.y) - float(target.y)) <= 74: return support
	return {}

func destroy_target(target: Dictionary) -> void:
	target.dead = true
	kills += 1
	explosions.append({"pos": Vector2(target.x, target.y), "time": 0.0})
	game.burst(Vector2(target.x, target.y), 14, Color("ffbe51"))
	var points := 200
	var label := "DRONE DOWN"
	if not game.grounded:
		points += 100
		label = "AIRBORNE TAKEDOWN"
	elif game.slide:
		points += 100
		label = "SLIDING TAKEDOWN"
	if target.warning > 0:
		points += 100 + (150 if has_upgrade("interrupt") else 0)
		label += " // INTERRUPT"
	game.award_style(label, points)
	game.play_sound("drone_down")

func gun_y() -> float: return game.y - (17.0 if game.slide else (52.0 if not game.grounded else 38.0))

func fire() -> bool:
	if not game.combat_mode or game.state != "running" or cooldown > 0 or reload_timer > 0: return false
	if ammo <= 0:
		reload()
		return false
	ammo -= 1
	if game.get("challenge_modes") != null: game.challenge_modes.contract_fire()
	cooldown = FIRE_INTERVAL
	muzzle = 0.09
	shots.append({"x": game.x + 29, "y": gun_y()})
	game.play_sound("phase")
	if ammo == 0: reload()
	return true

func reload() -> bool:
	if not game.combat_mode or game.state != "running" or reload_timer > 0 or ammo == MAGAZINE_SIZE: return false
	reload_timer = RELOAD_TIME
	return true

func damage() -> bool:
	if health <= 0 or hurt_timer > 0 or game.phase_timer > 0 or game.state != "running": return false
	hurt_timer = 1.1
	health -= 1
	return true

func update(dt: float, body: Rect2, phasing: bool) -> void:
	if game.state != "running" or dt < 0: return
	if reload_timer > 0:
		reload_timer = maxf(0, reload_timer - dt)
		if reload_timer == 0: ammo = MAGAZINE_SIZE
	cooldown = maxf(0, cooldown - dt)
	hurt_timer = maxf(0, hurt_timer - dt)
	muzzle = maxf(0, muzzle - dt)
	attack_spacing = maxf(0, attack_spacing - dt)
	spawn_timer -= dt
	if spawn_timer <= 0:
		spawn_encounter()
		var director = game.get("director")
		var phase: String = director.phase_name().to_lower() if director != null else "technical"
		var pace := 1.5 if phase == "recovery" else (0.9 if phase == "pressure" else 1.15)
		spawn_timer = encounter_random.randf_range(2.6, 3.8) * pace / minf(1.35, 1 + game.clock / 240.0)
		var campaign = game.get("campaign")
		if campaign != null and campaign.active: spawn_timer = 8.5
	for target in targets:
		var kind: String = target.get("kind", "scout")
		if not target.has("id"):
			target.id = next_target_id
			next_target_id += 1
		if not target.get("anchored", false): target.x -= (50 if kind == "heavy" or kind == "sniper" else 80) * dt
		target.delay = maxf(0, float(target.get("delay", 0)) - dt)
		# A charge delayed by terrain can outlive the approach. Never emit
		# a projectile inside or behind the runner after that warning.
		if target.x - 32 <= maxf(game.x, body.end.x):
			target.warning = 0
		elif target.warning < 0 and target.x - game.x < (725 if kind == "sniper" else 600) and target.delay == 0:
			target.warning = 1.4 if kind in ["heavy", "sniper"] else 0.8
			target.aim = game.FLOOR - 9 if kind == "lane_drone" else game.y - 38
			if kind == "sniper" or kind == "shield_support": target.aim = float(target.y)
		elif target.warning > 0:
			target.warning = maxf(0, target.warning - dt)
			if target.warning == 0:
				if attack_spacing > 0 or attack_lane_blocked(target) or hostile_shots.size() >= 6:
					target.warning = 0.05
				else:
					var shot_speed := 920.0 if kind == "sniper" else 580.0
					var attack_label := "SNIPER LINE  //  SLIDE" if kind == "sniper" else ("LOW PULSE  //  JUMP" if kind == "lane_drone" else "DRONE SHOT  //  JUMP OR SLIDE")
					hostile_shots.append({"x": target.x - 24, "y": target.aim, "speed": shot_speed, "label": attack_label})
					attack_spacing = 0.55
		if not phasing and target_rect(target).intersects(body):
			game.take_hit("ENEMY COLLISION", 0, 0.18)
	var operation_course = null
	var campaign = game.get("campaign")
	if campaign != null and campaign.get("active") == true and campaign.stage < 3:
		operation_course = campaign.transport if campaign.operation_id == "freightline" else campaign.course
	for shot in shots:
		var previous: float = shot.x
		shot.x += 1250 * dt
		var sweep := Rect2(previous, shot.y - 4, shot.x - previous + 18, 8)
		if not shot.has("hits"): shot.hits = []
		# Resolve in travel order: a shield in front must absorb before targets behind it.
		var ordered := targets.duplicate()
		ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return target_rect(a).position.x < target_rect(b).position.x)
		for target in ordered:
			if target.get("dead", false): continue
			if target.id in shot.hits: continue
			if sweep.intersects(target_rect(target)):
				if operation_course != null and operation_course.hit_shot(shot, sweep, target_rect(target).position.x): break
				shot.hits.append(target.id)
				var piercing := has_upgrade("piercing")
				if (target.get("kind", "scout") == "shield" and target.warning <= 0) or not protecting_support(target).is_empty():
					shot.spent = true
					game.burst(Vector2(target.x - 28, target.y), 5, Color("3ef4f2"))
					break
				target.hp = int(target.get("hp", 3 if target.get("kind", "scout") == "heavy" else 1)) - 1
				if target.hp <= 0: destroy_target(target)
				if not piercing:
					shot.spent = true
					break
		if not shot.get("spent", false) and operation_course != null: operation_course.hit_shot(shot, sweep)
	for shot in hostile_shots:
		if shot.get("spent", false): continue
		var previous: float = shot.x
		if previous - 8 >= body.end.x: shot.approached = true
		shot.x -= float(shot.get("speed", 580.0)) * dt
		var sweep := Rect2(shot.x - 8, shot.y - 4, previous - shot.x + 16, 8)
		# Remember Phase during the horizontal crossing, including an expiry
		# before the projectile's trailing edge clears the runner.
		if phasing and previous + 8 >= body.position.x and shot.x - 8 <= body.end.x:
			shot.phase_pass = true
		if not phasing and sweep.intersects(body):
			shot.hit = true
			shot.spent = true
			game.take_hit(shot.get("label", "DRONE SHOT  //  JUMP OR SLIDE"), 0, 0.18)
		elif not shot.get("passed", false) and shot.x + 8 < body.position.x:
			shot.passed = true
			if shot.get("approached", false) and not phasing and not shot.get("phase_pass", false) and not shot.get("hit", false):
				game.shots_dodged += 1
				var edge_distance := minf(absf(shot.y - body.position.y), absf(shot.y - body.end.y))
				var enhanced := has_upgrade("dodge")
				if edge_distance < (42 if enhanced else 28):
					game.near_misses += 1
					game.award_style("NEAR MISS", 150 + (100 if enhanced else 0))
				else: game.award_style("SHOT DODGE", 80)
	for explosion in explosions: explosion.time += dt
	targets = targets.filter(func(t: Dictionary) -> bool: return not t.get("dead", false) and t.x > game.x - 120)
	shots = shots.filter(func(s: Dictionary) -> bool: return not s.get("spent", false) and s.x < game.x + 1400)
	hostile_shots = hostile_shots.filter(func(s: Dictionary) -> bool: return not s.get("spent", false) and s.x > game.x - 100)
	explosions = explosions.filter(func(e: Dictionary) -> bool: return e.time < 0.48)

func draw(camera: float) -> void:
	for target in targets:
		var pos := Vector2(target.x - camera, target.y)
		if pos.x < -160 or pos.x > 1450: continue
		var kind: String = target.get("kind", "scout")
		var tint := Color("ff4fa3")
		if kind == "heavy":
			tint = Color("ffbe51")
			game.draw_rect(Rect2(pos - Vector2(32, 24), Vector2(64, 52)), Color(tint, 0.25))
			game.draw_rect(Rect2(pos - Vector2(36, 28), Vector2(72, 58)), tint, false, 3)
		elif kind == "shield":
			tint = Color("3ef4f2")
			game.draw_arc(pos, 33, PI * 0.55, PI * 1.45, 18, Color(tint, 0.25) if target.warning > 0 else tint, 4)
		elif kind == "scout":
			game.draw_line(pos + Vector2(-35, 0), pos + Vector2(35, 0), tint, 3)
		if kind == "sniper":
			tint = Color("ff736c")
			game.draw_rect(Rect2(pos + Vector2(-13, -23), Vector2(23, 16)), Color("482a4a"))
			game.draw_rect(Rect2(pos + Vector2(-19, -15), Vector2(19, 5)), tint)
			game.draw_rect(Rect2(pos + Vector2(-13, -4), Vector2(28, 19)), Color("723a63"))
			game.draw_rect(Rect2(pos + Vector2(-29, -1), Vector2(29, 6)), Color("e0a4b9"))
			game.draw_rect(Rect2(pos + Vector2(-10, 14), Vector2(9, 23)), Color("482a4a"))
			game.draw_rect(Rect2(pos + Vector2(8, 14), Vector2(9, 23)), Color("482a4a"))
		elif kind in ["lane_drone", "shield_support"]:
			tint = Color("ffbe51") if kind == "lane_drone" else Color("83dcff")
			game.draw_rect(Rect2(pos + Vector2(-22, -13), Vector2(44, 26)), Color("253453"))
			game.draw_rect(Rect2(pos + Vector2(-31, -8), Vector2(12, 14)), tint)
			game.draw_rect(Rect2(pos + Vector2(19, -8), Vector2(12, 14)), tint)
			game.draw_rect(Rect2(pos + Vector2(-15, -8), Vector2(30, 16)), tint)
			game.draw_rect(Rect2(pos + Vector2(-7, -4), Vector2(14, 8)), Color("181929"))
			if kind == "lane_drone":
				game.draw_rect(Rect2(pos + Vector2(-7, 13), Vector2(14, 12)), tint)
			elif target.warning < 0:
				for ally in targets:
					if protecting_support(ally) != target: continue
					var ally_pos := Vector2(ally.x - camera, ally.y)
					game.draw_line(pos, ally_pos, Color(tint, 0.46), 2)
					game.draw_arc(ally_pos, 32, PI * 0.5, PI * 1.5, 12, tint, 3)
		else:
			game.art.character(game, pos + Vector2(0, 42), game.clock, false, false, true)
		var label := kind.to_upper().replace("_", " ") + (" %d/3" % int(target.get("hp", 3)) if kind == "heavy" else "")
		game.text_at(label, pos + Vector2(-30, -36), 13, tint)
		if target.warning > 0 and not (kind == "lane_drone" and attack_lane_blocked(target)):
			var telegraph := "EXPOSED" if kind == "shield" else "FIRING"
			if kind == "sniper" or kind == "lane_drone":
				for segment in range(340, int(pos.x - 28), 21):
					game.draw_rect(Rect2(segment, target.aim, 11, 2), tint)
				telegraph = "SIGHTLINE / SLIDE" if kind == "sniper" else "LOW LANE / JUMP"
			else:
				game.draw_line(Vector2(340, target.aim), Vector2(pos.x - 30, target.aim), Color(1, 0.3, 0.55, 0.4), 1)
				if kind == "shield_support": telegraph = "SHIELD OFFLINE"
			game.text_at(telegraph, pos + Vector2(-25, -54), 14, Color("ffbe51"))
	for shot in shots:
		game.draw_texture_rect(game.art.animations.shot[posmod(int(game.clock * 18), 3)], Rect2(shot.x - camera - 14, shot.y - 6, 30, 12), false)
	for shot in hostile_shots:
		game.draw_line(Vector2(shot.x - camera - 12, shot.y), Vector2(shot.x - camera + 12, shot.y), Color("ff4fa3"), 5)
	for explosion in explosions:
		var frame: Texture2D = game.art.animations.explosion[mini(5, int(explosion.time * 12.5))]
		game.draw_texture_rect(frame, Rect2(explosion.pos - Vector2(camera + 36, 36), Vector2(72, 72)), false)
	# The armed run, crouch and airborne poses already contain their weapon.
	if muzzle > 0: game.draw_circle(Vector2(365, gun_y()), 4, Color("ffdf8a"))
	if hurt_timer > 0:
		game.draw_arc(Vector2(340, game.y - 32), 38, PI * 0.5, PI * 1.5, 12, Color("ffbe51"), 2)
	var status := "RELOAD %.1fs" % reload_timer if reload_timer > 0 else "AMMO %d / %d" % [ammo, MAGAZINE_SIZE]
	game.hud_text(status, Vector2(40, 143), 18, Color("ffbe51") if reload_timer > 0 else Color("3ef4f2"))
	for i in MAGAZINE_SIZE:
		game.draw_rect(Rect2(40 + i * 18, 152, 12, 6), Color("3ef4f2") if i < ammo else Color("284864"))
	if reload_timer > 0:
		game.draw_rect(Rect2(40, 164, 102 * (1 - reload_timer / RELOAD_TIME), 3), Color("ffbe51"))
