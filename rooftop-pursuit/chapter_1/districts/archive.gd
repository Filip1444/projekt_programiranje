extends "res://global/district.gd"
## District five: the Archive. A freight train, then shelves without end.
## Case folders cover what was just shown; REDACTOR jams when that fails to work.
## The fight gives no instructions. Everything it does is shown once, by itself.

const REDACTION := preload("res://chapter_1/redaction.gd")
const REDACTOR_SHEET := preload("res://chapter_1/assets/bosses/redactor.png")
const CELL := Vector2(320, 280)
const MOVES := {"hang": [0, 6], "roll": [1, 4], "cut": [2, 4], "jam": [3, 4], "down": [4, 2]}
const WARNING := 0.9
const STRIKE := 0.25
const LIFT := 0.4
## Dispatch's arrow appears from this distance.
const REMEMBER := 330.0
const ROW_AHEAD := 1000.0
const ROW_STEP := 420.0
const STAMP_TIME := 1.9
const JAM_TIME := 2.2
const DOWN_TIME := 3.0
## The sheet says where it went wrong for this long. What was there stays under the ink.
const AGAIN := 1.1
const RAIL_Y := 78.0
const PAPER := Color("f2e6bd")
const INK := Color("050506")

const CHAPTER := {
	"id": "archive", "district": 4, "title": "THE ARCHIVE", "runner": "vesper", "play": "district", "script": "res://chapter_1/districts/archive.gd",
	"boss": {"id": "redactor", "name": "REDACTOR", "color": Color("e9cf8a"), "sheet": "res://chapter_1/assets/bosses/redactor.png", "cell": Vector2(320, 280), "faces_left": true},
	"collected": "FILES SAVED",
	"objective": "Win back the packet, go down into the Archive and get past REDACTOR.",
	"edge": "DISPATCH REMEMBERS  /  Safe routes light up a moment before you need them.", "kit": [], "perks": ["quick"],
	"before": [
		["switch", "the freight doesn't st-stop until the Archive. I can give you one green light, Vesper. jump when I say"],
		["vesper", "I can't even see you though, you're just, like... static"],
		["switch", "good. then neither c-can it"],
		["dispatch", "Vesper... I worked there. Eleven floors down. I know every shelf.", "sad"],
		["vesper", "Wait, WHAT? You never said!", "surprised"],
		["dispatch", "I signed some of them. The deletions. They came across my desk and I signed, and I signed, and then one day I... I read one.", "sad"],
		["dispatch", "The packet is the last copy. I took it and I ran. Now I am going to talk you back in."]
	],
	"calls": [
		{"x": 130, "who": "switch", "line": "green light! couplings are l-loose, so\nmind the gaps between the cars"},
		{"x": 10260, "who": "vesper", "mood": "surprised", "line": "Got it! Uh, the case is cracked though?\nThere's light coming out"},
		{"x": 11700, "who": "dispatch", "mood": "sad", "line": "Don't! ...No. Look. You should have\nhad the choice from the start."},
		{"x": 14000, "who": "vesper", "mood": "sad", "line": "It's faces. Like, thousands of them\nDispatch... there's kids in here"},
		{"x": 16800, "who": "dispatch", "line": "Left at the green lamps. I ate lunch\nthere for nine years. Egg, mostly."},
		{"x": 19700, "who": "switch", "line": "Governors vote. six yes, one n-no\nask me how I know. actually, d— don't"},
		{"x": 22130, "who": "dispatch", "line": "REDACTOR. It blacks out what it can't\nanswer. I'll remember it for you."},
		{"x": 32300, "who": "dispatch", "mood": "sad", "line": "What it keeps on its own desk, I...\nnever saw. You'll have to look."},
		{"done": 2, "who": "dispatch", "mood": "surprised", "line": "It shows everything once. It never\nthought anyone was looking!"},
		{"done": 1, "who": "vesper", "mood": "angry", "line": "Hey! Those are MY files! I just saved\nthose, stop colouring them in!"},
		{"last": 0, "clock": 3.4, "who": "dispatch", "line": "They're not gone. Black ink sits on top.\nRead fast, Vesper. I'll hold the page."},
		{"last": 2, "who": "vesper", "mood": "surprised", "line": "It's working! They're coming back\nOkay who's next, who's next"}
	],
	# Only when all seven files were saved.
	"kept": {
		"at": 3,
		"lines": [
			["vesper", "Oren. Mabel. Ines. Tomas. Edith. Toby. Naomi. I said them the whole way out so I wouldn't lose one", "sad"],
			["dispatch", "Then keep that file, Vesper. I know the rule. Keep it anyway.", "sad"]
		],
		"cues": [[["cam", 530, 2.8]], [["cam", 560, 1.8]]]
	},
	"after": [
		["redactor", "THIS LINE HAS BEEN... THIS LINE HAS BEEN..."],
		["vesper", "It's open. Dispatch, the packet's OPEN, what am I looking at", "surprised"],
		["dispatch", "A voters' roll. Everyone it erased still has a vote. That's why it—oh. That is WHY it erased them.", "surprised"],
		["switch", "give them their names back and the city can outv-outvote it. it all counts in one place now, too... so it can be shut in there"],
		["vesper", "Wait, outvote it how", "surprised"],
		["dispatch", "More than half the city can vote the Governors out. The erased can't be counted, so it never got to half."],
		["switch", "they can still overrule it. but only if all s-seven agree"],
		["vesper", "And do they?"],
		["switch", "it s-says they do", "sad"],
		["dispatch", "Where are you, Switch? Really?"],
		["switch", "somewhere without a d— door", "sad"],
		["parity", "Halt. Courier detected near Skybridge."],
		["vesper", "Oh no oh no oh— wait. Parity! It's just me!", "panicked"],
		["parity", "I know. That was a joke. I am told I should practise them."]
	]
}

