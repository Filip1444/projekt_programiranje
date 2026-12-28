extends "res://global/story/third.gd"
## Some of the couriers Parity stopped are still in WARDEN's cells. Shoot the locks:
## whoever gets out runs behind Parity and copies every move.

const ART := preload("res://global/player/runner_art.gd")
const SIGHT := 760.0
const SPACING := 44.0
const HEIGHTS := {"run": 42.0, "jump": 142.0}
## Three couriers with looks of their own, five rows each. Drawn by DEBUG/art/c1/source/couriers.py.
const WHO := 3
const ROWS := {"idle": 0, "run": 1, "jump": 2, "slide": 3, "hurt": 4}
## The second three are other people in the same trade: their coats have had other weather.
const COATS := [Color.WHITE, Color.WHITE, Color.WHITE, Color("a9d4ff"), Color("ffd2a4"), Color("a8f0d0")]
## {x, at, open, passed}
var cells: Array[Dictionary] = []
## Where Parity has been: {x, y, slide, air}
var path: Array[Dictionary] = []
## Where each follower is, in steps behind; starts far back and catches up.
var line: Array[Dictionary] = []
var lost: Array[Dictionary] = []
## Whoever was knocked out of the line. They get up again and catch up when it is over.
var behind: Array[int] = []
var freed := 0

func configure() -> void:
	name = "BRING THEM HOME"
	brief = "Shoot the cell locks with {fire}. A stumble loses the last in line."
	done_words = "The cells are empty."
	goal = 6
	rows = [
		[1600, [[0, "spikes"], [660, "cell", "run"], [1150, "pylon"]]],
		[1650, [[0, "gap", 170], [700, "cell", "jump"], [1250, "snare"]]],
		[1650, [[0, "searchlight"], [640, "cell", "run"], [1150, "block"]]],
		[1700, [[0, "snare"], [620, "cell", "jump"], [1230, "gap", 180]]]
	]

func place(item: Array) -> bool:
	if item[1] != "cell": return false
	cells.append({"x": float(item[0]), "at": item[2], "open": -1.0, "passed": false})
	return true

func lock_rect(cell: Dictionary) -> Rect2: return Rect2(cell.x - 26, game.FLOOR - HEIGHTS[cell.at] - 26, 52, 52)

func next_cell() -> Dictionary:
	for cell in cells:
		if cell.open < 0 and not cell.passed and cell.x > game.x + 20: return cell
	return {}

func shot_at(sweep: Rect2) -> bool:
	for cell in cells:
		if cell.open >= 0 or cell.x - game.x > SIGHT or cell.x < game.x or not sweep.intersects(lock_rect(cell)): continue
		cell.open = 0.0
		game.burst(lock_rect(cell).get_center(), 14, Color("55dcc8"))
		line.append({"who": freed, "x": cell.x, "joined": false})
		freed += 1
		one_more()
		return true
	return false

## No cell is still shut, and nobody stays on the bridge.
func _complete() -> void:
	super()
	cells = cells.filter(func(cell: Dictionary) -> bool: return cell.open >= 0)
	for k in behind.size():
		var seen: Array = lost.filter(func(one: Dictionary) -> bool: return one.who == behind[k])
		line.append({"who": behind[k], "x": minf(game.x - 380 - k * 60, seen[0].x if not seen.is_empty() else INF), "joined": true})
	lost.clear()
	behind.clear()

func hurt() -> void:
	if line.is_empty() or over: return
	var last: Dictionary = line.pop_back()
	lost.append({"x": last.x, "who": last.who, "age": 0.0})
	behind.append(last.who)
	game.burst(Vector2(last.x, game.FLOOR - 40), 10, DANGER)
	count = maxi(0, count - 1)

func step(dt: float, _body: Rect2) -> void:
	path.append({"x": game.x, "y": game.y, "slide": game.slide, "air": not game.grounded})
	if path.size() > 260: path.pop_front()
	for cell in cells:
		if cell.open >= 0: cell.open += dt
		elif cell.x < game.x: cell.passed = true
	cells = cells.filter(func(cell: Dictionary) -> bool: return cell.x > game.x - 900)
	# At the end they close up, so that the last one is on the screen as well.
	var apart: float = minf(SPACING, 290.0 / maxi(1, line.size())) if over else SPACING
	for k in line.size():
		var one: Dictionary = line[k]
		var want: float = game.x - apart * (k + 1)
		# A courier waits at the cell until the runner comes past.
		if not one.joined and one.x <= want + 4: one.joined = true
		if one.joined: one.x = move_toward(one.x, want, maxf(absf(want - one.x) * 6, 420) * dt)
	for one in lost: one.age += dt
	lost = lost.filter(func(one: Dictionary) -> bool: return one.age < 3)

