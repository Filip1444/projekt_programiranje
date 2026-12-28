extends RefCounted
## The six original runners, Dispatch, and Tether's old crew. Sheets come from global/art/source:
## one move per row, 96x104 cells, feet at (50, 98), drawn at native size.

const LEAD := "vesper"
const CELL := Vector2(96, 104)
const FEET := Vector2(50, 98)
## The part of a cell somebody standing needs: 64 wide, feet two rows from the bottom.
const STAND := Rect2(17, 16, 64, 84)
const SHEETS := {
	"vesper": preload("res://global/assets/characters/runners/vesper.png"),
	"tether": preload("res://global/assets/characters/runners/tether.png"),
	"hush": preload("res://global/assets/characters/runners/hush.png"),
	"cinder": preload("res://global/assets/characters/runners/cinder.png"),
	"parity": preload("res://global/assets/characters/runners/parity.png"),
	# Inside Blackout Switch is only drawn through glitch().
	"switch": preload("res://global/assets/characters/runners/switch.png"),
	# Nobody has met Dispatch, so this one is only ever drawn as a dark shape.
	"dispatch": preload("res://global/assets/characters/runners/dispatch.png")
}
## A light edge behind runners who would vanish against dark walls.
const RIMS := {"hush": preload("res://global/assets/characters/runners/hush_rim.png")}
## The five who built the Span with Tether and never came back from Signal Ward (global/docs/crew.md).
## Their sheets have the same rows as the runners', so every function here that takes a sheet can draw them.
const CREW := {
	"oren": preload("res://global/assets/characters/crew/oren.png"),
	"ines": preload("res://global/assets/characters/crew/ines.png"),
	"hollis": preload("res://global/assets/characters/crew/hollis.png"),
	"greta": preload("res://global/assets/characters/crew/greta.png"),
	"pip": preload("res://global/assets/characters/crew/pip.png")
}
const CREW_NAMES := {"oren": "OREN", "ines": "INES", "hollis": "HOLLIS", "greta": "GRETA", "pip": "PIP"}
const CREW_COLORS := {"oren": Color("d98e52"), "ines": Color("f0d8a8"), "hollis": Color("a9bc6c"), "greta": Color("dbe4e2"), "pip": Color("ffdc4a")}
const NAMES := {"vesper": "VESPER", "tether": "TETHER", "hush": "HUSH", "cinder": "CINDER", "parity": "PARITY", "switch": "SWITCH"}
const COLORS := {"vesper": Color("ff7a66"), "tether": Color("f6b73c"), "hush": Color("a99bff"), "cinder": Color("ff8a2e"), "parity": Color("4fd3cc"), "switch": Color("ff8fc8")}
## Somebody sitting on an edge has it this far above where the feet would be.
const SEAT := 25.0
## Raised hand in each swing frame, measured from the feet.
const SWING_HANDS := [Vector2(13, -65), Vector2(11, -67), Vector2(9, -69), Vector2(7, -70), Vector2(4, -70)]
## How far the rope has swung when the next swing frame begins.
const SWING_TURNS := [-0.35, 0.0, 0.35, 0.75]
## Tip of the pistol in each frame of the armed run, and in the air.
const GUN_TIPS := [Vector2(36, -44), Vector2(36, -47), Vector2(36, -45), Vector2(35, -44), Vector2(35, -45), Vector2(35, -41)]
const GUN_TIPS_AIR := [Vector2(33, -47), Vector2(33, -52)]
## Where the packet hangs: from the front hand, measured from the feet.
const CARRY := {"idle": Vector2(13, -30), "land": Vector2(24, -19), "jump": Vector2(22, -50), "sit": Vector2(14, -27), "reach": Vector2(26, -48), "raise": Vector2(18, -62)}
const CARRY_RUN := [Vector2(23, -44), Vector2(23, -44), Vector2(22, -39), Vector2(17, -34), Vector2(11, -32), Vector2(6, -29), Vector2(5, -29), Vector2(6, -30), Vector2(11, -31), Vector2(17, -35), Vector2(22, -41), Vector2(23, -42)]
# Row and frame count, in the order of global/art/animations.json.
const MOVES := {
	"idle": [0, 6], "run": [1, 12], "run_shoot": [2, 12],
	# Two frames each to rise, hang and fall.
	"jump": [3, 6], "jump_shoot": [4, 2], "land": [5, 3],
	"slide": [6, 6], "wall_run": [7, 8], "wall_kick": [8, 6], "vault": [9, 6], "roll": [10, 8], "swing": [11, 5], "hurt": [12, 2], "sit": [13, 6],
	# The first two frames get there, the other four hold it.
	"reach": [14, 6], "raise": [15, 6],
	# Going down for good. Plays once, the last frame stays: see defeat_frame().
	"defeat": [16, 12]
}

## Sprint: a full stride every 0.44 seconds.
const RUN_FPS := 27.0
const JUMP_FPS := 10.0
const SLIDE_FPS := 12.0
## The slide's first frames drop into it, the rest loop.
const SLIDE_DROP := 2
const DROP_FPS := 30.0
static var slide_start := -1.0

static func region(move: String, frame: int) -> Rect2:
	return Rect2(Vector2(clampi(frame, 0, MOVES[move][1] - 1), MOVES[move][0]) * CELL, CELL)

