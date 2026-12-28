extends "res://global/story/district.gd"
## District three: Signal Ward. Scan beams walk towards the runner and stop just
## above the roof. The REGISTRAR sends back whatever Hush did when it looked,
## and breaks when its deep scan finds nobody there.

const REGISTRAR_SHEET := preload("res://c1/assets/bosses/registrar.png")
const CELL := Vector2(240, 300)
const MOVES := {"hover": [0, 6], "scan": [1, 4], "stamp": [2, 4], "glitch": [3, 4], "down": [4, 6]}
const PALE := Color("e7daff")
const LILAC := Color("896acb")

# --- Sweepers. A beam's place depends only on how far the runner has come, so
# it always meets the runner at the x written in the course.
const WALK := 0.2
const BEAM_WIDTH := 20.0
const BEAM_GAP := 48.0
const BEAM_NOTICE := 1080.0

# --- The sealed gate. The base rules see two obstacles; the picture is one, from SEAL_LEFT of the first.
const SEAL := Vector2(134, 400)
const SEAL_LEFT := 20.0
const SEAL_DOWN := 4.0
## The opening, in pixels of the picture, and how high the bolts sit above the roof.
const OPENING := Rect2(28, 98, 78, 290)
const BOLTS := [44.0, 134.0, 224.0]
const REACTION := 1.5

# --- The fight ---
const AHEAD := 620.0
const SCAN := 0.9
## The scan line stops on its way down and goes on: the flash only comes when it is at the roof.
const SCAN_STALL := 1.45
const COPY_FROM := 540.0
const STAMP := 0.3
## Rows of a copy that are printed, and rows left out after them.
const COPY_LINES := 6
const COPY_GAP := 2
const BACKING := Color("0c0b16")
const DEEP := 3.6
## It keeps scanning until Hush has had a fair chance to be ready again.
const DEEP_READY := 1.4
const FLASH := 0.25
## One round per piece of armor. pictures: exchanges before the end. Each is one of kinds:
##   one     a picture, and its copy
##   two     two pictures, and their copies, later also the last one first
##   carbon  one picture on carbon paper: its copy, then the opposite one
## end: the deep scan, or the record. every: seconds between two copies.
const ROUNDS := [
	{"pictures": 2, "kinds": ["one"], "end": ["deep"], "speeds": [150.0], "every": 1.15},
	{"pictures": 1, "kinds": ["two", "carbon"], "end": ["record"], "speeds": [150.0, 180.0], "every": 1.1, "pages": 2, "page": 2.05, "copy": 150.0},
	{"pictures": 2, "kinds": ["two", "carbon", "one"], "end": ["deep", "record"], "speeds": [170.0, 230.0], "every": 1.0, "pages": 3, "page": 1.95, "copy": 190.0},
	{"pictures": 2, "kinds": ["two", "carbon", "one"], "end": ["record"], "speeds": [200.0, 260.0], "every": 0.92, "pages": 3, "page": 1.85, "copy": 230.0}
]
# The record. A sealed gate with pages in it. Each page shows a pose, and is only filled by a picture
# of Hush in that pose. Whatever was taken comes back as a copy, right or wrong. The last entry has
# no picture: the gate asks for a name, and only nobody gets through.
const HOLD := 400.0
const RECORD_FROM := 1060.0
const RECORD_IN := 0.9
const FIRST_PAGE := 1.8
const TEAR := 0.35
## Pages in the gate, in pixels of its picture.
const PAGE_SIZE := Vector2(82, 66)
const PAGE_TOPS := [104.0, 172.0, 240.0]
const RECORD_READY := 6.5
const FILLER := 1.5
## The defeat, moment by moment.
const FALL := {"raise": 0.55, "stamp": 0.95, "dead": 1.2, "drop": 1.8, "land": 2.25, "paper": 3.3, "end": 4.3}

const CHAPTER := {
	"id": "signal_ward", "district": 2, "title": "SIGNAL WARD", "runner": "hush", "play": "district", "script": "res://c1/districts/signal_ward.gd",
	"boss": {"id": "registrar", "name": "REGISTRAR", "color": Color("d9ccff"), "sheet": "res://c1/assets/bosses/registrar.png", "cell": Vector2(240, 300), "faces_left": true},
	"collected": "NAMES RECOVERED",
	"objective": "Recover the names in Signal Ward and show the REGISTRAR a blank row.",
	"edge": "ENTANGLEMENT  /  Hush can phase through solid things for 2 seconds.", "kit": [], "perks": [],
	"before": [
		["dispatch", "Hush, I need you to tell me what that ward does. Exactly, please. For the record."],
		["hush", "you sit. it copies your face. it asks your name, very politely"],
		["hush", "then it takes you off every list. job... door... bank... your friends' phones", "sad"],
		["hush", "you can live like that... behind a door. until one of its gates asks your name, and you have none. then it takes the rest", "sad"],
		["dispatch", "...And you?", "sad"],
		["hush", "the power failed halfway. the city lost my face. i kept the rest... mostly"],
		["dispatch", "And the part you didn't keep?"],
		["hush", "erased. so the world is not sure about me... for a short time i can be here and not here, both at once. a superposition. walls do not know which one to stop"],
		["dispatch", "Its archive will have a row for everybody it took. Find it. Please."],
		["hush", "i am in there somewhere... it will be strange to meet me", "sad"]
	],
	"calls": [
		{"x": 130, "who": "hush", "line": "walk softly... the beams look at\neverything taller than a cat"},
		{"x": 6700, "who": "hush", "line": "a closed gate. it asks who is there\ni am here... and also not"},
		{"door": 8500, "who": "hush", "mood": "sad", "line": "oren... ines... tether's crew\nhe will want these"},
		{"x": 11120, "who": "unknown", "line": "...cam-cameras on the next roof are\nlooking the oth— other way. go"},
		{"x": 13750, "who": "dispatch", "mood": "panicked", "line": "Who was that? That's not my channel.\nThat's—that's nobody's channel."},
		{"x": 18250, "who": "hush", "mood": "sad", "line": "forty thousand blank rows\ni found mine... it is number nine"},
		{"x": 26150, "who": "dispatch", "mood": "sad", "line": "Every deletion is signed. By m—\nby The H.E.X.A. Every single one."},
		{"x": 33060, "who": "hush", "line": "it copies whatever i do\nso i will do... nothing at all"},
		{"last": 0, "when": "met", "who": "hush", "mood": "surprised", "line": "wait... they are still here. all of them\nalso in a state of probability"},
		{"last": 9, "who": "hush", "line": "this way. follow my voice...\nit is quiet, but it is mine"}
	],
	"after": [
		["registrar", "NAME... PLEASE... NAME... PLEASE..."],
		["hush", "number nine. you had it the whole time", "angry"],
		["dispatch", "Forty thousand people, Hush. In six years.", "sad"],
		["hush", "the same number as on the packet's label, dispatch"],
		["dispatch", "...Yes. It is.", "sad"],
		["hush", "you knew. we will talk about that... who was the voice", "angry"],
		["dispatch", "I don't know. I truly don't! But what a ward deletes, the Foundry burns, backups and all. Tonight's batch is already on the belt.", "panicked"],
		["cinder", "Then chuck it here, kid! I used to STOKE that furnace!"],
		["hush", "you burned us", "angry"],
		["cinder", "...Yeah. We did. Nobody told us. That's not a sorry, that's just what happened", "sad"],
		["dispatch", "Hush, please. The batch is on the belt. There is no time.", "panicked"],
		["hush", "i am not giving it to her. i am putting it down", "angry"]
	]
}

