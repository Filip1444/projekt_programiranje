extends "res://global/story/district.gd"
## District four: the Foundry. Cinder is armed, so scrap barricades are shot and
## CRUCIBLE is beaten by breaking its coolant tanks, then the fire inside it.

const SHEET := preload("res://c1/assets/bosses/crucible.png")
const SECOND_SHEET := preload("res://c1/assets/bosses/crucible_two.png")
const PARTS := preload("res://c1/assets/bosses/crucible_parts.png")
const CELL := Vector2(304, 224)
## Row, frames and the first of them.
const MOVES := {"stoke": [0, 8], "pour": [1, 6], "fling": [1, 2, 6], "vent": [2, 6], "cast": [3, 6], "lay": [3, 2, 6], "splash": [4, 4], "cool": [4, 4, 4],
	"intake": [15, 4], "backfire": [15, 4, 4], "gate": [16, 5]}
## Its second stage has a sheet of its own: six rows for every number of jaws lost, then the
## change from one stage to the other, and its end.
const SECOND := {"stoke": [0, 8], "pour": [1, 6], "fling": [1, 2, 6], "vent": [2, 6], "cast": [3, 6], "lay": [3, 2, 6], "splash": [4, 4], "strain": [4, 4, 4],
	"open": [5, 4], "kneel": [5, 2, 4], "hurt": [5, 2, 6], "split": [36, 8], "down": [37, 8], "out": [38, 4]}
const TORN := 6
## The first sheet repeats its first five rows for one tank lost, and two.
const WORN := 5
## How far each cell has moved and turned from the plain one: x, y, degrees. The art script prints these.
const LEANS := {"stoke": [Vector3(0, 1, -1.1), Vector3(1.1, 3.6, 0.6), Vector3(1.6, 1, 1.9), Vector3(1.1, -1.6, 2.1), Vector3(0, 1, 1.1), Vector3(-1.1, 3.6, -0.6), Vector3(-1.6, 1, -1.9), Vector3(-1.1, -1.6, -2.1)], "pour": [Vector3(0, 0, 0), Vector3(0, -2, 4), Vector3(0, 1, -2), Vector3(0, 4, -8), Vector3(0, 3, -7), Vector3(0, 0, -3)], "fling": [Vector3(4, -3, 7), Vector3(0, -1, 3)], "vent": [Vector3(0, 0, -2), Vector3(4, -1.5, 3.5), Vector3(8, -3, 9), Vector3(-7, 4, -7), Vector3(-4, 3, -5), Vector3(0, 0, -1)], "cast": [Vector3(0, 0, 2), Vector3(0, 2, -3), Vector3(0, 2, -3), Vector3(0, 2, -3), Vector3(0, 2, -3), Vector3(5, 0, 8)], "lay": [Vector3(-8, 6, -9), Vector3(-3, 2, -4)], "splash": [Vector3(14, -4, 12), Vector3(17, 3, 14), Vector3(9.5, 3, 5.5), Vector3(2, 3, -3)], "cool": [Vector3(0, 0, 3), Vector3(0, 2.5, -0.5), Vector3(0, 5, -4), Vector3(0, 7, -4)], "intake": [Vector3(0, 16, 0), Vector3(1.6, 17, 1.3), Vector3(4.4, 19, 3.7), Vector3(6, 20, 5)], "backfire": [Vector3(-10, 4, -10), Vector3(16, -4, 14), Vector3(9.5, -0.5, 8.5), Vector3(3, 3, 3)], "gate": [Vector3(6, 20, 5), Vector3(6, 20, 5), Vector3(6, 20, 5), Vector3(6, 19, 5), Vector3(6, 20, 5)]}
## Places on the plain cell: what it turns about, its door, and the two windows in its belly.
const MIDDLE := Vector2(166, 124)
const DOOR := Vector2(124, 140)
const WINDOWS := [Vector2(177, 153), Vector2(205, 151)]
## Its empty hand as it lowers a coolant tank, measured the same way.
const HAND := [Vector2(97, 26), Vector2(66, 74), Vector2(39, 126), Vector2(40, 132)]
## The mouths of its chimneys from the middle of the cell, whole and once one is bent.
const CHIMNEYS := [[Vector2(36, -104), Vector2(76, -90), Vector2(106, -62)], [Vector2(36, -104), Vector2(98, -74), Vector2(106, -62)]]
## How long its fire and its steam are announced: shorter with every piece of armor.
const WARNINGS := [0.92, 0.84, 0.76, 0.7, 0.65]
## The second of two follows straight from the first.
const FOLLOW := 0.64
const RECOVER := 0.12
## Pretending: the ladle or the arms go up, but nothing burns and nothing hisses.
const FEINT := 0.55
## Whoever believed it and jumped has to be down again before the real one.
const AFTER_FEINT := 0.8
const STRIKE := 0.25
const AHEAD := 610.0
const LEANS_IN := 520.0
## How long the tank hangs there, or the door stands open. Three hits need longer than one.
const CHANCES := [2.5, 2.2, 2.0, 2.5, 2.4]
const CORE_HITS := 3
const DOWN_TIME := 4.0
## When its knees give, when it hits the roof, and when the fire goes out.
const BUCKLES := 1.1
const DROPS := 1.75
const GOES_OUT := 2.4
## How long the last of the steam takes to tear apart.
const VAPOR := 0.6
const SCRAP := Vector2(70, 164)
const EMBER := Color("ff9a2a")
const COLD := Color("85777a")

const CHAPTER := {
	"id": "foundry", "district": 3, "title": "THE FOUNDRY", "runner": "cinder", "play": "district", "script": "res://c1/districts/foundry.gd",
	"boss": {"id": "crucible", "name": "CRUCIBLE", "color": Color("ffa04a"), "sheet": "res://c1/assets/bosses/crucible.png", "cell": Vector2(304, 224), "faces_left": true},
	"collected": "RECORDS SAVED",
	"objective": "Carry the packet through the Foundry and put out CRUCIBLE.",
	"edge": "FORGE ROUNDS  /  One shot breaks drones and barricades.", "kit": [], "perks": [],
	"before": [
		["cinder", "Eleven YEARS I fed that fire! Told us it was scrap! Old drives, dead hardware, they said!", "angry"],
		["dispatch", "It was people's records.", "sad"],
		["cinder", "Yeah... worked that out the week they swapped us for machines. Machines don't read the labels, see", "sad"],
		["dispatch", "Can it be put out?"],
		["cinder", "It's got a Governor for a stove now! Big lad, name of CRUCIBLE! Gonna take some PERSUADING!"],
		["cinder", "Hold the packet? Nah nah nah, I'll pop it down right here where I can see it!"]
	],
	"calls": [
		{"x": 130, "who": "cinder", "line": "Morning, crushers! Don't mind them,\nthey're only grumpy when they're awake!"},
		{"x": 4500, "who": "cinder", "line": "Scrap walls! Give 'em one round each!\nThese arms hate distance, so get CLOSE!"},
		{"x": 9300, "who": "cinder", "line": "That belt's tonight's batch! Grab\nwhat you can reach, go go GO!"},
		{"x": 17640, "who": "unknown", "mood": "panicked", "line": "...slowed the next cr-crusher down\ndon't thank me. don't st— stop"},
		{"x": 20900, "who": "cinder", "mood": "surprised", "line": "WHOA! Somebody just saved my skin!\nDispatch, was that you?!"},
		{"x": 23500, "who": "dispatch", "line": "No. The same voice as in the ward.\nIt keeps helping us. Why?"},
		{"x": 33060, "who": "cinder", "line": "Three tanks keep it cool, yeah?\nLet's see the big lad SWEAT!"},
		{"done": 3, "who": "cinder", "mood": "angry", "line": "Belly's cracked! When it opens up,\ngive it EVERYTHING!"},
		{"last": 0, "clock": 3.4, "who": "cinder", "mood": "panicked", "line": "Nobody's minding the pressure! She'll\ntake the whole block with her!"},
		{"last": 6, "who": "cinder", "line": "That's it, easy girl! Eleven years\nand I still know where it hurts!"}
	],
	"after": [
		["crucible", "FUEL... FUEL... FU..."],
		["cinder", "Out like a light... first dark night this place has ever had. Would you look at that"],
		["dispatch", "Cinder, where is the packet?"],
		["cinder", "On the belt, right behind m— no. No no NO! I needed both hands! It was ten seconds!", "panicked"],
		["unknown", "ten was en-enough. a drone has it. it's on an armored freight, heading for the Arch— Archive"],
		["dispatch", "You again. Get OFF this channel.", "angry"],
		["unknown", "I turned the cameras. I slowed the crusher. and I have to t-tell you something you won't like", "sad"],
		["switch", "my name's Switch. you're not k-killing Governors, you're breaking their bodies. the rest goes home to The H.E.X.A", "sad"],
		["cinder", "Say that again. Slowly.", "angry"],
		["switch", "four down. four sixths of it awake in one pl— place. you've been... putting it back together", "sad"]
	]
}

