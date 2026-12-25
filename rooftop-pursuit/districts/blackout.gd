extends "res://district.gd"
## The last district: Blackout. Switch hardly holds together and changes into whoever is
## needed. HEXA is beaten one borrowed side at a time, then by not doing what it
## expects, then by a vote. The ending is won by standing still.

const REDACTION := preload("res://redaction.gd")
const HEXA_SHEET := preload("res://assets/bosses/hexa.png")
## Its second form has the same rows.
const SECOND_SHEET := preload("res://assets/bosses/hexa_two.png")
const NAMES := preload("res://runner_art.gd").NAMES
const COLORS := preload("res://runner_art.gd").COLORS
const GRAPPLE := preload("res://grapple.gd")
const CELL := Vector2(360, 400)
const MOVES := {"drift": [0, 6], "attack": [1, 4], "open": [2, 4], "break": [3, 4], "collapse": [4, 4]}
const GOLD := Color("ffc85c")
const PALE := Color("fff0a8")
const GUNS := ["cinder", "parity"]

# --- Light ---
## Everything left of this screen position is lit.
const LIT := 330.0
const LAMP_EVERY := 380.0
const SHIFT := 0.45

# --- The six sides ---
const WARNING := 0.9
const STRIKE := 0.24
const RECOVER := 0.16
const HURT := 1.2
const ROUNDS := [
	{"shape": "vesper", "attacks": ["high", "low"], "chance": "lure"},
	{"shape": "tether", "attacks": ["low", "high"], "chance": "hook"},
	{"shape": "hush", "attacks": ["high", "low"], "chance": "deep"},
	{"shape": "cinder", "attacks": ["low", "high"], "chance": "tank"},
	{"shape": "vesper", "attacks": ["high", "low"], "chance": "row"},
	{"shape": "parity", "attacks": ["low", "high"], "chance": "ribs"}
]
const HITS := [["CUT OFF BY A CLAW", "HIT BY THE BOOM", "SCANNED", "SCALDED BY THE STEAM", "CUT BY THE SHEARS", "CAUGHT BY THE CANNON"],
	["CAUGHT BY A CLAW", "KNOCKED DOWN BY THE STOMP", "SCANNED", "BURNED BY THE FIRE", "HIT BY THE ROLLER", "CAUGHT BY THE CANNON"]]
const BROKEN := ["TRACE", "GANTRY", "REGISTRAR", "CRUCIBLE", "REDACTOR", "WARDEN"]
## Pause between attacks, one entry per side.
const PAUSES := [1.0, 0.95, 0.9, 0.85, 0.8, 0.7]
const TOWER_AHEAD := 1150.0
const HOOK_AHEAD := 760.0
const HOOK_Y := 185.0
const HOOK_DROP := 330.0
const DEEP := 3.4
const CHANCE := 2.8
const TANK_AHEAD := 450.0
const RIB_HITS := 3
const ROW := ["low", "high"]
const ROW_AHEAD := 900.0
const ROW_STEP := 420.0

# --- The second phase: one body made of everything it has seen ---
const SECOND := 5
const SECOND_ROUNDS := [
	{"shape": "tether", "attacks": ["high", "low"], "chance": "guess"},
	{"shape": "cinder", "attacks": ["low", "high"], "chance": "hand"},
	{"shape": "hush", "attacks": ["high", "low", "high"], "chance": "guess"},
	{"shape": "parity", "attacks": ["low", "high", "low"], "chance": "hand"},
	{"shape": "vesper", "attacks": ["high", "low"], "chance": "guess"}
]
const SECOND_PAUSE := 0.62
## Before each round it builds the places it took them from, one after another. Offsets from the
## start: [set piece, its own values..., then obstacles standing in it].
const RECALLS := [["lowline", "span"], ["foundry"], ["signal_ward"], ["skybridge"], ["archive"]]
const PLACES := {
	"lowline": {"name": "THE LOWLINE", "runner": "vesper", "pieces": [[0, "flood", 1900, [[450, "stall"], [830, "wreck"], [1560, "stall"]]]], "obstacles": [[1220, "scanner"]], "sprites": ["stall", "wreck", "scanner", "watertank", "swell", "wash", "foam", "bore", "spray", "loose"],
		"hint": "The Lowline, as it remembers it. Jump whatever floats."},
	"span": {"name": "THE SPAN", "runner": "tether", "pieces": [[0, "collapse", 130, [[240, 0], [240, 24], [230, 60], [240, 24]]]], "obstacles": [], "sprites": [],
		"hint": "The Span. Jump before the slab drops."},
	"foundry": {"name": "THE FOUNDRY", "runner": "cinder", "pieces": [[0, "lift", 1850, [[600, 1650, 1150]]]], "obstacles": [[320, "ingots"]], "sprites": ["ingots", "chimney"], "tower": "chimney",
		"hint": "The Foundry. You float while the lift falls, so jump early."},
	"signal_ward": {"name": "SIGNAL WARD", "runner": "hush", "pieces": [[0, "scan", [[0, 600], [1020, 1620]]]], "obstacles": [[780, "barrier"]], "sprites": ["barrier"],
		"hint": "Signal Ward. Slide, and stay down until the scan ends."},
	"skybridge": {"name": "SKYBRIDGE", "runner": "parity", "pieces": [[0, "convoy", 125, [[300, 30, 0.2], [300, 66, -0.2, true], [300, 30, 0.15], [300, 66, 0.0]]]], "obstacles": [], "sprites": ["carrier", "arch"],
		"hint": "Skybridge. Jump from carrier to carrier and slide under the arch."},
	"archive": {"name": "THE ARCHIVE", "runner": "vesper", "pieces": [[0, "junction", "up"], [930, "junction", "stay"]], "obstacles": [], "sprites": ["car"],
		"hint": "The Archive. The green light shows the open track."}
}
## Just past the right edge of the screen, so nothing appears out of thin air.
const RECALL_AHEAD := 980.0
const DISSOLVE := 0.55
const HAND := Vector2(150, 130)
const HAND_HITS := 4
const GUESS := 1.4
## The change between the phases. Nothing can hurt the runner during it.
const CHANGE := 6.6
const WAKES := 1.0
const RISES := 3.0
const STANDS := 5.0

# --- The vote and the door ---
const VOTES := ["THE LOWLINE", "THE SPAN", "SIGNAL WARD", "THE FOUNDRY", "THE ARCHIVE", "SKYBRIDGE", "BLACKOUT"]
const VOTE_FROM := 0.8
const VOTE_EVERY := 1.15
const VOTE_END := 9.0
const LAST_WORD := 4.7
const DOWN_TIME := 3.0
const DOOR_AHEAD := 1400.0
const STILL := 2.5
const EASE := 0.8
const SWARM := 240.0
const SWARM_CLOSER := 45.0
const SWARM_NEAR := 110.0
const AGAIN := 1.0
const CLOSE := 0.8
const SILENCE := 2.0
const ENDING := ["door", "again", "out"]

const CHAPTER := {
	"id": "blackout", "district": 6, "title": "BLACKOUT", "runner": "switch", "play": "district", "script": "res://districts/blackout.gd",
	"boss": {"id": "hexa", "name": "THE H.E.X.A", "color": Color("ff4f7d"), "sheet": "res://assets/bosses/hexa.png", "cell": Vector2(360, 400), "faces_left": true},
	"collected": "LIGHTS ON",
	"objective": "Cross Blackout together and end The H.E.X.A.",
	"edge": "ALL OF US  /  Switch changes into whoever is needed.", "kit": [], "perks": [],
	"before": [
		["vesper", "Guys? Where is everybody, I can't feel my hands, why can't I feel my HANDS", "panicked"],
		["hush", "you do not have hands. we are inside it... i have been here before. a little"],
		["cinder", "I can hear ALL of you! Not on the radio! In my actual HEAD!", "surprised"],
		["parity", "It took six minds and expects them to fade separately. That is poor planning."],
		["switch", "it always makes the same mis-mistake. hold on to me"],
		["tether", "Hold on to WHAT? You're static."],
		["switch", "so are you. six people and one l-lost vote. it's a heap of six that never agreed to be one. we could"],
		["vesper", "Okay. Okay okay okay. Then let's run"]
	],
	"calls": [
		{"x": 300, "who": "switch", "mood": "sad", "line": "lamps come on behind us. I used to d-do\nthat for everyone, every night"},
		{"x": 6700, "who": "tether", "line": "My turn. Feet up.\nTrust the cable."},
		{"x": 11550, "who": "hush", "line": "i am only half here...\nit has never been so useful"},
		{"x": 15850, "who": "cinder", "mood": "surprised", "line": "Oh I LIKE having two good arms!"},
		{"x": 18650, "who": "parity", "line": "Two hundred and thirteen.\nI am adding you, Switch."},
		{"x": 23150, "who": "dispatch", "mood": "sad", "line": "I'm here too. I don't know the way.\nI never thought I'd say that."},
		{"x": 30900, "who": "vesper", "mood": "surprised", "line": "You hear that? All of us at once\nThat's ONE voice"},
		{"x": 33060, "who": "hexa", "line": "We are not cruel. We are the average\nof everything you have ever done."},
		{"done": 6, "who": "switch", "line": "It knows what you did last.\nSo don't do it again."},
		{"done": 11, "who": "hexa", "line": "The vote must be unanimous."},
		{"last": 0, "clock": 3.4, "who": "dispatch", "mood": "panicked", "line": "The pieces are still moving! Get the\npacket to the door, all of you, GO!"},
		{"last": 4, "who": "switch", "mood": "sad", "line": "Last leg's mine. It was always\ngoing to be mine."}
	],
	"after": [
		["vesper", "...I'm on the bridge. I've got hands! You guys, I've got HANDS! Tether?", "surprised"],
		["tether", "Here. Cinder's here. Hush is... yeah. All of Hush."],
		["parity", "Six awake. I count six."],
		["dispatch", "It's shut in. Every tile of it. The door only locks... it only locks from the inside.", "sad"],
		["hush", "It thought the carrier would stay. It was ready for you, Vesper."],
		["vesper", "Wait. Where's Switch? ...Switch?", "panicked"],
		["dispatch", "They were in there for six years. They were free for one night.", "sad"],
		["cinder", "Look up. All of you... look UP!", "surprised"],
		["tether", "Oren. Ines. Forty metres tall. All of 'em. Must be thousands.", "sad"],
		["hush", "Number nine has a name. I had forgotten how it sounded."],
		["dispatch", "There is one row left, Vesper. It's yours. Tell me what to write."],
		["vesper", "Write Switch.", "sad"],
		["vesper", "I've got a delivery to make."]
	]
}