const COURSE := [
	# The freight: jump the couplings, duck the signals.
	[820, "signal"], [1190, "gap", 160], [1620, "gap", 170], [2060, "boxes"], [2450, "gap", 160], [2950, "signal"],
	[3500, "pad"], [3772, "door", 300], [4330, "junction", "up"], [5260, "junction", "stay"],
	[6350, "climb"], [6650, "door", 124], [7750, "junction", "stay"], [8660, "junction", "up"],
	[9650, "signal"], [10200, "packet"], [10600, "gap", 180],
	# The stacks: shelves, trolleys and a tower of cabinets.
	[11700, "trolley"], [12150, "shelf"], [12600, "lamp"], [13100, "gap", 170], [13650, "tube"], [14080, "trolley"],
	[14480, "lamp"], [14860, "shelf"], [15300, "pad"], [15537, "tower"], [16100, "door", 0], [16450, "gap", 180], [17000, "shelf"], [17400, "trolley"],
	[17850, "climb"], [18580, "door", 124], [19150, "tube"], [19550, "lamp"], [19950, "shelf"], [20350, "trolley"],
	[20850, "pad"], [21122, "door", 300], [21570, "gap", 170],
	# The missing rows: what the folders cover was shown first.
	[22600, "trolley"], [23060, "redact", 500], [23270, "shelf"], [23950, "gap", 170],
	[24480, "redact", 760], [24640, "lamp"], [25060, "tube"], [25700, "snare"], [26200, "pad"], [26472, "door", 300],
	[26900, "redact", 740], [27060, "shelf"], [27480, "trolley"], [28000, "gap", 180],
	[28500, "redact", 1160], [28660, "lamp"], [29080, "tube"], [29500, "lamp"],
	[29950, "climb"], [30680, "door", 124], [31300, "snare"],
	[31640, "redact", 1000], [31740, "shelf"], [32150, "trolley"], [32560, "lamp"]
]
## One round per piece of armor. REDACTOR attacks, then files a row and blacks it out.
const ROUNDS := [
	{"attacks": ["high", "low"], "row": ["low", "high"], "rest": 1.0},
	{"attacks": ["low", "stamp", "high"], "row": ["high", "low", "high"], "rest": 0.8},
	{"attacks": ["high", "high", "low"], "row": ["low", "low", "high"], "rest": 0.6},
	{"attacks": ["low", "high", "stamp", "low"], "row": ["low", "high", "low"], "rest": 0.45}
]