const COURSE := [
	# The loading belts: every move once, then the first walls and a drone.
	[750, "crusher"], [1130, "crusher"], [1560, "ingots"], [2020, "gap", 160], [2500, "valve"], [2950, "pipe"],
	[3500, "pad"], [3772, "door", 300], [4300, "gap", 160], [4850, "crate"], [5550, "scrap"], [6150, "scrap"],
	[6700, "climb"], [7000, "door", 124], [8250, "crusher"], [8700, "drone"], [9200, "ingots"], [9650, "scrap"],
	[10100, "door", 0], [10450, "hoist"],
	# The crusher line: presses in pairs, walls between them, one wall right after a press.
	[11600, "crusher"], [12020, "crate"], [12440, "crusher"], [12950, "scrap"], [13400, "pipe"], [13850, "gap", 170],
	[14400, "valve"], [14820, "crusher"], [15260, "scrap"], [15760, "door", 0], [16100, "drone"], [16600, "climb"], [17330, "door", 124],
	[18200, "crusher"], [18620, "crusher"], [19050, "lift", 125, [[330, 0, 96], [320, 96, 20], [330, 20, 110], [320, 110, 0]]],
	[21350, "crusher"],
	# Over the fire: holes in the gantry, thrown slag, drones and walls.
	[22450, "lift", 130, [[340, 0, 110], [330, 110, 10], [470, 10, 100, true], [330, 100, 130], [340, 130, 0]]], [25350, "scrap"],
	[25800, "snare"], [26250, "drone"], [26700, "crusher"], [27150, "gap", 180], [27700, "climb"], [28430, "door", 124],
	[29250, "scrap"], [29700, "snare"], [30150, "pad"], [30422, "door", 300], [30950, "gap", 180], [31400, "scrap"], [31850, "pipe"], [32300, "snare"]
]
## What CRUCIBLE does until it is too hot, one entry per piece of armor: groups, each of them in any
## order. "one" and "two" are fire or steam, in a row, "fake" is a feint. "cast" is a slab on the roof,
## "hang" a plate on chains, "twin" both of them close together. "draft" is its breath, see below.
const ROUNDS := [
	[["cast"], ["one"], ["cast"], ["one"]],
	[["hang", "two"], ["cast", "one"]],
	[["two", "fake", "cast"], ["draft"]],
	[["two", "fake"], ["twin"]],
	[["fake", "two"], ["two", "one"], ["twin"]]
]
## A casting: poured into the mold in its hand, then set down in the runner's way. While it
## glows, a round splashes it back at CRUCIBLE and heats it up. Once it has set it is iron:
## over the slab, or under the plate. The plate hangs too high for a shot from the roof.
const LAYS := 1.0
const CAST := 1.3
const HOT := {"slab": 1.0, "sheet": 1.2}
const CLEARS := 1.75
const TWIN := 0.15
const FLIES := 0.32
const SPLASH := 0.6
## Its own fires warm it as well: a round that ran its course counts for one casting.
const TOO_HOT := 0.8
## Pause after an attack: shorter with every piece of armor.
const PAUSES := [1.0, 0.85, 0.7, 0.62, 0.5]
## The backdraft: it kneels and breathes in, and its windows fill. When both are full the door
## stands open in front of the gun. A round through it sends the blast back inside, and the tank
## comes at once. A round that lands while the shutters have only begun to part jams them:
## whoever fires on seeing the gap is right on time, whoever never stopped is early.
## Untouched or jammed, the scrap comes back out as a low wave.
const INTAKE := 2.2
const VALVE_OUT := 0.5
const VALVE_OPEN := 0.85
const KICK := 0.75
const SPIT := 0.4
const WAVE_SPEED := 200.0
const WAVE_CELL := Vector2(136, 48)

## Six jaws hold the bare heart, one for every hit it takes. They come off in this order.
const JAWS := [210.0, 330.0, 90.0, 150.0, 270.0, 30.0]
## The change to the second stage: when each frame of it begins, and how long it all takes.
const SPLIT := [0.0, 0.3, 0.55, 0.75, 0.95, 1.2, 1.65, 1.8]
const DOOR_OFF := 0.55
const CLENCH := 1.65
const SPLIT_TIME := 2.1

var barricades: Array[Dictionary] = []
var distance := AHEAD
var attack := ""
var warning := 0.92
## Fire and steam still to come in this move.
var follow: Array = []
var recent: Array[String] = []
var hurry := false
## Which jaw flies off at the moment.
var flying := 0
## Where it lies once it is beaten, or INF.
var remains := INF
var plan: Array = []
var wait := 0.0
var core := CORE_HITS
var flash := 0.0
## Seconds since the last jaw came off.
var hit_age := 9.0
var tank_fall := -1.0
var tank_x := 0.0
var jammed := false
## The scrap on its way: {x, hit}, or {}.
var wave := {}
## How many castings' worth of heat is in it, and how full its windows are so far.
var heat := 0
var needle := 0.0
## Metal on its way back: {from, t}, or {}.
var flung := {}
## Steam that has left it, which outlives the blast: {x, t}, or {}.
var vapor := {}
## Whether this cast is the plate, and whether it is out of its hand.
var hanging := false
var laid := false

func configure() -> void:
	folder = "res://c1/assets/districts/foundry/"
	smoke = Color("e08a56")
	sections = [100.0, 11000.0, 22000.0, 33000.0]
	section_names = ["THE LOADING BELTS", "THE CRUSHER LINE", "OVER THE FIRE", "CRUCIBLE"]
	section_hints = ["Every open hatch has a record you can still save.", "Slide under the presses. Shoot the walls.", "Mind the holes. It's a long way down.", ""]
	course = COURSE
	low_skins = ["ingots", "valve", "crate", "slab"]
	high_skins = ["crusher", "pipe", "hoist", "sheet"]
	climb_skins = ["ingots", "valve", "crate"]
	pad_sprite = "bellows"
	tower_sprite = "chimney"
	snare_skin = "slag"
	extra_sprites = ["scrap", "rubble", "tank", "melt", "flame", "puff", "slab_hot", "sheet_hot", "overhead", "column", "scrapwave", "belt", "feed", "lift", "lift_arrow", "lift_wheel", "lift_chain", "lift_weight"]
	alive = {
		"ingots": [["glow", Rect2(17, 9, 14, 4), Color(1, 0.75, 0.3, 0.6), 1.9], ["puff", Vector2(24, 3), Color(0.75, 0.6, 0.55, 0.35), 18.0, 1.8]],
		"valve": [["puff", Vector2(3, 34), Color(1, 0.9, 0.8, 0.5), 20.0, 1.2], ["blink", Rect2(33, 33, 3, 3), Color("ff5a2a"), 1.1]],
		"crate": [["blink", Rect2(8, 6, 2, 2), Color("ff5a2a"), 0.9], ["blink", Rect2(24, 5, 2, 2), Color("ff5a2a"), 1.3], ["blink", Rect2(40, 7, 2, 2), Color("ff5a2a"), 0.7]],
		"slab": [["puff", Vector2(14, 4), Color(0.7, 0.62, 0.58, 0.35), 20.0, 2.0], ["puff", Vector2(36, 4), Color(0.7, 0.62, 0.58, 0.3), 16.0, 2.5]],
		"slag": [["flicker", Rect2(12, 14, 34, 34), 0.72], ["spark", Vector2(26, 8), Color("ffcf5c"), 1.3]],
		"crusher": [["glow", Rect2(44, 107, 8, 8), Color("fff0ea"), 1.3], ["flicker", Rect2(5, 160, 86, 6), 0.6], ["puff", Vector2(73, 72), Color(1, 0.9, 0.8, 0.4), 16.0, 1.7]],
		"pipe": [["puff", Vector2(68, 104), Color(1, 0.9, 0.8, 0.45), 18.0, 1.3], ["flicker", Rect2(17, 94, 16, 3), 0.5], ["flicker", Rect2(63, 94, 14, 3), 0.5]],
		"hoist": [["drip", Vector2(26, 124), Color("ffb03a"), 34.0, 1.6], ["glow", Rect2(24, 162, 45, 3), Color(1, 0.85, 0.4, 0.7), 1.5]],
		"sheet": [["drip", Vector2(84, 134), Color("c9a27c"), 26.0, 1.9], ["puff", Vector2(47, 74), Color(0.7, 0.62, 0.58, 0.35), 18.0, 2.1]],
		"bellows": [["puff", Vector2(8, 24), Color(1, 0.9, 0.8, 0.45), 16.0, 1.4], ["puff", Vector2(142, 24), Color(1, 0.9, 0.8, 0.45), 16.0, 1.6]],
		"chimney": [["flicker", Rect2(28, 127, 16, 28), 0.6], ["puff", Vector2(35, 0), Color(0.45, 0.36, 0.36, 0.6), 34.0, 2.2]],
		"scrap": [["spark", Vector2(18, 86), Color("ffb03a"), 2.1], ["flicker", Rect2(26, 111, 23, 24), 0.5]]
	}
	collect_name = "RECORDS"
	stumble_words = "THE FOUNDRY STOPPED YOU"
	armed = true
	boss_stumble = "CRUCIBLE BURNED YOU"
	ledge_post = Color("241614")
	backdrop_fill = Color("140a09")
	late_tint = Color("d99a86")
	roof_edge = Color("5a3324")
	hints = [
		[100, 1250, "slide"], [1260, 1640, "Press {jump} to vault the ingots."], [1700, 2100, "Hold {jump} at the edge for a long jump."],
		[3000, 3700, "Jump onto the bellows. It throws you high."], [4950, 6250, "Too tall to jump. Shoot the wall with {fire}."],
		[6300, 7000, "Hold {jump} to run up the wall."], [8350, 8750, "Shoot the drone with {fire}."]
	]