func hint() -> String:
	var cell := next_cell()
	if cell.is_empty() or cell.x - game.x > SIGHT: return "They do whatever you do. Mind the roof."
	return "High cell. Press {jump}, then {fire}." if cell.at == "jump" else "Shoot the lock with {fire}."

func _then(at_x: float) -> Dictionary:
	for k in range(path.size() - 1, -1, -1):
		if path[k].x <= at_x: return path[k]
	return {"x": at_x, "y": game.FLOOR, "slide": false, "air": false}

func _courier(who: int, foot: Vector2, move: String, frame: int, fade: float = 1.0) -> void:
	var sheet: Texture2D = level.sprites.couriers
	var area := Rect2(Vector2(frame, who % WHO * ROWS.size() + ROWS[move]) * ART.CELL, ART.CELL)
	var coat: Color = tint(Color(COATS[who % COATS.size()], fade))
	game.draw_texture_rect_region(sheet, Rect2(foot.round() - ART.FEET + Vector2(1, -1), ART.CELL), area, Color(3, 4, 4, 0.35 * fade))
	game.draw_texture_rect_region(sheet, Rect2(foot.round() - ART.FEET, ART.CELL), area, coat)

func draw_behind(camera: float) -> void:
	draw_rail(camera)
	for cell in cells:
		var px: float = roundf(cell.x - camera)
		if px < -200 or px > 1400: continue
		var middle: float = game.FLOOR - HEIGHTS[cell.at]
		var opened: bool = cell.open >= 0
		# The cell hangs from the bridge; the lock is on its lower corner.
		var box := Rect2(px - 6, middle - 78, 84, 104)
		for rope in [14.0, 66.0]: game.draw_rect(Rect2(box.position.x + rope, RAIL + 20, 3, box.position.y - RAIL - 20), Color("2f4a52"))
		game.draw_rect(box.grow(4), Color("0a1417"))
		game.draw_rect(box, Color("16282e"))
		game.draw_rect(Rect2(box.position, Vector2(84, 8)), Color("4d6b73"))
		game.draw_rect(Rect2(box.position + Vector2(0, 96), Vector2(84, 8)), Color("4d6b73"))
		if not opened: _courier(freed, box.position + Vector2(44, 96), "idle", int(time() * 5) % 6)
		for bar in 6:
			if opened: game.draw_rect(Rect2(box.position.x + bar * 4, box.position.y + 8, 3, 88), Color("7fa3aa"))
			else: game.draw_rect(Rect2(box.position.x + 8 + bar * 13, box.position.y + 8, 4, 88), Color("7fa3aa"))
		# A drop now and then off the floor of it, and a lamp under the roof that has seen better days.
		level.LIVELY.draw(game, level.sprites.lock_open if opened else level.sprites.lock, (Vector2(px, middle) - Vector2(13, 20)).round(), 0.0, level.alive["lock_open" if opened else "lock"], cell.x)
		var lit: bool = not game.motion_enabled or posmod(hash(int(time() * 9 + cell.x)), 7) != 0
		game.draw_rect(Rect2(box.position + Vector2(36, 8), Vector2(12, 4)), Color("d0fff0") if opened else (Color("ff86a0") if lit else Color("7a123f")))
		if game.motion_enabled:
			var age := fposmod(time() + cell.x * 0.013, 1.8)
			if age < 0.3: game.draw_rect(Rect2(box.position.x + 62, box.end.y + 4 + 600 * age * age, 2, 4), Color("8fb6bc"))
		if not opened and not cell.passed and cell.x > game.x:
			game.markers.target(Vector2(px, middle))
			if cell.at == "jump": game.markers.chevron(Vector2(px, middle + 48), Vector2.UP, AMBER)
	# Knocked out of the line, then left standing where it happened.
	for one in lost: _courier(one.who, Vector2(one.x - camera, game.FLOOR), "hurt" if one.age < 0.6 else "idle", (0 if one.age < 0.35 else 1) if one.age < 0.6 else int(time() * 5) % 6, clampf(3 - one.age, 0, 1))
	for k in line.size():
		var one: Dictionary = line[line.size() - 1 - k]
		var was := _then(one.x) if one.joined else {"y": game.FLOOR, "slide": false, "air": false}
		var move := "slide" if was.slide else ("jump" if was.air else ("run" if one.joined else "idle"))
		var frame := 3 if move == "slide" else (2 if move == "jump" else (ART.run_frame(time() + k * 0.17) if move == "run" else 0))
		_courier(one.who, Vector2(one.x - camera, was.y), move, frame)
