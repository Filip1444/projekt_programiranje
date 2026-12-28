extends "res://global/story/third.gd"
## H.E.X.A is in pieces, and the pieces are still coming. Six runners carry the
## packet to the door, one leg each. Then Switch is alone with it.

const ORDER := ["vesper", "tether", "hush", "cinder", "parity"]
const LEGS := [
	[2000, [[0, "shape", "vesper"], [420, "rubble"], [960, "pad"], [1197, "tower"], [1750, "cables"]]],
	[2250, [[0, "shape", "tether"], [500, "deadcar"], [1250, "anchor"]]],
	[2300, [[0, "shape", "hush"], [520, "deadsign"], [1150, "sealed", "shutter"], [1800, "fusebox"]]],
	[2100, [[0, "shape", "cinder"], [760, "drone"], [1400, "gap", 170], [1750, "drone"]]],
	[2300, [[0, "shape", "parity"], [560, "snare"], [1080, "deadsign"], [1600, "heavy"]]]
]
## How near the one with the packet is when the next one turns round for it.
const TAKES := 320.0
var marks: Array[float] = []
var swarm := 700.0

## The door scene follows without a cut: Parity reaches the mark, and Switch runs on.
func leave_time() -> float: return 0.0
func outro_time() -> float: return 0.0

func configure() -> void:
	name = "ONE LAST RELAY"
	brief = "Carry the packet to the door. Everybody runs a leg."
	done_words = "THE DOOR"
	goal = 5
	rows = LEGS

func begin() -> void:
	cursor = from + 700
	level.become("switch", true)

func _lay() -> void:
	if row < LEGS.size(): marks.append(cursor)
	super()
	if row == LEGS.size():
		marks.append(cursor)
		rows = []

func progress() -> float: return clampf((game.x - from) / 11650.0, 0, 1)

func step(dt: float, _body: Rect2) -> void:
	swarm = lerpf(swarm, 130.0 + 32 * level.strikes, minf(1, dt * 1.2))
	while count < goal and marks.size() > count + 1 and game.x >= marks[count + 1]:
		count += 1
		game.play_sound("pickup")
	# Entanglement is ready for the leg that needs it.
	if level.runner() == "hush" and game.x < marks[2] + 300: game.entangle_wait = 0

func hint() -> String:
	match level.runner():
		"vesper": return "Jump on the mattress to clear the tower."
		"tether": return "Hold {grapple} near the anchor. Let go when the ring lights up."
		"hush": return "Press {phase} just before the sealed gate."
		"cinder": return "Shoot the drones with {fire}."
		"parity": return "Jump the shard. Three shots for the heavy one."
	return brief

func draw_behind(camera: float) -> void:
	# The next runner waits at the mark with a lamp.
	for k in marks.size():
		var px := marks[k] - camera
		if px < 300 or px > 1400: continue
		var who: String = ORDER[k] if k < ORDER.size() else "switch"
		var color: Color = level.COLORS[who]
		game.draw_rect(Rect2(px - 2, game.FLOOR - 150, 4, 150), Color(color, 0.5))
		if who == "switch": level.draw_crew_waiting(marks[k], camera)
		for ring in 3: game.draw_circle(Vector2(px, game.FLOOR - 36), 30 + ring * 12, Color(color, 0.07))
		# A hand out for the packet as it comes near.
		var near: float = px - game.view_x
		var turned := near < TAKES
		var area: Rect2 = game.runner_art.region("reach", 1 + clampi(int((TAKES - near) / 40), 0, 1)) if turned else game.runner_art.region("idle", int(time() * 5) % 6)
		if who == "switch": game.runner_art.glitch(game, game.runner_art.SHEETS[who], Vector2(px, game.FLOOR), area, Color.WHITE, time(), -1 if turned else 1)
		else: level._draw_one(game.runner_art.SHEETS[who], Vector2(px, game.FLOOR), area, Color.WHITE, -1 if turned else 1, 1.0, 0.0)

func draw_over(_camera: float) -> void:
	level.FRAGMENTS.pour(game, 340 - swarm, game.FLOOR, time(), 0.58, 200)