# --- Barricades ------------------------------------------------------------

func setup(from: int, carried: int) -> void:
	barricades.clear()
	remains = INF
	super.setup(from, carried)

func place(item: Array) -> bool:
	if item[1] != "scrap": return false
	barricades.append({"x": float(item[0]), "broken": false})
	return true

func scrap_rect(wall: Dictionary) -> Rect2: return Rect2(wall.x + 4, game.FLOOR - SCRAP.y + 6, SCRAP.x - 8, SCRAP.y - 6)

func break_wall(wall: Dictionary) -> void:
	wall.broken = true
	game.play_sound("drone_down")
	for part in 3: game.burst(Vector2(wall.x + 35, game.FLOOR - 30 - part * 45), 9, [AMBER, Color("a64d24"), Color("82634f")][part])

func update_extra(dt: float, body: Rect2) -> void:
	if game.motion_enabled and game.x > CAUGHT - 700 and game.x < CAUGHT:
		var beat: float = fposmod((game.x - CAUGHT) / 345.0 / POUND, 1.0)
		if beat >= 0.2 and beat - dt / POUND < 0.2: game.play_sound("thud")
	for wall in barricades:
		if wall.broken or game.entangled_time > 0 or not body.intersects(scrap_rect(wall)): continue
		break_wall(wall)
		hurt("HIT THE SCRAP WALL")
	barricades = barricades.filter(func(wall: Dictionary) -> bool: return wall.x > game.x - 1200)

func shot_at(sweep: Rect2) -> bool:
	for wall in barricades:
		if not wall.broken and sweep.intersects(scrap_rect(wall)):
			break_wall(wall)
			return true
	if not in_boss() or mode in ["away", "down"]: return false
	for casting in game.obstacles:
		if not casting.has("heat") or not sweep.intersects(cast_rect(casting)): continue
		if casting.heat > 0: _melt(casting)
		else:
			game.gunplay.fx.add("ricochet", Vector2(casting.x, sweep.get_center().y))
			game.play_sound("ricochet")
		return true
	if mode == "tank" and sweep.intersects(tank_rect()):
		_break_tank()
		return true
	if mode == "open" and sweep.intersects(core_rect()):
		_hit_core()
		return true
	if mode == "intake" and valve_out() > 0 and sweep.intersects(relief_rect()):
		if valve_open(): _backfire()
		else: _jam()
		return true
	# Everything else rings off the iron.
	if sweep.intersects(iron_rect()):
		game.gunplay.fx.add("ricochet", Vector2(iron_rect().position.x, sweep.get_center().y))
		game.play_sound("ricochet")
		return true
	return false

# --- CRUCIBLE --------------------------------------------------------------

func stage() -> int: return clampi(boss_armor - armor, 0, ROUNDS.size() - 1)
func cracked() -> bool: return armor <= 2
func boss_x() -> float: return game.x + distance
## The tank in its hand, once it is all the way down.
func tank_rect() -> Rect2: return Rect2(boss_x() - CELL.x / 2 + HAND[3].x - 25, game.FLOOR - 79, 50, 74)
func cast_rect(casting: Dictionary) -> Rect2:
	return Rect2(casting.x, game.FLOOR - 53, 48, 53) if casting.skin == "slab" else Rect2(casting.x, game.FLOOR - HEAD_ROOM - 80, 94, 80)
## Castings it takes until it has to cool down. Without its tanks one is enough.
func limit() -> int: return 1 if cracked() else 2
## The bare heart while it kneels with its jaws open.
func core_rect() -> Rect2: return Rect2(boss_x() - 62, game.FLOOR - 96, 70, 74)
func chance() -> float: return CHANCES[stage()]
func iron_rect() -> Rect2: return Rect2(boss_x() - 40, game.FLOOR - 170, 110, 166)

func begin_boss() -> void:
	distance = 1150
	attack = ""
	core = CORE_HITS
	flash = 0
	hit_age = 9.0
	remains = INF
	recent.clear()
	follow.clear()
	hurry = false
	tank_fall = -1
	jammed = false
	wave = {}
	flung = {}
	vapor = {}
	needle = 0
	heat = 0
	_new_round(1.6)

func _new_round(pause: float) -> void:
	plan = []
	for group in ROUNDS[stage()]:
		var left: Array = group.duplicate()
		while not left.is_empty(): plan.append(_choose(left.pop_at(dice.randi() % left.size())))
	wait = pause
	set_mode("walk")

## High or low by chance, but never the same three times.
func _lane() -> String:
	var lane := "high" if dice.randf() < 0.5 else "low"
	if recent.size() >= 2 and recent[-1] == lane and recent[-2] == lane: lane = other(lane)
	recent.append(lane)
	return lane

static func other(lane: String) -> String: return "low" if lane == "high" else "high"

func _choose(kind: String) -> String:
	match kind:
		"one": return _lane()
		"two":
			var first := _lane()
			recent.append(other(first))
			return first + "-" + other(first)
		"fake": return "fake-" + _lane()
	return kind

func valve_open() -> bool: return mode == "intake" and not jammed and mode_time >= INTAKE and mode_time < INTAKE + VALVE_OPEN
## How far the valve has swung out, 0 to 1.
func valve_out() -> float:
	match mode:
		"intake": return clampf((mode_time - INTAKE + VALVE_OUT) / (VALVE_OUT * 0.6), 0, 1)
		"backfire": return 1.0
		"spit": return clampf(1 - mode_time / SPIT, 0, 1)
	return 0.0
## The door once it kneels: where a standing shot goes.
func relief_rect() -> Rect2: return Rect2(boss_x() - 56, game.FLOOR - 98, 66, 78)
func wave_rect() -> Rect2: return Rect2(wave.x - 44, game.FLOOR - 30, 92, 30)

func _jam() -> void:
	jammed = true
	game.gunplay.fx.add("ricochet", relief_rect().get_center())
	game.play_sound("ricochet")
	game.burst(relief_rect().get_center(), 8, AMBER)

## Sets the casting down where its hand is.
func _lay() -> void:
	laid = true
	var skin := "sheet" if hanging else "slab"
	add_obstacle(boss_x() - 120 - (47 if hanging else 24), skin)["heat"] = HOT[skin]
	game.play_sound("land")
	if not hanging and game.motion_enabled: game.shake = maxf(game.shake, 4)
	for side in [-1, 1]: game.burst(Vector2(boss_x() - 120 + side * 24, game.FLOOR - (110 if hanging else 8)), 6, EMBER)

func _melt(casting: Dictionary) -> void:
	game.obstacles.erase(casting)
	var at := cast_rect(casting).get_center()
	flung = {"from": at, "t": 0.0}
	game.play_sound("ricochet")
	for part in 3: game.burst(at, 9, [Color("fff4b8"), AMBER, EMBER][part])

func _splashed() -> void:
	flung = {}
	heat += 1
	game.play_sound("drone_down")
	if game.motion_enabled: game.shake = maxf(game.shake, 6)
	for part in 2: game.burst(Vector2(boss_x() - 40, game.FLOOR - 95), 12, [AMBER, EMBER][part])
	set_mode("splash")

func _backfire() -> void:
	var at := relief_rect().get_center()
	heat = limit()
	set_mode("backfire")
	game.play_sound("drone_down")
	for part in 3: game.burst(at + Vector2(part * 45, -part * 30), 12, [Color("fff4b8"), EMBER, Color("82634f")][part])
	if game.motion_enabled: game.shake = maxf(game.shake, 8)

func _update_wave(dt: float, body: Rect2) -> void:
	if wave.is_empty(): return
	wave.x -= WAVE_SPEED * dt
	if not wave.hit and body.intersects(wave_rect()):
		wave.hit = true
		hurt("HIT BY ITS SCRAP")
	if wave.x < game.x - 500: wave = {}

