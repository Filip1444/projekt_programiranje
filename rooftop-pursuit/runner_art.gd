extends RefCounted
## The six original runners. Sheets come from SPRITES-suggestions/source:
## one move per row, 112x88 cells, feet at (57, 85), drawn at native size.

const LEAD := "vesper"
const CELL := Vector2(112, 88)
const FEET := Vector2(57, 85)
const SHEETS := {
	"vesper": preload("res://assets/characters/runners/vesper.png"),
	"tether": preload("res://assets/characters/runners/tether.png"),
	"hush": preload("res://assets/characters/runners/hush.png"),
	"cinder": preload("res://assets/characters/runners/cinder.png"),
	"parity": preload("res://assets/characters/runners/parity.png"),
	# Inside Blackout Switch is only drawn through glitch().
	"switch": preload("res://assets/characters/runners/switch.png")
}
## A light edge behind runners who would vanish against dark walls.
const RIMS := {"hush": preload("res://assets/characters/runners/hush_rim.png")}
const NAMES := {"vesper": "VESPER", "tether": "TETHER", "hush": "HUSH", "cinder": "CINDER", "parity": "PARITY", "switch": "SWITCH"}
const COLORS := {"vesper": Color("ff7a66"), "tether": Color("f6b73c"), "hush": Color("d58bff"), "cinder": Color("ff8a2e"), "parity": Color("4fd3cc"), "switch": Color("ff8fc8")}
## Raised hand in each swing frame, measured from the feet.
const SWING_HANDS := [Vector2(12, -66), Vector2(9, -69), Vector2(5, -70)]
# Row and frame count, in the order of SPRITES-suggestions/animations.json.
const MOVES := {
	"idle": [0, 6], "run": [1, 8], "run_shoot": [2, 8], "jump": [3, 3], "jump_shoot": [4, 2], "land": [5, 2],
	"slide": [6, 6], "wall_run": [7, 6], "wall_kick": [8, 4], "vault": [9, 4], "roll": [10, 6], "swing": [11, 3], "hurt": [12, 2]
}

## Sprint: a full stride every 0.44 seconds.
const RUN_FPS := 18.0
const SLIDE_FPS := 12.0
## The slide's first frames drop into it, the rest loop.
const SLIDE_DROP := 2
const DROP_FPS := 22.0
static var slide_start := -1.0

static func region(move: String, frame: int) -> Rect2:
	return Rect2(Vector2(clampi(frame, 0, MOVES[move][1] - 1), MOVES[move][0]) * CELL, CELL)

static func still(id: String, area: Rect2 = Rect2(24, 12, 64, 76)) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = SHEETS[id]
	texture.region = area
	return texture

static func portrait(id: String) -> AtlasTexture: return still(id, Rect2(40, 9, 32, 32) if id == "switch" else Rect2(41, 13, 30, 30))

## Chooses [move, frame] from the running state.
static func pose(g: Node2D, action: String, progress: float) -> Array:
	var animate: bool = g.motion_enabled
	var time: float = g.clock
	var part := clampf(progress, 0.0, 0.999)
	if g.stumble > 0: return ["hurt", 0 if g.stumble > 0.15 else 1]
	if g.grapple.active: return ["swing", 0 if g.grapple.angle < -0.25 else (1 if g.grapple.angle < 0.35 else 2)]
	match action:
		"roll": return ["roll", int(part * 6) if animate else 1]
		"vault": return ["vault", int(part * 4) if animate else 1]
		"kick": return ["wall_kick", int(part * 4) if animate else 1]
		"wallrun": return ["wall_run", int(part * 6) if animate else 0]
	if g.slide: return ["slide", slide_frame(time) if animate else SLIDE_DROP]
	match action:
		"armed": return ["run_shoot", posmod(int(time * RUN_FPS), 8)]
		"armed_air": return ["jump_shoot", 1 if part < 0.4 else 0]
		"rise": return ["jump", 0]
		"apex": return ["jump", 1]
		"fall": return ["jump", 2]
		"land": return ["land", int(part * 2)]
	return ["run", posmod(int(time * RUN_FPS), 8)]

static func slide_frame(time: float) -> int:
	var dropped := int((time - slide_start) * DROP_FPS) if slide_start >= 0 and time >= slide_start else SLIDE_DROP
	return dropped if dropped < SLIDE_DROP else SLIDE_DROP + posmod(int(time * SLIDE_FPS), MOVES.slide[1] - SLIDE_DROP)

func draw_ghost(g: Node2D, pos: Vector2, sliding: bool, grounded: bool) -> void:
	var move := "slide" if sliding else ("run" if grounded else "jump")
	var frame := 1
	if move == "slide": frame = SLIDE_DROP
	elif move == "run": frame = int(float(g.clock) * RUN_FPS) if g.motion_enabled else 0
	g.draw_texture_rect_region(SHEETS[g.runner_id()], Rect2(pos.round() - FEET, CELL), region(move, posmod(frame, MOVES[move][1])), Color(0.45, 0.9, 1.0, 0.35))