const COURSE := [
	# The quiet streets: the usual moves, then the first beams with nothing near them.
	[900, "sweeper"], [1400, "kiosk"], [1780, "camera"], [2300, "gap", 160], [2800, "screen"], [3350, "sweeper"], [3900, "lightbar"],
	[4450, "gap", 170], [5000, "pad"], [5272, "door", 300], [5850, "barrier"], [6450, "sweeper"],
	[7550, "sealed", "scangate"], [8200, "climb"], [8500, "door", 124], [9700, "screen"], [10150, "door", 0], [10500, "kiosk"],
	# Numbered rows: a sealed gate between the beams.
	[11600, "camera"], [12050, "camera"], [13150, "sealed", "scangate"], [13750, "barrier"], [14300, "sweeper"],
	[14850, "scangate"], [15300, "gap", 170], [15900, "barrier"], [16350, "screen"], [17150, "climb"], [17450, "door", 124], [17880, "door", 124],
	[18600, "scan", [[18600, 19200], [19620, 20120], [20540, 21300]]], [19380, "barrier"], [20300, "kiosk"], [21650, "camera"],
	# The copy room: beams with broken roof between them.
	[22700, "sweeper"], [23150, "gap", 170], [23700, "scan", [[23700, 24150], [24570, 24920], [25340, 25660]]], [24280, "gap", 150], [25070, "camera"],
	[25950, "pad"], [26110, "gap", 280], [26900, "screen"], [27950, "sealed", "scangate"], [28600, "climb"], [29330, "door", 124],
	[30150, "sweeper"], [30600, "gap", 170], [31250, "sweeper"], [31750, "barrier"], [32200, "pad"], [32472, "door", 300]
]

var sweepers: Array[Dictionary] = []
var copies: Array[Dictionary] = []
## What the REGISTRAR saw in this exchange, "run", "slide" or "jump", and what it sends back for it.
var seen: Array[String] = []
var prints: Array[String] = []
var sent := 0
var kind := "one"
## Moves already met in this fight. The first time each one is plain.
var met := {}
var scan_long := SCAN
var scan_stall := false
var speed := 150.0
var pictures := 0
var ending := "deep"
var deep_long := DEEP
## "plain", "stall": the lines stop on the way, "late": one more copy comes first.
var deep_kind := "plain"
var pause := 0.0
var flash := 0.0
var blank_flash := false
## {x, pages, order, at, t, tear, torn, voided, beat, asked, sent, released, through, broken}
var record := {}
## What has come off the REGISTRAR: {kind, pos, vel, turn}.
var wreck: Array[Dictionary] = []

func configure() -> void:
	folder = "res://c1/assets/districts/signal_ward/"
	smoke = Color("b8a4ec")
	sections = [100.0, 11000.0, 22000.0, 33000.0]
	section_names = ["THE QUIET STREETS", "NUMBERED ROWS", "THE COPY ROOM", "REGISTRAR"]
	section_hints = ["Every dark terminal still holds a name.", "Save Entanglement for sealed gates. Beams stop just above the roof.", "Slide under each beam, then mind the gap.", ""]
	course = COURSE
	low_skins = ["kiosk", "barrier", "camera"]
	high_skins = ["scangate", "screen", "lightbar"]
	climb_skins = ["kiosk", "barrier", "camera"]
	pad_sprite = "canopy"
	tower_sprite = ""
	snare_skin = ""
	extra_sprites = ["camera_turn", "camera_off", "seal", "bolt", "lock", "void", "ticket"]
	collect_name = "NAMES"
	stumble_words = "THE WARD READ YOU"
	boss_armor = ROUNDS.size()
	boss_stumble = "REGISTERED"
	ledge_post = Color("2f2d47")
	backdrop_fill = Color("0f0e1a")
	late_tint = Color("a99fd0")
	roof_edge = Color("6f6a94")
	hints = [
		[100, 1010, "slide"], [1050, 1500, "Press {jump} to vault the kiosk."], [2350, 2920, "slide"], [2930, 3450, "slide"],
		[4500, 5200, "Jump onto the canopy. It throws you high."], [5950, 6550, "slide"],
		[6600, 7700, "No way over or under. Press {phase} just before the sealed gate."], [7750, 8500, "Hold {jump} to run up the wall."],
		[13850, 14400, "slide"], [18150, 18600, "slide"]
	]
	var lit := Color("ffe0e4")
	alive = {
		"kiosk": [["flicker", Rect2(9, 7, 33, 19), 0.55], ["blink", Rect2(31, 8, 8, 1), PALE, 1.7]],
		"barrier": [["flicker", Rect2(11, 25, 26, 7), 0.4], ["blink", Rect2(6, 15, 2, 3), lit, 1.1], ["blink", Rect2(42, 15, 2, 3), lit, 1.3]],
		"camera": [["glow", Rect2(14, 15, 3, 3), Color.WHITE, 1.9], ["blink", Rect2(16, 44, 3, 1), lit, 0.9]],
		"scangate": [["glow", Rect2(43, 110, 9, 9), Color(lit, 0.8), 1.6], ["blink", Rect2(9, 135, 4, 2), lit, 1.2], ["blink", Rect2(81, 135, 4, 2), lit, 1.5]],
		"screen": [["flicker", Rect2(7, 85, 80, 72), 0.6], ["glow", Rect2(7, 122, 80, 2), Color(lit, 0.8), 2.1]],
		"lightbar": [["flicker", Rect2(9, 90, 76, 12), 0.4], ["glow", Rect2(4, 162, 86, 2), Color(lit, 0.7), 2.3]],
		"canopy": [["bob", Rect2(33, 33, 21, 9), 2.0, 1.6], ["bob", Rect2(95, 33, 21, 9), 2.0, 1.8], ["flicker", Rect2(64, 14, 21, 13), 0.6]]
	}

func place(item: Array) -> bool:
	if item[1] == "sealed":
		var gate := add_obstacle(float(item[0]), item[2])
		gate.merge({"sealed": true, "gate": true, "touched": -1.0})
		add_obstacle(item[0] + 23.0, "barrier").merge({"sealed": true, "part_of": gate})
		return true
	if item[1] != "sweeper": return false
	sweepers.append({"meet": float(item[0]), "seen": false, "hit": false})
	return true

func setup(from: int, carried: int) -> void:
	sweepers.clear()
	super(from, carried)

# --- Sweepers ------------------------------------------------------------

func beam_x(beam: Dictionary) -> float: return beam.meet + (beam.meet - game.x) * WALK
func beam_rect(beam: Dictionary) -> Rect2: return Rect2(beam_x(beam) - BEAM_WIDTH / 2, -400, BEAM_WIDTH, game.FLOOR - BEAM_GAP + 400)

func update_extra(dt: float, body: Rect2) -> void:
	flash = maxf(0, flash - dt)
	for obstacle in game.obstacles:
		if obstacle.has("part_of") and obstacle.part_of.touched < 0 and (obstacle.hit or obstacle.part_of.hit or obstacle.has("ghosted") or obstacle.part_of.has("ghosted")): _touch(obstacle)
	for beam in sweepers:
		if not beam.seen and beam.meet - game.x < BEAM_NOTICE:
			beam.seen = true
			game.play_sound("phase")
		if not beam.hit and game.entangled_time <= 0 and body.intersects(beam_rect(beam)):
			beam.hit = true
			hurt("SCANNED")
	sweepers = sweepers.filter(func(beam: Dictionary) -> bool: return beam.meet > game.x - 500)

# --- The sealed gate -------------------------------------------------------