func update_boss(dt: float, body: Rect2) -> void:
	_update_wave(dt, body)
	flash = maxf(0, flash - dt)
	hit_age += dt
	if tank_fall >= 0: tank_fall += dt
	if not vapor.is_empty():
		vapor.t += dt
		if vapor.t <= STRIKE: vapor.x = boss_x() - 44
		if vapor.t > STRIKE + VAPOR: vapor = {}
	for casting in game.obstacles:
		if casting.has("heat"): casting.heat = maxf(0, casting.heat - dt)
	if mode == "intake": needle = maxf(needle, clampf(mode_time / INTAKE, 0, 1))
	else: needle = move_toward(needle, clampf(heat / float(limit()), 0, 1) if mode != "tank" else 1 - mode_time / chance(), dt * 2)
	if not flung.is_empty():
		flung.t += dt
		if flung.t >= FLIES: _splashed()
	# Once its fire is the target it leans in, near enough for a shotgun.
	var want := LEANS_IN if mode in ["intake", "open"] or (mode == "hot" and cracked()) else AHEAD
	match mode:
		"walk":
			if mode_time >= wait and flung.is_empty(): _next()
		"cast":
			want = AHEAD + 60
			if mode_time >= LAYS and not laid: _lay()
			if mode_time >= CAST:
				wait = TWIN if hurry else CLEARS
				hurry = false
				set_mode("walk")
		"splash":
			want = AHEAD + 40
			if mode_time >= SPLASH:
				wait = 0.35
				set_mode("walk")
				if heat >= limit(): _overheat()
		"hot":
			if mode_time >= TOO_HOT:
				set_mode("open" if cracked() else "tank")
				game.play_sound("phase")
		"warn":
			if mode_time >= warning:
				set_mode("strike")
				game.play_sound("jump")
				if attack == "high": vapor = {"x": boss_x() - 44, "t": 0.0}
		"strike":
			want = AHEAD - 25
			if mode_time < STRIKE and body.intersects(lane_rect(attack)):
				hurt("BURNED BY THE FIRE" if attack == "low" else "SCALDED BY THE STEAM")
				# Whoever is caught gets the second one spared.
				follow.clear()
			if mode_time > STRIKE + RECOVER:
				if follow.is_empty():
					wait = PAUSES[stage()] * dice.randf_range(0.85, 1.5)
					set_mode("walk")
				else: _warn(follow.pop_front(), FOLLOW)
		"feint":
			if mode_time >= FEINT: _warn(attack, maxf(AFTER_FEINT, WARNINGS[stage()]))
		"intake":
			# It holds its breath, and so does the music. The game fades it back in on its own.
			if is_instance_valid(game.music_player): game.music_player.volume_db = lerpf(game.music_player.volume_db, -60, minf(1, dt * 6))
			if mode_time >= INTAKE and mode_time - dt < INTAKE: game.play_sound("phase")
			if mode_time >= INTAKE + (0.3 if jammed else VALVE_OPEN):
				set_mode("spit")
				game.play_sound("land")
		"spit":
			if mode_time >= SPIT and mode_time - dt < SPIT:
				wave = {"x": boss_x() - 100, "hit": false}
				game.play_sound("jump")
			if mode_time > SPIT and (wave.is_empty() or wave.x < game.x - 90):
				# All that is left in it is heat.
				heat = limit()
				wait = 0.3
				set_mode("walk")
		"backfire":
			want = AHEAD + 45
			if mode_time >= KICK:
				set_mode("tank")
				game.play_sound("phase")
		"tank", "open":
			if mode_time >= chance():
				heat = 0
				_new_round(0.9)
		"split":
			want = AHEAD + 45
			for moment in [[DOOR_OFF, "slam", 12.0], [CLENCH, "land", 7.0]]:
				if mode_time < moment[0] or mode_time - dt >= moment[0]: continue
				game.play_sound(moment[1])
				if game.motion_enabled: game.shake = maxf(game.shake, moment[2])
				game.burst(core_rect().get_center(), 18, EMBER)
			if mode_time > SPLIT_TIME: _new_round(0.4)
		"stagger":
			want = AHEAD + 35
			if mode_time > 1.5: _new_round(0.6)
		"down":
			_fall(dt)
			return
	distance = lerpf(distance, want, minf(1, dt * (2.5 if mode == "walk" else 7.0)))

## Red all over: now it has to let the heat out, whatever it had planned.
func _overheat() -> void:
	plan.clear()
	set_mode("hot")
	game.play_sound("slam")

func _warn(lane: String, time: float) -> void:
	attack = lane
	warning = time
	set_mode("warn")

## Its last seconds: everything in it burns at once, its knees give, and the fire goes out.
func _fall(dt: float) -> void:
	if mode_time < BUCKLES: distance = lerpf(distance, AHEAD + 40, minf(1, dt * 5))
	else: distance -= game.SPEED * pace() * dt * clampf((mode_time - BUCKLES) / (DROPS - BUCKLES), 0, 1)
	for moment in [[BUCKLES, "land", 5.0], [DROPS, "slam", 14.0], [GOES_OUT, "drone_down", 0.0], [GOES_OUT + 0.45, "land", 0.0]]:
		if mode_time < moment[0] or mode_time - dt >= moment[0]: continue
		game.play_sound(moment[1])
		if game.motion_enabled: game.shake = maxf(game.shake, moment[2])
		if moment[0] == DROPS: for side in [-1, 1]: game.burst(Vector2(boss_x() + side * 70, game.FLOOR - 6), 16, [AMBER, EMBER][int(side > 0)])
	remains = boss_x()
	if mode_time > DOWN_TIME: win()

func _next() -> void:
	if plan.is_empty():
		if heat < limit(): heat += 1
		if heat >= limit(): _overheat()
		else: _new_round(0.5)
		return
	var move: String = plan.pop_front()
	attack = move
	if move == "twin":
		# One on the roof and one on chains, whichever comes first.
		move = "cast" if dice.randf() < 0.5 else "hang"
		plan.push_front("hang" if move == "cast" else "cast")
		hurry = true
	if move in ["cast", "hang"]:
		attack = move
		hanging = move == "hang"
		laid = false
		set_mode("cast")
		game.play_sound("phase")
		return
	if move == "draft":
		jammed = false
		set_mode("intake")
		return
	if move.begins_with("fake-"):
		attack = move.trim_prefix("fake-")
		set_mode("feint")
		return
	follow = Array(move.split("-"))
	_warn(follow.pop_front(), WARNINGS[stage()])

func _break_tank() -> void:
	var at := tank_rect().get_center()
	break_armor(at)
	game.burst(at, 18, Color("c6dcd6"))
	tank_fall = 0
	tank_x = at.x
	core = CORE_HITS
	heat = 0
	# The last tank takes the furnace door with it.
	set_mode("split" if cracked() else "stagger")

## How many of the six jaws are gone.
func jaws_lost() -> int: return clampi((2 - armor) * CORE_HITS + CORE_HITS - core, 0, JAWS.size()) if cracked() else 0

func _hit_core() -> void:
	flying = jaws_lost()
	core -= 1
	flash = 0.12
	hit_age = 0
	var at := core_rect().get_center()
	game.burst(at, 10, AMBER)
	if core > 0:
		game.play_sound("land")
		return
	core = CORE_HITS
	heat = 0
	break_armor(at)
	if armor > 0:
		set_mode("stagger")
		return
	set_mode("down")

func boss_hint() -> String:
	match mode:
		"warn", "strike": return slide_words() if attack == "high" else "Press {jump} to jump the fire."
		"intake": return "Too early. The door is stuck." if jammed else ("Shoot into the door with {fire}." if valve_open() else "It is breathing in. Hold your fire until the door opens.")
		"spit": return "Press {jump} to jump the scrap."
		"backfire": return "Right down its throat."
		"tank": return "Shoot the coolant tank with {fire}."
		"open": return "Its jaws are open. Shoot the heart with {fire}."
		"down": return "Keep running."
		"hot": return "Too hot. It has to cool down."
	for casting in game.obstacles:
		if casting.get("heat", 0.0) > 0: return ("Jump and shoot" if casting.skin == "sheet" else "Shoot") + " the casting with {fire} while it glows."
	return "Shoot its castings while they glow. " + ("The heat forces its jaws open." if cracked() else "When its windows are full, it has to open up.")

# --- Drawing ---------------------------------------------------------------

