extends RefCounted
## Deterministic setpiece geometry. Timers advance with the simulation.

const PANEL_WIDTH := 132.0
const PANEL_TIME := 0.62
const CRANE_START := 150.0
const CRANE_END := 365.0
const CRANE_EXIT := 485.0
const CRANE_EXIT_END := 740.0
const RAIL_START := 610.0
const RAIL_END := 686.0
const RAIL_HEIGHT := 214.0
const RAIL_TIME := 0.24
const CYAN := Color("3ef4f2")
const AMBER := Color("ffbe51")
const VIOLET := Color("c5a5ff")
const PINK := Color("ff8cbf")

var game: Node2D
var panels: Array[Dictionary] = []
var cranes: Array[Dictionary] = []
var forks: Array[Dictionary] = []
var signs: Array[Dictionary] = []
var next_setpiece := 0
var rider: Dictionary = {}
var rail_boost := 0.0

func _init(owner_game: Node2D) -> void: game = owner_game

func clear() -> void:
	panels.clear()
	cranes.clear()
	forks.clear()
	signs.clear()
	next_setpiece = 0
	rider = {}
	rail_boost = 0.0

func add_billboard(at_x: float) -> void:
	game.obstacles.append({"x": at_x, "kind": "beam", "billboard": true, "hit": false, "passed": false})

func add_panel(at_x: float) -> void:
	panels.append({"x": at_x, "end": at_x + PANEL_WIDTH, "timer": -1.0, "collapsed": false, "scored": false})

func add_crane(at_x: float, exit_deck: bool = false) -> void:
	cranes.append({"x": at_x, "end": at_x + CRANE_EXIT_END, "exit_deck": exit_deck, "age": -1.0,
		"y": game.FLOOR - 48.0, "previous_y": game.FLOOR - 48.0, "ride": 0.0, "scored": false})

func add_fork(at_x: float) -> void:
	game.generate_branch(at_x, true)
	forks.append({"x": at_x, "end": at_x + 1100.0, "timer": -1.0, "touched": false, "scored": false, "failed": false})

func setpiece(at_x: float) -> Dictionary:
	var district := int(maxf(0, at_x - 100) / game.director.LENGTH)
	var offset := fposmod(maxf(0, at_x - 100), game.director.LENGTH)
	var slot := district * 2 + (1 if offset >= 6900 else 0)
	if offset < 3300 or offset > 9300 or slot < next_setpiece: return {}
	next_setpiece = slot + 1
	var sequence_name: String
	var length: float = 1130
	if slot % 2 == 1:
		sequence_name = "THE THREE-WAY SPLIT"
		add_fork(at_x + 90)
		length = 1410
	else:
		match district % 4:
			0:
				sequence_name = "HOLO ALLEY"
				add_billboard(at_x + 150)
				game.gaps.append(Vector2(at_x + 530, at_x + 685))
				add_billboard(at_x + 990)
				length = 1410
			1:
				sequence_name = "THE TIN ROOF"
				add_panel(at_x + 190)
				game.obstacles.append({"x": at_x + 620, "kind": "crate", "hit": false, "passed": false})
			2:
				sequence_name = "CRANE CROSSING"
				add_crane(at_x + 80, true)
				game.gaps.append(Vector2(at_x + 990, at_x + 1145))
				length = 1430
			_:
				sequence_name = "BLACKOUT RELAY"
				add_billboard(at_x + 125)
				add_panel(at_x + 510)
				add_crane(at_x + 910, true)
				length = 1840
	signs.append({"x": at_x - 120, "start": at_x, "mid": at_x + length * 0.5, "end": at_x + length - 70, "title": sequence_name})
	return {"name": sequence_name, "length": length}

func advance(dt: float) -> void:
	rail_boost = maxf(0.0, rail_boost - dt)
	if not game.practice.active:
		panels = panels.filter(func(panel: Dictionary) -> bool: return panel.end > game.x - 1200)
		cranes = cranes.filter(func(crane: Dictionary) -> bool: return crane.end > game.x - 1200)
		forks = forks.filter(func(fork: Dictionary) -> bool: return fork.end > game.x - 1200)
		signs = signs.filter(func(sign: Dictionary) -> bool: return sign.x > game.x - 1200)
	for panel in panels:
		if panel.timer <= 0 or panel.collapsed: continue
		panel.timer = maxf(0.0, panel.timer - dt)
		panel.collapsed = panel.timer == 0.0
	for crane in cranes:
		crane.previous_y = crane.y
		if crane.age < 0 and game.x < crane.x + CRANE_END and game.x >= crane.x - 30:
			crane.age = 0.0
		if crane.age < 0: continue
		crane.age += dt
		crane.y = game.FLOOR - 48.0 - minf(64.0, crane.age * 44.0)
	if game.grounded and not rider.is_empty():
		game.y += float(rider.y) - float(rider.previous_y)

