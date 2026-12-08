extends RefCounted
## Authored operation courses. Everything resets from the stage checkpoint.
## Movement remains in runner; bespoke machinery and objectives live here.

var game: Node2D
var stage := 0
var elapsed := 0.0
var hazards: Array[Dictionary] = []
var objectives: Array[Dictionary] = []
var completed := 0
var rewarded: Dictionary = {}

func _init(owner_game: Node2D) -> void: game = owner_game

func route(at_x: float, height: float = 124.0) -> void:
	game.routes.append({"start": at_x, "end": at_x + 1100, "entered": false, "wallrun": false,
		"h1": height, "h2": height, "resolved": false, "clean": true, "upper_exit": false})
	game.pickups.append({"pos": Vector2(at_x + 800, game.FLOOR - height - 28), "taken": false})

func obstacle(at_x: float, kind: String) -> void:
	game.obstacles.append({"x": at_x, "kind": kind, "hit": false, "passed": false})

func machinery(at_x: float, kind: String, link: int = -1, offset: float = 0.0) -> void:
	hazards.append({"x": at_x, "kind": kind, "link": link, "offset": offset, "hit": false, "hp": 1 if kind == "laser" else 2, "dead": false})

func objective(at_x: float, kind: String, upper: bool = false) -> void:
	objectives.append({"x": at_x, "kind": kind, "upper": upper, "done": false, "hp": 2})

func build_stage(index: int) -> void:
	stage = index
	elapsed = 0
	completed = 0
	hazards.clear()
	objectives.clear()
	rewarded.clear()
	game.obstacles.clear()
	game.gaps.clear()
	game.routes.clear()
	game.pickups.clear()
	game.bullets.clear()
	game.parkour.clear()
	game.course_cursor = 1e9
	game.gunplay.reset()
	# Sparse skirmishes leave time to read and solve the authored machinery.
	game.gunplay.spawn_timer = 7.0 if stage == 2 else 1e9
	if stage == 0:
		game.parkour.add_billboard(630.0)
		for at_x in [900.0, 4000.0, 7600.0]:
			route(at_x)
			objective(at_x + 370, "uplink")
			machinery(at_x + 230, "barricade")
			obstacle(at_x + 650, "beam")
			game.gaps.append(Vector2(at_x + 950, at_x + 1100))
		for at_x in [2700.0, 6200.0, 10000.0]:
			obstacle(at_x, "crate")
			machinery(at_x + 600, "laser", -1, at_x / 1000.0)
	elif stage == 1:
		game.parkour.add_panel(2670.0)
		for at_x in [1500.0, 5000.0, 8500.0]: route(at_x)
		for at_x in [3100.0, 6600.0, 10100.0]: objective(at_x, "power")
		for index_in_stage in 3:
			var at_x := 3400.0 + index_in_stage * 3500.0
			machinery(at_x, "crusher", index_in_stage, index_in_stage * 0.8)
			machinery(at_x + 350, "laser", index_in_stage, index_in_stage * 0.8)
			obstacle(at_x + 950, "crate")
			game.gaps.append(Vector2(at_x + 1400, at_x + 1550))
	else:
		game.parkour.add_crane(7550.0)
		for at_x in [1000.0, 4400.0, 8000.0]: route(at_x)
		objective(1370, "key", true)
		objective(8370, "key", true)
		objective(3300, "sentry")
		objective(6800, "sentry")
		for at_x in [2300.0, 5700.0, 9400.0]:
			game.gaps.append(Vector2(at_x, at_x + 170))
			obstacle(at_x + 650, "beam")
		for at_x in [3800.0, 7300.0, 10800.0]: machinery(at_x, "barricade")

func objective_pos(item: Dictionary, upper: bool = false) -> Vector2:
	return Vector2(item.x, game.FLOOR - (156.0 if upper or item.get("upper", false) else 32.0))

func objective_rect(item: Dictionary) -> Rect2:
	return Rect2(float(item.x) - 24, game.FLOOR - 82, 48, 70)