## Strips of the level that will be redacted: [from, to].
var strips: Array[Vector2] = []
var bars: Array[Dictionary] = []
var packet_x := INF
var attack := ""
var queue: Array = []
var row: Array[Dictionary] = []
var pause := 1.4
## Which places in the last row caught the runner. Shown before it comes back.
var missed: Array[int] = []
## REDACTOR's place on the screen.
var at := Vector2(1500, 240)
## Files it has blacked out during the fight, and the ones on their way to it.
var stolen := 0
var flights: Array[Dictionary] = []
const FLIGHT := 0.8

func configure() -> void:
	folder = "res://chapter_1/assets/districts/archive/"
	smoke = Color("86bd9c")
	sections = [100.0, 11000.0, 22000.0, 33000.0]
	section_names = ["THE FREIGHT", "THE STACKS", "THE MISSING ROWS", "REDACTOR"]
	section_hints = ["Stay on the train. The packet is up ahead.", "Eleven floors of files. Save the open cases.", "Look before the folder drops, then trust Dispatch's arrows.", ""]
	course = COURSE
	low_skins = ["boxes", "trolley", "lamp"]
	high_skins = ["signal", "tube", "shelf"]
	climb_skins = ["boxes", "trolley", "lamp"]
	pad_sprite = "papers"
	tower_sprite = "cabinet"
	snare_skin = "stamp"
	extra_sprites = ["car", "packet", "rail", "roller"]
	collect_name = "FILES"
	stumble_words = "FILED AND FORGOTTEN"
	boss_armor = 4
	boss_stumble = "REDACTED"
	ledge_post = Color("1b2f27")
	backdrop_fill = Color("030706")
	roof_edge = Color("3a5b4c")
	late_tint = Color("8fae9c")
	quiet_boss = true
	hints = [
		[100, 940, "slide"], [950, 1640, "Hold {jump} to clear the gap between two cars."], [1800, 2150, "Press {jump} to vault the boxes."],
		[3000, 3700, "Jump onto the paper stack. It throws you high."], [3900, 5990, "Green arrow: up means jump to the next train. Straight means stay."], [6000, 6650, "Hold {jump} to run up the wall."],
		[14950, 15650, "Jump onto the paper stack. It throws you high."],
		[22700, 23800, "Look first. When the folder drops, follow the arrow."]
	]

func place(item: Array) -> bool:
	match item[1]:
		"redact": strips.append(Vector2(item[0], item[0] + item[2]))
		"packet": packet_x = item[0]
		_: return false
	return true

# --- Redaction -----------------------------------------------------------

func update_extra(dt: float, _body: Rect2) -> void:
	if game.x >= packet_x - 20:
		packet_x = INF
		game.play_sound("pickup")
		game.burst(Vector2(game.x + 30, game.FLOOR - 30), 18, PAPER)
	while not strips.is_empty() and game.x > strips[0].x - 1200:
		var strip: Vector2 = strips.pop_front()
		for obstacle in game.obstacles:
			if obstacle.x >= strip.x and obstacle.x < strip.y: REDACTION.add(bars, obstacle)
	REDACTION.update(game, bars, dt)
	bars = bars.filter(func(bar: Dictionary) -> bool: return bar.to > game.x - 500)

func _draw_bars(camera: float) -> void:
	REDACTION.draw(game, bars, camera)
	# Dispatch knows the shelves, but not what REDACTOR keeps for the fight.
	if in_boss(): return
	for bar in bars:
		if bar.age >= 0 and not bar.has("torn"): _draw_memory(bar.obstacle, camera)