func draw_extra(camera: float) -> void:
	# The river of metal, seen through every hole in the gantry.
	var melt: Texture2D = sprites.melt
	for gap in game.gaps:
		var left := maxf(gap.x - camera, 0)
		var right := minf(gap.y - camera, 1280)
		var tile := floorf((left + camera) / 96) * 96 - camera
		while tile < right:
			var a := maxf(left, tile)
			var b := minf(right, tile + 96)
			if b > a: game.draw_texture_rect_region(melt, Rect2(a, game.FLOOR + 20, b - a, 180), Rect2(a - tile, 0, b - a, 180))
			tile += 96
		for edge in [gap.x - camera - 6, gap.y - camera]:
			if edge > -10 and edge < 1290 and right > left:
				game.draw_rect(Rect2(edge, game.FLOOR + 2, 6, 198), Color("2a1713"))
				game.draw_rect(Rect2(edge if edge > gap.x - camera else edge + 4, game.FLOOR + 2, 2, 198), Color("c45a18"))
	if game.motion_enabled:
		for spark in 16:
			var life := fposmod(game.clock * (0.16 + spark % 5 * 0.03) + spark * 0.37, 1.0)
			var at := Vector2(fposmod(spark * 211.0 - camera * (0.5 + spark % 3 * 0.2) + sin(game.clock + spark) * 14, 1300.0), 700 - life * 480)
			game.draw_rect(Rect2(at.round(), Vector2(3, 3) if spark % 3 else Vector2(2, 2)), Color(EMBER, 0.65 * (1 - life)))
	if last != null and is_finite(remains) and absf(remains - camera - 640) < 900:
		draw_cell(SECOND_SHEET, CELL, SECOND.out[0], 3, Vector2(remains - camera, game.FLOOR - CELL.y / 2 + 1), COLD)
	for wall in barricades:
		var px: float = wall.x - camera
		if px < -120 or px > 1300: continue
		if wall.broken:
			game.draw_texture(sprites.rubble, Vector2(px - 11, game.FLOOR - 20))
			continue
		if game.controls.contrast: game.draw_rect(Rect2(px - 4, game.FLOOR - SCRAP.y - 4, SCRAP.x + 8, SCRAP.y + 4), Color.WHITE)
		LIVELY.draw(game, sprites.scrap, Vector2(px, game.FLOOR - SCRAP.y), 0.0, alive.scrap, wall.x)
		# Marked as soon as the shotgun gets that far.
		if wall.x > game.x and game.gunplay.reaches(wall.x): game.markers.target(Vector2(px + 35, game.FLOOR - SCRAP.y - 24))

## For the cutscenes: the sheet and the row of a pose.
func scene_move(move: String) -> Array:
	if move == "cracked": return [SECOND_SHEET, [SECOND.down[0], 1]]  # Beaten: the heart bare, every jaw gone
	return [SHEET, MOVES[move]] if MOVES.has(move) else [SECOND_SHEET, SECOND[move]]

func _sprite(move: String, frame: float, pos: Vector2, tint: Color = Color.WHITE) -> void:
	if cracked():
		var second: Array = SECOND[move]
		draw_cell(SECOND_SHEET, CELL, second[0] + (TORN * mini(5, jaws_lost()) if second[0] < TORN else 0), int(frame) % int(second[1]) + (second[2] if second.size() > 2 else 0), pos, tint)
		return
	var row: Array = MOVES[move]
	var cell := int(frame) % int(row[1])
	var line: int = row[0]
	if line < WORN: line += WORN * mini(2, boss_armor - armor)
	draw_cell(SHEET, CELL, line, cell + (row[2] if row.size() > 2 else 0), pos, tint)
	if not LEANS.has(move): return
	_draw_windows(pos - CELL / 2, LEANS[move][cell], tint)

## Where a place on the plain cell is, in a cell that leans.
static func leant(lean: Vector3, place: Vector2) -> Vector2: return MIDDLE + (place - MIDDLE).rotated(deg_to_rad(lean.z)) + Vector2(lean.x, lean.y)

## How full a window is, 0 to 1. Each stands for one casting's worth of heat.
func window_fill(which: int) -> float:
	return clampf(needle * limit() - which, 0, 1)

## How hot it is: its two windows fill with fire, one after the other. They go with
## the last tank: from then on a single casting is enough, and its jaws show the rest.
func _draw_windows(corner: Vector2, lean: Vector3, tint: Color) -> void:
	var full := needle > 0.98
	for which in limit():
		var fill := window_fill(which)
		if fill <= 0.02: continue
		var top := 12.0 - 24.0 * fill
		var tick := int(game.clock * 14) + which * 3 if game.motion_enabled else 0
		var layers := [[8.0, top, Color("d8480c")], [8.0, top + 6, Color("ff9a2a")], [5.0, top + 12, Color("ffe08a")]]
		if game.controls.contrast: layers = [[8.0, top, Color.WHITE]]
		for layer in layers:
			if layer[1] >= 11: continue
			var shape := PackedVector2Array([Vector2(-layer[0], 12), Vector2(-layer[0], layer[1] + 2)])
			# Tongues of fire along the top, unless it is full to the frame.
			for tooth in 4: shape.append(Vector2(lerpf(-layer[0], layer[0], (tooth + 0.5) / 4), maxf(-12, layer[1] - (posmod(tick + tooth * 5, 3) + 1 if tooth % 2 else -1))))
			shape.append_array([Vector2(layer[0], layer[1] + 2), Vector2(layer[0], 12)])
			for k in shape.size(): shape[k] = (corner + leant(lean, WINDOWS[which] + shape[k])).round()
			game.draw_colored_polygon(shape, layer[2] * tint)
		if full:
			# Lit all the way: the frame shines too.
			var frame := PackedVector2Array()
			for at in [Vector2(-7, -16), Vector2(7, -16), Vector2(12, -11), Vector2(12, 16), Vector2(-12, 16), Vector2(-12, -11), Vector2(-7, -16)]: frame.append((corner + leant(lean, WINDOWS[which] + at)).round())
			game.draw_polyline(frame, Color("fff4b8"), 3)

## What has just been torn off it, tumbling away: a jaw, or the whole furnace door.
func _draw_flying(pos: Vector2) -> void:
	if not game.motion_enabled: return
	if mode == "split":
		var age := mode_time - DOOR_OFF
		if age >= 0: _draw_part(1, pos - CELL / 2 + DOOR + Vector2(12, 8) + Vector2(-330, -420) * age + Vector2(0, 1100) * age * age, -age * 7)
	elif hit_age < 0.9 and mode in ["open", "stagger", "walk", "down"]:
		var way := Vector2.from_angle(deg_to_rad(JAWS[flying]))
		_draw_part(0, pos - CELL / 2 + DOOR + Vector2(0, 22) + way * 40 + (way * 210 + Vector2(-90, -230)) * hit_age + Vector2(0, 800) * hit_age * hit_age, way.angle() - PI / 2 + hit_age * 13)

func _draw_part(which: int, at: Vector2, angle: float) -> void:
	if at.y > game.FLOOR - 10: return
	game.draw_set_transform(at.round() + shaken(), angle)
	game.draw_texture_rect_region(PARTS, Rect2(-48, -48, 96, 96), Rect2(which * 96, 0, 96, 96))
	game.draw_set_transform(shaken())

## Where the shaking picture is right now, to go back to after turning something.
func shaken() -> Vector2: return Vector2(sin(game.clock * 110), cos(game.clock * 91)) * game.shake if game.controls.use_shake else Vector2.ZERO

## One cloud out of the strip: kind 0 is steam, kind 1 smoke. age runs from 0 to 1. There are three of each.
func _puff(at: Vector2, kind: int, age: float, tint: Color = Color.WHITE, which: int = 0) -> void:
	if age < 0 or age >= 1: return
	game.draw_texture_rect_region(sprites.puff, Rect2((at - Vector2(32, 32)).round(), Vector2(64, 64)), Rect2(int(age * 7) * 64, (kind * 3 + posmod(which, 3)) * 64, 64, 64), tint)

## Clouds one after the other out of a chimney or a hole, each on its own way and in its own time.
func _puffs(at: Vector2, row: int, amount: int, life: float, way: Vector2, tint: Color = Color.WHITE) -> void:
	for k in amount:
		var run: float = (game.clock / life if game.motion_enabled else 0.35) + k / float(amount)
		var turn := int(run) * 7 + k * 3
		var age := fposmod(run, 1.0)
		_puff(at + way * age * (0.8 + turn % 5 * 0.1) + Vector2(turn % 7 - 3, turn % 4 - 2) * (1 + age * 3), row, age, tint, turn)

## The chimneys. The hotter it is, the more comes out, with fire under it.
func _draw_smoke(pos: Vector2) -> void:
	var burning := needle > 0.9 or mode == "hot"
	for k in 3:
		var mouth: Vector2 = pos + CHIMNEYS[int(armor <= 3)][k]
		_puffs(mouth, 1, 4 + int(needle * 3), 1.1, Vector2(-90 - k * 14, -76 - k * 10))
		if not burning and (needle < 0.4 or k != 0): continue
		var tall := (34.0 if burning else 18.0) + (posmod(int(game.clock * 16) + k, 3) * 5 if game.motion_enabled else 0)
		for layer in 3: game.draw_rect(Rect2((mouth + Vector2(-7 + layer * 2 - tall * 0.12, 4 - tall * (1 - layer * 0.26))).round(), Vector2(14 - layer * 4, tall * (1 - layer * 0.26)).round()), [Color("f06a14"), Color("ff9a2a"), Color("fff4b8")][layer])