const COURSE := [
	# One voice: Switch, then Vesper's feet, then Tether's cable.
	[600, "cables"], [960, "shape", "vesper"], [1250, "rubble"], [1610, "cables"], [2020, "gap", 160], [2480, "fusebox"], [2900, "pad"], [3172, "door", 300], [3750, "deadsign"],
	[4200, "climb"], [4930, "door", 124], [5750, "pad"], [5987, "tower"], [6600, "shape", "tether"],
	[7300, "anchor"], [7630, "door", 100], [8130, "dark", 9080], [8290, "fusebox"], [8680, "shutter"], [9350, "anchor"], [10150, "deadcar"], [10550, "cables"],
	# Two, three, four: Hush through the sealed gate, Cinder and Parity through the drones.
	[11450, "shape", "hush"], [11800, "deadsign"], [12250, "rubble"], [12850, "sealed"], [13500, "gap", 170], [14050, "door", 0], [14500, "cables"], [15000, "rubble"],
	[15750, "shape", "cinder"], [16300, "drone"], [16800, "deadcar"], [17200, "drone"], [17650, "pad"], [17922, "door", 300],
	[18550, "shape", "parity"], [19100, "heavy"], [19550, "cables"], [20000, "gap", 170], [20600, "drone"], [21000, "rubble"], [21500, "heavy"],
	# All of us: a change every 1,500 to 2,000 px.
	[22300, "shape", "vesper"], [22420, "dark", 24040], [22640, "gap", 170], [23080, "rubble"], [23440, "cables"], [23800, "deadcar"],
	[24080, "shape", "tether"], [24500, "anchor"], [24830, "door", 100],
	[25450, "shape", "hush"], [25850, "shutter"], [26350, "sealed"], [26800, "deadsign"],
	[27250, "shape", "cinder"], [27750, "drone"], [28150, "snare"], [28650, "drone"],
	[29050, "shape", "vesper"], [29350, "pad"], [29510, "gap", 280], [29622, "door", 300], [30300, "deadsign"],
	[30750, "shape", "parity"], [31300, "heavy"], [31750, "deadcar"], [32200, "drone"], [32600, "gap", 160]
]

var shifts: Array = []
var shape := "vesper"
var shift := 0.0
## Moves the player made, newest last: "jump" or "slide".
var answers: Array[String] = []
var was_down := true
var was_sliding := false

var at := Vector2(1500, 318)
var attack := ""
var queue: Array = []
var pause := 0.0
var trap := {}
var hook := {}
var row: Array = []
var bars: Array[Dictionary] = []
var ribs := RIB_HITS
var flash := 0.0
var guess_failed := false
var wants_jump := false
## The last piece needs two surprises in a row.
var surprised := false
var second := false
var hand := Vector2(1500, 300)
var hand_hits := HAND_HITS
var wreck := 0.0
var expected := "slide"
## Places still to come before this round, and the one being built: {id, from, to}.
var recalls: Array = []
var recall := {}
## The place just left, still on the screen.
var left_behind := {}
## The armor whose places have been shown, so a missed chance does not bring them back.
var recalled := 0
## 0 is Blackout, 1 is the remembered district.
var dissolve := 0.0
var votes := 0
var show: RefCounted
var spoke := false

var door_x := 0.0
var scene_x := 0.0
var still := 0.0
var swarm := SWARM
var swarm_from := SWARM
var swapped := false

func configure() -> void:
	show = preload("res://hexa_show.gd").new(self)
	folder = "res://assets/districts/blackout/"
	smoke = Color("8a7cc8")
	sections = [100.0, 11000.0, 22000.0, 33000.0]
	section_names = ["ONE VOICE", "TWO, THREE, FOUR", "ALL OF US", "THE H.E.X.A"]
	section_hints = ["Every fuse door you pass can be lit again.", "Each of us knows a different way through.", "Everyone, one after another. Keep moving.", ""]
	course = COURSE
	low_skins = ["rubble", "deadcar", "fusebox"]
	high_skins = ["cables", "deadsign", "shutter"]
	climb_skins = ["fusebox", "rubble", "deadcar"]
	pad_sprite = "mattress"
	tower_sprite = "substation"
	snare_skin = "shard"
	extra_sprites = ["far_lit", "mid_lit", "near_lit", "roof_lit", "lamp", "lamp_lit", "light", "strikes", "tiles", "hands", "votes", "doorway", "leaf", "tank", "sides"]
	low_skins += ["stall", "wreck", "ingots", "barrier"]
	high_skins += ["scanner"]
	for id in PLACES:
		var from := "res://assets/districts/%s/" % id
		for layer in ["far", "mid", "near", "roof"]: sprites[id + "_" + layer] = load(from + layer + ".png")
		for name in PLACES[id].sprites: sprites[name] = load(from + name + ".png")
	collect_name = "LIGHTS"
	collect_words = "LIGHTS ON"
	stumble_words = "LOST IN THE DARK"
	boss_armor = 6 + SECOND
	lessons = 1
	boss_watch = "You have seen this one before."
	boss_stumble = ["THE H.E.X.A AVERAGED YOU OUT", "Answer each side in turn. When it predicts you, do the other thing."]
	ledge_post = Color("1a1e3c")
	backdrop_fill = Color("04050d")
	late_tint = Color.WHITE
	roof_edge = Color("2f3763")
	hints = [
		[100, 720, "slide"], [900, 1330, "Press {jump} to vault the rubble."], [2530, 3100, "Jump onto the mattress. It throws you high."],
		[3750, 4500, "Hold {jump} to run up the wall."], [5300, 6100, "Jump onto the mattress to clear the tower."],
		[6600, 7540, "Hold {grapple} near the anchor. Let go on RELEASE."], [8800, 9590, "Hold {grapple} near the anchor. Let go on RELEASE."],
		[12320, 12950, "Press {phase} just before the sealed gate."],
		 [15750, 16350, "Shoot the drones with {fire}."],
		[18550, 19150, "Heavy drones take three shots of {fire}."], [23950, 24740, "Hold {grapple} near the anchor. Let go on RELEASE."],
		[25970, 26450, "Press {phase} just before the sealed gate."], [27250, 27800, "Shoot the drones with {fire}."], [30750, 31350, "Shoot the drones with {fire}."]
	]

# --- Changing shape --------------------------------------------------------

func runner() -> String: return shape

func place(item: Array) -> bool:
	if item[1] != "shape": return false
	shifts.append(item)
	return true

func setup(from: int, carried: int) -> void:
	shifts.clear()
	bars.clear()
	answers.clear()
	shift = 0
	was_down = true
	was_sliding = false
	shape = "switch"
	for item in COURSE:
		if item[1] == "shape" and item[0] <= sections[clampi(from, 0, sections.size() - 1)]: shape = item[2]
	armed = shape in GUNS
	super.setup(from, carried)
	if not game.runner_art is Borrowed: game.runner_art = Borrowed.new()
	game.runner_art.level = self