## A runner whose picture will not hold together: torn rows, split colours and
## blocks that arrive late. `face` is -1 to look left, `size` enlarges it.
static func glitch(canvas: CanvasItem, sheet: Texture2D, foot: Vector2, area: Rect2, tint: Color, clock: float, face: int = 1, size: float = 1.0) -> void:
	var tick := int(clock * 13)
	var bad := posmod(hash(tick / 5), 5) == 0  # Now and then it nearly loses the signal.
	var left := FEET.x if face > 0 else CELL.x - FEET.x
	for layer in 3:
		var split := (-2.0 - 3 * int(bad) if layer == 0 else 2.0 + 3 * int(bad)) if layer < 2 else 0.0
		var color: Color = [Color(1, 0.15, 0.5, 0.6), Color(0.2, 0.8, 1, 0.6), Color.WHITE][layer] * tint
		var y := 0
		var row := 0
		while y < CELL.y:
			var roll := posmod(hash(tick * 389 + row * 71), 997)
			var tall := mini(3 + roll % 8, int(CELL.y) - y)
			var slide := 0.0
			if roll % (3 if bad else 6) == 0: slide = float(roll % 13 - 6) * (1.6 if bad else 1.0)
			if layer < 2 or roll % 23 != 0:  # A missing row leaves only its colours.
				canvas.draw_texture_rect_region(sheet, Rect2(foot + Vector2(-left + slide + split, y - FEET.y) * size, Vector2(CELL.x * face, tall) * size), Rect2(area.position + Vector2(0, y), Vector2(area.size.x, tall)), color)
			y += tall
			row += 1
	for i in (6 if bad else 3):
		var roll := posmod(hash(tick * 613 + i * 97), 9973)
		var spot := Vector2(roll % 52 - 26, -(roll / 7) % 66)
		canvas.draw_rect(Rect2((foot + spot * size).round(), Vector2(4 + roll % 9, 2) * size), Color([Color("ff4fa3"), Color("3ef4f2"), Color("ffd3ef")][roll % 3], 0.8 * tint.a))

## How far Hush's two states stand from the middle while entangled.
static func apart(g: Node2D) -> float:
	var swing: float = 0.8 + 0.2 * sin(g.clock * 11) if g.motion_enabled else 1.0
	return roundf(14 * minf(1, g.entangled_time / 0.4) * swing)

func draw(g: Node2D, id: String, pos: Vector2, action: String, progress: float) -> void:
	if not g.slide: slide_start = -1.0
	elif slide_start < 0: slide_start = g.clock
	var chosen := pose(g, action, progress)
	var tint := Color(0.75, 0.9, 1, 0.3) if g.entangled_time > 0 else Color.WHITE
	if id == "switch":
		glitch(g, SHEETS[id], pos.round(), region(chosen[0], chosen[1]), tint, g.clock if g.motion_enabled else 0.0)
		return
	if g.entangled_time > 0:
		for side in [-1, 1]:
			var there: float = 0.55 + 0.25 * sin(g.clock * 19 + side * 1.6) if g.motion_enabled else 0.55
			var state: Color = Color(0.35, 1, 1, there) if side < 0 else Color(0.85, 0.6, 1, there)
			g.draw_texture_rect_region(SHEETS[id], Rect2(pos.round() - FEET + Vector2(side * apart(g), 0), CELL), region(chosen[0], chosen[1]), state)
			if RIMS.has(id): g.draw_texture_rect_region(RIMS[id], Rect2(pos.round() - FEET + Vector2(side * apart(g), 0), CELL), region(chosen[0], chosen[1]), state)
	if g.story.active and g.story.chapter().runner == "switch":
		# Static: colour fringes that jump about.
		var jump := float(posmod(int(g.clock * 14) * 7, 5) - 2) if g.motion_enabled else 0.0
		for fringe in [[-3.0 - jump, Color(1, 0.2, 0.55, 0.55)], [3.0 + jump, Color(0.25, 0.7, 1, 0.55)]]:
			g.draw_texture_rect_region(SHEETS[id], Rect2(pos.round() - FEET + Vector2(fringe[0], 0), CELL), region(chosen[0], chosen[1]), fringe[1])
	if RIMS.has(id): g.draw_texture_rect_region(RIMS[id], Rect2(pos.round() - FEET, CELL), region(chosen[0], chosen[1]), Color(tint, 0.8 * tint.a))
	g.draw_texture_rect_region(SHEETS[id], Rect2(pos.round() - FEET, CELL), region(chosen[0], chosen[1]), tint)
