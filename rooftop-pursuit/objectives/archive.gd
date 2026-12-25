extends "res://objectives/third.gd"
## REDACTOR blacked out the names Vesper saved. This run is inside the black file:
## each name is shown once, then loses letters, and the right letter is up or down.

const READ := 1.7
const STAMP := 0.18
const AHEAD := 930.0
const NEXT := 640.0
## Above this the runner takes the upper letter.
const SPLIT := 40.0
const REST := 1.5
const PAPER := Color("eadfbd")
const INK := Color("0b0b10")
## Name, then [letter that goes, the wrong letter].
const NAMES := [
	["OREN", [[2, "I"]]], ["MIRELA", [[2, "N"], [4, "R"]]], ["INES", [[1, "R"], [3, "Z"]]], ["TOMAS", [[2, "B"], [4, "R"]]],
	["PETRA", [[1, "I"], [3, "L"]]], ["LUKA", [[0, "D"], [2, "C"]]], ["NADIA", [[2, "V"], [3, "E"]]]
]
## Who they are. Every file saved on the way brings one more of them back.
const WHO := {
	"OREN": "A welder on the Span. Tether still has his anchors.", "MIRELA": "She waves from a window on the Lowline.",
	"INES": "She tied the knots on the Span. Never missed one.", "TOMAS": "He mended radios and never charged for it.",
	"PETRA": "She taught half a street to read.", "LUKA": "Nine years old. He drew a dog on his form.",
	"NADIA": "She filed these names, until she filed her own."
}
var phase := "read"
var phase_time := 0.0
var hole := 0
## {x, up (the upper letter), low, right (true if the upper one is right)}
var pair := {}
var verdict := 0.0
var turns := 0

func configure() -> void:
	name = "THE BLACK FILE"
	brief = "Read each name before it goes. Jump for the upper letter, stay down for the lower."
	advice = "Remember the name. Jump for the upper letter, or stay on the ground for the lower one."
	done_words = "Every name is back."
	label = "NAMES"

func begin() -> void:
	# The names saved on the way down, or the ones Vesper read in the packet.
	goal = clampi(level.delivered, 3, NAMES.size())
	game.obstacles.clear()
	game.gaps.clear()
	level.pads.clear()
	level.towers.clear()
	phase_time = -CARD + 0.4
	if goal == NAMES.size(): done_words = "All seven names are back. Vesper keeps the file."

func word() -> String: return NAMES[mini(count, NAMES.size() - 1)][0]
func holes() -> Array: return NAMES[mini(count, NAMES.size() - 1)][1]
func progress() -> float: return clampf((count + float(hole) / holes().size()) / goal, 0, 1) if not over else 1.0

func _phase(next: String) -> void:
	phase = next
	phase_time = 0

func step(dt: float, _body: Rect2) -> void:
	phase_time += dt
	verdict = move_toward(verdict, 0, dt)
	if over: return
	match phase:
		"read":
			if phase_time >= READ:
				_phase("fill")
				hole = 0
				game.play_sound("land")
				_offer(AHEAD)
		"fill":
			if not pair.is_empty() and game.x >= pair.x: _take(game.y < game.FLOOR - SPLIT)
		"whole":
			if phase_time >= REST:
				count += 1
				hole = 0
				if count < goal: _phase("read")

func _offer(ahead: float) -> void:
	var lost: Array = holes()[hole]
	var right := word()[lost[0]]
	var up := posmod(hash(turns * 7 + count * 31 + hole), 2) == 0
	turns += 1
	pair = {"x": game.x + ahead, "up": right if up else lost[1], "low": lost[1] if up else right, "right": up}

func _take(upper: bool) -> void:
	var good: bool = upper == pair.right
	game.burst(Vector2(game.x, game.y - 40), 14, PAPER if good else DANGER)
	pair = {}
	if not good:
		verdict = -0.5
		level.hurt_time = 0
		level.hurt("WRONG LETTER")
		_offer(AHEAD)
		return
	verdict = 0.5
	hole += 1
	game.play_sound("pickup")
	if hole < holes().size(): _offer(NEXT)
	else:
		game.announce("%s IS BACK  %d / %d" % [word(), count + 1, goal], 2)
		_phase("whole")

func hint() -> String:
	if phase == "read": return "Read it. It will not stay."
	return "Which letter is missing? {jump} for the upper one." if phase == "fill" else "That's them."

# --- Drawing -------------------------------------------------------------

