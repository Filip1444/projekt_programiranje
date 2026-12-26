extends RefCounted

const MAGAZINE_SIZE := 6
const FIRE_INTERVAL := 0.32
const RELOAD_TIME := 1.5
## How long a full magazine is shown once it is back.
const LOADED := 0.35
## How far each drone's gun reaches ahead of its middle.
const MUZZLES := {"scout": -30, "shield": -27, "heavy": -38, "sniper": -46, "lane_drone": -12, "shield_support": -22}

var game: Node2D
var fx: RefCounted
var ammo := MAGAZINE_SIZE
var reload_timer := 0.0
var loaded := 0.0
var kills := 0
var cooldown := 0.0
var muzzle := 0.0
var targets: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var hostile_shots: Array[Dictionary] = []
var explosions: Array[Dictionary] = []
var next_target_id := 0
var attack_spacing := 0.0

func _init(owner_game: Node2D) -> void:
	game = owner_game
	fx = preload("res://global/combat_fx.gd").new(game)

func reset() -> void:
	ammo = MAGAZINE_SIZE
	reload_timer = 0
	loaded = 0
	kills = 0
	cooldown = 0
	muzzle = 0
	targets.clear()
	shots.clear()
	hostile_shots.clear()
	explosions.clear()
	fx.cues.clear()
	next_target_id = 0
	attack_spacing = 0

func add_target(kind: String, at_x: float, at_y: float, delay: float = 0.0, anchored: bool = false) -> void:
	targets.append({"id": next_target_id, "kind": kind, "hp": 3 if kind == "heavy" else 1,
		"x": at_x, "y": at_y, "warning": -1.0, "aim": 0.0, "delay": delay, "anchored": anchored})
	next_target_id += 1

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
	game.play_sound("drone_down")

func gun_y() -> float: return game.y - (17.0 if game.slide else (52.0 if not game.grounded else 38.0))

func fire() -> bool:
	if not game.combat_mode or game.state != "running" or cooldown > 0 or reload_timer > 0: return false
	if ammo <= 0:
		reload()
		return false
	ammo -= 1
	cooldown = FIRE_INTERVAL
	muzzle = 0.09
	shots.append({"x": game.x + 29, "y": gun_y(), "hot": game.runner_id() == "cinder"})
	game.play_sound("phase")
	if ammo == 0: reload()
	return true

func reload() -> bool:
	if not game.combat_mode or game.state != "running" or reload_timer > 0 or ammo == MAGAZINE_SIZE: return false
	reload_timer = RELOAD_TIME
	return true

func update(dt: float, body: Rect2, phasing: bool) -> void:
	if game.state != "running" or dt < 0: return
	fx.update(dt)
	if reload_timer > 0:
		reload_timer = maxf(0, reload_timer - dt)
		if reload_timer == 0:
			ammo = MAGAZINE_SIZE
			loaded = LOADED
			game.play_sound("ready")
	cooldown = maxf(0, cooldown - dt)
	muzzle = maxf(0, muzzle - dt)
	loaded = maxf(0, loaded - dt)
	attack_spacing = maxf(0, attack_spacing - dt)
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
			# Straight out of its own barrel, wherever the runner is.
			target.aim = game.FLOOR - 9 if kind == "lane_drone" else float(target.y)
			if kind == "shield" or kind == "shield_support": fx.add("offline", Vector2(target.x - 26, target.y))
		elif target.warning > 0:
			target.warning = maxf(0, target.warning - dt)
			if target.warning == 0:
				if attack_spacing > 0 or attack_lane_blocked(target) or hostile_shots.size() >= 6:
					target.warning = 0.05
				else:
					var shot_speed := 920.0 if kind == "sniper" else 580.0
					var attack_label := "SNIPER LINE  //  SLIDE" if kind == "sniper" else ("LOW PULSE  //  JUMP" if kind == "lane_drone" else "DRONE SHOT  //  JUMP OR SLIDE")
					hostile_shots.append({"x": target.x - 24, "y": target.aim, "speed": shot_speed, "label": attack_label, "kind": kind})
					attack_spacing = 0.55
		if not phasing and target_rect(target).intersects(body):
			game.take_hit("ENEMY COLLISION", 0, 0.18)
	var course = game.district()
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
			var bounds := target_rect(target)
			if sweep.intersects(bounds):
				if course != null and course.hit_shot(shot, sweep, bounds.position.x): break
				shot.hits.append(target.id)
				var contact := Vector2(maxf(previous, bounds.position.x), shot.y)
				if (target.get("kind", "scout") == "shield" and target.warning <= 0) or not protecting_support(target).is_empty():
					shot.spent = true
					fx.add("blocked", contact)
					break
				fx.add("impact", contact)
				target.hp = int(target.get("hp", 3 if target.get("kind", "scout") == "heavy" else 1)) - 1
				if target.hp <= 0: destroy_target(target)
				shot.spent = true
				break
		if not shot.get("spent", false) and course != null: course.hit_shot(shot, sweep)
	for shot in hostile_shots:
		if shot.get("spent", false): continue
		var previous: float = shot.x
		shot.x -= float(shot.get("speed", 580.0)) * dt
		var sweep := Rect2(shot.x - 8, shot.y - 4, previous - shot.x + 16, 8)
		if not phasing and sweep.intersects(body):
			shot.spent = true
			fx.add("impact", Vector2(minf(previous, body.end.x), shot.y), 1.0)
			game.take_hit(shot.get("label", "DRONE SHOT  //  JUMP OR SLIDE"), 0, 0.18)
	for explosion in explosions: explosion.time += dt
	targets = targets.filter(func(t: Dictionary) -> bool: return not t.get("dead", false) and t.x > game.x - 120)
	shots = shots.filter(func(s: Dictionary) -> bool: return not s.get("spent", false) and s.x < game.x + 1400)
	hostile_shots = hostile_shots.filter(func(s: Dictionary) -> bool: return not s.get("spent", false) and s.x > game.x - 100)
	explosions = explosions.filter(func(e: Dictionary) -> bool: return e.time < 0.48)