## Dispatch's memory: a cream arrow above the folder, just in time.
func _draw_memory(obstacle: Dictionary, camera: float) -> void:
	var low: bool = obstacle.kind == "crate"
	var middle: float = obstacle.x + (24 if low else 47)
	var near := clampf((REMEMBER - (middle - game.x)) / 70, 0, 1) * clampf((middle - game.x + 160) / 60, 0, 1)
	if near <= 0: return
	var tint := Color(Color.WHITE if game.controls.contrast else PAPER, (1.0 if game.controls.contrast else 0.9) * near)
	var way := -1.0 if low else 1.0
	var tip := Vector2(roundf(middle - camera), 290 if low else 350)
	var bob: float = sin(game.clock * 8) * 3 if game.motion_enabled else 0.0
	tip.y += bob
	game.draw_polyline(PackedVector2Array([tip + Vector2(-20, -20 * way), tip, tip + Vector2(20, -20 * way)]), tint, 6)
	game.draw_line(tip, tip + Vector2(0, -46 * way), tint, 6)
	game.draw_line(tip + Vector2(-26, -56 * way), tip + Vector2(26, -56 * way), Color(tint, tint.a * 0.5), 3)

# --- REDACTOR ------------------------------------------------------------

func begin_boss() -> void:
	at = Vector2(1500, 240)
	attack = ""
	row = []
	missed.clear()
	stolen = 0
	flights.clear()
	_plan(1.4)

func _round() -> Dictionary: return ROUNDS[boss_armor - armor]

func _plan(wait: float) -> void:
	queue = _round().attacks.duplicate()
	pause = wait
	set_mode("hang")

func _next() -> void:
	missed.clear()  # The sheet is shown in the first pause only.
	if queue.is_empty():
		_file_row()
		return
	var kind: String = queue.pop_front()
	if kind == "stamp":
		drop_snare(game.x + SNARE_AHEAD)
		set_mode("stamp")
		return
	attack = kind
	set_mode("warn")
	game.play_sound("phase")

func _file_row() -> void:
	row = []
	missed.clear()
	var from: float = game.x + ROW_AHEAD
	for lane in _round().row:
		row.append(add_obstacle(from + row.size() * ROW_STEP, "lamp" if lane == "low" else "shelf"))
	for obstacle in row: REDACTION.add(bars, obstacle)
	set_mode("redact")
	_steal()

## It takes back what Vesper saved. By the end every file is black.
func _steal() -> void:
	var want := delivered if armor <= 1 else ceili(delivered * float(boss_armor - armor + 1) / boss_armor)
	if want <= stolen: return
	for k in range(stolen, want): flights.append({"file": k, "age": -0.12 * (k - stolen)})
	stolen = want
	game.play_sound("drone_down")

func _place_for(name: String) -> Vector2:
	match name:
		"warn": return Vector2(940, 325) if attack == "high" else Vector2(950, 384)
		"strike": return Vector2(496, 368) if attack == "high" else Vector2(985, 350)
		"redact": return Vector2(1010, 222)
		"jam": return Vector2(970, 262)
	return Vector2(970, 240)

func update_boss(dt: float, body: Rect2) -> void:
	for file in flights: file.age += dt
	flights = flights.filter(func(file: Dictionary) -> bool: return file.age < FLIGHT)
	match mode:
		"hang": if mode_time >= pause: _next()
		"stamp":
			if mode_time >= STAMP_TIME:
				pause = 0.1
				set_mode("hang")
		"warn":
			if mode_time >= WARNING:
				set_mode("strike")
				game.play_sound("jump")
		"strike":
			if mode_time < STRIKE and body.intersects(lane_rect(attack)): hurt("CUT BY THE SHEARS" if attack == "high" else "HIT BY THE ROLLER")
			if mode_time > STRIKE + LIFT:
				pause = _round().rest
				set_mode("hang")
		"redact":
			if game.x > row[-1].x + 130:
				if row.any(func(o: Dictionary) -> bool: return o.hit): _again()
				else: _jam()
		"jam": if mode_time >= JAM_TIME: _plan(0.4)
		"down":
			if mode_time >= DOWN_TIME: win()
			return
	at = at.lerp(_place_for(mode), minf(1, dt * (15.0 if mode == "strike" else 5.0)))