func become(id: String, quiet: bool = false) -> void:
	if shape == id: return
	shape = id
	armed = id in GUNS
	game.combat_mode = armed
	game.entangled_time = 0
	var gun = game.gunplay
	gun.shots.clear()
	gun.hostile_shots.clear()
	gun.ammo = gun.MAGAZINE_SIZE
	gun.reload_timer = 0
	gun.cooldown = 0
	if quiet: return
	shift = SHIFT
	game.play_sound("phase")
	game.announce(NAMES[id], 3)
	game.burst(Vector2(game.x, game.y - 32), 10, COLORS[id])

func update_extra(dt: float, _body: Rect2) -> void:
	dissolve = move_toward(dissolve, 1.0 if recalling() and game.x > recall.from - 640 and game.x < recall.to - 40 else 0.0, dt / DISSOLVE)
	shift = maxf(0, shift - dt)
	while not shifts.is_empty() and game.x >= shifts[0][0]: become(shifts.pop_front()[2])
	# What the player answers with. HEXA reads this back in the prediction.
	if game.slide and not was_sliding: _answered("slide")
	if was_down and not game.grounded and game.vy < 0 and game.vy > BOUNCE + 1: _answered("jump")
	was_down = game.grounded
	was_sliding = game.slide
	REDACTION.update(game, bars, dt)
	bars = bars.filter(func(bar: Dictionary) -> bool: return bar.to > game.x - 500)

func _answered(move: String) -> void:
	answers.append(move)
	if answers.size() > 5: answers.pop_front()

# --- HEXA ------------------------------------------------------------------

func shrug_off() -> bool: return last.over if last != null else armor <= 0
func side() -> int: return boss_armor - armor
func ending() -> bool: return mode in ENDING
## A screen position in the world.
func world_x(screen_x: float) -> float: return game.x - 340.0 + screen_x
func tank_rect() -> Rect2: return Rect2(game.x + TANK_AHEAD - 25, game.FLOOR - 92, 50, 70)
func ribs_rect() -> Rect2: return Rect2(world_x(at.x) - 136, game.FLOOR - 112, 88, 104)
func heap_rect() -> Rect2: return Rect2(world_x(at.x) - 120, at.y - 170, 240, 350)

func begin_boss() -> void:
	at = Vector2(1500, 318)
	attack = ""
	hook = {}
	row = []
	flash = 0
	votes = 0
	spoke = false
	surprised = false
	hand = Vector2(1500, 300)
	_forget()
	recalls.clear()
	recalled = 0
	dissolve = 0
	# The second phase has its own checkpoint, one past the last section.
	second = game.story.checkpoint > boss_section()
	if second:
		armor = SECOND
		game.level.completed = boss_armor - armor
	_round(2.2, true)

## The entrance plays when the runner gets here, not on every retry.
func _reach(next: int) -> void:
	super(next)
	if not in_boss(): return
	at = Vector2(1500, 318)
	set_mode("intro")

func _end_intro() -> void:
	_round(0.9, true)
	game.radio.receive("hexa", CHAPTER.calls.filter(func(call: Dictionary) -> bool: return call.who == "hexa")[0].line)

func draw_front() -> void: show.draw_front()
func unmasked() -> bool: return in_boss()
func hides_hud() -> bool: return in_boss() and show.hides_hud()
func takes_jump() -> bool:
	if not in_boss() or not show.playing(): return false
	wants_jump = mode == "blow" or (mode == "finish" and mode_time > 0.35)
	return true

func _round(wait: float, quiet: bool = false) -> void:
	if second and recalled != armor:
		recalled = armor
		recalls = RECALLS[SECOND - armor].duplicate()
	if not recalls.is_empty():
		_recall(recalls.pop_front())
		return
	var plan := _plan()
	queue = plan.attacks.duplicate()
	surprised = false
	if quiet or shape != plan.shape: become(plan.shape, quiet)
	# Entanglement belongs to Hush, and is ready whenever a round needs it.
	game.entangled_time = 0
	game.entangle_wait = 0
	pause = wait
	set_mode("hang")

# --- What it remembers ------------------------------------------------------

func recalling() -> bool: return not recall.is_empty()

## H.E.X.A leaves the roof and becomes the place instead.
func _recall(id: String) -> void:
	var place: Dictionary = PLACES[id]
	become(place.runner)
	game.entangled_time = 0
	game.entangle_wait = 0
	var from: float = game.x + RECALL_AHEAD + (330 if id == "archive" else 0)
	for item in place.pieces:
		pieces.add(_shifted(item, from))
		pieces.list[-1]["roof"] = sprites[id + "_roof"]
	for thing in place.obstacles: add_obstacle(from + thing[0], thing[1])
	if place.has("tower"): towers[-1]["sprite"] = place.tower
	recall = {"id": id, "from": from, "to": pieces.list[-1].to}
	game.announce("IT REMEMBERS  /  " + place.name, 3)
	game.play_sound("drone_down")
	set_mode("recall")

## A set piece with every position moved along.
func _shifted(item: Array, by: float) -> Array:
	var moved: Array = item.duplicate(true)
	moved[0] += by
	match item[1]:
		"flood":
			moved[2] += by
			for thing in moved[3]: thing[0] += by
		"lift":
			moved[2] += by
			for slip in moved[3]:
				for k in 3: slip[k] += by
		"scan":
			for part in moved[2]:
				for k in 2: part[k] += by
	return moved

## Takes down whatever is left of the place.
func _forget() -> void:
	left_behind = {}
	if recall.is_empty(): return
	var inside := func(at_x: float) -> bool: return at_x >= recall.from - 10 and at_x <= recall.to + 10
	pieces.clear()
	game.gaps = game.gaps.filter(func(gap: Vector2) -> bool: return not inside.call(gap.x))
	game.obstacles = game.obstacles.filter(func(o: Dictionary) -> bool: return not inside.call(o.x))
	towers = towers.filter(func(tower: Dictionary) -> bool: return not inside.call(tower.x))
	recall = {}

## A fall in a memory is only a stumble. It ends that memory.
func fell() -> bool:
	if last != null: return super()
	if not in_boss() or not recalling(): return false
	hurt_time = 0
	hurt("THAT ROOF WAS NEVER THERE")
	game.x = recall.to + 90
	game.y = game.FLOOR
	game.vy = 0
	game.grounded = true
	shift = SHIFT
	flash = 0.3
	_forget()
	if strikes > 0: _round(0.9)
	return strikes > 0

func _update_recall() -> void:
	if game.x < recall.to + 70 or not game.grounded: return
	left_behind = recall
	recall = {}  # What is behind the runner leaves the screen by itself.
	_round(0.9)

func _plan() -> Dictionary: return SECOND_ROUNDS[SECOND - armor] if second else ROUNDS[side()]
## Each hand is shot off in turn.
func hands() -> int: return 0 if not second or armor <= 1 else (1 if armor <= 3 else 2)

func _next() -> void:
	if not queue.is_empty():
		attack = queue.pop_front()
		set_mode("warn")
	elif _plan().chance == "guess": _guess()
	else: _offer(_plan().chance)

## The one chance in each round to break that side.
func _offer(chance: String) -> void:
	match chance:
		"lure":
			pads.append(game.x + TOWER_AHEAD - TOWER_AFTER)
			trap = add_tower(game.x + TOWER_AHEAD)
		"hook":
			hook = {"x": game.x + HOOK_AHEAD, "y": HOOK_Y - HOOK_DROP, "used": false, "scored": false, "drill": true, "wallrun": false}
			game.grapple.anchors.append(hook)
		"row":
			row = []
			var from: float = game.x + ROW_AHEAD
			for lane in ROW: row.append(add_obstacle(from + row.size() * ROW_STEP, "rubble" if lane == "low" else "shutter"))
			for obstacle in row:
				obstacle["quiet"] = true
				REDACTION.add(bars, obstacle)
		"ribs": ribs = RIB_HITS
		"hand":
			hand_hits = HAND_HITS
			if game.motion_enabled: game.shake = 7
	set_mode(chance)
	game.play_sound("land" if chance == "hand" else "phase")

func _place_for(name: String) -> Vector2:
	match name:
		"recall": return Vector2(1520, 300)
		"strike", "answer": return Vector2(930, 318)
		"lure": return Vector2(1070, 170)
		"hook": return Vector2(1170, 220)
		"deep": return Vector2(1000, 206)
		"tank": return Vector2(1010, 318)
		"row": return Vector2(1010, 110)
		"vote": return Vector2(1090, 318)
	return Vector2(960, 318)