## Cinder's shots: an orange slug with a hot core and a tail of embers.
func _ember(at: Vector2) -> void:
	at = at.round()
	game.draw_rect(Rect2(at.x - 40, at.y - 1, 28, 2), Color(1, 0.35, 0.05, 0.35))
	game.draw_rect(Rect2(at.x - 26, at.y - 3, 38, 6), Color(1, 0.35, 0.05, 0.45))
	game.draw_rect(Rect2(at.x - 16, at.y - 2, 30, 4), Color("ff8a2e"))
	game.draw_rect(Rect2(at.x - 2, at.y - 1, 15, 2), Color("fff0b0"))
	if not game.motion_enabled: return
	for i in 3:
		var drift: float = fposmod(game.clock * 7 + i * 0.37, 1)
		game.draw_rect(Rect2(at.x - 22 - drift * 26, at.y - 4 + i * 3 + drift * 5, 2, 2), Color(1, 0.62, 0.2, 1 - drift))

func draw(camera: float) -> void:
	for target in targets:
		var pos := Vector2(target.x - camera, target.y)
		if pos.x < -160 or pos.x > 1450: continue
		var kind: String = target.get("kind", "scout")
		var tint: Color = fx.attack_color(kind)
		game.art.drone(game, pos, game.clock + float(target.get("id", 0)) * 0.13, kind, target.warning > 0)
		if game.controls.contrast: game.draw_rect(Rect2(target_rect(target).position - Vector2(camera, 0), target_rect(target).size), Color.WHITE, false, 2)
		if kind == "shield": fx.shield(pos, target.warning <= 0)
		elif kind == "shield_support" and target.warning < 0:
			for ally in targets:
				if protecting_support(ally) != target: continue
				var ally_pos := Vector2(ally.x - camera, ally.y)
				game.draw_line(pos, ally_pos, Color(tint, 0.62), 2)
				fx.shield(ally_pos, true)
		if kind == "heavy":
			game.markers.pips(pos - Vector2(0, 42), int(target.get("hp", 3)), 3, tint)
		if target.warning > 0 and not (kind == "lane_drone" and attack_lane_blocked(target)):
			fx.windup(kind, pos.x + float(MUZZLES.get(kind, -30)) - 4, target.aim, target.warning)
	for shot in shots:
		if shot.get("hot", false):
			_ember(Vector2(shot.x - camera, shot.y))
			continue
		game.draw_texture_rect(game.art.animations.shot[posmod(int(game.clock * 18), 3)], Rect2(shot.x - camera - 14, shot.y - 6, 30, 12), false)
	for shot in hostile_shots:
		fx.projectile(Vector2(shot.x - camera, shot.y), shot.get("kind", "scout"))
	for explosion in explosions:
		var frame: Texture2D = game.art.animations.explosion[mini(5, int(explosion.time * 12.5))]
		game.draw_texture_rect(frame, Rect2(explosion.pos - Vector2(camera + 36, 36), Vector2(72, 72)), false)
	fx.draw(camera)
	# The armed run, crouch and airborne poses already contain their weapon.
	if muzzle > 0:
		var tip: Vector2 = Vector2(game.view_x, game.y) + game.runner_art.gun_tip(game)
		if game.runner_id() == "cinder": game.draw_circle(tip, 8, Color(1, 0.42, 0.08, 0.55))
		game.draw_circle(tip, 4, Color("ffdf8a"))