func _again() -> void:
	# A row that caught the runner stays on file. The same one comes back.
	for i in row.size():
		if row[i].hit: missed.append(i)
	_plan(AGAIN)

func _jam() -> void:
	break_armor(Vector2(game.x - 340 + at.x - 40, at.y + 40))
	for bar in bars: REDACTION.tear(bar)
	if armor > 0:
		set_mode("jam")
		return
	set_mode("down")

# --- Drawing -------------------------------------------------------------

func draw_roof(left: float, width: float, camera: float) -> void:
	if last != null and last.clock > 0.35 and last.over_time < 1.6:
		last.draw_roof(left, width, camera)
		return
	# The train up to the Archive's door, shelves after it.
	var split: float = 10780.0 - camera
	var shelves: Texture2D = sprites.roof
	if left < split:
		sprites.roof = sprites.car
		super.draw_roof(left, minf(width, split - left), camera)
		sprites.roof = shelves
	if left + width > split: super.draw_roof(maxf(left, split), left + width - maxf(left, split), camera)

func draw_extra(camera: float) -> void:
	if game.x < 12200: _draw_train(camera)
	if game.x > 10400: _draw_papers(camera)
	if packet_x < INF:
		var spot := Vector2(packet_x - 22 - camera, game.FLOOR - 34)
		if spot.x < 1300:
			for ring in 3: game.draw_circle(spot + Vector2(22, 18), 26 + ring * 12, Color(1, 0.9, 0.6, 0.07))
			game.draw_texture(sprites.packet, spot)
	if section == 2: _draw_glimpse()

func _draw_train(camera: float) -> void:
	# Couplings between the cars.
	for gap in game.gaps:
		var x: float = gap.x - camera
		if gap.x > 10500 or x > 1280 or gap.y - camera < 0: continue
		var wide: float = gap.y - gap.x
		game.draw_rect(Rect2(x, 652, wide, 10), Color("22302b"))
		game.draw_rect(Rect2(x, 652, wide, 2), Color("6b8074"))
		game.draw_rect(Rect2(x + wide / 2 - 16, 644, 32, 26), Color("43554e"))
		game.draw_rect(Rect2(x + wide / 2 - 16, 644, 32, 2), Color("a8baa6"))
		game.draw_rect(Rect2(x, 704, wide, 3), Color("6b8074"))
	if not game.motion_enabled or section > 0: return
	# Lamps beside the track rush by, and their light slides along the cars.
	for i in 5:
		var x := fposmod(i * 410.0 - camera * 2.2 - game.clock * 260, 2050.0) - 300
		for tail in 3: game.draw_rect(Rect2(x + tail * 26, 296 + (i % 2) * 14, 34, 3), Color(0.6, 1.0, 0.7, 0.42 - tail * 0.13))
		for part in [[0.0, 120.0], [30.0, 60.0]]:
			var glow := Rect2(x + part[0], 534, part[1], 120).intersection(Rect2(0, 534, 1280, 120))
			for gap in game.gaps:
				if glow.end.x > gap.x - camera and glow.position.x < gap.y - camera: glow.size.x = 0
			if glow.size.x > 0: game.draw_rect(glow, Color(0.6, 1.0, 0.72, 0.06))