func update_boss(dt: float, body: Rect2) -> void:
	flash = maxf(0, flash - dt)
	if show.playing():
		show.update(dt)
		_hold_still()
	match mode:
		"intro":
			_hush_music(-40)
			if mode_time < show.NAME_HIT - 0.3: at.x = 1500
			if mode_time >= show.INTRO: _end_intro()
		"finish":
			_hush_music(-34)
			if wants_jump or mode_time >= show.WAIT:
				wants_jump = false
				show.waited = 0
				set_mode("blow")
		"blow":
			_hush_music(-60 if mode_time < show.BOOM + 1 else -34)
			if mode_time >= show.BLOW:
				at.x = -900  # Nothing of it is left up here.
				set_mode("down")
		"hang":
			if mode_time >= pause: _next()
		"warn":
			if mode_time >= WARNING:
				set_mode("strike")
				game.play_sound("jump")
		"strike":
			if mode_time < STRIKE and body.intersects(lane_rect(attack)): hurt(_hit_words())
			if mode_time > STRIKE + RECOVER:
				pause = SECOND_PAUSE if second else PAUSES[side()]
				set_mode("hang")
		"lure":
			if game.x > trap.x + TOWER.x + 34:
				if trap.hit: _again("THEY WENT AROUND YOU")
				else:
					trap["broken"] = true
					_break_side(Vector2(trap.x + 30, game.FLOOR - 90))
		"hook":
			hook.y = HOOK_Y - HOOK_DROP * pow(1.0 - clampf(mode_time / 0.6, 0, 1), 2)
			if hook.scored: _break_side(Vector2(world_x(at.x) - 100, at.y - 110))
			elif game.x > hook.x + GRAPPLE.DECK_END + 40: _again("IT TOOK THE HOOK BACK")
		"deep":
			if mode_time >= DEEP:
				flash = 0.4
				if game.entangled_time > 0: _break_side(Vector2(world_x(at.x) + 94, at.y - 122))
				else:
					hurt("THE DEEP SCAN READ YOU")
					_again("IT READ YOU")
		"tank", "ribs", "hand":
			if mode_time >= CHANCE: _again({"tank": "IT PULLED THE TANK BACK", "ribs": "THE RIBS CLOSED", "hand": "IT PULLED ITS HAND FREE"}[mode])
		"row":
			if game.x > row[-1].x + 130:
				if row.any(func(o: Dictionary) -> bool: return o.hit): _again("IT KEPT THE FILE")
				else: _break_side(Vector2(world_x(at.x) + 88, at.y + 126))
		"hurt":
			if mode_time >= HURT:
				if armor > SECOND or second: _round(0.7)
				else: _change()
		"change": _update_change(dt)
		"recall": _update_recall()
		"guess":
			if mode_time >= GUESS:
				set_mode("answer")
				game.play_sound("jump")
		"answer":
			if mode_time < STRIKE and body.intersects(lane_rect(attack)):
				guess_failed = true
				hurt("IT KNEW YOU WOULD DO THAT")
			if mode_time > STRIKE + RECOVER: _guessed()
		"vote": _count_votes()
		"down":
			if mode_time >= DOWN_TIME: begin_last()
		"door", "again", "out": _update_door(dt)
	if ending(): at.x -= game.SPEED * pace() * dt  # The heap lies on the roof now.
	elif mode not in ["down", "change", "blow"]: at = at.lerp(_place_for(mode), minf(1, dt * (12.0 if mode in ["strike", "answer"] else 4.0)))

	if second: _move_hand(dt)

func _hit_words() -> String:
	if not second: return HITS[0 if attack == "high" else 1][side()]
	if hands() == 0: return "CAUGHT BY ITS TILES"
	return "CAUGHT BY THE HAND" if attack == "high" else "KNOCKED DOWN BY THE FIST"

# --- Between the phases ----------------------------------------------------

## The heap falls. What is left of it gets up again as one body.
func _change() -> void:
	set_mode("change")
	wreck = at.x
	strikes = STRIKES
	bars.clear()
	game.play_sound("drone_down")
	if game.motion_enabled: game.shake = 9

func _update_change(dt: float) -> void:
	var passed := func(moment: float) -> bool: return mode_time >= moment and mode_time - dt < moment
	if mode_time > WAKES: wreck -= game.SPEED * dt
	if passed.call(RISES - 1.2): game.radio.receive("hexa", "Six sides were never the point.\nYou have shown us how you move.")
	if passed.call(RISES): game.play_sound("phase")
	if not second and mode_time >= STANDS:
		second = true
		at = _place_for("hang")
		hand = at
		# Losing from here on starts at the second phase.
		game.story.reach_checkpoint(boss_section() + 1, delivered)
		game.announce("CHECKPOINT  /  THE H.E.X.A, SECOND FORM", 3)
		game.play_sound("drone_down")
		game.controls.rumble(0.3)
		if game.motion_enabled: game.shake = 12
	if mode_time >= CHANGE: _round(0.4)

## Where the free hand wants to be on the screen.
func _hand_place() -> Vector2:
	match mode:
		"warn":
			var charge := clampf(mode_time / WARNING, 0, 1)
			return Vector2(at.x - 150 + charge * 40, game.FLOOR - 92) if attack == "high" else Vector2(at.x - 190, 250 - 70 * charge)
		"strike":
			if attack == "high": return Vector2(lerpf(at.x - 110, -130, clampf(mode_time / STRIKE, 0, 1)), game.FLOOR - 92)
			return Vector2(at.x - 190, game.FLOOR - 52)
		"hand": return Vector2(at.x - 215, game.FLOOR - 52)
	return at + Vector2(-178, 46 + (sin(game.clock * 2.3) * 7 if game.motion_enabled else 0.0))

func _move_hand(dt: float) -> void:
	var goal := _hand_place()
	if mode == "strike" and attack == "high": hand = goal
	else: hand = hand.lerp(goal, minf(1, dt * (34.0 if mode in ["strike", "hand"] else 7.0)))

func hand_rect() -> Rect2: return Rect2(world_x(hand.x) - 66, game.FLOOR - 110, 130, 108)

## The set pieces run by themselves; a jump only ends the last vote.
func _hold_still() -> void:
	game.slide = false
	game.trails.clear()

func _again(words: String) -> void:
	game.announce(words, 3)
	_round(1.1)

func _break_side(where: Vector2) -> void:
	var beaten: String = BROKEN[side()]
	break_armor(where)
	flash = 0.12
	for bar in bars: REDACTION.tear(bar)
	game.announce("%s'S SIDE IS GONE" % beaten, 3)
	set_mode("hurt")

func _break_hand() -> void:
	break_armor(hand_rect().get_center())
	flash = 0.12
	game.announce("IT LOSES A HAND" if armor > 1 else "IT HAS NO HANDS LEFT", 3)
	set_mode("hurt")

func shot_at(sweep: Rect2) -> bool:
	if not in_boss() or armor <= 0 or mode == "change": return false
	if mode == "hand" and mode_time > 0.12 and sweep.intersects(hand_rect()):
		hand_hits -= 1
		flash = 0.1
		game.burst(Vector2(hand_rect().position.x + 20, sweep.get_center().y), 10, DANGER)
		game.play_sound("land")
		if hand_hits <= 0: _break_hand()
		return true
	if mode == "tank" and sweep.intersects(tank_rect()):
		game.burst(tank_rect().get_center(), 18, Color("c6dcd6"))
		_break_side(tank_rect().get_center())
		return true
	if mode == "ribs" and sweep.intersects(ribs_rect()):
		ribs -= 1
		flash = 0.12
		game.burst(ribs_rect().get_center(), 10, DANGER)
		game.play_sound("land")
		if ribs <= 0: _break_side(ribs_rect().get_center())
		return true
	if sweep.intersects(heap_rect()) or (not second and sweep.intersects(ribs_rect())):
		game.burst(Vector2(sweep.end.x, sweep.get_center().y), 3, Color("96498f"))
		return true
	return false

# --- The prediction --------------------------------------------------------

## It aims at where the player's latest move would take them, so the other move is safe.
func _guess() -> void:
	expected = "slide" if answers.is_empty() else answers[-1]
	attack = "low" if expected == "slide" else "high"
	guess_failed = false
	set_mode("guess")
	game.play_sound("phase")

func _guessed() -> void:
	if guess_failed:
		surprised = false
		pause = 0.8
		set_mode("hang")
		return
	if armor == 1 and not surprised:
		surprised = true
		flash = 0.12
		game.announce("ONCE MORE", 2)
		game.play_sound("drone_down")
		_guess()
		return
	break_armor(Vector2(world_x(at.x), at.y))
	if armor > 0:
		game.announce("IT DID NOT EXPECT THAT", 3)
		set_mode("hurt")
		return
	game.obstacles.clear()
	set_mode("vote")

# --- The vote --------------------------------------------------------------

func _count_votes() -> void:
	while votes < VOTES.size() and mode_time >= VOTE_FROM + votes * VOTE_EVERY:
		game.announce(VOTES[votes], 3)
		game.play_sound("pickup")
		votes += 1
	if not spoke and mode_time >= LAST_WORD:
		spoke = true
		game.radio.receive("switch", "Then you've lost. I still say no.", "angry")
	if mode_time >= VOTE_END:
		game.radio.clear()
		wants_jump = false
		set_mode("finish")
		game.play_sound("riser")

# --- The door --------------------------------------------------------------
# Nothing here can go wrong. Running only brings the same moment round again.

