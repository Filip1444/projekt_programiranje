extends "res://global/story/district.gd"
## District five: the Archive. A freight train, then shelves without end.
## Case folders cover what was just shown; REDACTOR jams when that fails to work.
## The fight gives no instructions. Everything it does is shown once, by itself.

const REDACTION := preload("res://c1/districts/redaction.gd")
const REDACTOR_SHEET := preload("res://c1/assets/bosses/redactor.png")
const CELL := Vector2(320, 280)
const MOVES := {"hang": [0, 6], "roll": [1, 4], "cut": [2, 4], "jam": [3, 4], "down": [4, 6], "print": [5, 6], "choke": [6, 4], "misfile": [7, 4]}
const STRIKE := 0.25
const LIFT := 0.4
## The second move of a combination: how soon after the first, and its own warning.
const LINK := 0.12
const LINKED := 0.64
const FEINT := 0.5
## Dispatch's arrow appears from this distance.
const REMEMBER := 330.0
const STAMP_TIME := 1.9
const JAM_TIME := 1.7
const CHOKE_TIME := 2.0
const DOWN_TIME := 3.9
## The sheet says where it went wrong for this long. What was there stays under the ink.
const AGAIN := 1.1
## The row on the sheet: it slides out, stays, two places change, and the ink comes down.
const SHEET_OUT := 0.3
const INKED := 0.13
## A row that arrives shut is this far away when the ink is dry.
const UNSEEN := 960.0
const RAIL_Y := 78.0
const PAPER := Color("f2e6bd")
const INK := Color("050506")