## Fire on the roof from CRUCIBLE to the runner and past them. It tapers off at both ends and sinks when it is over.
func _fire(boss_at: float) -> void:
	var to := boss_at - 78
	var from := maxf(-40, to - 1000 * clampf(mode_time / 0.1, 0.2, 1))
	var frame := int(game.clock * 16) % 4 if game.motion_enabled else 0
	var left_of_it := 1.0 - clampf((mode_time - STRIKE) / 0.12, 0, 1)
	var x := floorf(from / 12) * 12
	while x < to:
		var tall := roundf(44 * left_of_it * clampf((x + 12 - from) / 90, 0.15, 1) * clampf((to - x) / 40, 0.3, 1))
		if tall > 2: game.draw_texture_rect_region(sprites.flame, Rect2(x, game.FLOOR + 2 - tall, minf(12, to - x), tall), Rect2(fposmod(x, 96), frame * 44, minf(12, to - x), 44))
		x += 12
	if game.controls.contrast and mode_time < STRIKE: _white_box("low", to)

func _white_box(lane: String, to: float) -> void:
	var area := lane_rect(lane, -200, to - 340)
	area.position.x += 340 - game.x
	game.draw_rect(area, Color.WHITE, false, 3)

## A jet of steam out of the door. Every cloud of it swells on the way, and when the jet
## is over each one drifts up and tears apart where it is.
func _draw_vapor(camera: float) -> void:
	if vapor.is_empty(): return
	var after: float = maxf(0, vapor.t - STRIKE)
	var torn := after / VAPOR
	var from: Vector2 = Vector2(vapor.x - camera, game.FLOOR - 80)
	var front := 1050.0 * clampf(vapor.t / 0.12, 0.12, 1)
	var flow := fposmod(minf(vapor.t, STRIKE) * 900, 34.0) if game.motion_enabled else 0.0
	for back in [true, false]:
		var far := flow + (17.0 if back else 0.0)
		var k := 0
		while far < front:
			var young := clampf(far / 210, 0.02, 0.5)
			var age := young if after <= 0 else maxf(young, 0.44) + torn * (0.5 + k % 4 * 0.05)
			var off := Vector2(-far - after * 60, (k * 5 % 9 - 4) * clampf(far / 120, 0, 1) - after * (46 + k % 3 * 26) + (-4 if back else 3))
			_puff(from + off, 0, age, Color("d9b7a0") if back else Color.WHITE, k * 2 + int(back))
			far += 34
			k += 1
	if game.controls.contrast and after <= 0: _white_box("high", from.x)

## A casting on its way: how hot it is, and what it can still be done about.
# --- The press Switch holds up -----------------------------------------------

## Which one it is, and how far Cinder has come when the voice catches it. Until then it pounds.
const STALLED := 18200.0
const CAUGHT := 17640.0
const POUND := 0.7
## Where the foot of it is, measured from where every other press waits. Down is positive.
func stall_drop() -> float:
	if not game.motion_enabled: return 0.0
	var since: float = (game.x - CAUGHT) / 345.0
	if since < 0:
		var part := fposmod(since / POUND, 1.0)
		if part < 0.2: return lerpf(-60, 46, part * part * 25)
		return 46.0 if part < 0.4 else lerpf(46, -60, (part - 0.4) / 0.6)
	# It wants to come down like before, and gets there in jerks. There it stays, shivering.
	if since < 0.9: return lerpf(-60, 0, floorf(since / 0.9 * 7) / 7)
	return -float(posmod(int(game.clock * 24), 3)) if fposmod(game.clock, 0.7) < 0.35 else 0.0

func _draw_stalled(obstacle: Dictionary, ox: float) -> void:
	var foot: float = game.FLOOR - HEAD_ROOM + stall_drop()
	var caught: bool = game.x >= CAUGHT
	game.draw_texture(sprites.gantry, Vector2(ox - 28, game.FLOOR - 216))
	if game.controls.contrast: game.draw_rect(Rect2(ox, foot - 126, 94, 126).grow(4), Color.WHITE)
	for rod in [17, 69]:
		game.draw_rect(Rect2(ox + rod, game.FLOOR - 200, 8, maxf(0, foot - 120 - game.FLOOR + 200)), Color("0d0708"))
		game.draw_rect(Rect2(ox + rod + 1, game.FLOOR - 200, 6, maxf(0, foot - 120 - game.FLOOR + 200)), Color("b08f78"))
	var top := maxf(foot - 126, game.FLOOR - 200)
	game.draw_texture_rect_region(sprites.crusher, Rect2(ox, top, 94, foot - top), Rect2(0, 166 - (foot - top), 94, foot - top))
	if caught:
		# The Governor's light is out, and somebody else's static runs over the iron.
		var eye := Vector2(ox + 47, foot - 56)
		var sides := PackedVector2Array()
		for k in 6: sides.append(eye + Vector2.from_angle(k * PI / 3 + PI / 6) * 17)
		game.draw_colored_polygon(sides, Color("1a0d14"))
		var tick := int(game.clock * 14) if game.motion_enabled else 3
		for k in 7:
			var roll := posmod(hash(tick * 389 + k * 71), 997)
			game.draw_rect(Rect2(ox + roll % 78, foot - 118 + (roll * 7) % 112, 8 + roll % 22, 3), Color([Color("ff8fc8"), Color("3ef4f2"), Color("ffd3ef")][k % 3], 0.9))
	game.markers.chevron(Vector2(ox + 47, game.FLOOR - 14), Vector2.DOWN, AMBER)

# --- The belts -------------------------------------------------------------

## Tonight's batch, on its way into the furnaces. It drops out of the duct from the floor
## above and rides to the fire. A belt stops once its door is shut.
const BELT := 288.0
const RECORD_EVERY := 58.0
## The hood over the start of the belt, and the piece above it that repeats up to the top of the picture.
const FEED := Vector2(76, 62)
const DUCT := 32.0
func draw_props(camera: float) -> void:
	for door in doors:
		var end: float = roundf(door.x - camera)
		if end < -60 or end > 1340 + BELT: continue
		var y: float = door.base - 102
		var moved: float = 0.0 if door.done or not game.motion_enabled else game.clock * 46
		for chain in [BELT * 0.45, 40.0]: game.draw_rect(Rect2(end - chain, 0, 3, y), Color("2b1c1a"))
		for k in int(BELT / RECORD_EVERY) + 1:
			var along := fposmod(k * RECORD_EVERY + moved, BELT + 20)
			# Over the end, and down behind the furnace door.
			var over := maxf(0, along - BELT)
			game.draw_texture(sprites.parcel, Vector2(end - BELT + along - 10, y - 14 + over * over * 0.2).round(), Color(0.78, 0.7, 0.68))
		for tile in int(BELT / 48): game.draw_texture_rect_region(sprites.belt, Rect2(end - BELT + tile * 48, y, 48, 14), Rect2(0, posmod(int(moved / 3), 4) * 14, 48, 14), Color(0.85, 0.8, 0.8))
		# In front of them, so they come out of it.
		var mouth := Vector2(end - BELT - 26, y - FEED.y + 6)
		game.draw_texture_rect_region(sprites.feed, Rect2(mouth, FEED), Rect2(Vector2(0, DUCT), FEED))
		for piece in ceili(mouth.y / DUCT): game.draw_texture_rect_region(sprites.feed, Rect2(mouth - Vector2(0, (piece + 1) * DUCT), Vector2(FEED.x, DUCT)), Rect2(0, 0, FEED.x, DUCT))
	super(camera)

func draw_obstacle(obstacle: Dictionary, ox: float) -> void:
	if obstacle.x == STALLED and obstacle.skin == "crusher" and not in_boss():
		_draw_stalled(obstacle, ox)
		return
	if not obstacle.has("heat"):
		super.draw_obstacle(obstacle, ox)
		return
	var plate: bool = obstacle.skin == "sheet"
	if obstacle.heat <= 0:
		super.draw_obstacle(obstacle, ox)
		return
	var size := Vector2(94, 166) if plate else Vector2(48, 53)
	var part: float = 1 - obstacle.heat / HOT[obstacle.skin]
	var up := HEAD_ROOM - 34 if plate else 0.0
	if plate: game.draw_texture(sprites.gantry, Vector2(ox - 28, game.FLOOR - 216))
	var at := Vector2(ox, game.FLOOR - (200 if plate else 53))
	var middle := Vector2(ox + size.x / 2, game.FLOOR - (HEAD_ROOM + 40 if plate else 26.0))
	if game.controls.contrast: game.draw_rect(Rect2(at + Vector2(0, 86 - up if plate else 0.0), Vector2(size.x, 80 if plate else 53)).grow(5), Color.WHITE)
	else:
		for ring in 3: game.draw_rect(Rect2(middle - (size / 2).min(Vector2(47, 40)) - Vector2.ONE * (5 + ring * 6), (size.min(Vector2(94, 80)) + Vector2.ONE * (10 + ring * 12))), Color(EMBER, 0.13 * (1 - part)))
	game.draw_texture_rect_region(sprites[obstacle.skin + "_hot"], Rect2(at, size - Vector2(0, up)), Rect2(Vector2(int(part * 4) * size.x, up), size - Vector2(0, up)))
	_puffs(middle - Vector2(0, 30), 0, 3, 0.7, Vector2(-26, -60), Color(1, 1, 1, 0.55))
	game.markers.target(middle)