## Somebody is in it: nobody, as far as it can tell, or a runner it can stop.
func _touch(part: Dictionary) -> void:
	var gate: Dictionary = part.part_of
	gate.touched = game.clock
	gate["broken"] = gate.hit or part.hit
	# Both halves let her through, also if Entanglement runs out between them.
	if not gate.broken:
		gate["ghosted"] = true
		part["ghosted"] = true
	game.play_sound("ricochet" if gate.broken else "shell")

## Seconds since Hush went through, and since she ran into it. -1 for not at all.
func gate_look(obstacle: Dictionary) -> Array:
	if obstacle.touched < 0: return [-1.0, -1.0]
	var since: float = game.clock - obstacle.touched
	return [-1.0, since] if obstacle.get("broken", false) else [since, -1.0]

## The two cameras Switch turns away. The first swings round as the voice says so, the next one soon after.
const TURNED := {11600.0: 11200.0, 12050.0: 11560.0}
const TURNS := 90.0
func _camera_looks(at_x: float) -> String:
	var since: float = game.x - TURNED[at_x]
	return "camera" if since < 0 else ("camera_turn" if since < TURNS else "camera_off")

func draw_obstacle(obstacle: Dictionary, ox: float) -> void:
	if obstacle.has("part_of"): return
	if obstacle.skin == "camera" and TURNED.has(obstacle.x) and game.x >= TURNED[obstacle.x]:
		if game.controls.contrast: game.draw_rect(Rect2(ox - 4, game.FLOOR - 57, 56, 61), Color.WHITE)
		game.draw_texture(sprites[_camera_looks(obstacle.x)], Vector2(ox, game.FLOOR - 53))
		game.markers.chevron(Vector2(ox + 24, game.FLOOR - 66), Vector2.UP, AMBER)
		return
	if not obstacle.has("gate"):
		super(obstacle, ox)
		return
	var look := gate_look(obstacle)
	draw_seal(ox - SEAL_LEFT, look[0], look[1], obstacle.x)

func _bolt(left: float, y: float, away: float, drop: float, right: bool, tint: Color) -> void:
	var at := Vector2(left + (68 + away if right else 20 - away), y - 10 + drop).round()
	game.draw_texture_rect_region(sprites.bolt, Rect2(at, Vector2(-46 if right else 46, 20)), Rect2(0, 0, 46, 20), tint)

## through and broken count seconds, or are -1. asked: it has nothing left to read but a name.
func draw_seal(left: float, through: float, broken: float, seed_at: float, asked: float = -1.0) -> void:
	left = roundf(left)
	var move: bool = game.motion_enabled
	var time: float = game.clock + fposmod(seed_at * 0.0137, 7.0) if move else 0.0
	var top: float = game.FLOOR - SEAL.y + SEAL_DOWN
	var tick := int(time * 12)
	var lost := through >= 0 and through < REACTION
	var hurt_it := broken >= 0
	var room := Rect2(OPENING.position + Vector2(left, top), OPENING.size)
	if game.controls.contrast and not hurt_it: game.draw_rect(Rect2(left, top, SEAL.x, SEAL.y - SEAL_DOWN).grow(4), Color.WHITE)
	if game.controls.contrast: game.draw_rect(room, BACKING)
	# The field: rows of light that climb, and a brighter edge on both sides.
	var power := 1.0 if not hurt_it else (0.0 if broken > 0.35 else float(posmod(int(broken * 30), 2)))
	if power > 0:
		var body := LILAC if not hurt_it else DANGER
		game.draw_rect(room, Color(body, 0.34))
		for side in [room.position.x, room.end.x - 6]: game.draw_rect(Rect2(side, room.position.y, 6, room.size.y), Color(body, 0.4))
		var climb := roundf(fposmod(time * 22, 16))
		for k in range(1, int(room.size.y / 16) + 1):
			var y := room.end.y - k * 16 - climb + 16
			if y > room.position.y and y < room.end.y - 1: game.draw_rect(Rect2(room.position.x, y, room.size.x, 2), Color(PALE, 0.28 if posmod(k + tick / 9, 4) else 0.6))
		if lost:
			# It gives way around her, up and down from where she is.
			for ring in 4:
				var far := roundf((through - ring * 0.12) * 260)
				if far < 0: continue
				for y in [room.end.y - 40 - far, room.end.y - 40 + far]:
					if y > room.position.y and y < room.end.y - 4: game.draw_rect(Rect2(room.position.x, y, room.size.x, 5), Color(game.MINT if ring % 2 else Color.WHITE, 0.9 * (1 - through / REACTION)))
	# The bolts. Run into, they snap and drop.
	for k in BOLTS.size():
		var y: float = game.FLOOR - BOLTS[k]
		if hurt_it:
			var gone := maxf(0, broken - 0.12 - k * 0.05)
			if gone < 0.7 and (move or gone < 0.2):
				for right in [false, true]: _bolt(left, y, 40 * gone + (3.0 if posmod(int(broken * 30), 2) else 0.0), 700 * gone * gone, right, Color(1, 0.75, 0.8, 1 - gone / 0.7))
			continue
		var shiver := 1.0 if move and posmod(hash(tick / 10 + k * 7), 6) == 0 and posmod(tick, 2) else 0.0
		for right in [false, true]: _bolt(left, y, shiver, 0, right, Color.WHITE)
	game.draw_texture(sprites.seal, Vector2(left, top))
	# Lamps in both jambs. They are sure of themselves until nobody comes through.
	for k in 13:
		for side in [10.0, 118.0]:
			var lamp := Color(DANGER, 1.0 if posmod(k - tick / 2, 5) == 0 else 0.45)
			if hurt_it: lamp = Color(DANGER, 1.0 if fposmod(broken, 0.24) < 0.12 or broken > 1 else 0.15)
			elif lost: lamp = [AMBER, PALE, Color.WHITE, Color(LILAC, 0.4), game.MINT][posmod(hash(tick * 5 + k * 13 + int(side)), 5) if move else k % 5]
			elif asked >= 0: lamp = Color(PALE, 1.0 if posmod(12 - k - tick, 6) < 2 else 0.35)
			game.draw_rect(Rect2(left + side, top + 107 + k * 21, 5, 12), lamp)
	_draw_reader(Vector2(left, top), through, broken, asked, time)

## The head of the gate looks for a person, and has a plate where the name goes.
func _draw_reader(at: Vector2, through: float, broken: float, asked: float, time: float) -> void:
	var glass := Rect2(at + Vector2(25, 10), Vector2(84, 58))
	var plate := Rect2(at + Vector2(25, 74), Vector2(84, 9))
	var ink := Color("392863")
	if broken >= 0:
		if broken < 0.9 and fposmod(broken, 0.3) < 0.18: game.draw_rect(glass, Color(DANGER, 0.6))
		game.draw_rect(plate, DANGER)
		return
	if through >= 0:
		# Nobody: the portrait itself is gone, and the line hunts for it.
		game.draw_rect(glass, BACKING)
		if through < REACTION:
			for k in 3: game.draw_rect(Rect2(glass.position.x, glass.position.y + roundf((0.5 + 0.5 * sin(through * (17 + k * 6) + k * 2)) * 54), glass.size.x, 3), Color(AMBER if k else Color.WHITE, 0.9))
		for k in 5: game.draw_rect(Rect2(plate.position + Vector2(8 + k * 15, 4), Vector2(8, 2)), ink)
		return
	var part := absf(fposmod(time * 0.45, 2) - 1)
	game.draw_rect(Rect2(glass.position + Vector2(0, roundf(part * 55)), Vector2(glass.size.x, 3)), DANGER)
	if asked >= 0:
		# Everything else is on file. Its empty portrait beats like a question.
		var beat := fposmod(asked, 0.5) / 0.5 if game.motion_enabled else 0.3
		game.draw_rect(glass.grow(4 + roundf(beat * 14)), Color(Color.WHITE, 1 - beat), false, 4)
		game.draw_rect(glass, Color(PALE, 0.35 * (1 - beat)))
	if fposmod(time, 1.0) < 0.5: game.draw_rect(Rect2(plate.position + Vector2(5, 2), Vector2(7, 5)), ink)