## Pages of struck-out lines instead of the city.
func draw_back(camera: float) -> void:
	var out := clampf(clock / 0.7, 0, 1)
	if over: out *= clampf(1 - (over_time - 1.2) / 0.8, 0, 1)
	for column in 32:
		if out < 1 and out <= posmod(column * 13, 32) / 32.0: continue
		game.draw_rect(Rect2(column * 40, 76, 40, 464), Color("111015"))
	if out < 1: return
	for layer in [[0.12, 620.0, Color("1d1b1e"), Color("2b282a"), 0.0], [0.34, 860.0, Color("2a2724"), Color("3f3a33"), 40.0]]:
		var gap: float = layer[1]
		for page in 4:
			var world := floorf(camera * layer[0] / gap) + page
			var x := roundf(world * gap - camera * layer[0]) - 60
			var wide := gap * 0.72
			game.draw_rect(Rect2(x, 96 + layer[4], wide, 444), layer[2])
			for line in 13:
				var roll := posmod(hash(int(world) * 41 + line * 7), 97)
				var long := wide * (0.35 + roll / 97.0 * 0.45)
				game.draw_rect(Rect2(x + 34, 126 + layer[4] + line * 30, long, 7), layer[3])
				if roll % 3 == 0: game.draw_rect(Rect2(x + 34 + long * 0.3, 119 + layer[4] + line * 30, long * 0.45, 21), INK)

func draw_roof(left: float, width: float, camera: float) -> void:
	var a := maxf(left, 0)
	var b := minf(left + width, 1280)
	if b <= a: return
	game.draw_rect(Rect2(a, game.FLOOR, b - a, 200), INK)
	game.draw_rect(Rect2(a, game.FLOOR, b - a, 4), PAPER)
	var tile := floorf((a + camera) / 120) * 120 - camera
	while tile < b:
		for line in 5:
			var roll := posmod(hash(int(roundf((tile + camera) / 120)) * 13 + line), 89)
			game.draw_rect(Rect2(tile + 6, game.FLOOR + 26 + line * 32, 40 + roll * 0.7, 12), Color("29262a"))
		tile += 120

func draw_over(camera: float) -> void:
	if clock < CARD - 0.3 or over: return
	_draw_word()
	if pair.is_empty(): return
	var px: float = pair.x - camera
	for part in [[pair.up, game.FLOOR - 132, Vector2.UP], [pair.low, game.FLOOR - 36, Vector2.DOWN]]:
		var area := Rect2(roundf(px) - 32, part[1] - 32, 64, 64)
		game.draw_rect(area.grow(4), INK)
		game.draw_rect(area, tint(PAPER))
		game.draw_rect(Rect2(area.position + Vector2(0, 58), Vector2(64, 6)), Color("b5a57a"))
		PIXELS.draw(game, Vector2(area.get_center().x - PIXELS.width(part[0], 40) / 2, area.position.y + 46), part[0], 40, INK, INK, 0, 0, 0)
	game.markers.chevron(Vector2(px, game.FLOOR - 184), Vector2.UP, AMBER)

func _draw_word() -> void:
	var words := word()
	var size := 80
	var gap := 12.0
	var wide := -gap
	for letter in words: wide += PIXELS.width(letter, size) + gap
	var x := roundf(640 - wide / 2)
	var plate := Rect2(x - 34, 146, wide + 68, 104)
	game.draw_rect(plate.grow(4), INK)
	game.draw_rect(plate, tint(PAPER) if verdict >= 0 else Color("e39a9a"))
	for at in words.length():
		var room := PIXELS.width(words[at], size)
		var missing := false
		if phase == "fill":
			for k in range(hole, holes().size()): missing = missing or holes()[k][0] == at
		if missing:
			var press := clampf(phase_time / STAMP, 0, 1)
			var current: bool = holes()[hole][0] == at
			game.draw_rect(Rect2(x - 5, 162 - 60 * (1 - press), room + 10, 72), INK)
			if current: game.draw_rect(Rect2(x - 5, 238, room + 10, 5), DANGER)
		else: PIXELS.draw(game, Vector2(x, 222), words[at], size, INK if phase != "whole" else Color("1f6b4c"), INK, 0, 0, 0)
		x += room + gap
	if phase == "whole":
		var line: String = WHO[words]
		var long: float = game.font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		game.draw_rect(Rect2(640 - long / 2 - 16, 262, long + 32, 36), INK)
		game.text_at(line, Vector2(640 - long / 2, 287), 22, PAPER)