const CHAPTER := {
	"id": "archive", "district": 4, "title": "THE ARCHIVE", "runner": "vesper", "play": "district", "script": "res://c1/districts/archive.gd",
	"boss": {"id": "redactor", "name": "REDACTOR", "color": Color("e9cf8a"), "sheet": "res://c1/assets/bosses/redactor.png", "cell": Vector2(320, 280), "faces_left": true},
	"collected": "FILES SAVED",
	"objective": "Win back the packet, go down into the Archive and get past REDACTOR.",
	"edge": "DISPATCH REMEMBERS  /  Safe routes light up a moment before you need them.", "kit": [], "perks": ["quick"],
	"before": [
		["dispatch", "I know Tether sent you home, Vesper. But nobody else is fast enough to catch a train. Thank you for coming back."],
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
		{"done": 1, "least": 1, "who": "vesper", "mood": "angry", "line": "Hey! Those are MY files! I just saved\nthose, stop colouring them in!"},
		{"done": 1, "most": 0, "who": "vesper", "mood": "angry", "line": "Hey! There was somebody's name under\nthat! Stop colouring people in!"},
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
		["vesper", "There's names under the faces. And every name's got, like, a little box next to it? To tick? Dispatch, what IS this", "surprised"],
		["dispatch", "A voters' roll. Everyone it erased still has a vote. That's why it—oh. That is WHY it erased them.", "surprised"],
		["switch", "give them their names back and the city can outv-outvote it. it all counts in one place now, too... so it can be shut in there"],
		["vesper", "Wait, outvote it how", "surprised"],
		["dispatch", "More than half the city can vote the Governors out. The erased can't be counted, so it never got to half."],
		["switch", "they can still overrule it. but only if all s-seven agree"],
		["vesper", "And do they?"],
		["switch", "it s-says they do", "sad"],
		["dispatch", "Where are you, Switch? Really?"],
		["switch", "there's one d— door. I'm on the wrong side of it", "sad"],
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
## One round per piece of armor: attacks in an order dealt by chance, then its big move.
## "high+low" follow each other at once. "~low": it reaches for the other lane first.
## A row is filed and blacked out. "swap": two places on the sheet change before the ink falls.
## A feed is the press printing along the roof. Treading on a fold sends it back into the rollers.
const ROUNDS := [
	{"warning": 0.9, "rest": 0.8, "step": 420.0, "view": 1.1,
		"attacks": [["high", "low"], ["low", "high"], ["high", "stamp"], ["low", "stamp"]],
		"rows": [["low", "high"], ["high", "low"], ["low", "high", "high"], ["high", "low", "low"]]},
	{"warning": 0.8, "rest": 0.6, "step": 420.0, "view": 0.95, "feed": 0, "stomps": 1,
		"attacks": [["low+high", "stamp"], ["high+low", "low"], ["stamp", "high+low"], ["low+high", "high"]],
		"rows": [["low", "high", "low"], ["high", "low", "high"], ["high", "high", "low"], ["low", "low", "high"]]},
	{"warning": 0.72, "rest": 0.45, "step": 400.0, "view": 0.9, "swap": 0.7,
		"attacks": [["~low", "high+low", "stamp"], ["low+high", "~high", "low"], ["stamps", "~low", "high"], ["~high", "low+high"]],
		"rows": [["low", "low", "high"], ["high", "high", "low"], ["low", "high", "low"], ["high", "low", "high"], ["high", "low", "low"]]},
	{"warning": 0.64, "rest": 0.35, "step": 370.0, "view": 0.95, "swap": 0.55, "feed": 1, "stomps": 2,
		"attacks": [["high+low+high", "stamp", "~low"], ["~high", "low+high+low"], ["stamps", "high+high+low"], ["~low", "low+high", "stamp"]],
		"rows": [["low", "high", "high", "low"], ["high", "low", "low", "high"], ["low", "low", "high", "low"], ["high", "low", "high", "high"], ["low", "high", "low", "high"]]}
]
## What it prints: "l" a bar to jump, "h" a bar to slide under, "f" a fold on its own,
## "L" a bar with a fold right where a jump over it comes down.
const PRINTS := [
	[["L", "h", "L", "h", "L"], ["h", "L", "l", "L", "L"], ["l", "L", "h", "h", "L"]],
	[["l", "h", "L", "h", "f", "L", "L"], ["h", "L", "l", "f", "h", "L", "L"], ["L", "h", "l", "L", "h", "f", "L"], ["h", "l", "L", "L", "h", "L"]]
]
## How fast the paper runs on top of the runner's own speed, the time between two bars,
## and how far beside the middle of a fold a landing still counts.
const PAPER_SPEED := [130.0, 215.0]
const PRINT_EVERY := [1.25, 1.05]
const FOLD_HALF := [80.0, 64.0]
## A jump over a bar comes down this much later.
const FOLD_AFTER := 0.55
const WAD_SPEED := 900.0
## The platen, measured from REDACTOR's place on the screen.
const PLATEN := -38.0

## The freight, from the back: where a set of coupled cars begins and ends, and what it is made of.
const TRAIN := [
	[-1700.0, 1190.0, ["box", "tank", "flat", "mail", "hopper", "box", "flat", "tank", "mail"]], [1350.0, 1620.0, ["hopper"]], [1790.0, 2450.0, ["flat", "tank"]],
	[2610.0, 6970.0, ["tank", "hopper", "flat", "box", "mail", "flat", "tank", "hopper", "box", "flat", "hopper", "box", "mail", "hopper"]],  # The climb opens a gap of its own here.
	[7130.0, 10600.0, ["mail", "hopper", "tank", "mail", "hopper", "box", "tank", "mail", "hopper", "box", "engine"]]
]
const TRAIN_END := 10600.0
## The clear space at each end of a car's picture (SIDE in archive.py).
const SIDE := 17.0
const DOCK := 10780.0

## Strips of the level that will be redacted: [from, to].
var strips: Array[Vector2] = []
var bars: Array[Dictionary] = []
var packet_x := INF
var attack := ""
var queue: Array = []
## What is left of a combination, and how long its next part warns.
var chain: Array = []
var warning := 0.9
## This round's draw: {armor, attacks, row, swap, fed}.
var plan := {}
## The paper on the roof: {items, left, next, front, tail, travel, stomps, flung}.
var feed := {}
var aloft := false
## Once somebody has trodden on a fold, folds are no longer marked.
var folded := false
var cars: Array[Dictionary] = []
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
	folder = "res://c1/assets/districts/archive/"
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
	extra_sprites = ["car", "wall_low", "wall_high", "packet", "rail", "roller", "stock_box", "stock_mail", "stock_tank", "stock_flat", "stock_hopper", "stock_engine", "plate", "bogie", "wheel",
		"file_far", "file_mid", "file_near", "file_roof", "file_stamp", "file_pad", "web", "slug", "banner", "fold", "wad"]
	_couple()
	collect_name = "FILES"
	stumble_words = "FILED AND FORGOTTEN"
	boss_armor = 4
	boss_stumble = "REDACTED"
	ledge_post = Color("1b2f27")
	backdrop_fill = Color("030706")
	roof_edge = Color("3a5b4c")
	late_tint = Color("8fae9c")
	quiet_boss = true
	alive = {
		"boxes": [["lean", Rect2(23, 0, 6, 7), 1.5, 2.6]],
		"trolley": [["lean", Rect2(15, 0, 15, 6), 2.0, 1.9], ["blink", Rect2(30, 23, 5, 1), Color(1, 1, 1, 0.7), 2.4]],
		"lamp": [["flicker", Rect2(7, 0, 41, 27), 0.6]],
		"stamp": [["glow", Rect2(1, 47, 46, 5), Color("ff86a0", 0.55), 1.1]],
		"signal": [["blink", Rect2(13, 101, 6, 6), Color("ffe0e4"), 1.1], ["blink", Rect2(75, 101, 6, 6), Color("ffe0e4"), 0.8]],
		"tube": [["puff", Vector2(88, 80), Color("dff5e4", 0.5), 26.0, 1.8], ["blink", Rect2(8, 121, 13, 1), Color("e4ffdf"), 0.9]],
		"shelf": [["sway", Rect2(0, 8, 94, 158), 2.0, 3.4]],
		"papers": [["lean", Rect2(64, 4, 34, 7), 2.5, 1.7]],
		"cabinet": [["lean", Rect2(33, 0, 35, 9), 1.5, 2.8], ["glow", Rect2(26, 45, 18, 1), Color(1, 1, 1, 0.5), 2.7]]
	}
	hints = [
		[100, 940, "slide"], [950, 1640, "Hold {jump} to clear the gap between two cars."], [1800, 2150, "Press {jump} to vault the boxes."],
		[3000, 3700, "Jump onto the paper stack. It throws you high."], [3900, 5990, "Green arrow: up means jump to the next train. Straight means stay."], [6000, 6650, "Hold {jump} to run up the wall."],
		[14950, 15650, "Jump onto the paper stack. It throws you high."],
		[22700, 23800, "Look first. When the folder drops, follow the arrow."]
	]

## A new try starts without what was still ahead or already covered in the last one.
func setup(from: int, carried: int) -> void:
	strips.clear()
	bars.clear()
	packet_x = INF
	super(from, carried)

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
	plan = {}
	feed = {}
	folded = false
	missed.clear()
	stolen = 0
	fallen = 0
	flights.clear()
	_plan(1.4)

func _round() -> Dictionary: return ROUNDS[mini(boss_armor - armor, ROUNDS.size() - 1)]

## What this piece of armor holds. A row that was not cleared stays the same, swap and all.
func _drawn() -> Dictionary:
	if plan.get("armor", -1) != armor:
		var shown: Array = deal("row", _round().rows)
		var pairs := range(shown.size() - 1).filter(func(i: int) -> bool: return shown[i] != shown[i + 1])
		plan = {"armor": armor, "row": shown, "swap": pairs[dice.randi() % pairs.size()] if _round().has("swap") else -1, "fed": not _round().has("feed")}
	return plan

func _plan(wait: float) -> void:
	_drawn()
	queue = deal("attacks%d" % armor, _round().attacks).duplicate()
	for i in range(queue.size() - 1, 0, -1):
		var other := dice.randi_range(0, i)
		var kept: String = queue[i]
		queue[i] = queue[other]
		queue[other] = kept
	chain = []
	pause = wait
	set_mode("hang")

func _next() -> void:
	missed.clear()  # The sheet is shown in the first pause only.
	if queue.is_empty():
		if _drawn().fed: _file_row()
		else: _feed()
		return
	var kind: String = queue.pop_front()
	if kind in ["stamp", "stamps"]:
		drop_snare(game.x + SNARE_AHEAD)
		if kind == "stamps": drop_snare(game.x + SNARE_AHEAD + 400)
		set_mode(kind)
		return
	chain = Array(kind.trim_prefix("~").split("+"))
	if kind.begins_with("~"):
		attack = "low" if chain[0] == "high" else "high"
		set_mode("feint")
		game.play_sound("phase")
		return
	_warn(_round().warning)

func _warn(time: float) -> void:
	attack = chain.pop_front()
	warning = time
	set_mode("warn")
	game.play_sound("phase")

## The lane an obstacle belongs to.
func _low(obstacle: Dictionary) -> bool: return obstacle.kind == "crate"

func _swap_time() -> float: return _round().get("swap", 0.0) if _drawn().swap >= 0 else 0.0
func _ink_time() -> float: return SHEET_OUT + _round().view + _swap_time() + (0.3 if _swap_time() > 0 else 0.0)

## With a swap the row comes in with its folders shut: only the sheet has shown it.
func _file_row() -> void:
	row = []
	missed.clear()
	var shut: bool = _drawn().swap >= 0
	var from: float = game.x + (UNSEEN + game.SPEED * _ink_time() if shut else 1000.0)
	for lane in plan.row:
		row.append(add_obstacle(from + row.size() * _round().step, "lamp" if lane == "low" else "shelf"))
	plan["swapped"] = not shut
	if not shut: for obstacle in row: REDACTION.add(bars, obstacle, 430.0 if armor == boss_armor else 520.0)
	set_mode("redact")
	_steal()

## The two folders change places, on the sheet and in the row.
func _misfile() -> void:
	plan.swapped = true
	var one: int = plan.swap
	var here: float = row[one].x
	row[one].x = row[one + 1].x
	row[one + 1].x = here
	var moved: Dictionary = row[one]
	row[one] = row[one + 1]
	row[one + 1] = moved
	for obstacle in row: REDACTION.add(bars, obstacle, UNSEEN + 60)
	game.play_sound("land")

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
		"feint": return Vector2(1010, 300) if attack == "high" else Vector2(1000, 330)
		"strike": return Vector2(496, 368) if attack == "high" else Vector2(985, 350)
		"redact": return Vector2(1010, 222)
		"feed", "choke": return Vector2(1000, 398)
		"jam": return Vector2(970, 262)
	return Vector2(970, 240)

func update_boss(dt: float, body: Rect2) -> void:
	for file in flights: file.age += dt
	flights = flights.filter(func(file: Dictionary) -> bool: return file.age < FLIGHT)
	if not feed.is_empty(): _run_paper(dt, body)
	aloft = not game.grounded
	match mode:
		"hang": if mode_time >= pause: _next()
		"stamp", "stamps":
			if mode_time >= STAMP_TIME + (1.1 if mode == "stamps" else 0.0):
				pause = 0.1
				set_mode("hang")
		"feint":
			if mode_time >= FEINT:
				game.play_sound("click")
				_warn(maxf(LINKED, _round().warning - 0.05))
		"warn":
			if mode_time >= warning:
				set_mode("strike")
				game.play_sound("jump")
		"strike":
			if mode_time < STRIKE and body.intersects(lane_rect(attack)): hurt("CUT BY THE SHEARS" if attack == "high" else "HIT BY THE ROLLER")
			if not chain.is_empty():
				if mode_time > STRIKE + LINK: _warn(LINKED)
			elif mode_time > STRIKE + LIFT:
				pause = _round().rest
				set_mode("hang")
		"redact":
			if not plan.swapped and mode_time >= SHEET_OUT + _round().view + _swap_time(): _misfile()
			if game.x > row[-1].x + 130:
				if row.any(func(o: Dictionary) -> bool: return o.hit): _again()
				else: _jam()
		"jam": if mode_time >= JAM_TIME: _plan(0.3)
		"choke": if mode_time >= CHOKE_TIME: _plan(0.2)
		"down":
			_fall()
			if mode_time >= DOWN_TIME: win()
			return
	at = at.lerp(_place_for(mode), minf(1, dt * (15.0 if mode == "strike" else 7.0)))

func _again() -> void:
	# A row that caught the runner stays on file. The same one comes back.
	for i in row.size():
		if row[i].hit: missed.append(i)
	plan.fed = not _round().has("feed")
	_plan(AGAIN)

func _jam() -> void:
	break_armor(Vector2(game.x - 340 + at.x - 40, at.y + 40))
	for bar in bars: REDACTION.tear(bar)
	set_mode("jam" if armor > 0 else "down")

# --- The press on the roof -----------------------------------------------

func _hard() -> int: return _round().get("feed", 0)
## How fast printed things come at the runner.
func _closing() -> float: return game.SPEED + PAPER_SPEED[_hard()]

## It comes down onto the roof and prints. The paper runs under the runner.
func _feed() -> void:
	_drawn().fed = true
	feed = {"items": [], "left": deal("print%d" % _hard(), PRINTS[_hard()]).duplicate(), "next": 0.9, "front": game.x - 340 + 1030.0, "tail": INF, "travel": 0.0, "stomps": 0, "flung": [], "pressed": 9.0, "hiccup": 9.0}
	set_mode("feed")
	game.play_sound("phase")
	_steal()

func _run_paper(dt: float, body: Rect2) -> void:
	var speed: float = PAPER_SPEED[_hard()]
	var press: float = game.x - 340 + at.x
	feed.pressed += dt
	feed.hiccup += dt
	for bit in feed.flung:
		bit.age += dt
		bit.pos += bit.vel * dt
		bit.vel.y += 1500 * dt
	feed.flung = feed.flung.filter(func(bit: Dictionary) -> bool: return bit.age < 1.1 and bit.pos.y < game.FLOOR - 6)
	if mode == "choke" or mode == "down":
		# The press swallows what is left of its own paper.
		feed.front = maxf(feed.front, press - 1100) + (2400 if mode_time > 0.35 else 0) * dt
		if feed.front > press and feed.flung.is_empty(): feed = {}
		return
	feed.front -= speed * dt
	feed.travel += speed * dt
	if feed.tail < INF: feed.tail -= speed * dt
	for item in feed.items: item.x -= speed * dt
	_tread(body)
	if mode != "feed":
		if feed.tail < game.x - 400: feed = {}
		return
	if feed.has("wad"):
		feed.wad += WAD_SPEED * dt
		# Whatever stands on the paper is thrown up as it runs through underneath.
		for item in feed.items:
			if item.kind != "fold" and item.x > game.x + 30 and item.x < feed.wad: _fling(item)
		feed.items = feed.items.filter(func(item: Dictionary) -> bool: return not item.has("gone"))
		if feed.wad >= press - 10: _swallow()
		return
	feed.next -= dt
	if feed.next <= 0 and not feed.left.is_empty() and mode_time > 0.6:
		_print(feed.left.pop_front(), press + PLATEN)
	elif feed.left.is_empty() and feed.items.all(func(item: Dictionary) -> bool: return item.x < game.x - 130):
		# Every fold was missed. It cuts the paper, and files the row after all.
		feed.tail = press - 100
		pause = 0.15
		set_mode("hang")

func _print(kind: String, at_x: float) -> void:
	feed.next = PRINT_EVERY[_hard()]
	feed.pressed = 0.0
	if kind != "f": feed.items.append({"kind": "high" if kind == "h" else "low", "x": at_x, "hit": false})
	if kind in ["L", "f"]: feed.items.append({"kind": "fold", "x": at_x + (_closing() * FOLD_AFTER if kind == "L" else 0.0), "down": false})
	game.play_sound("land")

func item_rect(item: Dictionary) -> Rect2:
	if item.kind == "high": return Rect2(item.x - 28, game.FLOOR - HEAD_ROOM - 160, 56, 160)
	return Rect2(item.x - 20, game.FLOOR - 30, 40, 30)

func _tread(body: Rect2) -> void:
	var landed: bool = aloft and game.grounded and is_equal_approx(game.y, game.FLOOR)
	for item in feed.items:
		if item.kind != "fold":
			if not item.hit and body.intersects(item_rect(item)):
				item.hit = true
				hurt("STRUCK OUT")
		elif landed and mode == "feed" and not item.down and not feed.has("wad") and absf(item.x - game.x) <= FOLD_HALF[_hard()]:
			item.down = true
			folded = true
			feed["wad"] = game.x
			game.play_sound("thud")
			game.play_sound("pickup")
			game.burst(Vector2(game.x, game.FLOOR - 4), 16, PAPER)

func _fling(item: Dictionary) -> void:
	item["gone"] = true
	feed.flung.append({"kind": item.kind, "pos": Vector2(item.x, game.FLOOR - 20), "vel": Vector2(game.SPEED + 120 + dice.randf_range(-60, 140), -dice.randf_range(520, 760)), "age": 0.0})
	game.play_sound("click")

## The wad is back in the rollers.
func _swallow() -> void:
	feed.erase("wad")
	feed.stomps += 1
	feed.items = feed.items.filter(func(item: Dictionary) -> bool: return item.x < game.x)
	if feed.stomps < _round().stomps:
		# It coughs, and prints on.
		feed.hiccup = 0.0
		feed.next = 0.7
		if feed.left.filter(func(kind: String) -> bool: return kind in ["L", "f"]).is_empty(): feed.left.append("L")
		game.play_sound("drone_down")
		if game.motion_enabled: game.shake = 6
		game.burst(Vector2(game.x - 340 + at.x - 30, game.FLOOR - 40), 16, PAPER)
		return
	break_armor(Vector2(game.x - 340 + at.x - 30, at.y + 60))
	set_mode("choke" if armor > 0 else "down")

## Its end, one step after the other: a fit, one hook gives, the drop, the crash,
## and its own folder comes down on it.
const HOOK := 0.6
const DROP := 1.1
const CRASH := 1.42
const FILED := 2.1
const WRECK_Y := 390.0
var fallen := 0

func _fall() -> void:
	var steps := [0.0, HOOK, DROP, CRASH, FILED, FILED + 0.2]
	while fallen < steps.size() and mode_time >= steps[fallen]:
		fallen += 1
		match fallen:
			1: game.play_sound("phase")
			2: game.play_sound("click")
			3: game.play_sound("jump")
			4:
				game.play_sound("drone_down")
				game.controls.rumble(0.25)
				if game.motion_enabled: game.shake = 12
				for ring in 3: game.burst(Vector2(game.x - 340 + _wreck().x + ring * 50 - 60, game.FLOOR - 10), 12, [PAPER, AMBER, Color.WHITE][ring])
			5: game.play_sound("thud")
			6: game.play_sound("land")

## Where it is while it falls. From the crash on it slides to a stop and is left behind.
func _wreck() -> Vector2:
	var t := mode_time
	if t < HOOK: return at + (Vector2(sin(t * 61) * 5, cos(t * 47) * 4) if game.motion_enabled else Vector2.ZERO)
	if t < DROP: return at + Vector2(sin((t - HOOK) * 9) * 10, minf(26, 160 * (t - HOOK)))
	var fall := clampf((t - DROP) / (CRASH - DROP), 0, 1)
	var spot := Vector2(lerpf(at.x, 930, fall), lerpf(minf(at.y + 26, WRECK_Y), WRECK_Y, fall * fall))
	if t < CRASH: return spot
	var on := t - CRASH
	if on < 0.24: spot.y -= sin(on / 0.24 * PI) * 14
	spot.x -= game.SPEED * (on * on / 1.4 if on < 0.7 else on - 0.35)
	return spot

# --- Drawing -------------------------------------------------------------

func draw_roof(left: float, width: float, camera: float) -> void:
	if last != null and last.clock > last.COVERED and last.over_time < last.UNCOVERED:
		last.draw_roof(left, width, camera)
		return
	# The train up to the Archive's door, shelves after it.
	var split: float = DOCK - camera
	if left < split: _draw_cars(left, minf(width, split - left), camera)
	if left + width > split: super.draw_roof(maxf(left, split), left + width - maxf(left, split), camera)

# --- The freight ---------------------------------------------------------

## Cars stand end to end, and what is left over goes between them.
func _couple() -> void:
	cars.clear()
	for set in TRAIN:
		var wide := 0.0
		for kind in set[2]: wide += _car_wide(kind)
		var spare: float = (set[1] - set[0] - wide) / maxi(1, set[2].size() - 1) if set[2].size() > 1 else 0.0
		var x: float = set[0] if set[2].size() > 1 else (set[0] + set[1] - wide) / 2
		for kind in set[2]:
			cars.append({"x": roundf(x), "wide": _car_wide(kind), "kind": kind, "set": set})
			x += _car_wide(kind) + spare

func _car_wide(kind: String) -> float: return {"box": 320.0, "mail": 288.0, "tank": 304.0, "flat": 352.0, "hopper": 272.0, "engine": 480.0}[kind]

## One stretch of roof: the rails, and on them the cars. Each has a roof of its own, and between
## two of them there is air, a coupling, a hose, and a steel plate to run across on.
func _draw_cars(left: float, width: float, camera: float) -> void:
	var a := maxf(left, 0)
	var b := minf(left + width, 1280)
	if b <= a: return
	var top: float = game.FLOOR
	var clock: float = game.clock if game.motion_enabled else 0.0
	_draw_tunnel(a, b, camera, clock)
	_draw_track(a, b, camera)
	for index in cars.size():
		var car: Dictionary = cars[index]
		var x: float = car.x - camera
		if x > b or x + car.wide + 60 < a or car.x < left + camera - 40 or car.x + car.wide > left + width + camera + 40: continue
		if index + 1 < cars.size() and is_same(cars[index + 1].set, car.set):
			var from: float = x + car.wide - SIDE
			var to: float = cars[index + 1].x - camera + SIDE
			game.draw_rect(Rect2(from, top + 127, to - from, 6), Color("2a3834"))
			game.draw_rect(Rect2(from, top + 127, to - from, 1), Color("a8baa6"))
			var swing: float = sin(clock * 5 + index) * 2
			var hose := PackedVector2Array()
			for k in 7: hose.append(Vector2(lerpf(from - 2, to + 2, k / 6.0), top + 134 + sin(k / 6.0 * PI) * (19 + swing)).round())
			game.draw_polyline(hose, Color("0b1211"), 5)
			game.draw_polyline(hose, Color("6b8074"), 1)
			# The plate rattles, and gives a little under a foot.
			var stepped: bool = game.grounded and game.x > from + camera - 12 and game.x < to + camera + 12
			var rattle := 1.0 if stepped or (clock > 0 and posmod(int(clock * 13) + index * 5, 23) == 0) else 0.0
			game.draw_texture(sprites.plate, Vector2(roundf((from + to) / 2 - 30), top + rattle))
		# At an open end half a plate sticks out as far as somebody can stand.
		if index == 0 or not is_same(cars[index - 1].set, car.set):
			game.draw_texture_rect_region(sprites.plate, Rect2(car.set[0] - camera, top, x + SIDE - car.set[0] + camera, 14), Rect2(60 - (x + SIDE - car.set[0] + camera), 0, x + SIDE - car.set[0] + camera, 14))
		if index + 1 == cars.size() or not is_same(cars[index + 1].set, car.set):
			var end: float = x + car.wide - SIDE
			if car.kind != "engine": game.draw_texture_rect_region(sprites.plate, Rect2(end, top, car.set[1] - camera - end, 14), Rect2(0, 0, car.set[1] - camera - end, 14))
		_draw_bogie(x + 26, index * 2, clock)
		_draw_bogie(x + car.wide - 130, index * 2 + 1, clock)
		game.draw_texture(sprites["stock_" + car.kind], Vector2(roundf(x), top))
		if car.kind == "engine": _draw_headlamp(Vector2(roundf(x) + 467, top + 86), clock)
## What goes by behind the cars: the lit wall of a cutting, darker where it is lower, and its posts.
func _draw_tunnel(a: float, b: float, camera: float, clock: float) -> void:
	var top: float = game.FLOOR
	for band in [[0.0, 60.0, "12241d"], [60.0, 60.0, "0e1c17"], [120.0, 60.0, "0a1511"]]: game.draw_rect(Rect2(a, top + band[0], b - a, band[1]), Color(band[2]))
	for i in 9:
		var x := fposmod(i * 173.0 - camera * 1.6 - clock * 900, 1557.0) - 130
		for part in [[0.0, 26.0, "0a1612"], [26.0, 3.0, "1d3a2f"]]:
			var post := Rect2(x + part[0], top, part[1], 180).intersection(Rect2(a, top, b - a, 200))
			if post.has_area(): game.draw_rect(post, Color(part[2]))

func _draw_track(a: float, b: float, camera: float) -> void:
	var y: float = game.FLOOR + 180
	game.draw_rect(Rect2(a, y, b - a, 20), Color("070b0a"))
	var rush: float = game.clock * 1100 if game.motion_enabled else 0.0
	for i in 28:
		# Sleepers, drawn out by the speed.
		var x := fposmod(i * 48.0 - camera - rush, 1344.0) - 48
		var from := maxf(x, a)
		var to := minf(x + 30, b)
		if to > from:
			game.draw_rect(Rect2(from, y + 5, to - from, 6), Color("2a1f16"))
			game.draw_rect(Rect2(from, y + 5, to - from, 1), Color("46341f"))
	game.draw_rect(Rect2(a, y, b - a, 4), Color("43554e"))
	game.draw_rect(Rect2(a, y, b - a, 1), Color("a8baa6"))

func _draw_bogie(x: float, index: int, clock: float) -> void:
	x = roundf(x)
	if x > 1290 or x < -120: return
	var y: float = game.FLOOR + 139
	var frame := posmod(int(clock * 26) + index, 4)
	for axle in [-2.0, 66.0]: game.draw_texture_rect_region(sprites.wheel, Rect2(x + axle, y, 40, 40), Rect2(frame * 40, 0, 40, 40))
	game.draw_texture(sprites.bogie, Vector2(x, y + 1))
	# A brake shoe grinds now and then.
	var turn := int(clock / 1.6)
	var age := fposmod(clock, 1.6)
	if clock <= 0 or age > 0.5 or posmod(hash(turn * 13 + index), 6) != 0: return
	for k in 12:
		var t := age - k * 0.02
		if t < 0 or t > 0.3: continue
		var away := Vector2(-260 - posmod(hash(k * 7 + turn), 240), -40 - posmod(hash(k * 5 + turn), 90))
		game.draw_rect(Rect2((Vector2(x + 14, y + 36) + away * t + Vector2(0, 330 * t * t)).round(), Vector2(5, 2)), Color(AMBER if k % 3 else Color.WHITE, 1 - t / 0.3))

func _draw_headlamp(from: Vector2, clock: float) -> void:
	var weak: float = 1.0 if int(clock * 9) % 17 else 0.6
	for part in [[260.0, 0.05], [190.0, 0.06], [110.0, 0.08]]:
		game.draw_colored_polygon(PackedVector2Array([from + Vector2(0, -7), from + Vector2(part[0], -part[0] * 0.2), from + Vector2(part[0], part[0] * 0.24), from + Vector2(0, 7)]), Color(1, 0.93, 0.66, part[1] * weak))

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
	# What holds two cars together over a gap: a long bar, with the rails below.
	for gap in game.gaps:
		var x: float = gap.x - camera
		if gap.x > TRAIN_END - 100 or x > 1280 or gap.y - camera < 0: continue
		var wide: float = gap.y - gap.x
		_draw_track(maxf(0, x), minf(1280, x + wide), camera)
		game.draw_rect(Rect2(x - 8, 645, wide + 16, 7), Color("2a3834"))
		game.draw_rect(Rect2(x - 8, 645, wide + 16, 1), Color("8a9c8c"))
		game.draw_rect(Rect2(x + wide / 2 - 15, 639, 30, 19), Color("43554e"))
		game.draw_rect(Rect2(x + wide / 2 - 15, 639, 30, 2), Color("a8baa6"))
		game.draw_rect(Rect2(x + wide / 2 - 2, 639, 4, 19), Color("182321"))
	if not game.motion_enabled or section > 0: return
	# Lamps beside the track rush by, and their light slides along the cars.
	for i in 5:
		var x := fposmod(i * 410.0 - camera * 2.2 - game.clock * 260, 2050.0) - 300
		for tail in 3: game.draw_rect(Rect2(x + tail * 26, 296 + (i % 2) * 14, 34, 3), Color(0.6, 1.0, 0.7, 0.42 - tail * 0.13))
		for part in [[0.0, 120.0], [30.0, 60.0]]:
			var glow := Rect2(x + part[0], 542, part[1], 98).intersection(Rect2(0, 542, 1280, 98))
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
## Before that its arm may lift two of them and put them down the other way round.
func _draw_proof(pos: Vector2, again: bool = false) -> void:
	var out := 1.0 if again else clampf(mode_time / SHEET_OUT, 0, 1)
	var wide := (24 + 52.0 * row.size()) * out
	var sheet := Rect2(pos.x - 72 - wide, pos.y - 44, wide, 56)
	game.draw_rect(sheet.grow(2), INK)
	game.draw_rect(sheet, PAPER)
	if out < 1: return
	var part := 0.0
	var one: int = plan.get("swap", -1)
	if not again and one >= 0 and not plan.swapped: part = clampf((mode_time - SHEET_OUT - _round().view) / maxf(0.01, _swap_time()), 0, 1)
	if part > 0:
		# Where each of them comes from and goes to.
		var left := sheet.position + Vector2(14 + one * 52 + 22, -6)
		for way in [[left, left + Vector2(52, 0)], [left + Vector2(52, 0), left]]:
			game.draw_line(way[0], way[1] + Vector2(0, -30), Color.WHITE if game.controls.contrast else DANGER, 2)
		for slot in 2: game.draw_rect(Rect2(sheet.position + Vector2(14 + (one + slot) * 52, 8), Vector2(44, 40)), Color("b5a57a"))
	for i in row.size():
		var slot := Rect2(sheet.position.x + 14 + i * 52, sheet.position.y + 8, 44, 40)
		if part > 0 and i in [one, one + 1]:
			var lift := sin(part * PI) * 46
			slot.position += Vector2((52 if i == one else -52) * smoothstep(0.2, 0.8, part), -lift if i == one else -lift * 0.35)
			game.draw_rect(slot.grow(3), INK)
			game.draw_rect(slot.grow(1), PAPER)
		if again or (mode_time > _ink_time() + i * INKED and not game.controls.contrast): game.draw_rect(slot, INK)
		elif _low(row[i]): game.draw_texture_rect(sprites.lamp, Rect2(slot.position + Vector2(4, 0), Vector2(36, 40)), false)
		else: game.draw_texture_rect_region(sprites.shelf, Rect2(slot.position + Vector2(1, 0), Vector2(42, 40)), Rect2(0, 78, 94, 88))
		if again and i in missed:
			# Torn right through, the way its folder was.
			var tear := PackedVector2Array()
			for k in 6: tear.append(slot.position + Vector2(44 - k * 8.8, -4 + k * 9.6) + Vector2(4 if k % 2 else -4, 0))
			game.draw_polyline(tear, PAPER, 7)
			game.draw_rect(slot.grow(4), Color.WHITE if game.controls.contrast else DANGER, false, 4)

func _draw_pole(pos: Vector2) -> void:
	for part in [[-6, 12, Color("0c1513")], [-4, 8, Color("28473c")], [1, 2, Color("68977f")]]:
		game.draw_rect(Rect2(roundf(pos.x) + 62 + part[0], RAIL_Y + 18, part[1], maxf(0, pos.y - 136 - RAIL_Y - 18)), part[2])

func draw_boss(camera: float) -> void:
	_draw_bars(camera)
	if not in_boss() or mode == "away": return
	_draw_rail(camera)
	if mode == "down":
		_draw_paper(camera, at)
		_draw_fall()
		_draw_flung(camera)
		return
	var pos := at
	var beat: float = game.clock * 8 if game.motion_enabled else 0.0
	if game.motion_enabled and mode in ["hang", "redact", "stamp", "stamps"]: pos.y += sin(game.clock * 2.6) * 4
	_draw_pole(pos)
	_draw_paper(camera, pos)
	var tint := Color.WHITE.lerp(Color("ffb3a8"), float(boss_armor - armor) / boss_armor * 0.45)
	match mode:
		"hang", "stamp", "stamps": _sprite("hang", beat, pos, tint)
		"redact":
			var since: float = mode_time - SHEET_OUT - _round().view
			if _swap_time() > 0 and since > -0.15 and since < _swap_time() + 0.1: _sprite("misfile", clampf((since + 0.15) / (_swap_time() + 0.25), 0, 0.99) * 4, pos, tint)
			else: _sprite("hang", beat, pos, tint)
		"feint":
			# It only half reaches: the lane stops well short of the runner.
			_sprite("cut" if attack == "high" else "roll", 3 if mode_time > FEINT - 0.12 else 0, pos, tint)
			if mode_time < FEINT - 0.12: draw_lane(attack, camera, 270, pos.x - 340 - (150 if attack == "high" else 30), 0)
		"warn":
			_sprite("cut" if attack == "high" else "roll", 0 if attack == "high" or mode_time < warning * 0.6 else 1, pos, tint)
			draw_lane(attack, camera, -340, pos.x - 340 - (150 if attack == "high" else 30), mode_time / warning)
		"strike":
			if attack == "high": _sprite("cut", 1 if mode_time < 0.07 else (2 if mode_time < STRIKE + 0.08 else 3), pos, tint)
			else:
				_sprite("roll", 2 if mode_time < STRIKE + 0.2 else 3, pos, tint)
				_draw_roller()
		"feed": _sprite("print", _platen(), pos + Vector2(sin(feed.get("hiccup", 9.0) * 60) * 5 if feed.get("hiccup", 9.0) < 0.4 and game.motion_enabled else 0.0, 0), tint)
		"choke": _sprite("choke", (mode_time * 9 if mode_time < 0.44 else 2 + int(mode_time * 11) % 2) if game.motion_enabled else 3, pos, tint)
		"jam": _sprite("jam", mode_time * 10 if game.motion_enabled else mode_time / JAM_TIME * 3, pos, tint)
	if mode == "redact": _draw_proof(pos)
	elif mode == "hang" and not missed.is_empty() and mode_time < AGAIN: _draw_proof(pos, true)
	_draw_flung(camera)
	_draw_flights(pos)
	if game.motion_enabled and mode in ["jam", "choke"] and int(game.clock * 30) % 3 == 0:
		spray({"pos": Vector2(pos.x + camera - 40, pos.y + 40), "vel": Vector2(-140 + 90 * sin(game.clock * 31), -170), "life": 0.9, "color": PAPER})

## Which picture of the platen: up, coming down before a print, and lifting again.
func _platen() -> int:
	var since: float = feed.get("pressed", 9.0)
	if since < 0.09: return 3
	if since < 0.2: return 4
	if since < 0.3: return 5
	if not feed.get("left", []).is_empty() and not feed.has("wad") and feed.next < 0.1: return 2
	return int(game.clock * 6) % 2 if game.motion_enabled else 0

## The paper on the roof and all that has been printed on it.
func _draw_paper(camera: float, pos: Vector2) -> void:
	if feed.is_empty(): return
	var a := maxf(0, feed.front - camera)
	var b := minf(pos.x + 30, 1280) if feed.tail == INF else minf(feed.tail - camera, 1280)
	var floor_y: float = game.FLOOR
	var tile := -fposmod(feed.travel + camera, 96.0)
	while tile < b:
		var from := maxf(a, tile)
		var to := minf(b, tile + 96)
		if to > from: game.draw_texture_rect_region(sprites.web, Rect2(from, floor_y, to - from, 14), Rect2(from - tile, 0, to - from, 14))
		tile += 96
	if a > 0 and a < b: # The loose end curls up.
		game.draw_rect(Rect2(a - 5, floor_y - 5, 6, 12), Color("cdbb88"))
		game.draw_rect(Rect2(a - 5, floor_y - 5, 12, 3), PAPER)
	if mode in ["choke", "down"]: return
	for item in feed.items:
		var x := roundf(item.x - camera)
		if x > 1380 or x < -120: continue
		if item.kind == "fold":
			game.draw_texture_rect_region(sprites.fold, Rect2(x - 75, floor_y - 24, 150, 26), Rect2(0, 26 if item.down else 0, 150, 26))
			if game.controls.contrast and not item.down: game.draw_polyline(PackedVector2Array([Vector2(x - 73, floor_y - 1), Vector2(x, floor_y - 26), Vector2(x + 73, floor_y - 1)]), Color.WHITE, 3)
			if not folded and not item.down and x > 320:
				var bob: float = sin(game.clock * 8) * 3 if game.motion_enabled else 0.0
				for k in 2: game.markers.chevron(Vector2(x, floor_y - 34 - k * 12 + bob), Vector2.DOWN, AMBER)
			continue
		if game.controls.contrast: game.draw_rect(Rect2(x - 20, floor_y - 30, 40, 30).grow_individual(4, 4, 4, 0) if item.kind == "low" else Rect2(x - 30, floor_y - HEAD_ROOM - 76, 60, 76).grow(4), Color.WHITE)
		_draw_printed(item.kind, Vector2(x, floor_y), Color("8a8094") if item.hit else Color.WHITE)
	if feed.has("wad"):
		var x := roundf(feed.wad - camera)
		var frame := posmod(int(feed.wad / 26), 4)
		# The paper heaves up in front of it.
		for k in 5: game.draw_rect(Rect2(x - 60 + k * 14, floor_y - [2, 5, 9, 12, 8][k], 14, [2, 5, 9, 12, 8][k] + 2), PAPER)
		game.draw_texture_rect_region(sprites.wad, Rect2(x - 20, floor_y - 35 - absf(sin(feed.wad * 0.03)) * 8, 40, 36), Rect2(frame * 40, 0, 40, 36))

## `foot` is on the roof below it. What has to be slid under hangs from the rail on its cords.
func _draw_printed(kind: String, foot: Vector2, tint: Color) -> void:
	if kind == "low":
		game.draw_texture(sprites.slug, foot + Vector2(-22, -33), tint)
		return
	for cord in [-18, 16]: game.draw_rect(Rect2(foot.x + cord, RAIL_Y + 18, 2, foot.y - HEAD_ROOM - 148 - RAIL_Y - 18), Color("9d8a5f") * tint)
	game.draw_texture(sprites.banner, foot + Vector2(-30, -HEAD_ROOM - 150), tint)

func _draw_flung(camera: float) -> void:
	if feed.is_empty(): return
	# The same shake as everything around it. See run_view.gd.
	var shaken: Vector2 = Vector2(sin(game.clock * 110) * game.shake, cos(game.clock * 91) * game.shake) if game.controls.use_shake else Vector2.ZERO
	for bit in feed.flung:
		var art: Texture2D = sprites.slug if bit.kind == "low" else sprites.banner
		var area := Rect2(0, 0, 44, 34) if bit.kind == "low" else Rect2(0, 72, 60, 78)
		game.draw_set_transform(Vector2(bit.pos.x - camera, bit.pos.y).round() + shaken, roundf(bit.age * 9) * PI / 4 if game.motion_enabled else 0.0)
		game.draw_texture_rect_region(art, Rect2(-area.size / 2, area.size), area, Color(1, 1, 1, clampf((1.1 - bit.age) * 3, 0, 1)))
		game.draw_set_transform(shaken)

func _draw_fall() -> void:
	var pos := _wreck()
	var t := mode_time
	if t < DROP: _draw_pole(pos if t < HOOK else at)
	var frame := (int(t * 11) % 2 if game.motion_enabled else 0) if t < HOOK else (2 if t < DROP else (3 if t < CRASH else (4 if t < CRASH + 0.35 else 5)))
	var fade := clampf((DOWN_TIME - t) / 0.25, 0, 1)
	_sprite("down", frame, pos, Color(Color.WHITE if t < CRASH + 0.35 else Color(0.66, 0.7, 0.66), fade))
	if t > CRASH and t < CRASH + 1.0:
		# The roller breaks off and runs away.
		var on := t - CRASH
		game.draw_texture(sprites.roller, Vector2(pos.x - 20 + on * 620, game.FLOOR - 60 - absf(sin(on * 7)) * 46 * (1 - on)), Color.WHITE)
	if t < CRASH and int(game.clock * 30) % 2 == 0: spray({"pos": Vector2(pos.x + game.x - 340 - 40, pos.y + 40), "vel": Vector2(-140 + 160 * sin(game.clock * 31), -210), "life": 0.9, "color": PAPER if int(game.clock * 15) % 3 else AMBER})
	if t < FILED - 0.14: return
	# It is filed and stamped like everybody else.
	var folder: Texture2D = REDACTION.FOLDER
	var drop := 1.0 - clampf((t - FILED + 0.14) / 0.14, 0, 1)
	var size := folder.get_size() * 2
	var place := Vector2(pos.x - 20 - size.x / 2, game.FLOOR + 4 - size.y - 560 * drop * drop).round()
	game.draw_texture_rect(folder, Rect2(place, size), false, Color(1, 1, 1, fade))
	if t < FILED + 0.14: return
	var press := 1.0 + 0.5 * clampf((FILED + 0.2 - t) / 0.06, 0, 1)
	var word: Texture2D = REDACTION.STAMPS[0]
	var wide := word.get_size() * 2 * press
	game.draw_texture_rect(word, Rect2((place + Vector2(size.x / 2, 206) - wide / 2).round(), wide), false, Color(1, 1, 1, fade))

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