func panel_open(at_x: float) -> bool:
	for panel in panels:
		if panel.collapsed and at_x > panel.x and at_x < panel.end: return true
	return false

func visible_gaps(base: Array[Vector2]) -> Array[Vector2]:
	if panels.is_empty(): return base
	var combined := base.duplicate()
	for panel in panels:
		if panel.collapsed: combined.append(Vector2(panel.x, panel.end))
	combined.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	return combined

func fixed_platforms() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for crane in cranes:
		if crane.exit_deck:
			result.append(Rect2(crane.x + CRANE_EXIT, game.FLOOR - 129.0, CRANE_EXIT_END - CRANE_EXIT, 16))
	for fork in forks:
		result.append(Rect2(fork.x + RAIL_START, game.FLOOR - RAIL_HEIGHT, RAIL_END - RAIL_START, 16))
	return result

func crane_landing(previous_y: float, landing_y: float) -> float:
	var next_rider: Dictionary = {}
	for crane in cranes:
		if game.x < crane.x + CRANE_START or game.x > crane.x + CRANE_END: continue
		var before: float = crane.y if is_same(crane, rider) else crane.previous_y
		if previous_y <= before + 1 and game.y >= crane.y and crane.y < landing_y:
			landing_y = crane.y
			next_rider = crane
	rider = next_rider
	return landing_y

func update(dt: float, previous_x: float) -> void:
	if not game.combat_mode and not game.practice.active:
		for sign in signs:
			if game.clean_start_x > sign.start or game.y > game.FLOOR: continue
			# Restore lead at paced intervals. An authored passage replaces
			# several ordinary clears, even if the runner takes its low lane.
			if previous_x <= sign.mid and game.x > sign.mid: game.reward_flow()
			if previous_x <= sign.end and game.x > sign.end: game.reward_flow(2)
	for panel in panels:
		if not panel.collapsed and panel.timer < 0 and game.grounded and game.y == game.FLOOR and game.x >= panel.x and game.x <= panel.end:
			panel.timer = PANEL_TIME
		if not panel.scored and not panel.collapsed and previous_x <= panel.end and game.x > panel.end and game.y <= game.FLOOR:
			panel.scored = true
			award("PANEL CLEAR", 125)
	for crane in cranes:
		if crane.scored: continue
		if is_same(crane, rider) and game.grounded: crane.ride += dt
		if crane.ride < 0.12: continue
		var exit_reached: bool = game.grounded and game.x >= crane.x + CRANE_EXIT and game.x <= crane.x + CRANE_EXIT_END and is_equal_approx(game.y, game.FLOOR - 129.0)
		if exit_reached or (not crane.exit_deck and previous_x <= crane.x + CRANE_END and game.x > crane.x + CRANE_END):
			crane.scored = true
			award("CRANE CROSSING", 200)
	for fork in forks:
		if fork.scored or fork.failed: continue
		var on_rail: bool = game.grounded and game.x >= fork.x + RAIL_START and game.x <= fork.x + RAIL_END and is_equal_approx(game.y, game.FLOOR - RAIL_HEIGHT)
		if on_rail:
			if not fork.touched: fork.timer = RAIL_TIME
			fork.touched = true
			fork.timer -= dt
		elif fork.touched and game.vy < 0 and game.x > fork.x + RAIL_START:
			fork.scored = true
			rail_boost = 0.42
			award("LIVE RAIL SHORTCUT", 450)
			if game.phase_charges == 0:
				game.phase_charges = 1
				game.phase_collected += 1
			game.announce("LIVE RAIL CLEAR  //  PHASE CELL", 1)
		if fork.touched and not fork.scored and (fork.timer <= 0.0 or game.x > fork.x + RAIL_END):
			fork.failed = true
			if game.phase_timer <= 0.0: game.take_hit("LIVE RAIL  //  JUMP OFF QUICKLY", 30, 0.36)

func award(label: String, points: int) -> void:
	game.reward_flow()
	game.award_style(label, points)
	if not game.practice.active: game.announce(label, 1)

func completed_drill(id: String) -> int:
	var count := 0
	for entry in panels if id == "panel" else cranes:
		if entry.scored: count += 1
	return count

func draw_billboard(at_x: float) -> void:
	var rect := Rect2(at_x, game.FLOOR - 166, 94, 132)
	var tint := Color.WHITE if game.controls.contrast else CYAN
	game.draw_rect(Rect2(rect.position - Vector2(8, 8), rect.size + Vector2(16, 8)), Color("12233a"))
	game.art.sprite(game, "60", rect)
	game.draw_rect(rect, tint, false, 2)
	game.draw_rect(Rect2(at_x + 5, game.FLOOR - 95, 84, 34), Color("102941"))
	game.text_at("HOLO", Vector2(at_x + 24, game.FLOOR - 73), 19, tint)
	game.draw_line(Vector2(at_x, rect.end.y), Vector2(rect.end.x, rect.end.y), tint, 4)
	game.text_at("SLIDE THROUGH", Vector2(at_x - 13, game.FLOOR + 38), 15, tint)
	for index in 3:
		var mark := Vector2(at_x - 84 + index * 24, game.FLOOR - 15)
		game.draw_polyline(PackedVector2Array([mark + Vector2(-6, -6), mark, mark + Vector2(-6, 6)]), tint, 3)