static func still(id: String, area: Rect2 = STAND) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = SHEETS[id]
	texture.region = area
	return texture

static func portrait(id: String) -> AtlasTexture: return still(id, {"hush": Rect2(33, 17, 32, 32), "switch": Rect2(38, 19, 30, 30), "parity": Rect2(35, 18, 30, 30)}.get(id, Rect2(37, 26, 30, 30)))

## The frame that fits how far a move has got.
static func through(move: String, part: float) -> int: return mini(int(part * MOVES[move][1]), MOVES[move][1] - 1)

static func run_frame(time: float) -> int: return posmod(int(time * RUN_FPS), MOVES.run[1])

## Loose clothes keep moving in the air: 0 to rise, 1 to hang, 2 to fall.
static func air_frame(part: int, time: float) -> int: return part * 2 + posmod(int(time * JUMP_FPS), 2)

## Seconds since they went down. About a second, then they stay as they lie.
const DEFEAT_FPS := 12.0
static func defeat_frame(time: float) -> int: return clampi(int(time * DEFEAT_FPS), 0, MOVES.defeat[1] - 1)

static func swing_frame(angle: float) -> int:
	var frame := 0
	while frame < SWING_TURNS.size() and angle >= SWING_TURNS[frame]: frame += 1
	return frame

## Where shots leave the pistol, measured from the feet.
static func gun_tip(g: Node2D) -> Vector2:
	if g.slide: return Vector2(22, -17)
	return GUN_TIPS[run_frame(g.clock) % GUN_TIPS.size()] if g.grounded else GUN_TIPS_AIR[0]

## Chooses [move, frame] from the running state.
static func pose(g: Node2D, action: String, progress: float) -> Array:
	var animate: bool = g.motion_enabled
	var time: float = g.clock
	var part := clampf(progress, 0.0, 0.999)
	if g.defeat.shown(): return g.defeat.pose()
	if g.stumble > 0: return ["hurt", 0 if g.stumble > 0.15 else 1]
	if g.grapple.active: return ["swing", swing_frame(g.grapple.angle)]
	match action:
		"roll": return ["roll", through("roll", part) if animate else 1]
		"vault": return ["vault", through("vault", part) if animate else 2]
		"kick": return ["wall_kick", through("wall_kick", part) if animate else 2]
		"wallrun": return ["wall_run", through("wall_run", part) if animate else 0]
	# Right in front of something low there is no time to come down slowly.
	if g.slide: return ["slide", slide_frame(time) if animate and not g.slide_lock_at(g.x) else SLIDE_DROP]
	match action:
		"armed": return ["run_shoot", run_frame(time)]
		"armed_air": return ["jump_shoot", 1 if part < 0.4 else 0]
		"rise": return ["jump", air_frame(0, time if animate else 0.0)]
		"apex": return ["jump", air_frame(1, time if animate else 0.0)]
		"fall": return ["jump", air_frame(2, time if animate else 0.0)]
		"land": return ["land", through("land", part)]
	return ["run", run_frame(time)]

static func slide_frame(time: float) -> int:
	var dropped := int((time - slide_start) * DROP_FPS) if slide_start >= 0 and time >= slide_start else SLIDE_DROP
	return dropped if dropped < SLIDE_DROP else SLIDE_DROP + posmod(int(time * SLIDE_FPS), MOVES.slide[1] - SLIDE_DROP)

func draw_ghost(g: Node2D, pos: Vector2, sliding: bool, grounded: bool) -> void:
	var move := "slide" if sliding else ("run" if grounded else "jump")
	var frame := 2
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
		var spot := Vector2(roll % 52 - 26, -(roll / 7) % 76)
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
			var state: Color = Color(0.6, 2.1, 2.1, there) if side < 0 else Color(1.7, 1.35, 1.9, there)  # Lighter than they are, or nobody would see them.
			g.draw_texture_rect_region(SHEETS[id], Rect2(pos.round() - FEET + Vector2(side * apart(g), 0), CELL), region(chosen[0], chosen[1]), state)
			if RIMS.has(id): g.draw_texture_rect_region(RIMS[id], Rect2(pos.round() - FEET + Vector2(side * apart(g), 0), CELL), region(chosen[0], chosen[1]), Color(0.5, 1.4, 1, 0.9) if side < 0 else Color(1.1, 1, 1, 0.9))
	if g.story.active and g.story.chapter().runner == "switch":
		# Static: colour fringes that jump about.
		var jump := float(posmod(int(g.clock * 14) * 7, 5) - 2) if g.motion_enabled else 0.0
		for fringe in [[-3.0 - jump, Color(1, 0.2, 0.55, 0.55)], [3.0 + jump, Color(0.25, 0.7, 1, 0.55)]]:
			g.draw_texture_rect_region(SHEETS[id], Rect2(pos.round() - FEET + Vector2(fringe[0], 0), CELL), region(chosen[0], chosen[1]), fringe[1])
	if RIMS.has(id): g.draw_texture_rect_region(RIMS[id], Rect2(pos.round() - FEET, CELL), region(chosen[0], chosen[1]), Color(tint, 0.8 * tint.a))
	g.draw_texture_rect_region(SHEETS[id], Rect2(pos.round() - FEET, CELL), region(chosen[0], chosen[1]), tint)
