extends "res://global/story/third.gd"
## REDACTOR blacked out the names Vesper saved. This run is inside the black file:
## each name is shown once, then loses letters. The right one is on the roof, a jump up,
## or, from the third name on, at the top, where a spring clip throws him.
## Name after name more letters go, sooner and closer together, and the wrong ones look more alike.

const STAMP := 0.18
const REST := 1.5
const PAPER := Color("eadfbd")
const INK := Color("0b0b10")
const THREAD := Color("c43a55")
## Above these heights the runner takes the letter in the middle, and the one at the top.
const SPLIT := 40.0
const TOP := 160.0
## A clip stands this far before its letters and throws this high. Its left edge counts.
const CLIP_AHEAD := 230.0
const THROW := -800.0
const NAMES := [["OREN"], ["MABEL"], ["INES"], ["TOMAS"], ["EDITH"], ["TOBY"], ["NAOMI"]]
## One step per name: letters lost, letters to pick from, seconds to read it, seconds to the
## first letter and from one to the next, running speed, and how alike the wrong letters are.
const STEPS := [
	{"lost": 1, "pick": 2, "read": 1.7, "ahead": 2.7, "next": 1.85, "pace": 1.0, "alike": 0},
	{"lost": 2, "pick": 2, "read": 1.6, "ahead": 2.5, "next": 1.7, "pace": 1.02, "alike": 0},
	{"lost": 2, "pick": 3, "read": 1.45, "ahead": 2.6, "next": 2.3, "pace": 1.05, "alike": 1},
	{"lost": 3, "pick": 3, "read": 1.3, "ahead": 2.45, "next": 2.2, "pace": 1.07, "alike": 1},
	{"lost": 3, "pick": 3, "read": 1.2, "ahead": 2.3, "next": 2.12, "pace": 1.1, "alike": 2},
	{"lost": 4, "pick": 3, "read": 1.1, "ahead": 2.2, "next": 2.05, "pace": 1.12, "alike": 2},
	{"lost": 4, "pick": 3, "read": 1.0, "ahead": 2.1, "next": 2.0, "pace": 1.15, "alike": 2}
]
## Letters that could be taken for each other, the closest first.
const ALIKE := {
	"A": "RHV", "B": "RPD", "D": "OBP", "E": "FBL", "H": "NMK", "I": "LTJ", "L": "ILE", "M": "NWH",
	"N": "MHW", "O": "QCD", "R": "PKB", "S": "ZGC", "T": "IYF", "Y": "VTX"
}
const UNLIKE := "KXZWVJU"
## Who they are. Every file saved on the way brings one more of them back.
const WHO := {
	"OREN": "A welder on the Span. Tether still has his anchors.", "MABEL": "She stays in, where no gate can ask. She waves.",
	"INES": "She tied the knots on the Span. Never missed one.", "TOMAS": "He mended radios and never charged for it.",
	"EDITH": "She taught half a street to read.", "TOBY": "Nine years old. He drew a dog on his form.",
	"NAOMI": "She filed these names, until she filed her own."
}
## The city is under the ink from here, and back from there.
const COVERED := 0.4
const UNCOVERED := 1.7
var phase := "read"
var phase_time := 0.0
var hole := 0
## What this name has lost: [place, the wrong letters], in the order they are asked for.
var gone: Array = []
## The letters ahead: {at, letters (from the roof up), good (which of them), clip (left edge, or INF),
## right (true if it takes a jump), x (the jump starts about 110 before this)}
var pair := {}
var verdict := 0.0
var was_y := 0.0
var thrown := 9.0
var clip_x := INF

func configure() -> void:
	name = "THE BLACK FILE"
	brief = "Read each name before it goes, then run into the letters that are missing."
	done_words = "Every name is back."

func begin() -> void:
	# The names saved on the way down, or the ones Vesper read in the packet.
	goal = clampi(level.delivered, 3, NAMES.size())
	game.obstacles.clear()
	game.gaps.clear()
	level.pads.clear()
	level.towers.clear()
	phase_time = -CARD + 0.4
	was_y = game.y
	_lose()
	if goal == NAMES.size(): done_words = "All seven names are back. Vesper keeps the file."

