extends "res://objectives/third.gd"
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
var marks: Array[float] = []
var swarm := 700.0

## The door scene follows without a cut.
func leave_time() -> float: return 0.0

func configure() -> void:
	name = "ONE LAST RELAY"
	brief = "Carry the packet to the door. Everybody runs a leg."
	advice = "The runner changes at every mark. Use what each of them does best."
	done_words = "THE DOOR"
	label = "HANDOFFS"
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
		"tether": return "Hold {grapple} near the anchor. Let go on RELEASE."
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
		for ring in 3: game.draw_circle(Vector2(px, game.FLOOR - 36), 30 + ring * 12, Color(color, 0.07))
		var frame := int(time() * 5) % 6
		if who == "switch": game.runner_art.glitch(game, game.runner_art.SHEETS[who], Vector2(px, game.FLOOR), game.runner_art.region("idle", frame), Color.WHITE, time())
		else: game.draw_texture_rect_region(game.runner_art.SHEETS[who], Rect2(Vector2(roundf(px), game.FLOOR) - game.runner_art.FEET, game.runner_art.CELL), game.runner_art.region("idle", frame))
		_label(level.NAMES[who], px, color)

func _label(words: String, px: float, color: Color) -> void:
	var wide: float = game.font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	game.text_at(words, Vector2(px - wide / 2, game.FLOOR - 160), 16, tint(color))

func draw_over(_camera: float) -> void:
	for i in range(63, -1, -1):
		var x := 340 - swarm - i * 9.0 - (i * 37) % 23
		if x < -30: continue
		var pile := minf(200, 16 + i * 5.2)
		var pos := Vector2(x + sin(time() * 5 + i * 2.1) * 6, game.FLOOR - 13 - fposmod(i * 53.0, pile) + sin(time() * 7 + i) * 3)
		game.draw_texture_rect_region(level.sprites.tiles, Rect2((pos - Vector2(16, 16)).round(), Vector2(32, 32)), Rect2(i % 4 * 32, 0, 32, 32))