func _draw_papers(camera: float) -> void:
	# Loose pages drift down between the shelves.
	var clock: float = game.clock if game.motion_enabled else 0.0
	for i in 16:
		var depth := 0.4 + (i % 4) * 0.12
		var x := fposmod(i * 397.0 - camera * depth + sin(clock * 0.9 + i) * 34, 1360.0) - 40
		var y := 80 + fposmod(i * 131.0 + clock * (22 + i % 5 * 7), 410.0)
		var turn := sin(clock * 1.3 + i * 1.7) if game.motion_enabled else sin(i * 1.7)
		var half := Vector2(7 * depth * 1.6, 5 * depth * 1.6)
		var lean := Vector2(half.x * (0.55 + 0.45 * absf(turn)), half.y * turn * 0.7)
		var fade := clampf(minf(y - 80, 490 - y) / 60, 0, 1)
		game.draw_colored_polygon(PackedVector2Array([Vector2(x - lean.x, y - half.y - lean.y), Vector2(x + lean.x, y - half.y + lean.y), Vector2(x + lean.x, y + half.y + lean.y), Vector2(x - lean.x, y + half.y - lean.y)]), Color(PAPER, (0.30 + 0.45 * (depth - 0.4) / 0.36) * fade))

func _draw_glimpse() -> void:
	# REDACTOR crosses overhead once while Dispatch names it.
	var part: float = (game.x - 22150.0) / 1300.0
	if part < 0 or part > 1: return
	var pos := Vector2(lerpf(1440, -160, part), 196)
	_draw_rail(game.x - 340.0, 0.7)
	draw_cell(REDACTOR_SHEET, CELL, 0, 0, pos, Color("4f6d62"), 0.8)

func _draw_rail(camera: float, fade: float = 1.0) -> void:
	var step := 96.0
	var x := -fposmod(camera, step)
	while x < 1280:
		game.draw_texture(sprites.rail, Vector2(roundf(x), RAIL_Y), Color(1, 1, 1, fade))
		x += step

func _sprite(move: String, frame: float, pos: Vector2, tint: Color = Color.WHITE) -> void:
	draw_cell(REDACTOR_SHEET, CELL, MOVES[move][0], int(frame) % MOVES[move][1], pos, tint)

## The press shows the row on a sheet of paper as pictures, then inks it out one by one.
func _draw_proof(pos: Vector2, again: bool = false) -> void:
	var out := 1.0 if again else clampf(mode_time / 0.35, 0, 1)
	var wide := (24 + 52.0 * row.size()) * out
	var sheet := Rect2(pos.x - 72 - wide, pos.y - 44, wide, 56)
	game.draw_rect(sheet.grow(2), INK)
	game.draw_rect(sheet, PAPER)
	if out < 1: return
	for i in row.size():
		var slot := Rect2(sheet.position.x + 14 + i * 52, sheet.position.y + 8, 44, 40)
		var low: bool = row[i].kind == "crate"
		if again or (mode_time > 1.4 + i * 0.22 and not game.controls.contrast): game.draw_rect(slot, INK)
		elif low: game.draw_texture_rect(sprites.lamp, Rect2(slot.position + Vector2(4, 0), Vector2(36, 40)), false)
		else: game.draw_texture_rect_region(sprites.shelf, Rect2(slot.position + Vector2(1, 0), Vector2(42, 40)), Rect2(0, 78, 94, 88))
		if again and i in missed:
			# Torn right through, the way its folder was.
			var tear := PackedVector2Array()
			for k in 6: tear.append(slot.position + Vector2(44 - k * 8.8, -4 + k * 9.6) + Vector2(4 if k % 2 else -4, 0))
			game.draw_polyline(tear, PAPER, 7)
			game.draw_rect(slot.grow(4), Color.WHITE if game.controls.contrast else DANGER, false, 4)