func now() -> Dictionary: return STEPS[mini(count, STEPS.size() - 1)]
func word() -> String: return NAMES[mini(count, NAMES.size() - 1)][0]
func holes() -> Array: return gone
func pace() -> float: return now().pace if not over else 1.0
## The name counts from the moment it is whole, while its story is on the screen.
func counter() -> String: return "%d / %d" % [mini(goal, count + int(phase == "whole")), goal]
func progress() -> float: return clampf((count + float(hole) / maxi(1, holes().size())) / goal, 0, 1) if not over else 1.0

func _phase(next: String) -> void:
	phase = next
	phase_time = 0

## Which letters the next name loses. Another choice on every attempt.
func _lose() -> void:
	var left := range(word().length())
	gone = []
	while gone.size() < mini(now().lost, word().length()): gone.append(left.pop_at(level.dice.randi() % left.size()))
	# From left to right, until the last two names.
	if count < 5: gone.sort()
	gone = gone.map(func(place: int) -> Array: return [place, wrong_letters(word()[place])])

func wrong_letters(right: String) -> Array:
	# Never a letter the name has anywhere: with more than one gone, it would look right as well.
	var pool := ""
	for letter in (ALIKE[right] if now().alike > 0 else "") + UNLIKE:
		if letter not in word() and letter not in pool: pool += letter
	if now().alike > 0: pool = pool.left(3)
	var found: Array = []
	var from: int = level.dice.randi() % pool.length() if now().alike == 0 else (1 if now().alike == 1 else 0)
	for k in now().pick - 1: found.append(pool[(from + k) % pool.length()])
	return found

func step(dt: float, _body: Rect2) -> void:
	phase_time += dt
	thrown += dt
	verdict = move_toward(verdict, 0, dt)
	_spring()
	was_y = game.y
	if over: return
	match phase:
		"read":
			if phase_time >= now().read:
				_phase("fill")
				hole = 0
				game.play_sound("land")
				_offer(now().ahead)
		"fill":
			if not pair.is_empty() and game.x >= pair.at:
				var high: float = game.FLOOR - game.y
				_take(2 if high > TOP and pair.letters.size() > 2 else int(high > SPLIT))
		"whole":
			if phase_time >= REST:
				count += 1
				hole = 0
				if count < goal:
					_lose()
					_phase("read")

## The clip works like the paper stacks outside: come down on it.
func _spring() -> void:
	if clip_x == INF: return
	var top: float = game.FLOOR - level.PAD.y
	if game.vy > 0 and was_y <= top and game.y >= top and game.x > clip_x - 8 and game.x < clip_x + level.PAD.x + 8:
		level.bounce()
		game.y = top
		game.vy = THROW
		thrown = 0.0
	if game.x > clip_x + 900: clip_x = INF

func _offer(seconds: float) -> void:
	var speed: float = game.SPEED * pace()
	var letters: Array = holes()[hole][1].duplicate()
	var good: int = level.dice.randi() % now().pick
	letters.insert(good, word()[holes()[hole][0]])
	var at_x: float = game.x + seconds * speed
	clip_x = at_x - CLIP_AHEAD if letters.size() > 2 else INF
	pair = {"at": at_x, "letters": letters, "good": good, "clip": clip_x, "right": good > 0, "x": clip_x - 75 - (pace() - 1) * 240 if good == 2 else at_x}

func _take(which: int) -> void:
	var good: bool = which == pair.good
	game.burst(Vector2(game.x, game.y - 40), 14, PAPER if good else DANGER)
	pair = {}
	if not good:
		verdict = -0.5
		level.hurt_time = 0
		level.hurt("WRONG LETTER")
		_offer(now().ahead)
		return
	verdict = 0.5
	hole += 1
	game.play_sound("pickup")
	if hole < holes().size(): _offer(now().next)
	else: _phase("whole")