func next_pos() -> Vector2:
	for item in objectives:
		if not item.done: return objective_pos(item, item.kind == "uplink")
	return Vector2(12100, game.FLOOR - 32)

func ready() -> bool: return completed == objectives.size() and not objectives.is_empty()

func complete(item: Dictionary) -> void:
	if item.done: return
	item.done = true
	completed += 1
	game.play_sound("pickup")
	game.announce("%s %d / %d  //  %s" % ["UPLINK" if stage == 0 else ("POWER CUT" if stage == 1 else "BRIDGE SECURED"), completed, objectives.size(), "REACH EXTRACTION" if ready() else "KEEP MOVING"], 4)

func active_hazard(item: Dictionary) -> bool:
	if item.dead: return false
	if int(item.link) >= 0 and objectives[int(item.link)].done: return false
	return fmod(elapsed + float(item.offset), 3.6) >= 2.2

func hazard_rect(item: Dictionary) -> Rect2:
	if item.kind == "barricade": return Rect2(item.x, game.FLOOR - 58, 50, 58)
	# Both machines have a permanent crouch lane; the upper route also bypasses them.
	return Rect2(item.x, game.FLOOR - 116, 64 if item.kind == "crusher" else 28, 80)

func machinery_offline(item: Dictionary) -> bool:
	return item.dead or (int(item.link) >= 0 and objectives[int(item.link)].done)

func shot_rect(item: Dictionary) -> Rect2:
	if item.kind == "barricade": return hazard_rect(item)
	if item.kind == "laser": return Rect2(float(item.x) - 147, game.FLOOR - 64, 34, 52)
	return objective_rect(item)

func hit_shot(shot: Dictionary, sweep: Rect2, before_x: float = INF) -> bool:
	if shot.get("spent", false): return false
	var hit_objects: Array[Dictionary] = []
	for item in objectives:
		if not item.done and item.kind in ["power", "sentry"]: hit_objects.append(item)
	for item in hazards:
		if item.kind in ["barricade", "laser"] and not machinery_offline(item): hit_objects.append(item)
	# Sort by collision surface because switch and objective anchors differ.
	hit_objects.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return shot_rect(a).position.x < shot_rect(b).position.x)
	for item in hit_objects:
		var rect := shot_rect(item)
		if rect.position.x >= before_x or not sweep.intersects(rect): continue
		item.hp -= 1
		shot.spent = true
		if item.hp <= 0:
			if item.kind == "barricade":
				item.dead = true
				game.announce("BARRICADE BROKEN", 1)
			elif item.kind == "laser":
				item.dead = true
				game.burst(rect.get_center(), 10, Color("3ef4f2"))
				game.award_style("LASER DISABLED", 125)
				game.announce("LASER DISABLED  //  STREET LANE CLEAR", 2)
			else: complete(item)
		return true
	return false

func update(dt: float, body: Rect2, phasing: bool, previous_centre: Vector2) -> void:
	if game.state != "running" or dt < 0: return
	elapsed += dt
	var centre := Vector2(game.x, game.y - 32)
	for item in objectives:
		if item.done or item.kind in ["power", "sentry"]: continue
		var positions: Array[Vector2] = [objective_pos(item)]
		if item.kind == "uplink": positions.append(objective_pos(item, true))
		for point in positions:
			if Geometry2D.get_closest_point_to_segment(point, previous_centre, centre).distance_to(point) <= 35:
				complete(item)
				break
	for item in hazards:
		if item.dead or item.hit or phasing: continue
		if item.kind != "barricade" and not active_hazard(item): continue
		if body.intersects(hazard_rect(item)):
			item.hit = true
			game.take_hit("BARRICADE  //  SHOOT OR JUMP" if item.kind == "barricade" else "MACHINERY  //  SLIDE UNDER OR TAKE HIGH ROUTE", 0, 0.2)

