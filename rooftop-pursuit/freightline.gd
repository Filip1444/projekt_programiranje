extends RefCounted
## An authored freight chase followed by a moving boss fight.

const BOARDING_X := 3390.0
const CARGO_GAP := Vector2(940.0, 1100.0)
const ARMOR := 6
const CYCLE_LENGTH := 4.8
const SHIELD_OPEN := 2.45
const MINT := Color("3ef4f2")
const AMBER := Color("ffbe51")
const ARMOR_BLUE := Color("273756")

var game: Node2D
var elapsed := 0.0
var front_x := 1930.0
var health := ARMOR
var boss_active := false
var cycle := 0.0
var volleys := 0
var cargo_dropped := false

func _init(owner_game: Node2D) -> void: game = owner_game

func setup() -> void:
	elapsed = 0.0
	front_x = 1930.0
	health = ARMOR
	boss_active = false
	cycle = 0.0
	volleys = 0
	cargo_dropped = false
	game.obstacles.clear()
	game.routes.clear()
	game.pickups.clear()
	game.bullets.clear()
	game.parkour.clear()
	game.gaps.assign([CARGO_GAP, Vector2(2010, 2160), Vector2(3050, 3205)])
	for at_x in [1730.0, 2750.0]:
		game.obstacles.append({"x": at_x, "kind": "beam", "hit": false, "passed": false})
	game.course_cursor = INF
	game.signals.reset()
	game.gunplay.reset()
	game.gunplay.spawn_timer = INF
	game.gunplay.add_target("sniper", 1520.0, game.FLOOR - 38.0, 0.0, true)
	game.gunplay.add_target("lane_drone", 2505.0, game.FLOOR - 38.0, 0.0, true)
	game.gunplay.add_target("shield_support", 2700.0, game.FLOOR - 38.0, 0.25, true)
	game.phase_charges = 1
	game.announce("FREIGHTLINE  //  SHOOT THE CARGO LATCH OR JUMP THE COUPLER", 4)

func update(dt: float, body: Rect2, phasing: bool) -> void:
	elapsed += dt
	front_x = maxf(1930.0 + elapsed * 155.0, game.x + 445.0 + sin(elapsed * 1.8) * 46.0)
	if not boss_active:
		if game.x < BOARDING_X: return
		boss_active = true
		game.gunplay.targets.clear()
		game.gunplay.hostile_shots.clear()
		game.announce("ARMORED ENGINE  //  FIRE WHEN THE CORE OPENS", 4)
		return
	if health <= 0: return
	var previous := cycle
	cycle += dt
	if previous < 1.55 and cycle >= 1.55:
		var line_y: float = game.FLOOR - (38.0 if volleys % 2 == 0 else 9.0)
		if game.gunplay.hostile_shots.size() < 6:
			game.gunplay.hostile_shots.append({"x": front_x - 76.0, "y": line_y, "label": "ENGINE PULSE"})
	if health <= 3 and previous < 3.55 and cycle >= 3.55:
		var pulse: Rect2 = Rect2(front_x - 720, game.FLOOR - 112, 650, 79)
		if not phasing and pulse.intersects(body): game.take_hit("ENGINE SWEEP  //  SLIDE UNDER", 0, 0.22)
	if cycle >= CYCLE_LENGTH:
		cycle = fposmod(cycle, CYCLE_LENGTH)
		volleys += 1

func cargo_latch() -> Rect2:
	return Rect2(790, game.FLOOR - 65, 34, 52)

func core_rect() -> Rect2:
	return Rect2(front_x - 64, game.FLOOR - 89, 39, 78)

func hit_shot(shot: Dictionary, sweep: Rect2, before_x: float = INF) -> bool:
	if shot.get("spent", false): return false
	if not cargo_dropped and cargo_latch().position.x < before_x and cargo_latch().intersects(sweep):
		cargo_dropped = true
		game.gaps.erase(CARGO_GAP)
		game.award_style("CARGO BRIDGE", 175)
		game.announce("CARGO DOWN  //  LOWER PATH OPEN", 3)
		game.burst(cargo_latch().get_center(), 14, AMBER)
		shot.spent = true
		return true
	var core := core_rect()
	if not boss_active or health <= 0 or core.position.x >= before_x or not core.intersects(sweep): return false
	shot.spent = true
	if cycle >= SHIELD_OPEN:
		health -= 1
		game.burst(core.get_center(), 8, MINT)
		game.award_style("ENGINE CORE HIT", 150)
	else:
		game.burst(core.get_center(), 5, AMBER)
	return true