## The metal flying back into its face.
func _draw_flung(camera: float) -> void:
	if flung.is_empty(): return
	var from: Vector2 = flung.from - Vector2(camera, 0)
	var to := Vector2(boss_x() - camera - 34, game.FLOOR - 96)
	for k in 9:
		var part: float = flung.t / FLIES - k * 0.05
		if part <= 0: continue
		var at := from.lerp(to, part) - Vector2(0, sin(part * PI) * (46 + k * 5 % 23)) + Vector2(k * 7 % 13 - 6, k * 5 % 11 - 5)
		var wide := 20.0 - k * 1.6
		for layer in 3: game.draw_rect(Rect2((at - Vector2.ONE * (wide - layer * 5) / 2).round(), Vector2.ONE * roundf(maxf(3, wide - layer * 5))), [Color("c23c0a"), Color("ff9a2a"), Color("fff4b8")][layer])

## What the breath pulls in: embers and loose scrap, all of it towards the furnace door.
func _draw_breath(door: Vector2) -> void:
	var strength := clampf(mode_time / 0.3, 0, 1) * clampf((INTAKE + 0.15 - mode_time) / 0.15, 0, 1)
	if strength <= 0: return
	for k in 34:
		var part := fposmod(game.clock * (0.75 + k % 5 * 0.09) + k * 0.377, 1.0) if game.motion_enabled else fposmod(k * 0.377, 1.0)
		var from := door + Vector2(-690 + k * 97 % 560, -190 + k * 61 % 250)
		from.y = minf(from.y, game.FLOOR - 8)
		# Slowly at first, then faster, on a bend.
		var at := from.lerp(door, part * part) + Vector2(0, sin(part * PI) * (24 if k % 2 else -24))
		var next := from.lerp(door, minf(1, part + 0.05) * minf(1, part + 0.05)) + Vector2(0, sin(minf(1, part + 0.05) * PI) * (24 if k % 2 else -24))
		var fade := strength * minf(1, part * 5)
		if k % 4 == 0:
			game.draw_set_transform(at.round() + shaken(), roundf((game.clock * 5 if game.motion_enabled else 0.0) + k))
			game.draw_rect(Rect2(-5, -3, 10, 6), Color(0.05, 0.03, 0.03, fade))
			game.draw_rect(Rect2(-4, -2, 8, 4), Color(0.51, 0.39, 0.31, fade))
			game.draw_set_transform(shaken())
		else: game.draw_line(at, next, Color(Color.WHITE if game.controls.contrast else (EMBER if k % 3 else Color("ffcf5c")), fade), 3)

## What announces its fire and its steam: small flames that run ahead along the roof, or
## thin jets that hiss out at head height. They grow until the real thing comes.
func _draw_threat(lane: String, to: float, part: float) -> void:
	var white: bool = game.controls.contrast
	var front := lerpf(to - 40, game.view_x - 190, clampf(part * 1.4, 0, 1))
	var tick := int(game.clock * 18) if game.motion_enabled else 0
	if lane == "low":
		var x := roundf(to)
		var k := 0
		while x > front:
			var tall := roundf(5 + 9 * part + posmod(k * 5 + tick, 3) * 3)
			for layer in 2 if not white else 1:
				var wide := 10 - layer * 4
				game.draw_colored_polygon(PackedVector2Array([Vector2(x - wide, game.FLOOR), Vector2(x - wide / 2 - 2, game.FLOOR - tall * (1 - layer * 0.45)), Vector2(x, game.FLOOR)]), Color.WHITE if white else [DANGER, Color("ffcf5c")][layer])
			x -= 17
			k += 1
		return
	for row in 3:
		var y: float = game.FLOOR - 96 + row * 18
		var x := roundf(to - row * 9)
		var k := row
		while x > front:
			var long := 12.0 + posmod(k * 7 + row * 3, 4) * 6
			var bob := posmod(k * 5 + tick / 2, 3) - 1
			game.draw_rect(Rect2(x - long, y + bob * 2, long, 2 + roundf(2 * part)), Color.WHITE if white else Color(DANGER if row == 1 else Color("ffe2c4"), 0.45 + 0.5 * part))
			x -= long + 9
			k += 1

## The door while it breathes: shut, a gap, wide open, or stuck.
func _draw_gate(pos: Vector2, tint: Color) -> void:
	var frame := 4
	if not jammed: frame = 2 + (posmod(int(game.clock * 10), 2) if game.motion_enabled else 0) if valve_open() else int(valve_out() > 0.5)
	if jammed and game.motion_enabled: pos.x += roundf(sin(game.clock * 70) * 2)
	_sprite("gate", frame, pos, tint)
	if valve_open(): _mark_door(pos)

## The sign for "shoot here" on its open door.
func _mark_door(pos: Vector2) -> void: game.markers.target(pos - CELL / 2 + DOOR + Vector2(0, 21))

func _draw_wave(camera: float) -> void:
	if wave.is_empty(): return
	var x := roundf(wave.x - camera)
	# Its shadow gets there first.
	if not wave.hit and wave.x > game.x:
		for k in 4: game.draw_rect(Rect2(x - 118 - k * 26, game.FLOOR - 1, 60 - k * 8, 5), Color(Color.WHITE if game.controls.contrast else Color("0d0708"), 0.85 - k * 0.2))
	if game.controls.contrast: game.draw_rect(Rect2(x - 60, game.FLOOR - 40, 118, 40), Color.WHITE)
	var frame := 3 - posmod(int(game.clock * 14), 4) if game.motion_enabled else 0
	game.draw_texture_rect_region(sprites.scrapwave, Rect2(Vector2(x - 58, game.FLOOR - 46), WAVE_CELL), Rect2(frame * WAVE_CELL.x, 0, WAVE_CELL.x, WAVE_CELL.y), Color(1, 1, 1, 0.5) if wave.hit else Color.WHITE)
	if not wave.hit and wave.x > game.x: game.markers.chevron(Vector2(x - 8, game.FLOOR - 62), Vector2.UP, AMBER)

func _draw_fall(pos: Vector2) -> void:
	var t := mode_time
	var frame := 0
	for at in [0.15, 0.3, BUCKLES, BUCKLES + 0.25, BUCKLES + 0.45, DROPS, DROPS + 0.15]: frame += int(t >= at)
	if t < BUCKLES and game.motion_enabled:
		pos.x += float(posmod(int(t * 40), 3) - 1) * (2 + 3 * t)
		if frame == 2: frame = 1 + posmod(int(t * 12), 2)
	if t < GOES_OUT:
		# Too much of its own fire, out of everything that is open.
		var blaze := clampf(t / BUCKLES, 0, 1) if t < DROPS else 0.4
		for k in 3:
			var mouth: Vector2 = pos + CHIMNEYS[1][k] + Vector2(8, 16)
			var tall := roundf(30 + 80 * blaze + (posmod(int(game.clock * 16) + k, 3) * 12 if game.motion_enabled else 0))
			if t < BUCKLES + 0.2: for layer in 3: game.draw_colored_polygon(PackedVector2Array([mouth + Vector2(-13 + layer * 4, 4), mouth + Vector2(-6 - k * 5, -tall * (1 - layer * 0.27)), mouth + Vector2(13 - layer * 4, 4)]), [Color("f06a14"), Color("ff9a2a"), Color("fff4b8")][layer])
		_sprite("down", frame, pos, Color.WHITE.lerp(Color(1.35, 1.1, 0.95), blaze if t < BUCKLES else 0.0))
	else:
		var out := 0
		for at in [GOES_OUT + 0.2, GOES_OUT + 0.45, GOES_OUT + 0.9]: out += int(t >= at)
		_sprite("out", out, pos, Color.WHITE.lerp(COLD, clampf((t - GOES_OUT) / 0.8, 0, 1)))
	if int(t * 60) % 6 == 0 and t < GOES_OUT: spray({"pos": Vector2(boss_x() - 60 + fposmod(t * 517, 150), game.FLOOR - 60 - fposmod(t * 331, 110)), "vel": Vector2(-60, -170), "life": 0.7, "color": AMBER})
	if t > DROPS: for hole in 3: _puffs(pos + Vector2(-30 + hole * 46, -10 - hole * 14), 1, 5 if t < GOES_OUT + 0.6 else 2, 1.6, Vector2(-30, -130))
	if t > DROPS and t < DROPS + 0.6:
		# Dust, both ways along the roof.
		for k in 8: _puff(Vector2(pos.x + (1 if k % 2 else -1) * (60 + (t - DROPS) * (120 + k * 30)), game.FLOOR - 12 - k * 2), 1, (t - DROPS) / 0.6, Color("c9a58c"), k)
	var after := t - GOES_OUT - 0.5
	if after > 0 and game.motion_enabled:
		# What drove it does not stay: one small light, straight up.
		var light := (pos + Vector2(-30, 20 - 420 * after * after)).round()
		var sides := PackedVector2Array()
		for k in 6: sides.append(light + Vector2.from_angle(k * PI / 3 + PI / 6) * 9)
		game.draw_colored_polygon(sides, DANGER)
		game.draw_rect(Rect2(light - Vector2(3, 3), Vector2(6, 6)), Color("fff0ea"))
		for k in 4: game.draw_rect(Rect2(light + Vector2(-1, 14 + k * 11), Vector2(3, 6)), Color(DANGER, 0.7 - k * 0.16))