func hint() -> String:
	if phase == "read": return "Read it. It will not stay."
	if phase != "fill": return "That's them."
	return "Which letter is missing? {jump} for the upper one." if now().pick == 2 else "Which letter is missing? Stay down, {jump}, or come down on the clip for the top one."

# --- Drawing -------------------------------------------------------------

## Bars of ink run across the city. When they are gone again, this is the inside of the file.
func draw_back(camera: float) -> void:
	var inside := clock > COVERED and (not over or over_time < UNCOVERED)
	if inside: _draw_inside(camera)
	var t := clock if not over else over_time - UNCOVERED + COVERED
	if t < 0 or t > COVERED * 2.4: return
	for bar in 12:
		var late := posmod(bar * 5, 12) / 12.0 * 0.16
		var to := smoothstep(0, 1, clampf((t - late) / 0.24, 0, 1)) * 1280
		var from := smoothstep(0, 1, clampf((t - COVERED - late) / 0.3, 0, 1)) * 1280
		if to > from: game.draw_rect(Rect2(roundf(from), bar * 45, roundf(to - from), 45), INK)

func _draw_layer(id: String, shift: float) -> void:
	for copy in 2: game.draw_texture_rect(level.sprites[id], Rect2(roundf(copy * 1280.0 - fposmod(shift, 1280.0)), 0, 1280, 540), false)

func _draw_inside(camera: float) -> void:
	_draw_layer("file_far", camera * 0.04)
	_draw_layer("file_mid", camera * 0.13)
	_draw_stamps(camera)
	var wind := time()
	# Ink runs from the ends of the bars that lie across the pages.
	for i in 7:
		var end: Vector2 = [Vector2(120, 140), Vector2(182, 116), Vector2(291, 162), Vector2(374, 130), Vector2(493, 150), Vector2(552, 108), Vector2(628, 158)][i] * 2
		var x := fposmod(end.x - camera * 0.13, 1280.0)
		var age := fposmod(wind + i * 0.77, 3.1)
		var long := clampf(age / 2.0, 0, 1) * 26
		game.draw_rect(Rect2(roundf(x), end.y, 4, roundf(long / 2) * 2), Color("050507"))
		if age > 2.0: game.draw_rect(Rect2(roundf(x), end.y + roundf((26 + 560 * (age - 2) * (age - 2)) / 2) * 2, 4, 8), Color(0.02, 0.02, 0.028, clampf((3.1 - age) * 3, 0, 1)))
	_draw_layer("file_near", camera * 0.32)
	# Letters that have come loose blow past.
	var loose := "RMEAOTHNSIDLBY"
	for i in loose.length():
		var deep := 0.45 + (i % 4) * 0.09
		var spot := Vector2(fposmod(i * 263.0 - camera * deep - wind * (70 + i % 3 * 40), 1400.0) - 60, 262 + posmod(i * 83, 200) + roundf(sin(wind * 1.7 + i * 2.1) * 9) * 2)
		PIXELS.draw(game, spot.round(), loose[i], 20, Color(0.55, 0.5, 0.39, 0.2 + (i % 4) * 0.06), INK, 0, 0, 0)

## Far off a stamp as tall as a house comes down on page after page.
func _draw_stamps(camera: float) -> void:
	var every := 4.4
	var turn := int(time() / every)
	for back in 2:
		var own := turn - back
		if own < 0: continue
		var age := time() - own * every
		var x := roundf(fposmod(220.0 + posmod(hash(own * 7919), 5) * 230.0 - camera * 0.13, 1280.0))
		var foot := 262.0 + posmod(hash(own * 31), 3) * 34
		if age > 0.9:
			var word: Texture2D = level.REDACTION.STAMPS[posmod(own, 4)]
			game.draw_texture(word, Vector2(x - word.get_width() / 2.0, foot - word.get_height() / 2.0).round(), Color(0.7, 0.45, 0.5, 0.5 * clampf((every * 2 - age) / 1.5, 0, 1)))
		if back > 0: continue
		var up := 1.0 - clampf((age - 0.7) / 0.2, 0, 1) if age < 1.25 else smoothstep(1.25, 2.3, age)
		if up < 1: game.draw_texture_rect(level.sprites.file_stamp, Rect2(x - 96, roundf((foot + 20 - 240 - up * 460) / 2) * 2, 192, 240), false)