## The near side of a gate, over Hush while she is inside it: she is seen between the bolts.
func draw_front() -> void:
	if game.controls.use_shake: game.draw_set_transform(Vector2(sin(game.clock * 110) * game.shake, cos(game.clock * 91) * game.shake))
	var camera: float = game.x - game.view_x
	for obstacle in game.obstacles:
		if obstacle.has("gate"): _draw_near(obstacle.x - SEAL_LEFT, gate_look(obstacle)[0], camera)
	if not record.is_empty(): _draw_near(record.x - SEAL.x / 2, record.through, camera)
	game.draw_set_transform(Vector2.ZERO)

func _draw_near(from: float, through: float, camera: float) -> void:
	if through < 0 or game.x < from - 50 or game.x > from + SEAL.x + 50: return
	var left := roundf(from - camera)
	var tall := 230.0
	game.draw_texture_rect_region(sprites.seal, Rect2(left, game.FLOOR + SEAL_DOWN - tall, SEAL.x, tall), Rect2(0, SEAL.y - tall, SEAL.x, tall), Color(1, 1, 1, 0.72))
	for k in 2:
		for right in [false, true]: _bolt(left, game.FLOOR - BOLTS[k], 0, 0, right, Color.WHITE)

# --- REGISTRAR -----------------------------------------------------------

func begin_boss() -> void:
	copies.clear()
	seen.clear()
	prints.clear()
	wreck.clear()
	met.clear()
	flash = 0
	record = {}
	_new_round(1.6)

func round_now() -> Dictionary: return ROUNDS[clampi(boss_armor - armor, 0, ROUNDS.size() - 1)]

func _new_round(wait: float) -> void:
	pictures = round_now().pictures
	ending = deal("ending%d" % armor, round_now().end)
	pause = wait
	set_mode("hover")

func boss_at() -> Vector2: return Vector2(game.x + AHEAD, game.FLOOR - 170)

func pose_now() -> String: return "jump" if not game.grounded else ("slide" if game.slide else "run")
func opposite(move: String) -> String: return "slide" if move == "jump" else "jump"

func _begin_exchange() -> void:
	kind = deal("kind", round_now().kinds)
	speed = deal("speed", round_now().speeds)
	seen.clear()
	prints.clear()
	sent = 0
	_begin_scan()

func _begin_scan() -> void:
	# Plain while the kind of exchange is new.
	var how: String = "plain" if armor == boss_armor or not met.has(kind) else deal("scan", ["plain", "quick", "stall"])
	scan_stall = how == "stall"
	scan_long = SCAN_STALL if scan_stall else (0.75 if how == "quick" else SCAN)
	set_mode("scan")
	game.play_sound("phase")

## Seconds until the next picture, or INF.
func to_flash() -> float:
	if mode == "scan": return scan_long - mode_time
	if mode == "record" and record.at < record.pages.size(): return record.due - record.t
	return INF

func _take_picture() -> String:
	var pose := pose_now()
	seen.append(pose)
	flash = FLASH
	blank_flash = false
	game.play_sound("land")
	return pose

func send(move: String, from: float, fast: float, stamped: bool = false) -> void:
	copies.append({"x": game.x + from, "move": move, "hit": false, "speed": fast, "void": stamped})
	game.play_sound("jump")

func update_boss(dt: float, body: Rect2) -> void:
	for copy in copies:
		copy.x -= copy.speed * dt
		if not copy.hit and body.intersects(copy_rect(copy)):
			copy.hit = true
			hurt("HIT BY YOUR OWN COPY")
	copies = copies.filter(func(copy: Dictionary) -> bool: return copy.x > game.x - 420)
	if not record.is_empty(): _update_record(dt, body)
	match mode:
		"hover":
			if mode_time < pause: return
			if pictures > 0:
				pictures -= 1
				_begin_exchange()
			elif ending == "record":
				if game.entangle_wait > RECORD_READY: _begin_exchange()
				else: _begin_record()
			elif game.entangle_wait > DEEP_READY: _begin_exchange()
			else: _begin_deep()
		"scan":
			if mode_time < scan_long: return
			_take_picture()
			if kind == "two" and seen.size() < 2:
				_begin_scan()
				return
			prints.assign(seen)
			if kind == "carbon": prints.append(opposite(seen[0]))
			# The last picture first. The frames over the runner change places as well.
			elif kind == "two" and met.has("two") and dice.randf() < 0.5: prints.reverse()
			met[kind] = true
			set_mode("stamp")
		"stamp":
			if sent < prints.size() and mode_time >= STAMP + sent * round_now().every:
				send(prints[sent], COPY_FROM, speed)
				sent += 1
			# Later it is already looking again while the last copy goes by.
			var last_one: float = copies.back().x - game.x if not copies.is_empty() else -INF
			if sent == prints.size() and last_one < (140.0 if armor < boss_armor - 1 else -40.0):
				pause = 0.2
				set_mode("hover")
		"deep":
			if deep_kind == "late" and mode_time >= 0.3 and sent == 0:
				sent = 1
				send(seen.back() if not seen.is_empty() else "run", COPY_FROM, maxf(speed, 200))
			if mode_time < deep_long: return
			flash = FLASH * 2
			if game.entangled_time > 0:
				blank_flash = true
				_blank_row()
			else:
				blank_flash = false
				hurt("THE DEEP SCAN READ YOU")
				_new_round(0.9)
		"glitch":
			if mode_time >= 1.2: _new_round(0.1)
		"down": _update_down(dt)

func _begin_deep() -> void:
	deep_kind = deal("deep", ["plain", "stall", "late"]) if met.has("deep") else "plain"
	deep_long = {"plain": DEEP if not met.has("deep") else 3.0, "stall": 3.9, "late": 3.3}[deep_kind]
	met["deep"] = true
	sent = 0
	set_mode("deep")
	game.play_sound("phase")

## How far the lines have closed. They stand still for a while in a "stall".
func deep_part() -> float:
	var t := clampf(mode_time / deep_long, 0, 1)
	if deep_kind != "stall": return t
	return minf(t / 0.4 * 0.6, 0.6) if t < 0.64 else 0.6 + (t - 0.64) / 0.36 * 0.4

func _blank_row() -> void:
	break_armor(boss_at() + Vector2(-14, -70))
	copies.clear()
	set_mode("glitch" if armor > 0 else "down")

# --- The record ------------------------------------------------------------

func _begin_record() -> void:
	var plan := round_now()
	var pages: Array[String] = []
	for k in plan.pages: pages.append(deal("page", ["run", "slide", "jump"]))
	var order: Array = range(pages.size())
	# From the top the first time, then in any order.
	if met.has("record"):
		for k in range(order.size() - 1, 0, -1):
			var other := dice.randi_range(0, k)
			var kept: int = order[k]
			order[k] = order[other]
			order[other] = kept
	record = {"x": game.x + RECORD_FROM, "pages": pages, "order": order, "at": 0, "t": RECORD_IN * -1, "due": FIRST_PAGE, "tear": -1, "torn": 9.0, "voided": 9.0, "done": 9.0,
		"beat": dice.randf_range(0.5, 1.1), "asked": -1.0, "ready": -1.0, "fill": 0, "queue": [], "released": false, "through": -1.0, "broken": -1.0}
	# One page is torn out and replaced while it is being asked for. Never the first one.
	if armor < boss_armor - 1: record.tear = dice.randi_range(1, pages.size() - 1)
	seen.clear()
	prints.clear()
	met["record"] = true
	set_mode("record")
	game.play_sound("riser")