func draw_boss(camera: float) -> void:
	_draw_bars(camera)
	if not in_boss() or mode == "away": return
	_draw_rail(camera)
	var pos := at
	var beat: float = game.clock * 8 if game.motion_enabled else 0.0
	if game.motion_enabled and mode in ["hang", "redact", "stamp"]: pos.y += sin(game.clock * 2.6) * 4
	if mode != "down": # The pole that lets it down from the rail
		for part in [[-6, 12, Color("0c1513")], [-4, 8, Color("28473c")], [1, 2, Color("68977f")]]:
			game.draw_rect(Rect2(roundf(pos.x) + 62 + part[0], RAIL_Y + 18, part[1], maxf(0, pos.y - 136 - RAIL_Y - 18)), part[2])
	var tint := Color.WHITE.lerp(Color("ffb3a8"), float(boss_armor - armor) / boss_armor * 0.45)
	match mode:
		"hang", "redact", "stamp": _sprite("hang", beat, pos, tint)
		"warn":
			_sprite("cut" if attack == "high" else "roll", 0 if attack == "high" or mode_time < WARNING * 0.6 else 1, pos, tint)
			draw_lane(attack, camera, -340, pos.x - 340 - (150 if attack == "high" else 30), mode_time / WARNING)
		"strike":
			if attack == "high": _sprite("cut", 1 if mode_time < 0.07 else (2 if mode_time < STRIKE + 0.08 else 3), pos, tint)
			else:
				_sprite("roll", 2 if mode_time < STRIKE + 0.2 else 3, pos, tint)
				_draw_roller()
		"jam": _sprite("jam", mode_time * 10 if game.motion_enabled else mode_time / JAM_TIME * 3, pos, tint)
		"down":
			var drop := maxf(0, mode_time - 0.5)
			var fade := clampf((DOWN_TIME - mode_time) / 0.6, 0, 1)
			_sprite("down", 0 if mode_time < 0.7 else 1, pos + Vector2(drop * 30, minf(150, 200 * drop * drop)), Color(0.72, 0.75, 0.7, fade))
	if mode == "redact": _draw_proof(pos)
	elif mode == "hang" and not missed.is_empty() and mode_time < AGAIN: _draw_proof(pos, true)
	_draw_flights(pos)
	if game.motion_enabled and mode in ["jam", "down"] and int(game.clock * 30) % 3 == 0:
		game.particles.append({"pos": Vector2(pos.x + camera - 40, pos.y + 40), "vel": Vector2(-140 + 90 * sin(game.clock * 31), -170), "life": 0.9, "color": PAPER})

func _draw_flights(pos: Vector2) -> void:
	for file in flights:
		if file.age < 0: continue
		var part: float = file.age / FLIGHT
		var spot := Vector2(340, game.y - 40).lerp(pos + Vector2(-60, 20), part * part) - Vector2(0, sin(part * PI) * 90)
		game.draw_rect(Rect2(spot - Vector2(15, 19), Vector2(30, 38)), INK)
		game.draw_rect(Rect2(spot - Vector2(13, 17), Vector2(26, 34)), PAPER)
		for line in 4: game.draw_rect(Rect2(spot + Vector2(-9, -12 + line * 7), Vector2(18, 5 if part > 0.35 else 2)), INK)

## The saved files, one by one, while REDACTOR blacks them out.
func draw_status() -> void:
	super()
	if not in_boss() or delivered <= 0: return
	game.hud.plate(delivered * 20 + 46, true, PAPER)
	for k in delivered:
		var sheet := Rect2(1252 - (delivered - k) * 20 + 5, 670, 15, 20)
		game.draw_rect(sheet, INK if k < stolen else PAPER)
		game.draw_rect(sheet, DANGER if k < stolen else PAPER, false, 1)
		if k >= stolen: for line in 3: game.draw_rect(Rect2(sheet.position + Vector2(3, 4 + line * 5), Vector2(9, 2)), Color("6d6245"))

func _draw_roller() -> void:
	var part := mode_time / STRIKE
	if part > 1.35: return
	var x := lerpf(900, -220, part)
	game.draw_rect(Rect2(x, game.FLOOR - 5, maxf(0, 900 - x), 5), INK)
	for ghost in 3: game.draw_texture(sprites.roller, Vector2(x + ghost * 46 - 30, game.FLOOR - 60), Color(1, 1, 1, [1.0, 0.35, 0.15][ghost]))
	game.draw_line(Vector2(x + 30, game.FLOOR - 2), Vector2(x + 260, game.FLOOR - 2), Color.WHITE if game.controls.contrast else DANGER, 3)