func objective_text() -> String:
	if boss_active:
		return "ARMORED ENGINE %d / %d  /  %s" % [health, ARMOR, "CORE OPEN — SHOOT" if cycle >= SHIELD_OPEN else "WATCH THE ATTACK LANE"]
	return "BOARD THE ENGINE  /  %d m TO GO" % int(maxf(0, BOARDING_X - game.x) / 10.0)

func draw_deck(camera: float) -> void:
	game.draw_rect(Rect2(0, game.FLOOR + 100, 1280, 5), Color("626980"))
	game.draw_rect(Rect2(0, game.FLOOR + 115, 1280, 4), Color("344361"))
	for tie in range(int(fposmod(-camera, 84.0)) - 84, 1320, 84):
		game.draw_rect(Rect2(tie, game.FLOOR + 105, 38, 17), Color("1e2943"))
	var edges: Array[Vector2] = [CARGO_GAP, Vector2(2010, 2160), Vector2(3050, 3205)]
	var car_start := -1400.0
	for index in range(edges.size() + 1):
		var car_end: float = edges[index].x if index < edges.size() else game.x + 1800.0
		if car_end - camera > 0 and car_start - camera < 1280:
			var left := maxf(-60.0, car_start - camera)
			var right := minf(1340.0, car_end - camera)
			var top: float = game.FLOOR
			game.draw_rect(Rect2(left, top, right - left, 83), Color("131a32"))
			game.draw_rect(Rect2(left, top, right - left, 10), Color("65708e"))
			game.draw_rect(Rect2(left, top + 13, right - left, 5), Color("ec9f4f"))
			for seam in range(int(left), int(right), 72):
				var width := minf(52, right - float(seam))
				game.draw_rect(Rect2(seam, top + 29, width, 35), Color("253453"))
				game.draw_rect(Rect2(seam + 4, top + 34, maxf(0.0, width - 8), 3), Color("3a4b70"))
			if car_start - camera >= 0:
				game.draw_rect(Rect2(left + 15, top + 68, 34, 22), Color("080b18"))
			if car_end - camera < 1280:
				game.draw_rect(Rect2(right - 47, top + 68, 34, 22), Color("080b18"))
		if index < edges.size(): car_start = edges[index].y