func gate_rect() -> Rect2:
	return Rect2() if record.is_empty() else Rect2(record.x - 38, game.FLOOR - 390, 76, 390)

func _update_record(dt: float, body: Rect2) -> void:
	for clocked in ["torn", "voided", "done"]: record[clocked] += dt
	if record.through >= 0: record.through += dt
	if record.broken >= 0: record.broken += dt
	if mode != "record":
		if record.x < game.x - 600: record = {}
		return
	for waiting in record.queue: waiting.wait -= dt
	while not record.queue.is_empty() and record.queue[0].wait <= 0:
		var next: Dictionary = record.queue.pop_front()
		send(next.move, HOLD, round_now().copy, next.void)
	if not record.released:
		var into := clampf(mode_time / RECORD_IN, 0, 1)
		record.x = game.x + lerpf(HOLD, RECORD_FROM, pow(1 - into, 2))
	if record.at < record.pages.size(): _update_page(dt)
	elif not record.released: _update_asked(dt)
	else: _update_passage(body)

func _update_page(dt: float) -> void:
	record.t += dt
	var slot: int = record.order[record.at]
	if record.tear == record.at and record.t >= TEAR:
		record.tear = -1
		record.torn = 0.0
		var old: String = record.pages[slot]
		record.pages[slot] = ["run", "slide", "jump"].filter(func(pose: String) -> bool: return pose != old)[dice.randi_range(0, 1)]
		game.play_sound("slash")
	if record.t < record.due: return
	var pose := _take_picture()
	var right: bool = pose == record.pages[slot]
	record.queue.append({"move": pose, "wait": 0.25, "void": not right})
	record.t = 0.0
	record.due = round_now().page
	if right:
		record.at += 1
		record.done = 0.0
		game.play_sound("pickup")
		if record.at == record.pages.size():
			record.asked = 0.0
			game.play_sound("ready")
	else:
		record.voided = 0.0
		game.play_sound("thud")

## Every page is full. Now it wants a name, and waits until Hush can be nobody.
func _update_asked(dt: float) -> void:
	record.asked += dt
	# Whoever is early is not kept waiting until it wears off.
	if game.entangled_time > 1.4:
		_release()
		return
	if game.entangle_wait > 0.8 and record.ready < 0:
		if record.asked > (record.fill + 1) * FILLER and record.queue.is_empty():
			record.queue.append({"move": record.pages[record.fill % record.pages.size()], "wait": 0.0, "void": false})
			record.fill += 1
		return
	record.ready = maxf(0, record.ready) + dt
	if not next_copy().is_empty() or not record.queue.is_empty(): return
	if record.ready >= record.beat: _release()

func _release() -> void:
	record.released = true
	game.play_sound("slam")

func _update_passage(body: Rect2) -> void:
	if record.through < 0 and record.broken < 0 and body.intersects(gate_rect()):
		if game.entangled_time > 0:
			record.through = 0.0
			game.play_sound("shell")
		else:
			record.broken = 0.0
			game.play_sound("ricochet")
			hurt("NOT ON FILE")
	if record.through >= 0.3:
		flash = FLASH * 2
		blank_flash = true
		_blank_row()
	elif record.broken >= 0.5: _new_round(0.5)

## The nearest copy still ahead of the runner, or {}.
func next_copy() -> Dictionary:
	for copy in copies:
		if copy.x > game.x - 40: return copy
	return {}

func copy_rect(copy: Dictionary) -> Rect2:
	match copy.move:
		"jump": return Rect2(copy.x - 15, game.FLOOR - 96, 30, 60)
		"slide": return Rect2(copy.x - 24, game.FLOOR - 24, 48, 24)
	return Rect2(copy.x - 12, game.FLOOR - 42, 24, 42)  # Knee height, so a short jump is enough.

# --- Its end ---------------------------------------------------------------

func _passed(moment: String, dt: float) -> bool: return mode_time >= FALL[moment] and mode_time - dt < FALL[moment]

## Where it is while it comes down: over the roof, then on it, and left behind.
func down_at() -> Vector2:
	var sink := clampf((mode_time - FALL.drop) / (FALL.land - FALL.drop), 0, 1)
	var at := boss_at() + Vector2(0, 14 * clampf((mode_time - FALL.dead) / 0.6, 0, 1))
	return Vector2(at.x - game.SPEED * maxf(0, mode_time - FALL.land), lerpf(at.y, game.FLOOR - 146, sink * sink))

func _arm_due(k: int) -> float: return FALL.dead + 0.1 + k * 0.08
func _arm_at(k: int) -> Vector2: return Vector2(-6, -50) + Vector2.from_angle(k * TAU / 6 + 0.55) * 66

func _update_down(dt: float) -> void:
	for part in wreck:
		part.vel.y += 1300 * dt
		part.pos += part.vel * dt
		part.turn += absf(part.vel.x) * dt / 26
		var rest: float = game.FLOOR - [22, 9, 14, 14, 42][part.kind]
		if part.pos.y > rest and part.vel.y > 0:
			part.pos.y = rest
			part.vel = Vector2(part.vel.x * 0.5, part.vel.y * -0.35 if part.vel.y > 120 else 0.0)
	var at := down_at()
	if _passed("raise", dt): game.play_sound("riser")
	if _passed("stamp", dt):
		game.play_sound("slam")
		game.burst(at + Vector2(-16, -50), 18, DANGER)
		if game.motion_enabled: game.shake = 9
	# The scanner arms let go one after another.
	for k in 6:
		var due := _arm_due(k)
		if mode_time >= due and mode_time - dt < due:
			game.play_sound("shell")
			if game.motion_enabled: wreck.append({"kind": 0, "pos": at + _arm_at(k), "vel": Vector2(260 + k * 31, -160 - k % 3 * 60), "turn": float(k)})
	if _passed("drop", dt) and game.motion_enabled:
		for k in 6: wreck.append({"kind": 1, "pos": at + Vector2(-6, -50) + Vector2.from_angle(k * TAU / 6 + 0.5) * 66, "vel": Vector2(180 + k * 45, -80 - k % 2 * 90), "turn": float(k)})
	if _passed("land", dt):
		game.play_sound("boom")
		game.burst(Vector2(at.x, game.FLOOR - 20), 22, PALE)
		if game.motion_enabled:
			game.shake = 14
			for k in 3: wreck.append({"kind": 2 + k % 2, "pos": at + Vector2(-40 + k * 30, 60), "vel": Vector2(120 + k * 110, -260 - k * 50), "turn": float(k)})
			# Its own blank portrait, stamped, is what gets furthest.
			wreck.append({"kind": 4, "pos": at + Vector2(40, 40), "vel": Vector2(330, -420), "turn": 0.0})
	if mode_time >= FALL.end: win()