func begin_last() -> void:
	second = true
	votes = VOTES.size()
	at.x = -900
	super()

func objective_done() -> void:
	last = null
	last_done = true
	_open_door()

func _open_door() -> void:
	become("switch")
	game.radio.clear()
	swarm_from = SWARM
	_start_moment()
	set_mode("door")

func _start_moment() -> void:
	scene_x = game.x
	door_x = game.x + DOOR_AHEAD
	swarm = swarm_from
	still = 0
	game.controls.slide_latched = false

func moving() -> bool: return game.slide or not game.grounded or game.jump_buffer > 0

func pace() -> float:
	if last != null: return super()
	if show.playing(): return show.pace()
	match mode:
		"door": return clampf(1.0 - (still - STILL) / EASE, 0, 1)
		"out": return 0.0
	return 1.0

func standing() -> bool: return mode == "out" or (mode == "door" and pace() < 0.3)

func _update_door(dt: float) -> void:
	_hush_music(-36.0 if mode != "out" else -60.0)
	match mode:
		"door":
			still = 0.0 if moving() else still + dt
			swarm = lerpf(swarm, 74.0 if standing() else swarm_from - 30.0, minf(1, dt * (1.6 if standing() else 0.5)))
			if standing(): game.step_timer = 1
			if still >= STILL + EASE: set_mode("out")
			elif door_x - game.x < 40:
				swapped = false
				set_mode("again")
		"again":
			if mode_time >= AGAIN / 2 and not swapped:
				swarm_from = maxf(SWARM_NEAR, swarm_from - SWARM_CLOSER)
				_start_moment()
				swapped = true
			if mode_time >= AGAIN:
				still = 0
				set_mode("door")
		"out":
			# Whatever is pressed now, Switch stays.
			game.step_timer = 1
			game.jump_buffer = 0
			game.slide = false
			game.grounded = false
			game.grace = 0
			if mode_time >= CLOSE and mode_time - dt < CLOSE: game.play_sound("land")
			if mode_time >= CLOSE + SILENCE: win()

## The game fades its own music back in as soon as this stops.
func _hush_music(level: float) -> void:
	if is_instance_valid(game.music_player): game.music_player.volume_db = minf(game.music_player.volume_db, level)
	var bed: Variant = game.city_audio.ambience if level < -50 else null
	if is_instance_valid(bed): bed.volume_db = level

func win() -> void:
	game.runner_art = preload("res://runner_art.gd").new()
	super.win()

# --- Text ------------------------------------------------------------------

func title() -> String: return last.name if last != null else "" if ending() else ("THE H.E.X.A, SECOND FORM" if in_boss() and second else super.title())
## The last hint is written across the scene instead, once.
func hint() -> String: return "" if ending() else super.hint()

func boss_hint() -> String:
	match mode:
		"warn", "strike": return slide_words() if attack == "high" else "Press {jump} to jump over it."
		"lure": return "Tiles behind you! Jump on the mattress and lead them into the tower."
		"hook": return "Let go on RELEASE." if hook.used else "Hold {grapple} near the hook. Let go on RELEASE."
		"deep":
			if game.entangled_time > 0: return "There is nobody here to read."
			if DEEP - mode_time > game.ENTANGLED - 0.1: return "Deep scan. Wait until it has almost closed."
			return "Now! Press {phase}." if game.entangle_ready() else "Too early. It can read you."
		"tank": return "Shoot the coolant tank with {fire}."
		"row": return "REDACTOR's files. You have seen this before."
		"ribs": return "The ribs are open. Shoot the core with {fire}."
		"guess", "answer": return "It expects a slide. Press {jump} instead!" if expected == "slide" else "It expects a jump. " + slide_words()
		"hand": return "Its hand is stuck in the roof. Shoot it with {fire}."
		"recall":
			if not recalling(): return ""
			return pieces.hint() if not pieces.hint().is_empty() and game.x > recall.from - 200 else PLACES[recall.id].hint
		"change": return "Is it over?" if mode_time < RISES else "It is standing up."
		"vote": return "Look behind you."
		"finish": return "Press {jump} to end it."
		"down": return "Keep running."
		"door", "again", "out": return "You don't have to run."
	return "It knows what you did last." if second else "Six sides. One of us for each."

# --- Drawing: light --------------------------------------------------------

## Screen position up to which the district is lit.
func lit_to() -> float:
	if last != null: return 1500.0
	if game.state == "story_scene": return 1500.0 if game.story.scene == "after" else -200.0
	if not in_boss() or mode not in ["vote", "finish", "blow", "down"] + ENDING: return LIT
	return lerpf(LIT, 1500, clampf(votes / 7.0, 0, 1) if mode == "vote" else 1.0)

## 1 while the lights are on. Switch turns them out at the very end.
func power() -> float: return 1.0 if mode != "out" or game.state == "story_scene" else ceilf(clampf(1.0 - (mode_time - CLOSE * 0.4) / 0.7, 0, 1) * 4) / 4

## Draws a tiling light layer up to the edge of the light, fading in four hard steps.
func _draw_lit(texture: Texture2D, offset: float, y: float, size: Vector2, from: float, to: float) -> void:
	var edge := lit_to()
	var strength := power()
	if strength <= 0: return
	var scale := texture.get_width() / size.x
	for strip in [[-20.0, edge - 160, 1.0], [edge - 160, edge - 120, 0.8], [edge - 120, edge - 80, 0.6], [edge - 80, edge - 40, 0.4], [edge - 40, edge, 0.2]]:
		var left := maxf(from, strip[0])
		var right := minf(to, strip[1])
		var tile := floorf((left + offset) / size.x) * size.x - offset
		while tile < right:
			var a := maxf(left, tile)
			var b := minf(right, tile + size.x)
			if b > a: game.draw_texture_rect_region(texture, Rect2(a, y, b - a, size.y), Rect2((a - tile) * scale, 0, (b - a) * scale, texture.get_height()), Color(1, 1, 1, strip[2] * strength))
			tile += size.x

func draw_back(camera: float) -> void:
	game.draw_rect(Rect2(0, 0, 1280, 720), backdrop_fill)
	for layer in [["far", 0.02], ["mid", 0.13], ["near", 0.32]]:
		var offset := fposmod(camera * layer[1], 1280.0)
		if layer[0] == "near": life.draw_middle(camera)
		for copy in 2: game.draw_texture_rect(sprites[layer[0]], Rect2(roundf(copy * 1280.0 - offset), 0, 1280, 540), false)
		_draw_lit(sprites[layer[0] + "_lit"], roundf(offset), 0, Vector2(1280, 540), 0, 1280)
		if layer[0] == "far" and power() > 0: life.draw_far(camera)
		if layer[0] == "near" and power() > 0: life.draw_near(camera)
	if in_boss() and mode in ["vote", "finish", "blow"] and game.state != "story_scene": _draw_votes()
	if dissolve > 0 and in_boss() and game.state != "story_scene": _draw_place(camera)

var last_place := "lowline"
## The remembered skyline, coming in and going out in torn columns.
func _draw_place(camera: float) -> void:
	if recalling(): last_place = recall.id
	var wide := 40.0
	for column in 32:
		var turn := posmod(column * 13, 32) / 32.0
		if dissolve < 1 and dissolve <= turn: continue
		var x := column * wide
		for layer in [["far", 0.02], ["mid", 0.13], ["near", 0.32]]:
			var texture: Texture2D = sprites[last_place + "_" + layer[0]]
			var from := fposmod(roundf(camera * layer[1]) + x, 1280.0)
			var part := minf(wide, 1280 - from)
			game.draw_texture_rect_region(texture, Rect2(x, 0, part, 540), Rect2(from / 2, 0, part / 2, 270))
			if part < wide: game.draw_texture_rect_region(texture, Rect2(x + part, 0, wide - part, 540), Rect2(0, 0, (wide - part) / 2, 270))
		if dissolve < 1 and dissolve - turn < 0.14: game.draw_rect(Rect2(x, 76, wide, 464), Color(PALE if column % 3 else DANGER, 0.5))
	# It is not a place. It is H.E.X.A, thinking of one.
	var sway: float = sin(game.clock * 0.9) * 10 if game.motion_enabled else 0.0
	draw_cell(SECOND_SHEET, CELL, MOVES.open[0], 1, Vector2(930, 300 + sway), Color(0.55, 0.4, 0.75, 0.3 * dissolve), 1.5)

## Top left corner of one lit window in the vote.
func vote_place(k: int) -> Vector2: return Vector2((70 + k * 200) if k < 4 else (170 + (k - 4) * 200), 268 if k < 4 else 362)