func draw_boss(camera: float) -> void:
	if not in_boss() or mode == "away": return
	var pos := Vector2(boss_x() - camera, game.FLOOR - CELL.y / 2 + 1)
	var beat: float = game.clock * 10 if game.motion_enabled else 0.0
	var tint := Color.WHITE.lerp(Color("ff9a78"), needle * 0.35)
	if flash > 0: tint = Color(1.8, 1.6, 1.4)
	if mode != "down": _draw_smoke(pos)
	match mode:
		"warn":
			# Up to the frame before the blast, then held there, trembling.
			var part := clampf(mode_time / warning, 0, 1)
			if game.motion_enabled and part > 0.6: pos.x += float(posmod(int(game.clock * 40), 2)) * 2
			_sprite("pour" if attack == "low" else "vent", minf(2, part * 4), pos, tint)
			_draw_threat(attack, pos.x - (80 if attack == "low" else 56), part)
		"feint":
			# The other one, without a flame or a hiss: only a cough of cold smoke.
			var part := clampf(mode_time / FEINT, 0, 1)
			_sprite("vent" if attack == "low" else "pour", minf(2, part * 7) if part < 0.8 else 1.0, pos, tint.darkened(0.15))
			for k in 3: _puff(pos + (Vector2(-44, 30) if attack == "low" else Vector2(-92, 0)) + Vector2(-30 * part - k * 9, -20 * part - k * 6), 1, part * 0.8 + k * 0.06, Color.WHITE, k)
		"strike":
			_sprite("pour" if attack == "low" else "vent", 3 + clampf(mode_time / (STRIKE + RECOVER), 0, 0.99) * 3, pos, tint)
			if attack == "low": _fire(pos.x)
		"cast":
			if mode_time < LAYS:
				_sprite("cast", clampf(mode_time / LAYS, 0, 0.99) * 6, pos, tint)
				var way := inverse_lerp(LAYS * 0.8, LAYS, mode_time)
				if way > 0 and hanging: _draw_empty(Vector2(pos.x - 120, game.FLOOR - 200), way)
			else: _sprite("fling" if hanging else "lay", (mode_time - LAYS) / (CAST - LAYS) * 2, pos, tint)
		"splash": _sprite("splash", clampf(mode_time / SPLASH, 0, 0.99) * 4, pos, tint)
		"hot":
			if game.motion_enabled: pos.x += roundf(sin(mode_time * 55) * 3)
			var glow := 0.5 + (0.5 * sin(mode_time * 22) if game.motion_enabled else 0.0)
			_sprite("strain" if cracked() else "cool", mode_time / TOO_HOT * 3.99 if cracked() else 0.0, pos, Color(1.5, 0.95, 0.75).lerp(Color(1.9, 1.35, 1.0), glow) if not game.controls.contrast else Color.WHITE)
		"tank": _sprite("cool", _hand_frame(), pos, tint)
		"intake":
			var full := tint.lerp(Color(1.3, 1.1, 0.95), clampf(mode_time / INTAKE, 0, 1))
			if valve_out() > 0: _draw_gate(pos, tint if jammed else full)
			else: _sprite("intake", clampf(mode_time / (INTAKE - VALVE_OUT), 0, 0.99) * 4, pos, full)
		"spit": _sprite("pour", 2 + clampf((mode_time - SPIT * 0.5) / 0.55, 0, 0.99) * 4 if mode_time < SPIT + 0.35 else 0.0, pos, tint)
		"backfire":
			if game.motion_enabled: pos.x += roundf(sin(mode_time * 60) * 6 * (1 - mode_time / KICK))
			_sprite("backfire", clampf(mode_time / KICK, 0, 0.99) * 4, pos, Color(1.7, 1.35, 1.1).lerp(tint, clampf(mode_time / KICK, 0, 1)))
		"open":
			if flash > 0 or hit_age < 0.22: _sprite("hurt", 0 if hit_age < 0.1 else 1, pos, tint)
			elif mode_time < 0.2: _sprite("kneel", mode_time / 0.1, pos, tint)
			else: _sprite("open", mode_time * 7 if game.motion_enabled else 0.0, pos, tint)
		"split":
			var frame := 0
			for at in SPLIT: frame += int(mode_time >= at)
			if game.motion_enabled and mode_time < DOOR_OFF: pos.x += float(posmod(int(mode_time * 40), 3) - 1) * 3
			_sprite("split", frame - 1, pos, tint)
		"stagger":
			if game.motion_enabled: pos.x += roundf(sin(mode_time * 50) * 4 * maxf(0, 1 - mode_time))
			if cracked() and armor < 2: _sprite("hurt" if mode_time < 0.5 else "kneel", 0 if mode_time < 0.25 or mode_time >= 0.5 else 1, pos, tint)
			else: _sprite("splash", 1 + clampf(mode_time / 1.2, 0, 0.99) * 3, pos, tint)
		"down": _draw_fall(pos)
		_: _sprite("stoke", beat, pos, tint)
	if mode == "down": pass
	elif boss_armor - armor > 0: _puffs(pos + Vector2(74, -28), 0, 4, 0.8, Vector2(-70, -90))  # Where the pipe burst
	if cracked() and mode != "down" and game.motion_enabled and int(game.clock * 20) % 5 == 0:
		spray({"pos": Vector2(boss_x() + 10, game.FLOOR - 130), "vel": Vector2(-90, -120), "life": 0.6, "color": EMBER})
	# A bare heart needs no sign, except for whoever asked for one.
	if mode == "open" and game.controls.contrast: _mark_door(pos)
	_draw_flying(pos)
	if mode == "intake": _draw_breath(Vector2(pos.x - 24, game.FLOOR - 62))
	if mode == "backfire" and mode_time < 0.6:
		# Out through its own back.
		for k in 7: _puff(pos + Vector2(70 + k * 60 * mode_time, -40 - k * 34 * mode_time), 1 if k % 2 else 0, mode_time / 0.6 * (0.8 + k * 0.03), Color.WHITE if k % 2 else Color("ffcf8a"), k)
	_draw_vapor(camera)
	_draw_wave(camera)
	_draw_flung(camera)
	_draw_tank(camera, pos)

## Which of the four cells its arm is in while the tank is down.
func _hand_frame() -> float: return clampf(minf(mode_time, chance() - mode_time) / 0.3, 0, 0.99) * 4

## The empty plate mold, running in along the rail before the metal gets there.
func _draw_empty(at: Vector2, way: float) -> void:
	var up := HEAD_ROOM - 34
	game.draw_texture(sprites.gantry, Vector2(at.x - 47 - 28, game.FLOOR - 216))
	game.draw_texture_rect_region(sprites.sheet, Rect2(at.x - 47, at.y, 94, 74 * way), Rect2(0, up, 94, 74 * way))

## The coolant it lowers in front of its own fire.
func _draw_tank(camera: float, boss: Vector2) -> void:
	var texture: Texture2D = sprites.tank
	if tank_fall >= 0 and tank_fall < 0.8:
		# Burst: the shell tumbles, and what was in it goes up in steam.
		game.draw_set_transform(Vector2(tank_x - camera, game.FLOOR - 47 + 260 * tank_fall * tank_fall) + shaken(), -tank_fall * 2.4 if game.motion_enabled else 0.0)
		game.draw_texture(texture, -texture.get_size() / 2, Color("8a7a78", 1 - tank_fall / 0.8))
		game.draw_set_transform(shaken())
		for k in 9: _puff(Vector2(tank_x - camera + cos(k * 0.7) * 150 * tank_fall, game.FLOOR - 50 - sin(k * 0.7 + 0.2) * 130 * tank_fall), 0, 0.1 + tank_fall * (0.95 + k % 3 * 0.08), Color("d6f2ee"), k)
	if mode != "tank": return
	var hand: Vector2 = boss - CELL / 2 + HAND[int(_hand_frame())]
	var at := (hand + Vector2(-25, 12)).round()
	if game.controls.contrast: game.draw_rect(Rect2(at - Vector2(4, 3), Vector2(58, 80)), Color.WHITE)
	game.draw_texture(texture, at)
	if mode_time < 0.3 or mode_time > chance() - 0.2: return
	# It works, too: cold spray on the furnace door.
	_puffs(at + Vector2(44, 34), 0, 5, 0.5, Vector2(56, -18), Color("d6f2ee"))
	game.markers.target(at + Vector2(25, 38))