func boss_hint() -> String:
	match mode:
		"record":
			if record.at < record.pages.size(): return "The gate wants a picture for each page. Be in the pose of the lit one at the flash. What it takes comes back at you."
			if game.entangled_time > 0: return "There is nobody here to read."
			return "Every page is full. Only a name is missing. Press {phase} just before the gate." if game.entangle_ready() else "It wants a name now. Keep clear of the copies until Entanglement is back."
		"scan": return "It copies what you do at the flash." if kind != "carbon" else "Carbon paper: it sends your pose, and then the opposite."
		"stamp":
			var move: String = next_copy().get("move", prints[mini(sent, prints.size() - 1)])
			return "This copy is in the air. " + slide_words() if move == "jump" else "This copy is on the roof. Press {jump} to clear it."
		"deep":
			if game.entangled_time > 0: return "There is nobody here to read."
			if deep_long - mode_time > game.ENTANGLED - 0.1: return "Deep scan. Wait until it has almost closed."
			return "Now! Press {phase}." if game.entangle_ready() else "Too early. It can read you."
		"glitch": return "It read a blank row."
		"down": return "Keep running."
	return "It copies whatever you do."

# --- Drawing -------------------------------------------------------------

func danger(alpha: float) -> Color: return Color(1, 1, 1, minf(1, alpha * 1.6)) if game.controls.contrast else Color(DANGER, alpha)

func _draw_beam(beam: Dictionary, camera: float) -> void:
	var ahead: float = beam.meet - game.x
	if ahead > BEAM_NOTICE: return
	var x: float = roundf(beam_x(beam) - camera)
	var foot: float = game.FLOOR - BEAM_GAP
	if x > 1270:
		# Still outside: the edge of the screen lights up and says where to go.
		var pulse: float = 0.6 + 0.4 * sin(game.clock * 14) if game.motion_enabled else 1.0
		for band in 3: game.draw_rect(Rect2(1280 - 10 * (band + 1), 0, 10 * (band + 1), foot), danger(0.16 * pulse))
		game.draw_rect(Rect2(1276, 0, 4, foot), danger(0.9 * pulse))
		game.markers.chevron(Vector2(1256, game.FLOOR - 14), Vector2.DOWN, AMBER)
		return
	if x < -40: return
	var fade := 0.4 if beam.hit or ahead < -60 else 1.0
	for band in [[34.0, 0.10], [BEAM_WIDTH, 0.24], [8.0, 0.42]]: game.draw_rect(Rect2(x - band[0] / 2, 0, band[0], foot), danger(band[1] * fade))
	game.draw_rect(Rect2(x - 1, 0, 2, foot), Color(1, 0.92, 0.95, 0.95 * fade))
	var roll: float = fposmod(game.clock * 90, 36) if game.motion_enabled else 0.0
	for y in range(80 + int(roll), int(foot) - 4, 36): game.draw_rect(Rect2(x - 10, y, 20, 2), Color(1, 0.75, 0.84, 0.8 * fade))
	# The lens at the foot shows exactly how low the beam reaches.
	game.draw_rect(Rect2(x - 15, foot - 5, 30, 5), Color("100f1d"))
	game.draw_rect(Rect2(x - 13, foot - 4, 26, 3), danger(1.0 * fade))
	if ahead > -20: game.markers.chevron(Vector2(x, game.FLOOR - 12), Vector2.DOWN, AMBER)

## A copy is printed line by line, with gaps. Its outline is never the one Hush has.
func _printed(sheet: Texture2D, at: Rect2, area: Rect2, off: Vector2, tint: Color) -> void:
	for y in range(0, int(at.size.y), COPY_LINES + COPY_GAP):
		game.draw_texture_rect_region(sheet, Rect2(at.position + Vector2(0, y) + off, Vector2(at.size.x, COPY_LINES)), Rect2(area.position + Vector2(0, y), Vector2(area.size.x, COPY_LINES)), tint)

## The poses it has taken, waiting over the runner's head in the order they will be sent.
func _draw_taken(color: Color) -> void:
	var shown: Array[String] = prints if mode == "stamp" else seen
	for pip in (1 if kind == "one" else 2):
		var next := mode == "stamp" and pip == sent
		var gone := mode == "stamp" and pip < sent
		var box := Rect2(294 + pip * 48, 318 - (4 if next else 0), 40, 46)
		# The second sheet of carbon paper is the picture turned inside out.
		var turned := kind == "carbon" and pip == 1
		game.draw_rect(box, Color(PALE, 0.4 if gone else 0.95) if turned else Color(BACKING, 0.85))
		game.draw_rect(box, Color(color, 0.35 if gone else 0.95), false, 4 if next else 2)
		if gone or not turned and pip >= shown.size() or turned and seen.is_empty(): continue
		var pose: String = opposite(seen[0]) if turned else shown[pip]
		_draw_file(pose, Rect2(box.position + Vector2(2, 2), Vector2(36, 42)), Color(0.12, 0.05, 0.25) if turned else (Color(9, 9, 9) if game.controls.contrast else Color(9, 1.6, 3)))

## At the flash the pose itself leaves Hush for the lens.
func _draw_sample(lens: Vector2) -> void:
	if seen.is_empty(): return
	var art: Object = game.runner_art
	var pose: String = seen.back()
	var frame: int = art.MOVES.slide[1] - 1 if pose == "slide" else 2
	var gone := 1.0 - clampf(flash / FLASH, 0, 1)
	var from := Vector2(game.view_x, game.FLOOR - (32 if pose == "jump" else 0))
	var at := (from.lerp(lens + Vector2(0, 40), gone * gone * 0.8) if game.motion_enabled else from).round()
	_printed(art.SHEETS["hush"], Rect2(at - art.FEET, art.CELL), art.region(pose, frame), Vector2.ZERO, Color(9, 6, 8, 1 - gone * 0.7))

## Only the real one touches the roof.
func _draw_contact() -> void:
	var lift := clampf((game.FLOOR - game.y) / 130.0, 0, 1)
	var half := roundf(24 - 14 * lift)
	game.draw_rect(Rect2(game.view_x - half - 4, game.FLOOR - 2, half * 2 + 8, 7), Color(BACKING, 0.9))
	game.draw_rect(Rect2(game.view_x - half, game.FLOOR - 1, half * 2, 3), Color.WHITE if game.controls.contrast else Color(game.MINT, 1 - 0.5 * lift))

func _draw_copy(copy: Dictionary, camera: float) -> void:
	var art: Object = game.runner_art
	var move: String = copy.move
	# The last two slide frames are the low, settled ones.
	var frame := 2
	if move == "run": frame = art.run_frame(game.clock * 0.67) if game.motion_enabled else 0
	elif move == "slide": frame = art.MOVES.slide[1] - 1 - (posmod(int(game.clock * 8), 2) if game.motion_enabled else 0)
	var pos := Vector2(roundf(copy.x - camera), game.FLOOR - (32.0 if move == "jump" else 0.0))
	var place_at := Rect2(pos - Vector2(art.CELL.x - art.FEET.x, art.FEET.y), Vector2(-art.CELL.x, art.CELL.y))
	var sheet: Texture2D = art.SHEETS["hush"]
	var fade := 0.35 if copy.hit else 1.0
	# A hard outline first, so a copy never reads as the real Hush.
	var rim := Color(9, 9, 9, fade) if game.controls.contrast else Color(9, 0.9, 2.2, fade)
	for step in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2)]: _printed(sheet, place_at, art.region(move, frame), step, rim)
	_printed(sheet, place_at, art.region(move, frame), Vector2.ZERO, Color(2.0, 0.8, 1.3, fade))
	var middle := pos - Vector2(0, 14 if move == "slide" else 38)
	# A fast one drags its rows behind it.
	if copy.speed > 190:
		for k in 4: game.draw_rect(Rect2(middle.x + 22 + k * 5, middle.y - 18 + k * 11, 26 + k % 2 * 16, 3), Color(rim.r, rim.g, rim.b, 0.6 * fade))
	if copy.void: game.draw_texture(sprites.void, (middle - Vector2(29, 13)).round(), Color(1, 1, 1, fade))
	if copy.hit or copy.x < game.x: return
	if move == "jump": game.markers.chevron(Vector2(pos.x, game.FLOOR - 12), Vector2.DOWN, AMBER)
	else: game.markers.chevron(Vector2(pos.x, game.FLOOR - (84 if move == "run" else 46)), Vector2.UP, AMBER)