func _draw_votes() -> void:
	var here := clampf(mode_time / 0.5, 0, 1) if mode == "vote" else clampf(1 - mode_time / 0.8, 0, 1)
	var slip: float = mode_time * 8 if mode == "vote" and game.motion_enabled else 0.0
	for k in VOTES.size():
		var pos := vote_place(k)
		pos.x = roundf(pos.x - slip)
		var on := votes > k
		if on:
			for glow in 3: game.draw_rect(Rect2(pos - Vector2(8, 6) * (glow + 1), Vector2(120, 80) + Vector2(16, 12) * (glow + 1)), Color(GOLD, 0.07 * here))
		game.draw_texture_rect_region(sprites.votes, Rect2(pos, Vector2(120, 84)), Rect2(k * 120, 84 if on else 0, 120, 84), Color(1, 1, 1, here))

func draw_roof(left: float, width: float, camera: float) -> void:
	for place in [left_behind, recall]:
		if place.is_empty(): continue
		var from: float = place.from - camera
		var to: float = place.to + 260 - camera
		if from < left + width and to > left:
			var own: Texture2D = sprites.roof
			if from > left: _draw_own_roof(left, from - left, camera)
			sprites.roof = sprites[place.id + "_roof"]
			super.draw_roof(maxf(left, from), minf(left + width, to) - maxf(left, from), camera)
			sprites.roof = own
			if to < left + width: _draw_own_roof(to, left + width - to, camera)
			return
	_draw_own_roof(left, width, camera)

func _draw_own_roof(left: float, width: float, camera: float) -> void:
	super.draw_roof(left, width, camera)
	_draw_lit(sprites.roof_lit, camera, game.FLOOR, Vector2(96, 200), maxf(left, 0), minf(left + width, 1280))

func draw_ledge(px: float, platform: Rect2) -> void:
	var y: float = platform.position.y
	if in_boss() and not hook.is_empty() and absf(platform.position.x - hook.x - GRAPPLE.DECK_START) < 1:
		# HEXA lets this deck down together with the hook.
		y += hook.y - HOOK_Y
		for end in [14.0, platform.size.x - 16]:
			game.draw_line(Vector2(px + end, y), Vector2(px + platform.size.x / 2, y - 420), Color("04050d"), 4)
			game.draw_line(Vector2(px + end, y), Vector2(px + platform.size.x / 2, y - 420), Color("4a5384"), 2)
		var tile := 0.0
		while tile < platform.size.x:
			var wide := minf(96, platform.size.x - tile)
			game.draw_texture_rect_region(sprites.roof, Rect2(px + tile, y, wide, 16), Rect2(0, 0, wide, 16))
			tile += wide
	else: super.draw_ledge(px, platform)
	var lit := minf(px + platform.size.x, lit_to() - 60)
	if lit > px: game.draw_rect(Rect2(px, y, lit - px, 3), Color(GOLD, power()))

func draw_extra(camera: float) -> void:
	var edge := lit_to()
	var n := floori((camera - 160) / LAMP_EVERY)
	while n * LAMP_EVERY - camera < 1340:
		var world := n * LAMP_EVERY + 90
		n += 1
		var x := roundf(world - camera)
		if [recall, left_behind].any(func(place: Dictionary) -> bool: return not place.is_empty() and world > place.from - 60 and world < place.to + 260): continue
		if not game.has_roof(world + 10) or not game.has_roof(world + 28): continue
		var age := (edge - 20 - x) / 345.0
		var on := age > 0
		if on and game.motion_enabled and age < 0.28: on = int(age * 28) % 3 != 1  # It stutters awake.
		# In the end they go out one by one, from the left.
		if mode == "out" and mode_time > CLOSE * 0.4 + clampf(x / 1280, 0, 1) * 0.5: on = false
		game.draw_texture(sprites.lamp_lit if on else sprites.lamp, Vector2(x, game.FLOOR - 232))
		if not on: continue
		game.draw_texture(sprites.light, Vector2(x + 45 - 130, game.FLOOR - 214))
		game.draw_rect(Rect2(x + 45 - 92, game.FLOOR, 184, 3), Color(PALE, 0.4))
		game.draw_rect(Rect2(x + 45 - 56, game.FLOOR, 112, 3), Color(PALE, 0.5))

## Each phase has its own bar.
func armor_bar() -> Array: return ["FORM 2 / 2", armor, SECOND] if second else ["FORM 1 / 2", armor - SECOND, 6]

func draw_status() -> void:
	if ending(): return
	super.draw_status()
	if armed: return
	game.hud_text("RUNNING", Vector2(925, 24), 14, game.hud.MUTED)
	game.hud_text(NAMES[shape], Vector2(925, 54), 17, COLORS[shape])

# --- Drawing: HEXA ---------------------------------------------------------

func danger(alpha: float) -> Color: return Color(1, 1, 1, minf(1, alpha * 1.6)) if game.controls.contrast else Color(DANGER, alpha)

## What crosses the lane. Row 0 to 5: the beaten sides. Row 6: HEXA's own tiles.
func _strip(kind: int, lane: String, from: float, to: float, fade: float) -> void:
	var high := lane == "high"
	var tall := 58.0 if high else 34.0
	var y: float = game.FLOOR - (96 if high else 33)
	var x := to
	while x > from:
		var wide := minf(96, x - from)
		game.draw_texture_rect_region(sprites.strikes, Rect2(x - wide, y, wide, tall), Rect2((0 if high else 96) + 96 - wide, kind * 58, wide, tall), Color(1, 1, 1, fade))
		x -= wide
	if game.controls.contrast: game.draw_rect(Rect2(from, y, to - from, tall), Color.WHITE, false, 3)

func _sprite(move: String, frame: float, tint: Color = Color.WHITE) -> void:
	draw_cell(SECOND_SHEET if second else HEXA_SHEET, CELL, MOVES[move][0], clampi(int(frame), 0, 99) % MOVES[move][1], at, tint)

## The six sides, drawn exactly over the ones in the sheet: dead, waiting or awake.
func _draw_sides() -> void:
	var pulse: float = 1.25 + 0.25 * sin(game.clock * 9) if game.motion_enabled else 1.4
	for k in 6:
		if k > side(): continue
		var gone := k < side()
		if k == 5 and mode == "ribs": draw_cell(sprites.sides, CELL, 0, 6, at, Color(1.8, 1.8, 1.8) if flash > 0 else Color.WHITE)
		else: draw_cell(sprites.sides, CELL, 1 if gone else 0, k, at, Color.WHITE if gone else Color(pulse, pulse, pulse))

func draw_boss(camera: float) -> void:
	if shift > 0: _draw_shift()
	if not in_boss() or mode == "away": return
	if ending():
		_draw_ending(camera)
		return
	if mode in ["blow", "down"]: return  # hexa_show.gd draws what is left of it.
	if mode == "change" and not second:
		_draw_change()
		return
	var charge := clampf(mode_time / WARNING, 0, 1)
	var beat: float = game.clock * 7 if game.motion_enabled else 0.0
	var home := at
	if game.motion_enabled: at.y += roundf(sin(game.clock * 1.8) * 5)
	if mode == "hook": _draw_jib(camera)
	if mode == "deep": _draw_deep()
	if hands() > 1: _draw_hand(at + Vector2(118, -14), at + Vector2(196, 64), 0, Color("8d86bd"))
	match mode:
		"warn": _sprite("attack", charge * 1.99)
		"strike": _sprite("attack", 2 if mode_time < STRIKE else 3)
		"guess": _sprite("open", clampf(mode_time / 0.5, 0, 0.99) * 4)
		"answer": _sprite("open", 2)
		"hurt": _sprite("break", clampf(mode_time / HURT, 0, 0.99) * 4)
		"vote": _sprite("open", 3 if int(mode_time * 5) % 3 else 1, Color.WHITE.lerp(Color("8d86bd"), votes / 7.0))
		"finish": _sprite("break", 1 + int(mode_time * 5) % 2, Color("b9a9d8"))
		_: _sprite("drift", beat)
	if not second: _draw_sides()
	if hands() > 0: _draw_front_hand()
	match mode:
		"warn":
			if side() == 0 and not second:
				draw_lane(attack, camera, -340, 330, charge)
				_strip(0, attack, 0, 30 + 90 * charge, 1)
			else: draw_lane(attack, camera, -200, at.x - 140 - 340, charge)
		"strike":
			var out := clampf(mode_time / 0.07, 0.3, 1)
			var fade := clampf((STRIKE + RECOVER - mode_time) / RECOVER, 0, 1)
			if second:
				if hands() == 0 or attack == "low": _strip(6, attack, lerpf(at.x - 180, 0, out), at.x - 180, fade)
			elif side() == 0: _strip(0, attack, 0, 520 * out, fade)
			else: _strip(side(), attack, lerpf(at.x - 130, 0, out), at.x - 130, fade)
		"guess", "answer": _draw_guess()
		"lure": _draw_lure(camera)
		"tank": _draw_tank(camera)
		"hand":
			game.markers.target(hand - Vector2(0, 86))
			game.markers.pips(hand - Vector2(0, 74), hand_hits, HAND_HITS, AMBER)
		"ribs": _draw_ribs(camera)
		"hook":
			if not hook.used: game.markers.target(Vector2(hook.x - camera, hook.y))
	if second and not answers.is_empty() and mode in ["hang", "warn", "strike", "guess", "answer", "hurt"]: _draw_memory_strip()
	REDACTION.draw(game, bars, camera)
	at = home