func label(words: String, at: Vector2, width: float, color: Color) -> void:
	game.draw_rect(Rect2(at - Vector2(6, 17), Vector2(width, 23)), Color("0d192e"))
	game.text_at(words, at, 15, color)

func draw(camera: float) -> void:
	for sign in signs:
		var sx: float = sign.x - camera
		if sx < -280 or sx > 1330: continue
		game.draw_rect(Rect2(sx - 10, 168, 217, 38), Color("0d192e"))
		game.draw_line(Vector2(sx - 10, 205), Vector2(sx + 207, 205), CYAN, 2)
		game.text_at(sign.title, Vector2(sx, 193), 18, CYAN)
	for panel in panels:
		var px: float = panel.x - camera
		if px < -PANEL_WIDTH or px > 1380: continue
		var y: float = game.FLOOR
		if panel.collapsed:
			game.draw_rect(Rect2(px, y + 5, 6, 36), AMBER)
			game.draw_rect(Rect2(px + PANEL_WIDTH - 6, y + 5, 6, 36), AMBER)
			game.text_at("FLOOR OPEN", Vector2(px + 18, y + 35), 15, AMBER)
			continue
		game.art.sprite(game, "36", Rect2(px, y, PANEL_WIDTH, 16), Color("f3bf75"))
		game.draw_rect(Rect2(px, y, PANEL_WIDTH, 16), AMBER, false, 2)
		game.draw_polyline(PackedVector2Array([Vector2(px + 28, y), Vector2(px + 46, y + 7), Vector2(px + 61, y + 2), Vector2(px + 73, y + 11), Vector2(px + 103, y + 7), Vector2(px + 115, y + 16)]), Color("151021"), 2)
		label("WEAK FLOOR  /  KEEP MOVING", Vector2(px - 92, y + 43), 197, AMBER)
		if panel.timer > 0:
			game.draw_rect(Rect2(px, y + 21, PANEL_WIDTH, 4), Color("482d2b"))
			game.draw_rect(Rect2(px, y + 21, PANEL_WIDTH * panel.timer / PANEL_TIME, 4), AMBER)
	for crane in cranes:
		var px: float = crane.x - camera
		if px < -CRANE_EXIT_END or px > 1380: continue
		var deck := Rect2(px + CRANE_START, crane.y, CRANE_END - CRANE_START, 16)
		var beam_y := 252.0
		game.draw_rect(Rect2(px + 394, beam_y, 12, game.FLOOR - beam_y), Color("362944"))
		for segment in range(266, int(game.FLOOR - 19), 24):
			game.draw_line(Vector2(px + 394, segment), Vector2(px + 405, segment + 12), Color("624878"), 2)
		game.draw_line(Vector2(px + 108, beam_y), Vector2(px + 400, beam_y), Color("4a355e"), 15)
		game.draw_line(Vector2(px + 108, beam_y - 5), Vector2(px + 400, beam_y - 5), VIOLET, 2)
		for attach in [14.0, deck.size.x - 14.0]:
			game.draw_line(Vector2(deck.position.x + attach, beam_y), Vector2(deck.position.x + attach, deck.position.y), VIOLET, 2)
		game.art.sprite(game, "36", deck, VIOLET)
		game.draw_rect(deck, Color.WHITE if game.controls.contrast else VIOLET, false, 2)
		game.draw_line(Vector2(px + 52, game.FLOOR - 4), Vector2(px + 78, game.FLOOR - 4), VIOLET, 4)
		label("CRANE  /  JUMP ON", Vector2(px - 25, 416), 134, VIOLET)
		if crane.exit_deck: label("JUMP OFF  >  LAND HERE", Vector2(px + CRANE_EXIT, game.FLOOR - 147), 174, CYAN)
	for fork in forks:
		var px: float = fork.x - camera
		if px < -1180 or px > 1380: continue
		var y: float = game.FLOOR - RAIL_HEIGHT
		game.draw_line(Vector2(px + RAIL_START, y), Vector2(px + RAIL_END, y), PINK, 4)
		label("LIVE RAIL  /  PHASE CELL", Vector2(px + RAIL_START - 21, y - 19), 168, PINK)
		label("JUMP LATE  /  JUMP OFF FAST", Vector2(px + 226, y + 46), 200, PINK)
		if fork.timer > 0 and not fork.scored:
			game.draw_rect(Rect2(px + RAIL_START, y + 18, (RAIL_END - RAIL_START) * fork.timer / RAIL_TIME, 4), PINK)