## 0 to 1 while a picture is being taken, or less when none is. This is also how far the line has come.
func scanning() -> float:
	if mode == "scan":
		var t := clampf(mode_time / scan_long, 0, 1)
		if not scan_stall: return t
		# Down, back up a little as if it had lost her, and down for good.
		if t < 0.4: return t / 0.4 * 0.7
		return 0.7 - (t - 0.4) / 0.22 * 0.3 if t < 0.62 else 0.4 + (t - 0.62) / 0.38 * 0.6
	var left := to_flash()
	return 1 - left / SCAN if left <= SCAN else -1.0

## Hush in one pose, printed small.
func _draw_file(pose: String, box: Rect2, color: Color) -> void:
	var art: Object = game.runner_art
	# Half size, cut to the middle of the cell. The last slide frame is the low, settled one.
	var area: Rect2 = Rect2(art.region(pose, {"slide": art.MOVES.slide[1] - 1, "jump": 2, "run": 0}[pose]).position + Vector2(12, 20), Vector2(72, 84))
	game.draw_texture_rect_region(art.SHEETS["hush"], box, area, color)

func _draw_page(slot: int, left: float, top: float) -> void:
	var turn: int = record.order.find(slot)
	var now: bool = turn == record.at
	var full: bool = turn < record.at
	var shut := 1.0
	if record.asked >= 0: shut = 1 - clampf((record.asked - 0.25) / 0.25, 0, 1)
	if shut <= 0: return
	var at := Vector2(left + 26, top + PAGE_TOPS[slot]).round()
	if now and record.tear == record.at and record.t > 0 and game.motion_enabled: at.x += float(posmod(int(game.clock * 30), 3) - 1) * 3
	if now:
		var beat := fposmod(game.clock * 1.8, 1) if game.motion_enabled else 0.3
		game.draw_rect(Rect2(at, PAGE_SIZE).grow(2 + roundf(beat * 6)), Color(Color.WHITE if game.controls.contrast else AMBER, 1 - beat * 0.7), false, 4)
	game.draw_texture_rect_region(sprites.lock, Rect2(at, Vector2(PAGE_SIZE.x, roundf(PAGE_SIZE.y * shut))), Rect2(PAGE_SIZE.x * (2 if full else (1 if now else 0)), 0, PAGE_SIZE.x, roundf(PAGE_SIZE.y * shut)))
	if shut < 1: return
	# A new page drops into its frame.
	var fresh := clampf(record.torn / 0.18, 0, 1) if now else 1.0
	if fresh >= 1:
		# On the line, or well above it with marks of the leap below.
		var up: bool = record.pages[slot] == "jump"
		if up: for k in 3: game.draw_rect(Rect2(at + Vector2(29 + k * 10, 44 - k % 2 * 3), Vector2(4, 9)), DANGER if now else (Color("2f9d8a") if full else BACKING))
		_draw_file(record.pages[slot], Rect2(at + Vector2(23, 4 if up else 14), Vector2(36, 42)), Color(0.05, 0.02, 0.12))
	else: game.draw_rect(Rect2(at + Vector2(21, 9), Vector2(40, roundf(48 * (1 - fresh)))), BACKING)
	var middle := at + PAGE_SIZE / 2
	if now and record.torn < 0.7:
		# The two halves of the old one.
		var t: float = record.torn / 0.7
		for side in [0, 1]:
			var drop := Vector2((-90 if side == 0 else 60) * t, -110 * t + 330 * t * t) if game.motion_enabled else Vector2(-40 + side * 60, -8)
			game.draw_texture_rect_region(sprites.ticket, Rect2((middle + drop - Vector2(44 - side * 44, 18)).round(), Vector2(44, 36)), Rect2(side * 22, 0, 22, 18), Color(1, 1, 1, 1 - t * t))
	if full and turn == record.at - 1 and record.done < 0.45: game.draw_rect(Rect2(at, PAGE_SIZE).grow(roundf(record.done * 60)), Color(game.MINT, 1 - record.done / 0.45), false, 4)
	if now and record.voided < 0.6:
		var press := 1 + maxf(0, 0.12 - record.voided) * 6 if game.motion_enabled else 1.0
		game.draw_texture_rect(sprites.void, Rect2((middle - Vector2(29, 13) * press).round(), Vector2(58, 26) * press), false)

func _draw_record(camera: float) -> void:
	if record.is_empty(): return
	var left := roundf(record.x - camera - SEAL.x / 2)
	if left > 1330 or left < -160: return
	draw_seal(left, record.through, record.broken, 0.0, record.asked)
	for slot in record.pages.size(): _draw_page(slot, left, game.FLOOR - SEAL.y + SEAL_DOWN)
	if record.released and record.through < 0 and record.broken < 0 and game.motion_enabled and int(game.clock * 30) % 2 == 0: spray({"pos": Vector2(record.x - 60, game.FLOOR - 4), "vel": Vector2(-200, -90), "life": 0.3, "color": PALE})

func _draw_scan(lens: Vector2) -> void:
	var t := scanning()
	var top := 424.0
	var color := danger(0.5 + 0.4 * t)
	game.draw_colored_polygon(PackedVector2Array([lens, Vector2(388, top), Vector2(388, game.FLOOR)]), danger(0.09 + 0.10 * t))
	var y := lerpf(top, game.FLOOR - 2, t)
	game.draw_line(lens, Vector2(388, y), color, 2)
	game.draw_line(Vector2(292, y), Vector2(388, y), color, 3)
	# Four corners close in on the runner as the flash comes near.
	var room := lerpf(26, 0, t)
	var frame := Rect2(292 - room, top - room, 96 + room * 2, game.FLOOR - top + room)
	for corner in [[frame.position, 1, 1], [Vector2(frame.end.x, frame.position.y), -1, 1], [Vector2(frame.position.x, frame.end.y), 1, -1], [frame.end, -1, -1]]:
		game.draw_line(corner[0], corner[0] + Vector2(20 * corner[1], 0), color, 4)
		game.draw_line(corner[0], corner[0] + Vector2(0, 20 * corner[2]), color, 4)

func _draw_deep(lens: Vector2) -> void:
	# Lines close in from the top and the roof; when they meet, everything is read.
	var t := deep_part()
	var middle := 298.0
	var reach := (middle - 76) * t
	game.draw_rect(Rect2(0, 0, 1280, reach + 76), danger(0.06 + 0.12 * t))
	game.draw_rect(Rect2(0, game.FLOOR - reach, 1280, reach), danger(0.06 + 0.12 * t))
	# The closing lines turn mint once Entanglement would outlast them.
	var edge: Color = game.MINT if deep_long - mode_time < game.ENTANGLED and game.entangle_ready() else danger(0.9)
	for side in [76 + reach, game.FLOOR - reach]:
		game.draw_line(Vector2(0, side), Vector2(1280, side), edge, 4)
		game.draw_line(Vector2(0, side), Vector2(1280, side), Color(1, 0.92, 0.95, 0.9), 1)
	for row in range(1, 9):
		var off := reach * row / 9
		for y in [76 + off, game.FLOOR - off]: game.draw_line(Vector2(0, y), Vector2(1280, y), danger(0.10 + 0.16 * t), 1)
	for ring in 3: game.draw_arc(lens, 30 + ring * 16 + 20 * t, 0, TAU, 6, danger(0.7 - ring * 0.2), 3)