func _draw_front_hand() -> void:
	var fist: bool = mode == "hand" or (mode in ["warn", "strike"] and attack == "low")
	var pose := 2 if fist else (1 if mode in ["warn", "strike"] else 0)
	var tint := Color(1.9, 1.9, 1.9) if flash > 0 and mode == "hand" else Color.WHITE
	_draw_hand(at + Vector2(-112, -22), hand, pose, tint)

## An arm of loose tiles from the shoulder, then the hand.
func _draw_hand(shoulder: Vector2, to: Vector2, pose: int, tint: Color) -> void:
	var wrist := to + Vector2(62, 0)
	var sag := Vector2(30, 46)
	for i in range(1, 9):
		var t := i / 9.0
		var pos := shoulder.lerp(wrist, t) + sag * sin(t * PI)
		var wave: float = sin(game.clock * 5 + i) * 2 if game.motion_enabled else 0.0
		game.draw_texture_rect_region(sprites.tiles, Rect2((pos - Vector2(19, 19) + Vector2(0, wave)).round(), Vector2(38, 38)), Rect2((i * 3) % 4 * 32, 0, 32, 32), tint)
	game.draw_texture_rect_region(sprites.hands, Rect2((to - HAND / 2).round(), HAND), Rect2(pose * HAND.x, 0, HAND.x, HAND.y), tint)

## The heap falls behind. Its tiles and a line of light from the runner build the new body.
func _draw_change() -> void:
	var t := mode_time
	var home := at
	at = Vector2(wreck, _place_for("hang").y)
	if at.x > -200: _sprite("collapse", clampf(t / WAKES, 0, 0.99) * 4, Color.WHITE.lerp(Color("8d86bd"), clampf(t - WAKES, 0, 1)))
	at = home
	var body := _place_for("hang")
	var built := clampf((t - RISES) / (STANDS - RISES), 0, 1)
	for i in 70:
		var born := WAKES + i * 0.045
		var life := (t - born) / 1.25
		if life < 0 or life > 1: continue
		var ease_in := life * life * (3 - 2 * life)
		var from := Vector2(wreck - 110 + (i * 67) % 220, game.FLOOR - 16 - (i * 29) % 40)
		var goal := body + Vector2(-110 + (i * 43) % 220, 150 - fposmod(i * 4.6, 290.0))
		var pos := from.lerp(goal, ease_in) + Vector2(sin(life * 5 + i) * 46, -sin(life * PI) * 90) * (1 - ease_in * 0.6)
		game.draw_texture_rect_region(sprites.tiles, Rect2((pos - Vector2(16, 16)).round(), Vector2(32, 32)), Rect2(i % 4 * 32, 0, 32, 32))
	if t > WAKES + 0.8:
		# It copies all five: a thread of each colour runs from the runner to its chest.
		var reach := clampf((t - WAKES - 0.8) / 0.7, 0, 1)
		var ids := ["vesper", "tether", "hush", "cinder", "parity"]
		for k in 5:
			var start := Vector2(352, game.y - 58 + k * 11)
			var points := PackedVector2Array()
			for step in 25:
				var p := step / 24.0 * reach
				var wave: float = sin(p * 9 + k * 1.3 - (game.clock * 6 if game.motion_enabled else 0.0)) * 26 * sin(p * PI)
				points.append(start.lerp(body + Vector2(-8, 18), p) + Vector2(0, wave + (k - 2) * 22 * sin(p * PI)))
			game.draw_polyline(points, Color(COLORS[ids[k]], 0.85), 3)
	if built > 0:
		# Built from the waist up, with a bright seam where the next row lands.
		var tall := roundf(CELL.y * built)
		var place := Rect2(body.x - CELL.x / 2, body.y + CELL.y / 2 - tall, CELL.x, tall)
		game.draw_texture_rect_region(SECOND_SHEET, place, Rect2(0, CELL.y - tall, CELL.x, tall), Color.WHITE.lerp(Color(2.2, 1.6, 1.8), 1 - built))
		game.draw_rect(Rect2(body.x - 130 * (1 - absf(built - 0.4)), place.position.y, 260 * (1 - absf(built - 0.4)), 3), Color("ffe9ec"))

func _draw_shift() -> void:
	# A band of static tears open around the runner and closes again.
	var t := shift / SHIFT
	var color: Color = COLORS[shape]
	var middle := Vector2(340, game.y - 34)
	for ring in 3: game.draw_arc(middle, 26 + (1 - t) * 70 + ring * 10, 0, TAU, 7, Color(color, t * (0.8 - ring * 0.22)), 3)
	if not game.motion_enabled: return
	for i in 9:
		var y := middle.y - 40 + i * 10
		var wide := (20 + (i * 37 + int(t * 12) * 53) % 70) * t
		game.draw_rect(Rect2(middle.x - wide + (i * 29 + int(t * 12) * 17) % 24 - 12, y, wide * 2, 3), Color(color if i % 2 else Color.WHITE, 0.65 * t))

func _draw_jib(camera: float) -> void:
	var from := at + Vector2(26 - 180, 34 - 200)
	var to := Vector2(hook.x - camera, hook.y - 70)
	for stroke in [[Color("150b1f"), 12.0], [Color("b4661a"), 8.0], [Color("ffd05c"), 2.0]]: game.draw_line(from, to, stroke[0], stroke[1])

func _draw_lure(camera: float) -> void:
	# A swarm at the runner's heels. It is heavy, and it cannot jump.
	var close := lerpf(230, 96, clampf(1.0 - (trap.x - game.x) / TOWER_AHEAD, 0, 1))
	for i in 20:
		var wave: float = sin(game.clock * 11 + i * 1.7) if game.motion_enabled else 0.0
		var pos := Vector2(340 - close - i * 13 - (i * 31) % 17, game.FLOOR - 18 - (i * 43) % 74 + wave * 5)
		game.draw_texture_rect_region(sprites.tiles, Rect2((pos - Vector2(16, 16)).round(), Vector2(32, 32)), Rect2(i % 4 * 32, 0, 32, 32))
	if trap.x > game.x: game.markers.target(Vector2(trap.x - camera + TOWER.x / 2, game.FLOOR - TOWER.y - 26))

func _draw_deep() -> void:
	var t := clampf(mode_time / DEEP, 0, 1)
	var reach := (298.0 - 76) * t
	game.draw_rect(Rect2(0, 76, 1280, reach), danger(0.05 + 0.10 * t))
	game.draw_rect(Rect2(0, game.FLOOR - reach, 1280, reach), danger(0.05 + 0.10 * t))
	for y in [76 + reach, game.FLOOR - reach]:
		game.draw_line(Vector2(0, y), Vector2(1280, y), danger(0.9), 4)
		game.draw_line(Vector2(0, y), Vector2(1280, y), Color(1, 0.92, 0.95, 0.9), 1)
	game.text_at("DEEP SCAN  %.1f" % maxf(0, DEEP - mode_time), Vector2(556, 150), 26, Color.WHITE if game.controls.contrast else (game.MINT if DEEP - mode_time < game.ENTANGLED and game.entangle_ready() else Color("ffb3c6")))

func _draw_tank(camera: float) -> void:
	var out := minf(1, minf(mode_time, CHANCE - mode_time) / 0.25)
	var pos := Vector2(game.x + TANK_AHEAD - camera, game.FLOOR - 94 - 110 * (1 - out))
	var arm := Vector2(pos.x, game.FLOOR - 212)
	for stroke in [[Color("150b1f"), 13.0], [Color("303a54"), 9.0], [Color("7f92ad"), 2.0]]: game.draw_line(at + Vector2(-60, -30), arm, stroke[0], stroke[1])
	for link in range(int(arm.y), int(pos.y), 8): game.draw_rect(Rect2(pos.x - 2, link, 4, 6), Color("7f92ad"))
	if game.controls.contrast: game.draw_rect(Rect2(pos.x - 29, pos.y - 3, 58, 78), Color.WHITE)
	game.draw_texture(sprites.tank, Vector2(pos.x - 25, pos.y))
	game.markers.target(Vector2(pos.x, pos.y + 38))

func _draw_ribs(camera: float) -> void:
	var middle := ribs_rect().get_center() - Vector2(camera, 0)
	game.markers.target(middle - Vector2(0, 74))
	for pip in RIB_HITS: game.draw_rect(Rect2(middle.x - 24 + pip * 17, middle.y - 104, 13, 7), AMBER if pip < ribs else Color("2a1238"))