func draw(camera: float) -> void:
	var cargo_x := CARGO_GAP.x - camera
	if cargo_x > -220 and cargo_x < 1400:
		if cargo_dropped:
			game.draw_rect(Rect2(cargo_x - 3, game.FLOOR, CARGO_GAP.y - CARGO_GAP.x + 6, 12), AMBER)
			game.draw_rect(Rect2(cargo_x + 8, game.FLOOR + 12, 144, 36), ARMOR_BLUE)
		else:
			var latch := cargo_latch()
			latch.position.x -= camera
			game.draw_line(latch.get_center(), Vector2(cargo_x + 70, game.FLOOR - 125), Color("a86b5c"), 3)
			game.draw_rect(Rect2(cargo_x - 8, game.FLOOR - 184, 155, 72), ARMOR_BLUE)
			game.draw_rect(Rect2(cargo_x - 8, game.FLOOR - 184, 155, 72), AMBER, false, 3)
			for stripe in range(0, 140, 18):
				game.draw_rect(Rect2(cargo_x + stripe, game.FLOOR - 172, 5, 48), Color("4a5478"))
			game.art.sprite(game, "control-box-3", latch)
			game.draw_rect(latch, AMBER, false, 2)
			game.text_at("SHOOT LATCH", latch.position - Vector2(20, 12), 15, AMBER)
	var p := Vector2(front_x - camera, game.FLOOR)
	if p.x > 1450: return
	var engine_profile := PackedVector2Array([
		p + Vector2(-68, -99), p + Vector2(-59, -99), p + Vector2(-59, -121), p + Vector2(-42, -121),
		p + Vector2(-42, -138), p + Vector2(82, -138), p + Vector2(82, -153), p + Vector2(175, -153),
		p + Vector2(175, -136), p + Vector2(201, -136), p + Vector2(201, -119), p + Vector2(214, -119),
		p + Vector2(214, -18), p + Vector2(191, -18), p + Vector2(191, -7), p + Vector2(-51, -7),
		p + Vector2(-51, -18), p + Vector2(-68, -18)
	])
	game.draw_colored_polygon(engine_profile, Color("121a31"))
	game.draw_rect(Rect2(p + Vector2(-43, -126), Vector2(232, 10)), Color("546181"))
	game.draw_rect(Rect2(p + Vector2(-54, -114), Vector2(260, 89)), ARMOR_BLUE)
	game.draw_rect(Rect2(p + Vector2(-52, -111), Vector2(251, 3)), Color("65708e"))
	game.draw_rect(Rect2(p + Vector2(-60, -23), Vector2(274, 17)), Color("a36c51"))
	for panel_x in [0, 65, 130]:
		game.draw_rect(Rect2(p + Vector2(panel_x, -99), Vector2(60, 62)), Color("333f62"))
		game.draw_rect(Rect2(p + Vector2(panel_x + 2, -97), Vector2(55, 3)), Color("536085"))
		for slat in range(3):
			game.draw_rect(Rect2(p + Vector2(panel_x + 8 + slat * 16, -86), Vector2(9, 41)), Color("161f36"))
		game.draw_rect(Rect2(p + Vector2(panel_x + 5, -17), Vector2(46, 11)), Color("101428"))
		game.draw_rect(Rect2(p + Vector2(panel_x + 10, -13), Vector2(36, 7)), Color("29334e"))
	game.draw_rect(Rect2(p + Vector2(95, -145), Vector2(68, 23)), Color("87655f"))
	game.draw_rect(Rect2(p + Vector2(100, -141), Vector2(58, 12)), MINT if boss_active else Color("539eb7"))
	game.draw_rect(Rect2(p + Vector2(-64, -109), Vector2(21, 12)), AMBER)
	game.draw_rect(Rect2(p + Vector2(-64, -106), Vector2(13, 3)), Color("ffedcc"))
	game.draw_rect(Rect2(p + Vector2(189, -54), Vector2(14, 8)), Color("f37c6c"))
	game.text_at("ARMORED ENGINE", p + Vector2(5, -167), 19, AMBER)
	if not boss_active: return
	var core := core_rect()
	core.position.x -= camera
	game.draw_rect(core, Color("153647") if cycle >= SHIELD_OPEN else Color("724249"))
	game.draw_rect(core.grow(-5), MINT if cycle >= SHIELD_OPEN else Color("422b39"), false, 4)
	for slot in ARMOR:
		game.draw_rect(Rect2(p + Vector2(2 + slot * 26, -151), Vector2(21, 5)), MINT if slot < health else Color("151b2a"))
	if cycle < 1.55:
		var high := volleys % 2 == 0
		var aim_y: float = game.FLOOR - (38.0 if high else 9.0)
		for segment in range(172, int(core.position.x), 24):
			game.draw_rect(Rect2(segment, aim_y, 15, 2), AMBER)
		game.text_at("PULSE  /  " + ("SLIDE" if high else "JUMP"), Vector2(375, aim_y - 15), 17, AMBER)
	elif health <= 3 and cycle >= 2.9 and cycle < 3.7:
		game.draw_rect(Rect2(p.x - 720, game.FLOOR - 112, 650, 79), Color(1.0, 0.3, 0.35, 0.12))
		game.draw_line(Vector2(p.x - 720, game.FLOOR - 33), Vector2(p.x - 70, game.FLOOR - 33), AMBER, 2)
		game.text_at("SWEEP  /  SLIDE", Vector2(378, game.FLOOR - 88), 17, AMBER)