func _sprite(move: String, frame_time: float, pos: Vector2, tint: Color = Color.WHITE) -> void:
	draw_cell(REGISTRAR_SHEET, CELL, MOVES[move][0], int(frame_time) % MOVES[move][1], pos, tint)

func _draw_down(camera: float) -> void:
	var pos := down_at() - Vector2(camera, 0)
	var frame := 0
	for moment in [["raise", 1], ["stamp", 2], ["dead", 3], ["drop", 4], ["land", 5]]:
		if mode_time >= FALL[moment[0]]: frame = moment[1]
	if frame == 1 and game.motion_enabled: pos.x += float(posmod(int(mode_time * 40), 3) - 1) * 2
	if frame == 5 and mode_time > FALL.paper:
		# What is left of it was paper all along: rows of it lift off.
		var gone := (mode_time - FALL.paper) / (FALL.end - 0.15 - FALL.paper)
		for y in range(0, 300, 10):
			var late := clampf(gone * 1.8 - (y / 300.0) * 0.8, 0, 1)
			if late >= 1: continue
			var away := Vector2(roundf(sin(y * 1.7) * 60 * late), roundf(-120 * late * late)) if game.motion_enabled else Vector2.ZERO
			game.draw_texture_rect_region(REGISTRAR_SHEET, Rect2((pos - CELL / 2 + Vector2(0, y)).round() + away, Vector2(CELL.x, 10)), Rect2(5 * CELL.x, 4 * CELL.y + y, CELL.x, 10), Color(1, 1, 1, 1 - late))
	else: _sprite("down", frame, pos)
	if mode_time >= FALL.dead:
		for k in 6:
			if mode_time < _arm_due(k): _draw_part(0, down_at() + _arm_at(k), k, camera)
	for part in wreck: _draw_part(part.kind, part.pos, int(part.turn), camera)
	if not game.motion_enabled: return
	# The pages go free: every one of them somebody's.
	if mode_time > FALL.dead:
		for k in 26:
			var age := mode_time - FALL.dead - k * 0.09
			if age < 0: continue
			var at := Vector2(pos.x - 10 + sin(k * 2.4) * 60 + sin(age * 3 + k) * 22 - (0.0 if mode_time < FALL.land else 40 * age), minf(pos.y + 60, game.FLOOR - 30) - age * (150 + k % 5 * 26))
			var wide := 4.0 + roundf(absf(sin(age * 7 + k)) * 5) * 2
			game.draw_rect(Rect2((at - Vector2(wide / 2, 9)).round(), Vector2(wide, 18)), Color(PALE if k % 3 else Color("b69bef"), clampf(2.4 - age, 0, 1)))
			if wide > 8: game.draw_rect(Rect2((at - Vector2(wide / 2 - 3, 3)).round(), Vector2(wide - 6, 2)), Color(LILAC, clampf(2.4 - age, 0, 1)))

func _draw_part(part: int, at: Vector2, turn: int, camera: float) -> void:
	var size := Vector2(90, 100)
	var flip := posmod(turn, 4)
	var from := Rect2(Vector2(part * CELL.x + 75, 5 * CELL.y + 100), size)
	game.draw_texture_rect_region(REGISTRAR_SHEET, Rect2((at - Vector2(camera, 0) - size / 2).round(), size * Vector2(-1 if flip in [1, 2] else 1, -1 if flip in [2, 3] else 1)), from, Color(1, 1, 1, clampf((FALL.end - mode_time) / 0.4, 0, 1)))

func draw_boss(camera: float) -> void:
	for beam in sweepers: _draw_beam(beam, camera)
	if not in_boss() or mode == "away": return
	if mode == "down": _draw_down(camera)
	else: _draw_machine(camera)
	_draw_record(camera)
	if mode == "record" and scanning() >= 0: _draw_contact()
	for copy in copies: _draw_copy(copy, camera)
	if flash > 0:
		var power := clampf(flash / FLASH, 0, 1)
		if mode in ["scan", "stamp", "record"]:
			# A flash bulb: light on the roof and a burst of short rays, no box around her.
			for band in 3: game.draw_rect(Rect2(game.view_x - 76 + band * 20, game.FLOOR - 2, 152 - band * 40, 4), Color(1, 0.94, 0.97, 0.3 * power))
			for k in 12:
				var way := Vector2.from_angle(k * TAU / 12)
				if way.y > 0.6: continue  # Not into the roof.
				for step in 3: game.draw_rect(Rect2((Vector2(game.view_x, game.FLOOR - 52) + way * (54 + step * 8 + 20 * (1 - power)) - Vector2(2, 2)).round(), Vector2(4, 4)), Color(1, 0.94, 0.97, power * (0.9 - step * 0.25)))
			_draw_sample(boss_at() - Vector2(camera, 0) + Vector2(-15, -50))
		else: game.draw_rect(Rect2(0, 0, 1280, game.FLOOR), Color(PALE if blank_flash else Color("ff9ab4"), (0.45 if game.motion_enabled else 0.25) * power))

func _draw_machine(camera: float) -> void:
	var pos: Vector2 = boss_at() - Vector2(camera, 0)
	var beat: float = game.clock * 9 if game.motion_enabled else 0.0
	if mode == "hover" and armor == boss_armor and pause > 1: pos.x += 420 * pow(1.0 - clampf(mode_time / 1.3, 0, 1), 2)
	if game.motion_enabled: pos.y += roundf(sin(game.clock * 2.4) * 7)
	var tint := Color.WHITE.lerp(Color("ffb7cf"), float(boss_armor - armor) / boss_armor * 0.6)
	var lens := pos + Vector2(-15, -50)
	if mode == "deep": _draw_deep(lens)
	if scanning() >= 0: _draw_scan(lens)
	if mode in ["scan", "stamp"]:
		_draw_taken(danger(0.95))
		_draw_contact()
	match mode:
		"record":
			var slam: bool = record.torn < 0.25 or record.voided < 0.3 or record.done < 0.2
			if slam: _sprite("stamp", 2, pos, tint)
			elif record.at < record.pages.size() and record.tear == record.at and record.t > 0: _sprite("stamp", 0, pos, tint)
			elif scanning() >= 0: _sprite("scan", minf(3, scanning() * 4), pos, tint)
			else: _sprite("hover", beat, pos, tint)
		"scan": _sprite("scan", minf(3, scanning() * 4), pos, tint)
		"deep": _sprite("scan", beat if game.motion_enabled else 1.0, pos, tint)
		"stamp":
			# Raise, slam as the copy leaves, hold, lift.
			var every: float = round_now().every
			var part := fposmod(mode_time, every)
			if sent == prints.size() and part > 0.75 or mode_time > STAMP + (prints.size() - 1) * every + 0.6: _sprite("hover", beat, pos, tint)
			else: _sprite("stamp", 0 if part < STAMP - 0.06 else (1 if part < STAMP else (2 if part < STAMP + 0.22 else 3)), pos, tint)
		"glitch": _sprite("glitch", minf(3, mode_time / 1.2 * 4) if not game.motion_enabled else mode_time * 9, pos, tint)
		_: _sprite("hover", beat, pos, tint)