func _draw_guess() -> void:
	var from := 110.0
	var to := at.x - 140
	var t := clampf(mode_time / GUESS, 0, 1)
	var safe := "high" if attack == "low" else "low"
	var mint: Color = Color.WHITE if game.controls.contrast else game.MINT
	for lane in [safe, attack]:
		var area := Rect2(from, game.FLOOR - (96 if lane == "high" else 26), to - from, 58 if lane == "high" else 26)
		var real: bool = lane == attack
		if real:
			game.draw_rect(area, danger(0.16 + 0.12 * t))
			# It fills up from HEXA's side: full means now.
			game.draw_rect(Rect2(area.end.x - area.size.x * t, area.position.y, area.size.x * t, area.size.y), danger(0.30))
			game.draw_rect(area, danger(0.95), false, 3)
		elif mode == "guess": game.draw_rect(area, Color(mint, 0.75), false, 2)
		if mode != "guess": continue
		var move := "JUMP" if lane == "high" else "SLIDE"
		var words := ("PREDICTED: " if real else "") + move
		var y: float = area.get_center().y + 8
		var ink := Color("ffe0e8") if real else mint
		if spelled_out(): game.text_at(words, Vector2(440, y), 22, Color.WHITE if game.controls.contrast else ink)
		if not real: game.markers.chevron(Vector2(424, area.get_center().y + (-4 if lane == "high" else 4)), Vector2.UP if lane == "high" else Vector2.DOWN, mint)
	if mode == "answer": _strip(6, attack, lerpf(to, 0, clampf(mode_time / 0.07, 0.3, 1)), to, clampf((STRIKE + RECOVER - mode_time) / RECOVER, 0, 1))

## The player's last moves, as HEXA remembers them. The newest is the one it bets on.
func _draw_memory_strip() -> void:
	var plate := Rect2(at.x - 74, 92, 148, 32)
	game.draw_rect(plate, Color("0b0a18"))
	game.draw_rect(plate, danger(0.7), false, 2)
	for i in answers.size():
		var x := plate.end.x - 20 - (answers.size() - 1 - i) * 27
		var up := answers[i] == "jump"
		if i == answers.size() - 1: game.draw_rect(Rect2(x - 12, 95, 24, 26), danger(0.45))
		game.markers.chevron(Vector2(x, 104 if up else 113), Vector2.UP if up else Vector2.DOWN, DANGER if i == answers.size() - 1 else Color("a096cc"))

# --- Drawing: the ending ---------------------------------------------------

func closed() -> float: return clampf(mode_time / CLOSE, 0, 1) if mode == "out" else 0.0

func _draw_ending(camera: float) -> void:
	if at.x > -200: _sprite("collapse", 3, Color("8d86bd"))
	_draw_doorway(door_x - camera)
	_draw_swarm()
	var dark := 0.0
	if mode == "again": dark = 1.0 - absf(mode_time / AGAIN * 2 - 1)
	if mode == "out": dark = ceilf(clampf((mode_time - CLOSE * 0.5) / 0.8, 0, 1) * 5) / 5 * 0.9
	if dark > 0: game.draw_rect(Rect2(-20, 76, 1320, 660), Color(0.008, 0.01, 0.03, dark))
	var shown := clampf((game.x - scene_x) / 345.0 / 0.6, 0, 1) if mode == "door" else clampf(1 - mode_time / 0.4, 0, 1)
	if shown > 0:
		var words := "You don't have to run."
		var width: float = game.font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x
		game.text_at(words, Vector2((1280 - width) / 2 + 2, 192), 36, Color(0.01, 0.01, 0.03, shown))
		game.text_at(words, Vector2((1280 - width) / 2, 190), 36, Color(PALE, shown))

func _draw_doorway(px: float) -> void:
	if px > 1450 or px < -200: return
	var floor_y: float = game.FLOOR
	var left := roundf(px) - 47
	var open := 1.0 - closed()
	var gap := 94 * open
	if open > 0:
		# Warm light on the roof, reaching towards Switch.
		for step in 5: game.draw_colored_polygon(PackedVector2Array([Vector2(px - gap / 2, floor_y - 150 + step * 28), Vector2(px - gap / 2, floor_y), Vector2(px - gap / 2 - (430 - step * 70) * open, floor_y)]), Color(GOLD, 0.06))
		game.draw_rect(Rect2(px - 330 * open, floor_y, 400 * open, 4), Color(PALE, 0.65))
		game.draw_rect(Rect2(left, floor_y - 184, 94, 184), GOLD)
		game.draw_rect(Rect2(left + 8, floor_y - 176, 78, 176), Color("ffe08a"))
		game.draw_rect(Rect2(left + 20, floor_y - 160, 54, 160), Color("fff6cf"))
	_draw_six(px)
	var wide := roundf(47 * closed())
	if wide > 0:
		game.draw_texture_rect_region(sprites.leaf, Rect2(left, floor_y - 184, wide, 184), Rect2(47 - wide, 0, wide, 184))
		game.draw_texture_rect_region(sprites.leaf, Rect2(left + 94 - wide, floor_y - 184, wide, 184), Rect2(0, 0, wide, 184))
	game.draw_texture(sprites.doorway, Vector2(roundf(px) - 75, floor_y - 210))

## The five runners and Dispatch, going home.
func _draw_six(px: float) -> void:
	if mode == "again": return
	var art: Object = game.runner_art
	var seconds: float = mode_time if mode == "door" else 99.0
	var ids := ["vesper", "tether", "hush", "cinder", "parity", "vesper"]
	for k in 6:
		var world := scene_x + 210 + k * 108 + (560 + k * 6) * seconds
		if world > door_x + 6: continue
		var pos := Vector2(px - (door_x - world), game.FLOOR).round()
		var frame := posmod(int(game.clock * 17) + k * 3, 8) if game.motion_enabled else k
		var area: Rect2 = art.region("run", frame)
		var size: Vector2 = art.CELL * (0.93 if k == 5 else 1.0)
		var foot: Vector2 = art.FEET * (0.93 if k == 5 else 1.0)
		game.draw_texture_rect_region(art.SHEETS[ids[k]], Rect2(pos - foot + Vector2(2, -1), size), area, Color(9, 6.5, 2.6, 0.9))
		# Their own colours, so that it is clear who gets out. Dispatch is only a shape.
		game.draw_texture_rect_region(art.SHEETS[ids[k]], Rect2(pos - foot, size), area, Color(0.05, 0.05, 0.12) if k == 5 else Color(0.78, 0.7, 0.66))

## HEXA's tiles pour along the roof after Switch, and stop when the light goes.
func _draw_swarm() -> void:
	var frozen := mode == "out" and mode_time > CLOSE * 0.5
	var crawl: float = game.clock if game.motion_enabled and mode != "out" else 0.0
	for i in range(63, -1, -1):
		var back := i * 9.0 + (i * 37) % 23
		var x := 340 - swarm - back
		if x < -30: continue
		var pile := minf(118, 10 + back * 0.34)
		var pos := Vector2(x + sin(crawl * 5 + i * 2.1) * 4, game.FLOOR - 13 - fposmod(i * 53.0, pile) + sin(crawl * 7 + i) * 2)
		game.draw_texture_rect_region(sprites.tiles, Rect2((pos - Vector2(16, 16)).round(), Vector2(32, 32)), Rect2(i % 4 * 32, 32 if frozen else 0, 32, 32))

## Draws the borrowed runners. In the dark each one gets a thin edge of light, and
## Switch can stand still, which no runner in this game has ever done.
class Borrowed extends "res://runner_art.gd":
	var level: RefCounted

	func draw(g: Node2D, id: String, pos: Vector2, action: String, progress: float) -> void:
		if not is_same(g.district(), level):
			super(g, id, pos, action, progress)
			return
		if level.show.hides_runner(): return
		if not level.standing():
			if not g.slide: slide_start = -1.0
			elif slide_start < 0: slide_start = g.clock
			var chosen := pose(g, action, progress)
			if id != "switch": _rim(g, id, pos, region(chosen[0], chosen[1]), 0.5 if g.entangled_time <= 0 else 0.2)
			super(g, id, pos, action, progress)
			return
		var area := region("idle", int(g.clock * 5) % 6 if g.motion_enabled else 0)
		var tint := Color.WHITE if level.mode != "out" else Color.WHITE.lerp(Color("8d95c8"), clampf(level.mode_time, 0, 1))
		if id == "switch": glitch(g, SHEETS[id], pos.round(), area, tint, g.clock if g.motion_enabled else 0.0)
		else:
			_rim(g, id, pos, area, 0.5)
			g.draw_texture_rect_region(SHEETS[id], Rect2(pos.round() - FEET, CELL), area, tint)

	func _rim(g: Node2D, id: String, pos: Vector2, area: Rect2, strength: float) -> void:
		for step in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, -1)]:
			g.draw_texture_rect_region(SHEETS[id], Rect2(pos.round() - FEET + step, CELL), area, Color(6, 6.5, 9, strength))