func draw_roof(left: float, width: float, camera: float) -> void:
	var a := maxf(left, 0)
	var b := minf(left + width, 1280)
	var tile := floorf((a + camera) / 192) * 192 - camera
	while tile < b:
		var from := maxf(a, tile)
		var to := minf(b, tile + 192)
		if to > from: game.draw_texture_rect_region(level.sprites.file_roof, Rect2(from, game.FLOOR, to - from, 200), Rect2(from - tile, 0, to - from, 200))
		tile += 192

func draw_behind(camera: float) -> void:
	if clip_x == INF: return
	var give := roundf(maxf(0, 1 - thrown * 6) * 10) if thrown < 0.3 else 0.0
	var at := Vector2(roundf(clip_x - camera), game.FLOOR - 64 + give)
	game.draw_texture_rect_region(level.sprites.file_pad, Rect2(at, Vector2(150, 64 - give)), Rect2(0, 0, 150, 64 - give))
	if game.controls.contrast: game.draw_rect(Rect2(at + Vector2(0, 10), Vector2(150, 5)), Color.WHITE)
	if not pair.is_empty(): game.markers.chevron(at + Vector2(75, 0), Vector2.UP, AMBER)

func draw_over(camera: float) -> void:
	if clock < CARD - 0.3 or over: return
	var px := roundf(pair.at - camera) if not pair.is_empty() else 0.0
	# The letters hang on one thread.
	if not pair.is_empty(): game.draw_rect(Rect2(px - 1, 0, 2, game.FLOOR - 66), THREAD)
	_draw_word()
	if pair.is_empty(): return
	var spots := [game.FLOOR - 36, game.FLOOR - 132, game.FLOOR - 246]
	for i in pair.letters.size():
		var area := Rect2(px - 32, spots[i] - 32, 64, 64)
		game.draw_rect(area.grow(4), INK)
		game.draw_rect(area, tint(PAPER))
		game.draw_rect(Rect2(area.position + Vector2(0, 58), Vector2(64, 6)), Color("b5a57a"))
		game.draw_rect(Rect2(px - 5, area.position.y - 6, 10, 9), INK)
		game.draw_rect(Rect2(px - 3, area.position.y - 4, 6, 5), THREAD)
		PIXELS.draw(game, Vector2(roundf(px - PIXELS.width(pair.letters[i], 40) / 2), area.position.y + 46), pair.letters[i], 40, INK, INK, 0, 0, 0)
	if pair.letters.size() == 2: game.markers.chevron(Vector2(px, game.FLOOR - 184), Vector2.UP, AMBER)

func _draw_word() -> void:
	var words := word()
	var size := 80
	var gap := 12.0
	var wide := -gap
	for letter in words: wide += PIXELS.width(letter, size) + gap
	var x := roundf(640 - wide / 2)
	var plate := Rect2(x - 34, 112, wide + 68, 104)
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
			game.draw_rect(Rect2(x - 5, 128 - 60 * (1 - press), room + 10, 72), INK)
			if current: game.draw_rect(Rect2(x - 5, 204, room + 10, 5), DANGER)
		else: PIXELS.draw(game, Vector2(x, 188), words[at], size, INK if phase != "whole" else Color("1f6b4c"), INK, 0, 0, 0)
		x += room + gap
	if phase == "whole":
		var line: String = WHO[words]
		var long: float = game.font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		game.draw_rect(Rect2(640 - long / 2 - 16, 228, long + 32, 36), INK)
		game.text_at(line, Vector2(640 - long / 2, 253), 22, PAPER)