func objective_text() -> String:
	if ready(): return "ALL OBJECTIVES SECURED  /  EXTRACT AT 1,200 m"
	if stage == 0: return "LINK UPLINKS %d / 3  /  HIGH OR STREET ROUTE" % completed
	if stage == 1: return "SHOOT POWER UNITS %d / 3  /  SHUT DOWN MACHINERY" % completed
	var keys := 0
	var sentries := 0
	for item in objectives:
		if item.done:
			if item.kind == "key": keys += 1
			else: sentries += 1
	return "HIGH KEYS %d / 2  /  SHOOT SENTRIES %d / 2" % [keys, sentries]

func draw(camera: float) -> void:
	for item in hazards:
		if item.x < camera - 100 or item.x > camera + 1450 or (item.dead and item.kind != "laser"): continue
		var rect := hazard_rect(item)
		rect.position.x -= camera
		var color := Color("ff4fa3") if active_hazard(item) else Color("ffbe51")
		var disabled := machinery_offline(item)
		if disabled: color = Color("3ef4f2")
		if item.kind == "barricade":
			game.art.sprite(game, "control-box-3", rect)
			game.draw_rect(rect, Color("ffbe51"), false, 3)
			game.draw_line(rect.position, rect.end, Color("ffbe51"), 4)
			game.text_at("SHOOT / VAULT", rect.position - Vector2(30, 18), 12, Color("ffbe51"))
		else:
			if item.kind == "laser" and not disabled:
				var switch_rect := shot_rect(item)
				switch_rect.position.x -= camera
				game.art.sprite(game, "control-box-3", switch_rect)
				game.draw_rect(switch_rect, Color("ffbe51"), false, 2)
				game.draw_line(switch_rect.get_center() + Vector2(18, 12), rect.position + Vector2(0, rect.size.y - 5), Color("a86b5c"), 2)
				game.text_at("SHOOT SWITCH", switch_rect.position - Vector2(25, 10), 12, Color("ffbe51"))
			game.art.sprite(game, "control-box-1", Rect2(rect.position.x - 14, rect.position.y - 40, rect.size.x + 28, 36))
			game.draw_rect(Rect2(rect.position.x - 10, rect.position.y - 14, rect.size.x + 20, 14), Color("405471"))
			game.draw_rect(Rect2(rect.position.x - 10, game.FLOOR - 7, rect.size.x + 20, 7), color)
			if active_hazard(item):
				game.draw_rect(rect, Color(color, 0.28))
				for x_offset in range(4, int(rect.size.x), 12): game.draw_line(rect.position + Vector2(x_offset, 0), rect.position + Vector2(x_offset, rect.size.y), color, 3)
			else: game.draw_rect(rect, Color(color, 0.25), false, 1)
			game.text_at("OFFLINE" if disabled else ("CRUSHER / SLIDE" if item.kind == "crusher" else "LASER / SLIDE"), rect.position - Vector2(45, 24), 12, color)
	for item in objectives:
		if item.done or item.x < camera - 100 or item.x > camera + 1400: continue
		if item.kind in ["power", "sentry"]:
			var rect := objective_rect(item)
			rect.position.x -= camera
			game.art.sprite(game, "control-box-1" if item.kind == "power" else "control-box-3", rect)
			game.draw_rect(rect, Color("ffbe51"), false, 3)
			game.draw_circle(rect.get_center(), 13, Color("ff4fa3"))
			game.text_at(("POWER" if item.kind == "power" else "SENTRY") + " %d/2" % int(item.hp), rect.position - Vector2(18, 24), 13, Color("ffbe51"))
		else:
			var positions: Array[Vector2] = [objective_pos(item)]
			if item.kind == "uplink": positions.append(objective_pos(item, true))
			for position in positions:
				var point := position - Vector2(camera, 0)
				game.draw_circle(point, 25, Color(0.25, 0.7, 1, 0.18))
				game.draw_arc(point, 17, 0, TAU, 24, Color("72caff"), 3)
				game.draw_line(point - Vector2(10, 0), point + Vector2(10, 0), Color("ecf6ff"), 3)
				game.text_at("UPLINK" if item.kind == "uplink" else "BRIDGE KEY", point - Vector2(28, 34), 12, Color("72caff"))
