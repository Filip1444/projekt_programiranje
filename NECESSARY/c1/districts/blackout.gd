extends "res://global/story/district.gd"
## The last district: Blackout. Switch hardly holds together and changes into whoever is
## needed. HEXA is beaten one borrowed side at a time, then by not doing what it
## expects, then by a vote. The ending is won by standing still.

const REDACTION := preload("res://c1/districts/redaction.gd")
const HEXA_SHEET := preload("res://c1/assets/bosses/hexa.png")
## Its second form has the same rows.
const SECOND_SHEET := preload("res://c1/assets/bosses/hexa_two.png")
const NAMES := preload("res://global/player/runner_art.gd").NAMES
const COLORS := preload("res://global/player/runner_art.gd").COLORS
const GRAPPLE := preload("res://global/player/grapple.gd")
const CELL := Vector2(360, 400)
const MOVES := {"drift": [0, 12], "attack": [1, 12], "open": [2, 12], "break": [3, 12], "collapse": [4, 12]}
## In "attack" the first six wind up, three strike and three swing back. In "open" the first six part the
## mask and the rest is the core beating. In "break" two take the blow and four fly apart before it closes.
const HALF := 6
const GOLD := Color("ffc85c")
const PALE := Color("fff0a8")
const GUNS := ["cinder", "parity"]

# --- Light ---
## Everything left of this screen position is lit.
const LIT := 330.0
const LAMP_EVERY := 380.0
const SHIFT := 0.45

# --- The six sides ---
## The warning before a plain attack, in its first and in its last round.
const WARNING := [0.9, 0.68]
const SECOND_WARNING := [0.76, 0.62]
## From the third side on it sometimes shows one lane and then changes its mind. The new lane gets a full warning.
const FEINT := 0.4
const FEINTS := 0.34
const STRIKE := 0.24
const RECOVER := 0.16
const HURT := 1.2
const ROUNDS := [
	{"shape": "vesper", "own": "lock", "chance": "lure"},
	{"shape": "tether", "own": "swing", "chance": "hook"},
	{"shape": "hush", "own": "hold", "chance": "deep"},
	{"shape": "cinder", "own": "rain", "chance": "tank"},
	{"shape": "vesper", "own": "rain", "chance": "row"},
	{"shape": "parity", "own": "hold", "chance": "ribs"}
]
const HITS := [["CUT OFF BY A CLAW", "HIT BY THE BOOM", "SCANNED", "SCALDED BY THE STEAM", "CUT BY THE SHEARS", "CAUGHT BY THE CANNON"],
	["CAUGHT BY A CLAW", "KNOCKED DOWN BY THE STOMP", "SCANNED", "BURNED BY THE FIRE", "HIT BY THE ROLLER", "CAUGHT BY THE CANNON"]]
const BROKEN := ["TRACE", "GANTRY", "REGISTRAR", "CRUCIBLE", "REDACTOR", "WARDEN"]
## Pause between attacks, one entry per side.
const PAUSES := [0.8, 0.7, 0.62, 0.55, 0.5, 0.45]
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
## Six hits, like its first form. The sixth belongs to Switch: the vote, and the dive that ends it.
const SECOND := 6
## The fifth hit takes two surprises in a row, and leaves one.
const LAST_GUESS := 2
const SECOND_ROUNDS := [
	{"shape": "tether", "plain": 2, "own": 1, "chance": "guess"},
	{"shape": "cinder", "plain": 1, "own": 2, "chance": "hand"},
	{"shape": "hush", "plain": 2, "own": 2, "chance": "guess"},
	{"shape": "parity", "plain": 2, "own": 2, "chance": "hand"},
	{"shape": "vesper", "plain": 1, "own": 2, "chance": "guess"},
	{"shape": "switch", "plain": 2, "own": 2, "chance": "vote"}
]
const SECOND_PAUSE := 0.4
## Before each round it builds the places it took them from, one after another. Offsets from the
## start: [set piece, its own values..., then obstacles standing in it].
## Of Switch it has nothing to remember.
const RECALLS := [["lowline", "span"], ["foundry"], ["signal_ward"], ["skybridge"], ["archive"], []]
const PLACES := {
	"lowline": {"name": "THE LOWLINE", "runner": "vesper", "pieces": [[0, "flood", 1900, [[450, "stall"], [830, "wreck"], [1560, "stall"]]]], "obstacles": [[1220, "scanner"]], "sprites": ["stall", "wreck", "scanner", "watertank", "swell", "wash", "foam", "bore", "spray", "loose"],
		"hint": "The Lowline, as it remembers it. Jump whatever floats."},
	"span": {"name": "THE SPAN", "runner": "tether", "pieces": [[0, "collapse", 130, [[240, 0], [240, 24], [230, 60], [240, 24]]]], "obstacles": [], "sprites": [],
		"hint": "The Span. Jump before the slab drops."},
	"foundry": {"name": "THE FOUNDRY", "runner": "cinder", "pieces": [[0, "lift", 125, [[330, 0, 100], [330, 100, 20], [330, 20, 0]]]], "obstacles": [], "sprites": ["lift", "lift_arrow", "lift_wheel", "lift_chain", "lift_weight"],
		"hint": "The Foundry. Jump from lift to lift. The arrows show which way each one goes."},
	"signal_ward": {"name": "SIGNAL WARD", "runner": "hush", "pieces": [[0, "scan", [[0, 600], [1020, 1620]]]], "obstacles": [[780, "barrier"]], "sprites": ["barrier"],
		"hint": "Signal Ward. Slide, and stay down until the scan ends."},
	"skybridge": {"name": "SKYBRIDGE", "runner": "parity", "pieces": [[0, "convoy", 125, [[300, 30, 0.2], [300, 66, -0.2, true], [300, 30, 0.15], [300, 66, 0.0]]]], "obstacles": [], "sprites": ["carrier", "arch", "burner"],
		"hint": "Skybridge. Jump from carrier to carrier and slide under the arch."},
	"archive": {"name": "THE ARCHIVE", "runner": "vesper", "pieces": [[0, "junction", "up"], [930, "junction", "stay"]], "obstacles": [], "sprites": ["car", "wall_low", "wall_high"],
		"hint": "The Archive. The green light shows the open track."}
}
## Just past the right edge of the screen, so nothing appears out of thin air.
const RECALL_AHEAD := 980.0
const DISSOLVE := 0.8
const LAYERS := [["far", 0.02], ["mid", 0.13], ["near", 0.32]]
## The pieces a remembered place comes in: steps of 16 px that fit into one another like tiles.
const HEX := Vector2(96, 112)
const HEX_STEP := 80.0
const HEX_STEPS := [32.0, 64.0, 96.0, 96.0, 96.0, 64.0, 32.0]
const HAND := Vector2(150, 130)
const HAND_HITS := 4
const GUESS := 1.4
## Three beams high, so a jump it expected cannot simply go over the top.
const GUESS_TALL := 58.0 * 3
## Said in a longer pause before the first round that ends in a prediction, on every attempt.
const LESSON := "It knows what you did last.\nSo don't do it again."
const LESSON_TIME := 3.2
const MEND := 0.7
## The change between the phases. Nothing can hurt the runner during it.
const CHANGE := 6.6
## The new body puts itself together in twenty frames, five to a row.
const BUILD_SHEET := preload("res://c1/assets/bosses/hexa_build.png")
const BUILD_FRAMES := 20
const BUILDS := 2.3
const FRAGMENTS := preload("res://c1/hexa/fragments.gd")
const WAKES := 1.0
const RISES := 3.0
const STANDS := 5.0

# --- The vote and the door ---
const VOTES := ["THE LOWLINE", "THE SPAN", "SIGNAL WARD", "THE FOUNDRY", "THE ARCHIVE", "SKYBRIDGE", "BLACKOUT"]
const OVERRULE := "Vote, then. We will overrule you.\nThe vote must be unanimous."
const VOTE_FROM := 0.8
const VOTE_EVERY := 1.15
const VOTE_END := 9.0
const LAST_WORD := 4.7
const DOWN_TIME := 7.4
## They were one since the street went dark. Now they come out of Switch again, one after the other: who, when,
## how far from Switch on the screen, and the end of it, when they run ahead to their marks.
const SPLIT := [["vesper", 0.8, 104.0], ["tether", 1.3, 186.0], ["cinder", 1.75, -86.0], ["hush", 2.3, -168.0], ["parity", 2.75, 268.0]]
const COMES_OUT := 0.6
const RUN_AHEAD := 5.3
const SPLIT_LINES := [[1.5, "vesper", "HANDS! I've got hands again! Look!", "surprised"], [4.3, "switch", "f-five out. and I'm still\nhere. I'm still... somebody", "calm"]]
const DOOR_AHEAD := 1400.0
const STILL := 1.6
const EASE := 0.8
const SWARM := 240.0
const SWARM_CLOSER := 45.0
const SWARM_NEAR := 110.0
const AGAIN := 1.0
## How far before the door Switch stands, and how near it anybody gets before it all begins again.
const ROOM := 320.0
const CLOSEST := 200.0
## The six at the last mark: where each one waits, how fast they run and how late they start.
## Parity comes in at full speed with the packet. Vesper is last to the door.
const CREW := [["dispatch", 334.0, 590.0, 0.0], ["tether", 280.0, 556.0, 0.04], ["cinder", 176.0, 520.0, 0.05], ["hush", 114.0, 474.0, 0.02], ["parity", 0.0, 640.0, 0.0], ["vesper", 72.0, 440.0, 0.0]]
const GETS_GOING := 0.35
# Switch stays. Seconds from the moment Switch stands still.
const RAISE := 0.5
const SPEAKS := 1.3
const LAMPS := 2.9
## How long it takes all the lamps, and how long one lamp's light runs.
const LAMPS_LAST := 1.2
const RUNS := 0.55
const PUSH := 4.2
const THROUGH := 5.0
const CLOSES := 5.1
const CLOSE := 0.9
## Three from the other side while Switch still holds it, and one more when nobody is there to hear it.
const KNOCKS := [6.4, 6.75, 7.1, 14.4]
const OVER := 16.2
const ENDING := ["door", "again", "out"]

const CHAPTER := {
	"id": "blackout", "district": 6, "title": "BLACKOUT", "runner": "switch", "play": "district", "script": "res://c1/districts/blackout.gd",
	"boss": {"id": "hexa", "name": "THE H.E.X.A", "color": Color("ff4f7d"), "sheet": "res://c1/assets/bosses/hexa.png", "cell": Vector2(360, 400), "faces_left": true},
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
		{"x": 3700, "who": "switch", "mood": "sad", "line": "this was a real street once. they\nb-built the rest inside it"},
		{"x": 6700, "who": "tether", "line": "My turn. Feet up.\nTrust the cable."},
		{"x": 11550, "who": "hush", "line": "a gate that asks who is there...\nprobably nobody. probably me"},
		{"x": 13900, "who": "hush", "line": "the people at the windows...\nthey are the ones it took. wave back"},
		{"x": 15850, "who": "cinder", "mood": "surprised", "line": "Oh I LIKE having two good arms!"},
		{"x": 18650, "who": "parity", "line": "Two hundred and thirteen.\nI am adding you, Switch."},
		{"x": 23150, "who": "dispatch", "mood": "sad", "line": "I'm here too. I don't know the way.\nI never thought I'd say that."},
		{"x": 30900, "who": "vesper", "mood": "surprised", "line": "You hear that? All of us at once\nThat's ONE voice"},
		{"x": 33060, "who": "hexa", "line": "We are not cruel. We are the average\nof everything you have ever done."},
		{"done": 11, "who": "switch", "line": "my t-turn. six years I've had\nto think about this"},
		{"last": 0, "clock": 3.4, "who": "dispatch", "mood": "panicked", "line": "The pieces are still moving! Get the\npacket to the door, all of you, GO!"},
		{"last": 2, "who": "hush", "line": "something is under this place...\nolder than the city. it is warm"},
		{"last": 4, "who": "switch", "mood": "sad", "line": "Last leg's mine. It was always\ngoing to be mine."}
	],
	"after": [
		["vesper", "Switch?", "sad"],
		["tether", "I'm here. Cinder's here. Hush is... yeah. All of her."],
		["parity", "Five here. One on the radio. I count six."],
		["dispatch", "Nothing is moving in there. Not one tile. And the door only locks... it only locks from the inside.", "sad"],
		["dispatch", "They were in there for six years. They were free for one night.", "sad"],
		["cinder", "Look up. All of you... look UP!", "surprised"],
		["tether", "Oren. Ines. Forty metres tall. All of 'em. Must be thousands.", "sad"],
		["hush", "Number nine has a name. I had forgotten how it sounded."],
		["dispatch", "There is one row left, Vesper. It's yours. Tell me what to write."],
		["vesper", "Write Switch.", "sad"],
		["vesper", "I've got a delivery to make."]
	],
	# Switch answers once, with the lamp: twice for yes. Nobody on the roof knows that yet.
	"roof": [
		["cinder", "Best seats in the whole city! And nobody is chasing us! That's weird, right?!"],
		["tether", "Feels wrong. Give it a minute."],
		["vesper", "Hey, shove over a bit? No, the other way. Leave that spot"],
		["hush", "Under the lamp. Yes. It is the one they would have picked."],
		["cinder", "I keep listening for the static. That little st-st-stutter. It's so quiet without it.", "sad"],
		["tether", "Told 'em they were just static. Never took it back.", "sad"],
		["hush", "And they said, so are you. I think they liked the company."],
		["parity", "We shared one mind in there. Switch was frightened the entire time. They did not mention it once.", "sad"],
		["vesper", "I held that door. I thought that was enough", "sad"],
		["hush", "Six years in that room, and none of it was their choice. This time it was."],
		["cinder", "Then we keep their spot! Every night, somebody sits up here with that lamp! EVERY night!"],
		["parity", "I will draw up a rota."],
		["vesper", "You'd have liked this, Switch. Bit cold, good company"],
		["parity", "The lamp flickered. Twice.", "surprised"],
		["tether", "Old wiring."],
		["vesper", "...Yeah. Probably"]
	]
}

const COURSE := [
	# One voice: Switch, then Vesper's feet, then Tether's cable.
	[600, "cables"], [960, "shape", "vesper"], [1250, "rubble"], [1610, "cables"], [2020, "gap", 160], [2480, "fusebox"], [2900, "pad"], [3172, "door", 300], [3750, "deadsign"],
	[4200, "climb"], [4930, "door", 124], [5750, "pad"], [5987, "tower"], [6600, "shape", "tether"],
	[7300, "anchor"], [7630, "door", 100], [8290, "fusebox"], [8680, "shutter"], [9350, "anchor"], [10150, "deadcar"], [10550, "cables"],
	# Two, three, four: Hush through the sealed gate, Cinder and Parity through the drones.
	[11450, "shape", "hush"], [11800, "deadsign"], [12250, "rubble"], [12850, "sealed"], [13500, "gap", 170], [14050, "door", 0], [14500, "cables"], [15000, "rubble"],
	[15750, "shape", "cinder"], [16300, "drone"], [16800, "deadcar"], [17200, "drone"], [17650, "pad"], [17922, "door", 300],
	[18550, "shape", "parity"], [19100, "heavy"], [19550, "cables"], [20000, "gap", 170], [20600, "drone"], [21000, "rubble"], [21500, "heavy"],
	# All of us: a change every 1,500 to 2,000 px.
	[22300, "shape", "vesper"], [22640, "gap", 170], [23080, "rubble"], [23440, "cables"], [23800, "deadcar"],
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
## Switch has explained the prediction in this attempt.
var explained := false
## The crack from the first of two surprises, closing again.
var mend := 0.0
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
## The sides whose own move has been seen in this attempt.
var seen_sides: Array[int] = []
## 0 is Blackout, 1 is the remembered district.
var dissolve := 0.0
var votes := 0
var show: RefCounted
var stand: RefCounted
var moves: RefCounted
## The warning that is running, and the lane it will still change to.
var warning := 0.9
var feint := ""
## How far it had wound up when it changed its mind. It goes on from there.
var wound := 0.0
## How long the strike that is running can hurt, and whether it has.
var strike_for := STRIKE
var struck := false
var spoke := false

var door_x := 0.0
var scene_x := 0.0
var still := 0.0
## Seconds since the moment began, also while the picture is still dark.
var since := 0.0
## What has been said at the door. Coming back to it in the same try does not repeat it.
var door_said := {}
var swarm := SWARM
var swarm_from := SWARM
var swapped := false

func configure() -> void:
	show = preload("res://c1/hexa/hexa_show.gd").new(self)
	moves = preload("res://c1/hexa/hexa_moves.gd").new(self)
	stand = preload("res://c1/hexa/last_stand.gd").new(self)
	folder = "res://c1/assets/districts/blackout/"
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
	extra_sprites = ["far_lit", "mid_lit", "near_lit", "near_folk_0", "near_folk_1", "roof_lit", "lamp", "lamp_lit", "light", "strikes", "hands", "votes", "doorway", "leaf", "tank", "sides"]
	low_skins += ["stall", "wreck", "barrier"]
	high_skins += ["scanner"]
	for id in PLACES:
		var from := "res://c1/assets/districts/%s/" % id
		for layer in ["far", "mid", "near", "roof"]: sprites[id + "_" + layer] = load(from + layer + ".png")
		for name in PLACES[id].sprites: sprites[name] = load(from + name + ".png")
	# A district without power still twitches. The rubble does not.
	alive = {
		"deadcar": [["blink", Rect2(2, 44, 5, 5), Color(1, 0.25, 0.3, 0.7), 1.7]],
		"fusebox": [["spark", Vector2(17, 30), Color("ffe08a"), 2.3], ["flicker", Rect2(30, 12, 13, 28), 1.7]],
		"shard": [["glow", Rect2(15, 13, 12, 5), Color(1, 0.75, 0.82, 0.7), 1.3], ["glow", Rect2(19, 20, 15, 6), Color(1, 0.75, 0.82, 0.7), 1.7]],
		"cables": [["spark", Vector2(24, 148), Color("ffd36a"), 1.9], ["spark", Vector2(75, 146), Color("ffd36a"), 3.1]],
		"deadsign": [["flicker", Rect2(23, 87, 58, 60), 2.0]],
		"shutter": [["blink", Rect2(40, 159, 10, 2), Color("ffc85c"), 2.4], ["flicker", Rect2(3, 82, 88, 76), 0.8]],
		"substation": [["spark", Vector2(14, 14), Color("bfe8ff"), 2.1], ["blink", Rect2(27, 168, 3, 9), Color("ffe9a8"), 1.2]]
	}
	collect_name = "LIGHTS"
	stumble_words = "LOST IN THE DARK"
	boss_armor = 6 + SECOND
	boss_stumble = "THE H.E.X.A AVERAGED YOU OUT"
	ledge_post = Color("1a1e3c")
	backdrop_fill = Color("04050d")
	late_tint = Color.WHITE
	roof_edge = Color("2f3763")
	hints = [
		[100, 720, "slide"], [900, 1330, "Press {jump} to vault the rubble."], [2530, 3100, "Jump onto the mattress. It throws you high."],
		[3750, 4500, "Hold {jump} to run up the wall."], [5300, 6100, "Jump onto the mattress to clear the tower."],
		[6600, 7540, "Hold {grapple} near the anchor. Let go when the ring lights up."], [8800, 9590, "Hold {grapple} near the anchor. Let go when the ring lights up."],
		[12320, 12950, "Press {phase} just before the sealed gate."],
		 [15750, 16350, "Shoot the drones with {fire}."],
		[18550, 19150, "Heavy drones take three shots of {fire}."], [23950, 24740, "Hold {grapple} near the anchor. Let go when the ring lights up."],
		[25970, 26450, "Press {phase} just before the sealed gate."], [27250, 27800, "Shoot the drones with {fire}."], [30750, 31350, "Shoot the drones with {fire}."]
	]

# --- Changing shape --------------------------------------------------------

func runner() -> String: return shape

func place(item: Array) -> bool:
	if item[1] != "shape": return false
	shifts.append(item)
	return true

func setup(from: int, carried: int) -> void:
	door_said.clear()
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
	# Nobody takes over a rope, or a slide the last one left switched on.
	if game.grapple.active: game.grapple.cancel()
	if last != null: game.controls.slide_latched = false
	var gun = game.gunplay
	gun.loaded = 0
	gun.muzzle = 0
	gun.shots.clear()
	gun.hostile_shots.clear()
	gun.ammo = gun.magazine
	gun.reload_timer = 0
	gun.cooldown = 0
	if quiet: return
	shift = SHIFT
	game.play_sound("phase")
	game.burst(Vector2(game.x, game.y - 32), 10, COLORS[id])

func update_extra(dt: float, _body: Rect2) -> void:
	if dissolve <= 0 and recalling(): last_place = recall.id
	dissolve = move_toward(dissolve, 1.0 if recalling() and last_place == recall.id and game.x > recall.from - 640 and game.x < recall.to - 40 else 0.0, dt / DISSOLVE)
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

func shrug_off() -> bool: return last.over if last != null else decided()
## From the vote on nothing it does counts any more. Its last hit only goes when Switch lands.
func decided() -> bool: return armor <= 0 or mode in ["vote", "finish", "blow", "down"] + ENDING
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
	explained = false
	mend = 0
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
	# A new try meets every side for the first time again.
	seen_sides.clear()
	_round(2.2, true)

## The entrance plays when the runner gets here, not on every retry.
func _reach(next: int) -> void:
	super(next)
	if not in_boss(): return
	at = Vector2(1500, 318)
	set_mode("intro")

func _end_intro() -> void:
	# The round was dealt in begin_boss().
	pause = 0.9
	set_mode("hang")

func draw_front() -> void: show.draw_front()
func unmasked() -> bool: return in_boss()
## The second form is a checkpoint of its own, just before the greeting of the first.
func was_said(radio_call: Dictionary) -> bool: return super(radio_call) or (game.story.checkpoint > boss_section() and radio_call.has("x"))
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
	queue = _attacks(plan)
	surprised = false
	if quiet or shape != plan.shape: become(plan.shape, quiet)
	# Entanglement belongs to Hush, and is ready whenever a round needs it.
	game.entangled_time = 0
	game.entangle_wait = 0
	pause = wait
	set_mode("hang")
	if second and plan.chance == "guess" and not explained:
		explained = true
		pause = maxf(wait, LESSON_TIME)
		game.radio.receive("switch", LESSON)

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
	recall = {"id": id, "from": from, "to": pieces.list[-1].to}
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
func hands() -> int: return 0 if not second or armor <= 2 else (1 if armor <= 4 else 2)

## Two or three plain attacks and what it has taken over, in an order nobody can learn.
## Its very first round is plain, and a side's own move always comes last the first time.
func _attacks(plan: Dictionary) -> Array:
	var list: Array = []
	if not second:
		list = deal("pair", [["high", "low"], ["low", "high"], ["low", "low"], ["high", "high"]]).duplicate()
		if side() in seen_sides: list.insert(dice.randi() % 3, plan.own)
		else: list.append(plan.own)
		if side() not in seen_sides: seen_sides.append(side())
		return list
	for k in plan.plain: list.append(deal("plain", ["high", "low", "high", "low"]))
	for k in plan.own: list.insert(dice.randi() % (list.size() + 1), deal("own", ["lock", "swing", "hold", "rain"]))
	return list

func warn(lane: String, time: float) -> void:
	attack = lane
	warning = time
	struck = false
	strike_for = STRIKE
	feint = ""
	wound = 0
	set_mode("warn")

func rest() -> void:
	pause = SECOND_PAUSE if second else PAUSES[side()]
	set_mode("hang")

func warning_time() -> float: return lerpf(SECOND_WARNING[0], SECOND_WARNING[1], (SECOND - armor) / 5.0) if second else lerpf(WARNING[0], WARNING[1], side() / 5.0)

func _next() -> void:
	if not queue.is_empty():
		var kind: String = queue.pop_front()
		moves.clear()
		if kind in ["lock", "swing", "rain"]: moves.start(kind)
		elif kind == "hold":
			warn("high", warning_time() + 0.1)
			strike_for = moves.HOLD
		else:
			warn(kind, warning_time())
			if (second or side() >= 2) and dice.randf() < FEINTS:
				feint = kind
				attack = "low" if kind == "high" else "high"
	elif _plan().chance == "guess": _guess()
	else: _offer(_plan().chance)

## The one chance in each round to break that side.
func _offer(chance: String) -> void:
	match chance:
		# Whoever has just used Entanglement against something else must still have it for this.
		"deep": game.entangle_wait = 0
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
		"vote":
			game.obstacles.clear()
			game.radio.receive("hexa", OVERRULE)
		"hand":
			hand_hits = HAND_HITS
			if game.motion_enabled: game.shake = 7
	set_mode(chance)
	game.play_sound("land" if chance == "hand" else "phase")

func _place_for(name: String) -> Vector2:
	match name:
		"recall": return Vector2(1520, 300)
		"strike", "answer": return Vector2(930, 318)
		"lure", "shock": return Vector2(1070, 170)
		"hook": return Vector2(1170, 220)
		"deep": return Vector2(1000, 206)
		"tank": return Vector2(1010, 318)
		"row": return Vector2(1010, 110)
		"vote": return Vector2(1090, 318)
	return Vector2(960, 318)

func update_boss(dt: float, body: Rect2) -> void:
	flash = maxf(0, flash - dt)
	mend = maxf(0, mend - dt)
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
			if not feint.is_empty() and mode_time >= FEINT:
				attack = feint
				wound = clampf(mode_time / warning, 0, 1)
				feint = ""
				mode_time = 0
				game.play_sound("slash")
			elif mode_time >= warning:
				set_mode("strike")
				game.play_sound("boom" if strike_for > STRIKE else "jump")
		"lock", "swing", "rain": moves.update(body)
		"strike":
			if not struck and mode_time < strike_for and body.intersects(lane_rect(attack)):
				struck = true
				hurt(_hit_words())
			if mode_time > strike_for + RECOVER: rest()
		"lure":
			if game.x > trap.x + TOWER.x + 34:
				if trap.hit: _again()
				else:
					# The hound runs into it. The charge goes back up the leash, to where it came from.
					trap["broken"] = true
					game.play_sound("slam")
					game.burst(Vector2(trap.x + 30, game.FLOOR - 90), 30, PALE)
					if game.motion_enabled: game.shake = 9
					set_mode("shock")
		"shock":
			if mode_time >= moves.SHOCK: _break_side(Vector2(world_x(at.x) - 118, at.y + 33))
		"hook":
			hook.y = HOOK_Y - HOOK_DROP * pow(1.0 - clampf(mode_time / 0.6, 0, 1), 2)
			if hook.scored: _break_side(Vector2(world_x(at.x) - 100, at.y - 110))
			elif game.x > hook.x + GRAPPLE.DECK_END + 40: _again()
		"deep":
			if mode_time >= DEEP:
				flash = 0.4
				if game.entangled_time > 0: _break_side(Vector2(world_x(at.x) + 94, at.y - 122))
				else:
					hurt("THE DEEP SCAN READ YOU")
					_again()
		"tank", "ribs", "hand":
			if mode_time >= CHANCE: _again()
		"row":
			if game.x > row[-1].x + 130:
				if row.any(func(o: Dictionary) -> bool: return o.hit): _again()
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
			if mode_time < STRIKE and body.intersects(guess_rect(attack)):
				guess_failed = true
				hurt("IT KNEW YOU WOULD DO THAT")
			if mode_time > STRIKE + RECOVER: _guessed()
		"vote": _count_votes()
		"down":
			for one in SPLIT:
				if passed(one[1], dt):
					game.burst(Vector2(game.x, game.y - 32), 14, COLORS[one[0]])
					game.play_sound("phase")
			for said in SPLIT_LINES:
				if passed(said[0], dt): game.radio.receive(said[1], said[2], said[3])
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
	bars.clear()
	game.play_sound("drone_down")
	if game.motion_enabled: game.shake = 9

func _update_change(dt: float) -> void:
	var passed := func(moment: float) -> bool: return mode_time >= moment and mode_time - dt < moment
	if mode_time > WAKES: wreck -= game.SPEED * dt
	if passed.call(RISES - 1.2): game.radio.receive("hexa", "Six sides were never the point.\nYou have shown us how you move.")
	if passed.call(STANDS - BUILDS): game.play_sound("riser")
	if passed.call(RISES): game.play_sound("phase")
	# The plates can be heard going in.
	for click in 6:
		if passed.call(STANDS - BUILDS + 0.35 + click * 0.24): game.play_sound("land")
	if not second and mode_time >= STANDS:
		second = true
		at = _place_for("hang")
		hand = at
		# Losing from here on starts at the second phase.
		game.story.reach_checkpoint(boss_section() + 1, delivered)
		game.play_sound("drone_down")
		game.controls.rumble(0.3)
		if game.motion_enabled: game.shake = 12
	if mode_time >= CHANGE: _round(0.4)

## Where the free hand wants to be on the screen.
func _hand_place() -> Vector2:
	match mode:
		"warn":
			var charge := clampf(mode_time / warning, 0, 1)
			return Vector2(at.x - 150 + charge * 40, game.FLOOR - 100) if attack == "high" else Vector2(at.x - 190, 250 - 70 * charge)
		"strike":
			if strike_for > STRIKE: return Vector2(at.x - 150, lane_rect(attack).get_center().y)  # The beam comes out of the open palm.
			if attack == "high": return Vector2(lerpf(at.x - 110, -130, clampf(mode_time / STRIKE, 0, 1)), game.FLOOR - 100)
			return Vector2(at.x - 190, game.FLOOR - 52)
		"hand": return Vector2(at.x - 215, game.FLOOR - 52)
	return at + Vector2(-178, 46 + (sin(game.clock * 2.3) * 7 if game.motion_enabled else 0.0))

func _move_hand(dt: float) -> void:
	var goal := _hand_place()
	if mode == "strike" and attack == "high" and strike_for <= STRIKE: hand = goal
	else: hand = hand.lerp(goal, minf(1, dt * (34.0 if mode in ["strike", "hand"] else 7.0)))

func hand_rect() -> Rect2: return Rect2(world_x(hand.x) - 66, game.FLOOR - 110, 130, 108)

## The set pieces run by themselves; a jump only ends the last vote.
func _hold_still() -> void:
	game.slide = false
	game.trails.clear()

func _again() -> void:
	_round(1.1)

func _break_side(where: Vector2) -> void:
	break_armor(where)
	flash = 0.12
	for bar in bars: REDACTION.tear(bar)
	set_mode("hurt")

func _break_hand() -> void:
	break_armor(hand_rect().get_center())
	flash = 0.12
	set_mode("hurt")

func shot_at(sweep: Rect2) -> bool:
	if not in_boss() or decided() or mode == "change": return false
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

## One of the last two surprises is in, and the other one is still to come.
func cracked() -> bool: return surprised and armor == LAST_GUESS and mode in ["guess", "answer"]

func _guessed() -> void:
	if guess_failed:
		if surprised:
			mend = MEND
			game.play_sound("phase")
		surprised = false
		pause = 0.8
		set_mode("hang")
		return
	if armor == LAST_GUESS and not surprised:
		surprised = true
		flash = 0.12
		game.play_sound("drone_down")
		_guess()
		return
	break_armor(Vector2(world_x(at.x), at.y))
	set_mode("hurt")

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
	var close: float = last.swarm if last != null else SWARM
	last = null
	last_done = true
	_open_door()
	swarm = close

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
	since = 0
	game.controls.slide_latched = false

func moving() -> bool: return game.slide or not game.grounded or game.jump_buffer > 0

func pace() -> float:
	if last != null: return super()
	if show.playing(): return show.pace()
	match mode:
		"door":
			var slow := clampf(1.0 - (still - STILL) / EASE, 0, 1)
			# Near the door Switch slows down sooner, so as to stand well before it and not in it.
			var room: float = door_x - game.x
			if room < 520: slow = minf(slow, maxf(clampf((room - ROOM) / (520 - ROOM), 0, 1), clampf(1.5 - still * 2, 0, 1)))
			return slow
		"out": return 0.0
	return 1.0

func standing() -> bool: return mode == "out" or (mode == "door" and pace() < 0.3)

func passed(time: float, dt: float) -> bool: return mode_time >= time and mode_time - dt < time

## Once each, however often the moment comes round.
func _say(who: String, line: String, mood: String = "calm") -> void:
	if door_said.has(who): return
	door_said[who] = true
	game.radio.receive(who, line, mood)

func vesper_arrives() -> float: return CREW[-1][3] + GETS_GOING / 2 + (DOOR_AHEAD - CREW[-1][1]) / CREW[-1][2]
func crew_x(one: Array) -> float:
	if one[0] == "parity": return scene_x + one[2] * since
	var t := maxf(0, since - one[3])
	return scene_x + one[1] + one[2] * (t * t / (2 * GETS_GOING) if t < GETS_GOING else t - GETS_GOING / 2)
## Vesper stands in the doorway, and it cannot close.
func in_doorway() -> bool: return mode in ENDING and since >= vesper_arrives() and not (mode == "out" and mode_time >= THROUGH)

func _update_door(dt: float) -> void:
	_hush_music(-60.0 if mode == "out" and mode_time > CLOSES else -36.0)
	since += dt
	if in_doorway() and mode == "door": _say("vesper", "Come ON, there's room", "panicked")
	match mode:
		"door":
			still = 0.0 if moving() else still + dt
			swarm = lerpf(swarm, 74.0 if standing() else swarm_from - 30.0, minf(1, dt * (1.6 if standing() else 0.5)))
			if standing(): game.step_timer = 1
			# Vesper has to be there to catch the packet, and those words end just as Switch's begin.
			if still >= STILL + EASE and in_doorway() and game.radio.remaining <= SPEAKS: set_mode("out")
			elif door_x - game.x < CLOSEST:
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
			if mode_time >= SPEAKS: _say("switch", "I know. I'm staying. It's my vote.")
			if passed(CLOSES + CLOSE, dt): game.play_sound("land")
			for knock in KNOCKS:
				if not passed(knock, dt): continue
				game.play_sound("thud")
				if game.motion_enabled: game.shake = maxf(game.shake, 3)
			swarm = lerpf(swarm, 64.0, minf(1, dt * 1.6))
			for lean in stand.LEANS:
				if passed(lean, dt): _hit("slam", 8)
			if passed(stand.BURIES, dt): game.play_sound("riser")
			if passed(stand.BURIES + stand.FALLS * 0.8, dt): _hit("slam", 14)
			for beat in stand.BEATS:
				if passed(beat, dt): _hit("thud", 2)
			if passed(stand.BURSTS, dt): _hit("boom", 22)
			if passed(stand.VANISHES, dt): game.play_sound("drone_down")
			if passed(stand.VANISHES + stand.LINE, dt): game.play_sound("click")
			if mode_time >= OVER: win()

func _hit(sound: String, amount: float) -> void:
	game.play_sound(sound)
	game.controls.rumble(amount / 60)
	if game.motion_enabled: game.shake = maxf(game.shake, amount)

## The game fades its own music back in as soon as this stops.
func _hush_music(level: float) -> void:
	if is_instance_valid(game.music_player): game.music_player.volume_db = minf(game.music_player.volume_db, level)
	var bed: Variant = game.city_audio.ambience if level < -50 else null
	if is_instance_valid(bed): bed.volume_db = level

func win() -> void:
	game.runner_art = preload("res://global/player/runner_art.gd").new()
	super.win()

# --- Text ------------------------------------------------------------------

func title() -> String: return last.name if last != null else "" if ending() else ("THE H.E.X.A, SECOND FORM" if in_boss() and second else super.title())
## The last hint is written across the scene instead, once.
func hint() -> String: return "" if ending() else super.hint()

func boss_hint() -> String:
	match mode:
		"lock": return "It strikes where your feet are when the corners close."
		"swing": return "Jump the load. When it is pulled up, slide."
		"rain": return "They land where the roof lights up."
		"warn", "strike": return slide_words() if attack == "high" else "Press {jump} to jump over it."
		"lure": return "It sends TRACE after you. Jump from the mattress over the tower and let it run into it."
		"hook": return "Let go when the ring lights up." if hook.used else "Hold {grapple} near the hook. Let go when the ring lights up."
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
	if game.state == "story_scene": return -200.0 if game.story.scene == "before" else 1500.0
	if not in_boss() or mode not in ["vote", "finish", "blow", "down"] + ENDING: return LIT
	return lerpf(LIT, 1500, clampf(votes / 7.0, 0, 1) if mode == "vote" else 1.0)

## The lamps give their light to Switch, the farthest first. 0 before that, 1 when all are out.
func given() -> float: return clampf((mode_time - LAMPS) / LAMPS_LAST, 0, 1) if mode == "out" and game.state != "story_scene" else 0.0
## How far from Switch it is still light.
func light_reach() -> float: return 5000.0 if given() <= 0 else ceilf(760 * (1 - given()) / 40) * 40
## 1 while the lights are on. Switch turns them out at the very end.
func power() -> float: return 1.0 if given() < 1 else 0.0
## When the lamp at this place on the screen gives up its light.
func lamp_out(x: float) -> float: return LAMPS + LAMPS_LAST * clampf(1 - absf(x + 45 - game.view_x) / 760, 0, 1)

## Draws a tiling light layer up to the edge of the light, fading in four hard steps.
func _draw_lit(texture: Texture2D, offset: float, y: float, size: Vector2, from: float, to: float) -> void:
	var edge := lit_to()
	var strength := power()
	if strength <= 0: return
	if given() > 0:
		from = maxf(from, game.view_x - light_reach())
		to = minf(to, game.view_x + light_reach())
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
		# Whoever was taken stands at the windows as the light comes back, and some wave.
		if layer[0] == "near": _draw_lit(sprites["near_folk_%d" % (posmod(int(game.clock * 2.5), 2) if game.motion_enabled else 0)], roundf(offset), 0, Vector2(1280, 540), 0, 1280)
		if layer[0] == "far" and power() > 0: life.draw_far(camera)
		if layer[0] == "near" and power() > 0: life.draw_near(camera)
	if in_boss() and mode in ["vote", "finish", "blow"] and game.state != "story_scene": _draw_votes()
	if dissolve > 0 and in_boss() and game.state != "story_scene": _draw_place(camera)

var last_place := "lowline"
## A piece of the remembered backdrop, wherever it wraps round.
func _place_strip(layer: Array, camera: float, area: Rect2) -> void:
	area = area.intersection(Rect2(0, 0, 1280, 540))
	if area.size.x <= 0 or area.size.y <= 0: return
	var texture: Texture2D = sprites[last_place + "_" + layer[0]]
	var from := fposmod(roundf(camera * layer[1]) + area.position.x, 1280.0)
	var part := minf(area.size.x, 1280 - from)
	game.draw_texture_rect_region(texture, Rect2(area.position, Vector2(part, area.size.y)), Rect2(from / 2, area.position.y / 2, part / 2, area.size.y / 2))
	if part < area.size.x: game.draw_texture_rect_region(texture, Rect2(area.position + Vector2(part, 0), Vector2(area.size.x - part, area.size.y)), Rect2(0, area.position.y / 2, (area.size.x - part) / 2, area.size.y / 2))

## The whole outline of one piece, in steps like its sides.
func _hex_edge(corner: Vector2, grown: float, color: Color) -> void:
	var before := 0.0
	for step in HEX_STEPS.size() + 1:
		var wide: float = roundf(HEX_STEPS[step] * grown) if step < HEX_STEPS.size() else 0.0
		var y := corner.y + step * 16
		var middle := corner.x + HEX.x / 2
		if wide != before:
			var out := maxf(wide, before) / 2
			var long := absf(wide - before) / 2
			for side_ in [-1, 1]: game.draw_rect(Rect2(middle - out if side_ < 0 else middle + out - long, y - (4 if wide < before else 0), long, 4), color)
		if wide > 0:
			game.draw_rect(Rect2(middle - wide / 2, y, 4, 16), color)
			game.draw_rect(Rect2(middle + wide / 2 - 4, y, 4, 16), color)
		before = wide

func _draw_place(camera: float) -> void:
	if dissolve >= 1:
		for layer in LAYERS: _place_strip(layer, camera, Rect2(0, 0, 1280, 540))
	else:
		# It thinks the place up from where it is itself: six-sided pieces of it turn over, one ring after the other.
		var tiles := []
		for row in 8:
			for column in 15:
				var corner := Vector2(column * HEX.x - (HEX.x / 2 if row % 2 else 0.0), row * HEX_STEP - 32)
				var far: float = (corner + HEX / 2).distance_to(Vector2(930, 300)) / 1000.0
				var age := clampf((dissolve * 1.42 - far) / 0.42, 0, 1)
				if age > 0: tiles.append([corner, age, row * 15 + column])
		# Neighbours share their rows, so that each row is drawn in a few long pieces.
		var rows := {}
		for tile in tiles:
			if tile[1] < 0.5: continue
			for step in HEX_STEPS.size():
				var y: float = tile[0].y + step * 16
				if not rows.has(y): rows[y] = []
				rows[y].append(Vector2(tile[0].x + (HEX.x - HEX_STEPS[step]) / 2, tile[0].x + (HEX.x + HEX_STEPS[step]) / 2))
		var runs: Array[Rect2] = []
		for y in rows:
			var parts: Array = rows[y]
			parts.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
			var open: Vector2 = parts[0]
			for part in parts:
				if part.x <= open.y: open.y = maxf(open.y, part.y)
				else:
					runs.append(Rect2(open.x, y, open.y - open.x, 16))
					open = part
			runs.append(Rect2(open.x, y, open.y - open.x, 16))
		for layer in LAYERS:
			for run in runs: _place_strip(layer, camera, run)
		for tile in tiles:
			var age: float = tile[1]
			if age >= 1: continue
			# A plate comes in and turns over. What was behind it is the place.
			var grown := minf(1, age * 2)
			if age < 0.5:
				for step in HEX_STEPS.size(): game.draw_rect(Rect2(tile[0].x + (HEX.x - HEX_STEPS[step] * grown) / 2, tile[0].y + step * 16, HEX_STEPS[step] * grown, 16), Color("1b1030"))
			_hex_edge(tile[0], grown, Color(Color("ff86a0") if age < 0.5 else DANGER, 0.9 * (1 - absf(age * 2 - 1)) + 0.1 * (1 - age)))
			if game.motion_enabled and age < 0.62: FRAGMENTS.tumble(game, tile[0] + HEX / 2, tile[2], age * 1.6, Color.WHITE, 1.0 + age)
	# It is not a place. It is H.E.X.A, thinking of one.
	var sway: float = sin(game.clock * 0.9) * 10 if game.motion_enabled else 0.0
	draw_cell(SECOND_SHEET, CELL, MOVES.open[0], 3, Vector2(930, 300 + sway), Color(0.55, 0.4, 0.75, 0.3 * dissolve), 1.5)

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
	# The place just left and the next one can both be on the screen, each on its own ground.
	var x := left
	var end := left + width
	for place in [left_behind, recall]:
		if place.is_empty(): continue
		var from := maxf(x, place.from - camera)
		var to := minf(end, place.to + 260 - camera)
		if to <= from: continue
		if from > x: _draw_own_roof(x, from - x, camera)
		var own: Texture2D = sprites.roof
		sprites.roof = sprites[place.id + "_roof"]
		super.draw_roof(from, to - from, camera)
		sprites.roof = own
		x = to
	if x < end: _draw_own_roof(x, end - x, camera)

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

## A lamp stands where nothing else does: a little to one side if it has to, and nowhere if there is no room.
func _lamp_place(n: int) -> float:
	var home := n * LAMP_EVERY + 90
	var taken: Array[Vector2] = []
	for obstacle in game.obstacles:
		if absf(obstacle.x - home) < 400: taken.append(Vector2(obstacle.x - (30 if obstacle.kind == "beam" else 0), obstacle.x + (124 if obstacle.kind == "beam" else 48)))
	for at_x in pads: taken.append(Vector2(at_x, at_x + sprites[pad_sprite].get_width()))
	for tower in towers: taken.append(Vector2(tower.x, tower.x + TOWER.x))
	for step in [0, 70, -70, 130, -130, 180]:
		var x: float = home + step
		if taken.all(func(one: Vector2) -> bool: return x + 64 < one.x or x - 6 > one.y): return x
	return -1.0

func draw_extra(camera: float) -> void:
	var edge := lit_to()
	var n := floori((camera - 160) / LAMP_EVERY)
	while n * LAMP_EVERY - camera < 1340:
		var world := _lamp_place(n)
		n += 1
		var x := roundf(world - camera)
		if [recall, left_behind].any(func(place: Dictionary) -> bool: return not place.is_empty() and world > place.from - 60 and world < place.to + 260): continue
		if world < 0 or not game.has_roof(world + 10) or not game.has_roof(world + 28): continue
		var age := (edge - 20 - x) / 345.0
		var on := age > 0
		if on and game.motion_enabled and age < 0.28: on = int(age * 28) % 3 != 1  # It stutters awake.
		# In the end they go out one by one, and their light runs to Switch.
		if mode == "out" and game.state != "story_scene" and mode_time >= lamp_out(x): on = false
		game.draw_texture(sprites.lamp_lit if on else sprites.lamp, Vector2(x, game.FLOOR - 232))
		if not on: continue
		game.draw_texture(sprites.light, Vector2(x + 45 - 130, game.FLOOR - 184))
		game.draw_rect(Rect2(x + 45 - 92, game.FLOOR, 184, 3), Color(PALE, 0.4))
		game.draw_rect(Rect2(x + 45 - 56, game.FLOOR, 112, 3), Color(PALE, 0.5))

## Each phase has its own bar.
func armor_bar() -> Array: return ["FORM 2 / 2", armor, SECOND] if second else ["FORM 1 / 2", armor - SECOND, 6]

func draw_status() -> void:
	if ending(): return
	super.draw_status()

# --- Drawing: HEXA ---------------------------------------------------------

func danger(alpha: float) -> Color: return Color(1, 1, 1, minf(1, alpha * 1.6)) if game.controls.contrast else Color(DANGER, alpha)

## What crosses the lane. Row 0 to 5: the beaten sides. Row 6: HEXA's own tiles.
func _strip(kind: int, lane: String, from: float, to: float, fade: float, above: float = 0.0) -> void:
	var high := lane == "high"
	var tall := 58.0 if high else 34.0
	var y: float = game.FLOOR - (HEAD_ROOM + 58 if high else 33.0) - above
	var x := to
	while x > from:
		var wide := minf(96, x - from)
		game.draw_texture_rect_region(sprites.strikes, Rect2(x - wide, y, wide, tall), Rect2((0 if high else 96) + 96 - wide, kind * 58, wide, tall), Color(1, 1, 1, fade))
		x -= wide
	if game.controls.contrast: game.draw_rect(Rect2(from, y, to - from, tall), Color.WHITE, false, 3)

## Everything but the long beam.
func _draw_strike() -> void:
	var out := clampf(mode_time / 0.07, 0.3, 1)
	var fade := clampf((strike_for + RECOVER - mode_time) / RECOVER, 0, 1)
	if second:
		if hands() == 0 or attack == "low": _tiles(attack, minf(300, lerpf(at.x - 180, 0, out)), at.x - 10 if hands() == 0 else hand.x + 20, fade)
	elif side() == 0:
		_strip(0, attack, 0, maxf(390, 520 * out), fade)
		_arm_end(maxf(390, 520 * out), fade)
	else: _strip(side(), attack, minf(300, lerpf(at.x - 130, 0, out)), at.x - 80, fade)

## The claw's arm ends in a bolt with a light on it.
func _arm_end(x: float, fade: float) -> void:
	var y: float = game.FLOOR - (HEAD_ROOM + 29 if attack == "high" else 16.0)
	for plate in [[15.0, Color("150b1f")], [13.0, Color("4e5d7b")], [8.0, Color("1b2135")], [5.0, DANGER]]: moves._hexagon(Vector2(x, y), plate[0], Color(plate[1], fade))

## Where the long beam comes from: WARDEN's open ribs, later the palm of the hand, and the core once both hands are gone.
func beam_from() -> Vector2:
	if not second: return at + Vector2(-93, 147)
	return hand + Vector2(-14, 0) if hands() > 0 else at + (Vector2(8, 8) if mode == "warn" else Vector2(-56, 24))

## Its own tiles in a row. Both ends are whole ones that get smaller.
func _tiles(lane: String, from: float, to: float, fade: float, above: float = 0.0) -> void:
	from = to - ceilf((to - from) / 32) * 32
	_strip(6, lane, from, to, fade, above)
	var y: float = game.FLOOR - (HEAD_ROOM + 29 if lane == "high" else 16.0) - above
	for k in 3:
		for end in [Vector2(to + 10 + k * 20, y), Vector2(from - 10 - k * 20, y)]: FRAGMENTS.hold(game, end + Vector2(0, (12 if k % 2 else -12) if lane == "high" else 0), k + 1, 0.0, Color(1.3, 1.1, 1.2, fade), 0.9 - k * 0.22)

func _sprite(move: String, frame: float, tint: Color = Color.WHITE) -> void:
	draw_cell(SECOND_SHEET if second else HEXA_SHEET, CELL, MOVES[move][0], maxi(0, int(frame)) % MOVES[move][1], at, tint)

## Where in "attack" a strike is: let go in two pictures, held while the lane burns, then back.
func strike_frame() -> int:
	if mode_time >= strike_for: return 9 + mini(2, int((mode_time - strike_for) / RECOVER * 3))
	if mode_time < 0.05: return 6
	return 7 if mode_time < STRIKE / 2 or (game.motion_enabled and int(mode_time * 14) % 2) else 8

## The whole of it leans away before a strike and throws itself after it. Only the picture moves.
func _lunge(charge: float) -> float:
	match mode:
		"warn": return roundf(22 * ease(charge, 0.5))
		"strike": return roundf(lerpf(22, -34, clampf(mode_time / 0.06, 0, 1)) * (1 - clampf((mode_time - strike_for) / RECOVER, 0, 1)))
		"hurt": return roundf(30 * exp(-mode_time * 5) * cos(mode_time * 16))
	return 0.0

## The six sides, drawn exactly over the ones in the sheet: dead, waiting or awake.
func _draw_sides() -> void:
	var pulse: float = 1.25 + 0.25 * sin(game.clock * 9) if game.motion_enabled else 1.4
	for k in 6:
		# WARDEN's ribs open for the long beam, whoever's turn it is.
		if k > side() and not (k == 5 and strike_for > STRIKE and mode in ["warn", "strike"]): continue
		var gone := k < side()
		if k == 5 and mode == "ribs": draw_cell(sprites.sides, CELL, 0, 6, at, Color(1.8, 1.8, 1.8) if flash > 0 else Color.WHITE)
		elif k == 5 and strike_for > STRIKE and mode in ["warn", "strike"]: draw_cell(sprites.sides, CELL, 0, 6, at)
		else: draw_cell(sprites.sides, CELL, 1 if gone else 0, k, at, Color.WHITE if gone else Color(pulse, pulse, pulse))

func draw_boss(camera: float) -> void:
	if shift > 0 and last == null: _draw_shift()
	if not in_boss() or mode == "away": return
	if ending():
		_draw_ending(camera)
		return
	if mode == "down": _draw_split()
	if mode in ["blow", "down"]: return  # hexa_show.gd draws what is left of it.
	if mode == "change" and not second:
		_draw_change()
		return
	var charge := clampf(mode_time / warning, 0, 1)
	var wind := lerpf(wound, 1, charge)
	var beat: float = game.clock * 7 if game.motion_enabled else 0.0
	var home := at
	if game.motion_enabled: at += Vector2(_lunge(wind), roundf(sin(game.clock * 1.8) * 5))
	if mode == "hook": _draw_jib(camera)
	if mode == "deep": _draw_deep()
	if hands() > 1: _draw_hand(at + Vector2(118, -14), at + Vector2(196, 64) + _far_hand(wind), _idle_pose(1.3), Color("8d86bd"))
	# What crosses the lane comes out from behind it, so that no end of it hangs in the air.
	if mode == "strike" and strike_for <= STRIKE: _draw_strike()
	if mode in ["guess", "answer"]: _draw_guess()
	match mode:
		# Quick into the wind-up, then it hangs there.
		"warn": _sprite("attack", ease(wind, 0.5) * 5.99)
		"strike": _sprite("attack", strike_frame())
		"guess", "answer", "vote":
			var tint := Color.WHITE.lerp(Color("8d86bd"), votes / 7.0) if mode == "vote" else Color.WHITE
			if cracked(): _sprite("break", 10 + int(beat * 0.6) % 2, tint)
			else: _sprite("open", mode_time * 14 if mode == "guess" and mode_time * 14 < HALF else HALF + fposmod(beat * 1.4, HALF), tint)
		"hurt": _sprite("break", clampf(mode_time / HURT, 0, 0.99) * 12)
		"finish": _sprite("break", 2 + (int(beat * 1.2) % 4), Color("b9a9d8"))
		_:
			# The cracked mask comes and goes while it closes; standing still it just closes later.
			var open: bool = mend > 0 and (int(mend * 12) % 2 == 1 if game.motion_enabled else mend > MEND / 2)
			var whole := clampf(1 - (mode_time - STANDS) / 0.4, 0, 1) if mode == "change" else 0.0
			_sprite("break" if open else "drift", 11 if open else beat * 1.4, Color.WHITE.lerp(Color(2.4, 1.9, 2.1), whole))
	if not second: _draw_sides()
	moves.draw(camera)
	if hands() > 0: _draw_front_hand()
	if mode == "change": _draw_waves()
	match mode:
		"warn":
			if side() == 0 and not second:
				draw_lane(attack, camera, -340, 330, charge)
				_strip(0, attack, 0, 30 + 90 * charge, 1)
				_arm_end(30 + 90 * charge, 1)
			else: draw_lane(attack, camera, -200, at.x - 140 - 340, charge)
			if strike_for > STRIKE: moves.draw_charge(beam_from(), charge)
		"strike":
			if strike_for > STRIKE:
				var lane := lane_rect(attack)
				# It hurts from the first moment, so it is at the runner in the first picture.
				moves.draw_beam(beam_from(), lane.get_center().y, lane.size.y / 2, minf(300, lerpf(beam_from().x, -40, clampf(mode_time / 0.07, 0.3, 1))), clampf((strike_for + RECOVER - mode_time) / RECOVER, 0, 1))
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
	var pose := 2 if fist else (1 if mode in ["warn", "strike"] else _idle_pose(0.0))
	# It closes, or opens, on the way.
	if mode == "warn" and mode_time < 0.14 or mode == "hand" and mode_time < 0.08: pose = 5
	var tint := Color(1.9, 1.9, 1.9) if flash > 0 and mode == "hand" else Color.WHITE
	# The sweep leaves pictures of itself behind.
	if mode == "strike" and attack == "high" and strike_for <= STRIKE and mode_time < STRIKE and game.motion_enabled:
		for echo in range(3, 0, -1):
			game.draw_texture_rect_region(sprites.hands, Rect2((hand + Vector2(echo * 58, 0) - HAND / 2).round(), HAND), Rect2(HAND.x, 0, HAND.x, HAND.y), Color(DANGER, 0.42 - echo * 0.1))
	_draw_hand(at + Vector2(-112, -22), hand, pose, tint)

## An idle hand moves its fingers one after another: the three pictures there and back.
func _idle_pose(after: float) -> int: return [0, 3, 4, 3][posmod(int(game.clock * 4 + after * 3), 4)] if game.motion_enabled else 0

## The far hand goes against the near one, and up while that one winds up.
func _far_hand(charge: float) -> Vector2:
	if not game.motion_enabled: return Vector2.ZERO
	var sway := Vector2(cos(game.clock * 1.7) * 8, sin(game.clock * 2.1 + 1.5) * 10)
	return sway + (Vector2(18, -54) * ease(charge, 0.5) if mode == "warn" else Vector2.ZERO)

## An arm of loose tiles from the shoulder, then the hand.
func _draw_hand(shoulder: Vector2, to: Vector2, pose: int, tint: Color) -> void:
	var wrist := to + Vector2(62, 0)
	var sag := Vector2(30, 46)
	var links := clampi(ceili(shoulder.distance_to(wrist) / 32), 8, 26)
	for i in range(1, links + 1):
		var t := i / (links + 1.0)
		var pos := shoulder.lerp(wrist, t) + sag * sin(t * PI)
		var wave: float = sin(game.clock * 5 + i) * 2 if game.motion_enabled else 0.0
		FRAGMENTS.hold(game, pos + Vector2(0, wave), i * 3, 1.0 if wave > 0.9 else (-1.0 if wave < -0.9 else 0.0), tint)
	game.draw_texture_rect_region(sprites.hands, Rect2((to - HAND / 2).round(), HAND), Rect2(pose * HAND.x, 0, HAND.x, HAND.y), tint)

## The heap falls behind. A core catches light in the air ahead, the plates of the heap fly to
## it and lock on, and what it has learned from the five of them runs in from the runner.
func _draw_change() -> void:
	var t := mode_time
	var home := at
	at = Vector2(wreck, _place_for("hang").y)
	if at.x > -200: _sprite("collapse", clampf(t / WAKES, 0, 0.99) * 12, Color.WHITE.lerp(Color("8d86bd"), clampf(t - WAKES, 0, 1)))
	at = home
	var body := _place_for("hang")
	var heart := body + Vector2(-8, 18)
	var built := clampf((t - (STANDS - BUILDS)) / BUILDS, 0, 1)
	for i in 64:
		# Out of the heap, up in an arc, then round the core in a narrowing turn until there is a place free.
		var born := WAKES + i * 0.042
		var life := (t - born) / 1.5
		if life < 0 or life > 1: continue
		var from := Vector2(wreck - 110 + (i * 67) % 220, game.FLOOR - 16 - (i * 29) % 40)
		var turn := i * 2.4 + life * 5.0
		var wide := 210.0 * (1 - life) + 26
		var orbit := heart + Vector2(cos(turn) * wide, sin(turn) * wide * 0.7)
		var pos := from.lerp(orbit, smoothstep(0.0, 0.62, life)) - Vector2(0, sin(minf(1, life / 0.62) * PI) * 70)
		var shade := Color.WHITE if life < 0.85 else Color(1.6, 1.3, 1.4)
		FRAGMENTS.tumble(game, pos, i, life * 2.2 + i * 0.17 if game.motion_enabled else i * 0.17, shade)
	if t > WAKES + 0.8 and t < STANDS + 0.4:
		# It copies all five: their colours run from the runner into the core, in blocks.
		var reach := clampf((t - WAKES - 0.8) / 0.7, 0, 1)
		var tail := clampf((t - STANDS + 0.2) / 0.6, 0, 1)
		var ids := ["vesper", "tether", "hush", "cinder", "parity"]
		var run: float = game.clock * 1.6 if game.motion_enabled else 0.0
		for k in 5:
			var start := Vector2(352, game.y - 58 + k * 11)
			for step in 60:
				var p := step / 60.0
				if p > reach or p < tail or fposmod(p * 6 - run + k * 0.37, 1.0) > 0.62: continue
				var bow := sin(p * PI)
				var spot := start.lerp(heart, p) + Vector2(0, (sin(p * 9 + k * 1.3) * 22 + (k - 2) * 24) * bow)
				var big := 7.0 if step % 7 == 0 else 5.0
				game.draw_rect(Rect2((spot / 4).round() * 4, Vector2(big, big)), Color(Color.WHITE if step % 7 == 0 else COLORS[ids[k]], 0.95))
	if built > 0 and built < 1:
		var frame := mini(BUILD_FRAMES - 1, int(built * BUILD_FRAMES))
		game.draw_texture_rect_region(BUILD_SHEET, Rect2((body - CELL / 2).round(), CELL), Rect2(Vector2(frame % 5, frame / 5) * CELL, CELL))

## It is whole: three six-sided waves go out from the core.
func _draw_waves() -> void:
	if not game.motion_enabled: return
	for wave in 3:
		var far := (mode_time - STANDS - wave * 0.12) / 0.6
		if far <= 0 or far >= 1: continue
		_hex_ring(at + Vector2(-8, 18), 60 + 560 * (1 - pow(1 - far, 2)), [Color.WHITE, Color("ff86a0"), DANGER][wave], 1 - far)

## Six sides in square blocks, on the pixel grid.
func _hex_ring(middle: Vector2, radius: float, color: Color, strength: float) -> void:
	var tint := Color(color, strength)
	for side_ in 6:
		var a := middle + Vector2.from_angle(side_ * PI / 3 + PI / 6) * radius
		var b := middle + Vector2.from_angle((side_ + 1) * PI / 3 + PI / 6) * radius
		var count := maxi(2, int(radius / 9))
		for step in count:
			var spot := (a.lerp(b, float(step) / count) / 6).round() * 6
			if spot.y < 540 and spot.x > -10 and spot.x < 1290: game.draw_rect(Rect2(spot, Vector2(6, 6)), tint)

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

## The closing lines turn mint once Entanglement would outlast them.
func deep_line() -> Color: return game.MINT if DEEP - mode_time < game.ENTANGLED and game.entangle_ready() else danger(0.9)

func _draw_deep() -> void:
	var t := clampf(mode_time / DEEP, 0, 1)
	var reach := (298.0 - 76) * t
	game.draw_rect(Rect2(0, 0, 1280, reach + 76), danger(0.05 + 0.10 * t))
	game.draw_rect(Rect2(0, game.FLOOR - reach, 1280, reach), danger(0.05 + 0.10 * t))
	for y in [76 + reach, game.FLOOR - reach]:
		game.draw_line(Vector2(0, y), Vector2(1280, y), deep_line(), 4)
		game.draw_line(Vector2(0, y), Vector2(1280, y), Color(1, 0.92, 0.95, 0.9), 1)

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

## Where a prediction hits: the whole way up when it expects a jump.
func guess_rect(lane: String) -> Rect2:
	var area := lane_rect(lane)
	return area.grow_side(SIDE_TOP, GUESS_TALL - area.size.y) if lane == "high" and lane == attack else area

func _draw_guess() -> void:
	var from := 110.0
	var to := at.x - (140 if attack == "high" else 60)
	var t := clampf(mode_time / GUESS, 0, 1)
	var safe := "high" if attack == "low" else "low"
	var mint: Color = Color.WHITE if game.controls.contrast else game.MINT
	for lane in [safe, attack]:
		var area := Rect2(from, game.FLOOR - (HEAD_ROOM + 58 if lane == "high" else 26.0), to - from, 58 if lane == "high" else 26)
		var real: bool = lane == attack
		if real and lane == "high": area = area.grow_side(SIDE_TOP, GUESS_TALL - area.size.y)
		if real:
			game.draw_rect(area, danger(0.16 + 0.12 * t))
			# It fills up from HEXA's side: full means now.
			game.draw_rect(Rect2(area.end.x - area.size.x * t, area.position.y, area.size.x * t, area.size.y), danger(0.30))
			game.draw_rect(area, danger(0.95), false, 3)
		elif mode == "guess": game.draw_rect(area, Color(mint, 0.75), false, 2)
		if mode != "guess": continue
		if not real: game.markers.chevron(Vector2(424, area.get_center().y + (-4 if lane == "high" else 4)), Vector2.UP if lane == "high" else Vector2.DOWN, mint)
	if mode == "guess": _draw_memory(Vector2(560, game.FLOOR), t)
	if mode == "answer":
		for level in (3 if attack == "high" else 1): _tiles(attack, minf(300, lerpf(to, 0, clampf(mode_time / 0.07, 0.3, 1))), at.x - (10 if attack == "high" else 60), clampf((STRIKE + RECOVER - mode_time) / RECOVER, 0, 1), level * 58.0)

## The runner's own last move, played back in the lane it is about to hit.
func _draw_memory(foot: Vector2, t: float) -> void:
	var art = game.runner_art
	var move: String = "slide" if expected == "slide" else "jump"
	if move == "jump": foot.y -= 42
	var part: float = 1.0 if move == "slide" or not game.motion_enabled else clampf(t / 0.3, 0, 1)
	foot.y = lerpf(game.FLOOR, foot.y, part)
	var area: Rect2 = art.region(move, art.SLIDE_DROP if move == "slide" else 2)
	game.draw_texture_rect_region(art.SHEETS[shape], Rect2(foot.round() - art.FEET, art.CELL), area, danger(0.75) * Color(1.6, 1.6, 1.6))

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

func closed() -> float: return clampf((mode_time - CLOSES) / CLOSE, 0, 1) if mode == "out" else 0.0

## How far the leaves get while Vesper stands between them: they try, and slide back.
func jammed() -> float:
	if not in_doorway(): return 0.0
	# The light that goes in pushes them open, from wherever they are.
	var late := maxf(0, mode_time - PUSH) if mode == "out" else 0.0
	if late > 0.3: return 0.0
	var pushed := 1 - late / 0.3
	if not game.motion_enabled: return roundf(22 * pushed)
	var waits := since - late - vesper_arrives() - 0.4
	var turn := fposmod(waits, 1.5) if waits > 0 else 1.4
	return roundf(26 * pushed * (turn / 0.3 if turn < 0.3 else (1.0 if turn < 0.55 else maxf(0, 1 - (turn - 0.55) / 0.4))))

## The last knock, fading.
func knock() -> float:
	var hit := 0.0
	for at_time in KNOCKS:
		if mode == "out" and mode_time >= at_time: hit = exp(-(mode_time - at_time) * 8)
	return hit

func _draw_ending(camera: float) -> void:
	if at.x > -200: _sprite("collapse", 11, Color("8d86bd"))
	# The street goes dark first. The door only shines brighter for it.
	if given() > 0: game.draw_rect(Rect2(-20, -20, 1320, 760), Color(0.008, 0.01, 0.03, ceilf(4 * given()) / 10))
	_draw_doorway(door_x - camera)
	if mode == "out":
		# Once the door is shut there is only the light Switch makes.
		var dark := ceilf(5 * closed() * closed()) / 10
		if game.controls.contrast: dark *= 0.5
		if dark > 0: game.draw_rect(Rect2(-20, -20, 1320, 760), Color(0.008, 0.01, 0.03, dark))
		_draw_seam(door_x - camera)
	stand.draw_swarm()
	if mode == "out":
		_draw_gift(camera)
		_draw_throw(door_x - camera)
	if mode == "again": game.draw_rect(Rect2(-20, -20, 1320, 760), Color(0.008, 0.01, 0.03, 1.0 - absf(mode_time / AGAIN * 2 - 1)))
	var shown := clampf((game.x - scene_x) / 345.0 / 0.6, 0, 1) if mode == "door" else clampf(1 - mode_time / 0.4, 0, 1)
	if shown > 0:
		var words := "You don't have to run."
		var width: float = game.font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x
		game.text_at(words, Vector2((1280 - width) / 2 + 2, 132), 36, Color(0.01, 0.01, 0.03, shown))
		game.text_at(words, Vector2((1280 - width) / 2, 130), 36, Color(PALE, shown))

func _draw_doorway(px: float) -> void:
	if px > 1450 or px < -200:
		_draw_six(px)  # The door is still out of sight. They are not.
		return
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
	var wide := maxf(roundf(47 * closed()), jammed())
	if wide > 0:
		game.draw_texture_rect_region(sprites.leaf, Rect2(left, floor_y - 184, wide, 184), Rect2(47 - wide, 0, wide, 184))
		game.draw_texture_rect_region(sprites.leaf, Rect2(left + 94 - wide, floor_y - 184, wide, 184), Rect2(0, 0, wide, 184))
	_draw_six(px)
	game.draw_texture(sprites.doorway, Vector2(roundf(px) - 75, floor_y - 210))
	if mode == "out" and mode_time > PUSH and mode_time < CLOSES + CLOSE:
		# All that light goes in, and takes Vesper along.
		var full: float = minf(1, (mode_time - PUSH) / 0.6) * open * (0.4 + 0.6 * game.controls.flash_strength)
		game.draw_rect(Rect2(px - gap / 2, floor_y - 184, gap, 184), Color(1, 0.98, 0.88, 0.75 * full))

## Everybody waits for the packet at the last mark. Dispatch is only a shape.
func draw_crew_waiting(mark: float, camera: float) -> void:
	for k in CREW.size():
		var one: Array = CREW[k]
		if one[0] == "parity": continue  # Still running this leg.
		var frame := (int(game.clock * 5) + k * 2) % 6 if game.motion_enabled else k
		_draw_crew(one[0], mark + one[1] - camera, "idle", frame, -1, 0)

func _draw_crew(id: String, px: float, move: String, frame: int, face: int, near: float) -> void:
	var art: Object = game.runner_art
	var shape_only := id == "dispatch"
	# Against the light of the door they turn darker, with a bright edge.
	var tint := Color(0.05, 0.05, 0.12) if shape_only else Color.WHITE.lerp(Color(0.78, 0.7, 0.66), near)
	_draw_one(art.SHEETS[id], Vector2(px, game.FLOOR), art.region(move, frame), tint, face, 1.0, maxf(near, 0.35 if shape_only else 0.0))

## Out of Switch, as bands of their own colour, until each of them is there and runs on their own feet.
func _draw_split() -> void:
	var art: Object = game.runner_art
	for k in SPLIT.size():
		var one: Array = SPLIT[k]
		var age: float = mode_time - one[1]
		if age < 0: continue
		var id: String = one[0]
		var part := 1 - pow(1 - clampf(age / COMES_OUT, 0, 1), 3)
		var ahead := maxf(0, mode_time - RUN_AHEAD - (268.0 - one[2]) * 0.0016)
		var foot := Vector2(game.view_x + one[2] * part + 420 * ahead * ahead, lerpf(game.y, game.FLOOR, part))
		if foot.x > 1340: continue
		var area: Rect2 = art.region("run", art.run_frame(game.clock * (0.94 + k % 3 * 0.05) + k * 0.17) if game.motion_enabled else k)
		if age < COMES_OUT:
			if game.motion_enabled:
				for echo in range(3, 0, -1): art.glitch(game, art.SHEETS[id], foot.lerp(Vector2(game.view_x, game.y), echo * 0.28).round(), area, Color(COLORS[id], 0.5 - echo * 0.12), game.clock + echo)
			art.glitch(game, art.SHEETS[id], foot.round(), area, Color(COLORS[id].lerp(Color.WHITE, part), 0.4 + 0.6 * part), game.clock if game.motion_enabled else 0.0)
		else:
			var fresh := clampf(1 - (age - COMES_OUT) / 0.25, 0, 1)
			_draw_one(art.SHEETS[id], foot, area, Color.WHITE.lerp(Color(2.4, 2.4, 2.4), fresh), 1, 1.0, 0.0)

## They run for the door. Vesper is last, turns round in the doorway and holds out a hand.
func _draw_six(px: float) -> void:
	for k in CREW.size():
		var one: Array = CREW[k]
		var world := crew_x(one)
		if world > door_x + 6 or (one[0] == "vesper" and since >= vesper_arrives()): continue
		var starts: bool = one[0] != "parity" and since <= one[3]
		var frame: int = (int(game.clock * 5) + k * 2) % 6 if starts else game.runner_art.run_frame(game.clock * (0.9 + k % 3 * 0.06) + k * 0.17)
		if not game.motion_enabled: frame = k
		_draw_crew(one[0], px - (door_x - world), "idle" if starts else "run", frame, 1, clampf(1 - (door_x - world) / 500, 0, 1))
	if not in_doorway(): return
	var waits := since - vesper_arrives()
	var gone := clampf((mode_time - PUSH) / (THROUGH - PUSH), 0, 1) if mode == "out" else 0.0
	var frame := mini(int(waits * 7), 2 + (int(game.clock * 5) % 4 if game.motion_enabled else 0))
	_draw_one(game.runner_art.SHEETS.vesper, Vector2(px + 4 + 16 * gone, game.FLOOR), game.runner_art.region("reach", frame), Color(0.78, 0.7, 0.66).lerp(Color(2, 1.8, 1.4), gone), -1, 1 - gone * gone)

func _draw_one(sheet: Texture2D, foot: Vector2, area: Rect2, tint: Color, face: int, alpha: float = 1.0, glow: float = 1.0) -> void:
	var art: Object = game.runner_art
	var left: float = art.FEET.x if face > 0 else art.CELL.x - art.FEET.x
	var place := Rect2(foot.round() - Vector2(left, art.FEET.y), Vector2(art.CELL.x * face, art.CELL.y))
	var edges := [Vector2(2, -1)]
	if game.controls.contrast: edges = [Vector2(2, 0), Vector2(-2, 0), Vector2(0, -2)]
	for edge in edges: game.draw_texture_rect_region(sheet, Rect2(place.position + edge, place.size), area, Color(9, 9, 9, alpha) if game.controls.contrast else Color(9, 6.5, 2.6, 0.9 * alpha * glow))
	game.draw_texture_rect_region(sheet, place, area, Color(tint, alpha))

## Who has the packet: whoever runs the leg, and at the door still Switch, who throws it to Vesper.
const THROWS := 0.35
const CATCHES := 0.95
const CASE := preload("res://global/assets/effects/packet.png")
func holds_packet() -> bool: return last != null or mode in ["door", "again"] or (mode == "out" and mode_time < THROWS)

## The place of the front hand in a pose, from the feet.
func hand_in(chosen: Array) -> Vector2:
	var art: Object = game.runner_art
	match chosen[0]:
		"run": return art.CARRY_RUN[posmod(chosen[1], art.CARRY_RUN.size())]
		"run_shoot": return Vector2(-8, -30)  # The other hand has the gun.
		"jump_shoot": return Vector2(-12, -36)
		"slide": return Vector2(-16, -24)
		"swing": return Vector2(2, -26)
		"defeat": return Vector2(20, -20)
	if mode == "out" and mode_time < THROWS: return art.CARRY.idle.lerp(art.CARRY.reach, mode_time / THROWS)
	return art.CARRY.get(chosen[0], Vector2(12, -34))

func draw_packet(hand_at: Vector2, alpha: float = 1.0) -> void:
	# A new hand has just taken it.
	if shift > 0 and game.motion_enabled: hand_at.y -= sin((1 - shift / SHIFT) * PI) * 34
	var loop := hand_at.round()
	for ring in 3: game.draw_circle(loop + Vector2(0, 8), 5 + ring * 4, Color(GOLD, 0.1 * alpha))
	if game.controls.contrast: game.draw_rect(Rect2(loop - Vector2(14, 5), Vector2(28, 25)), Color(1, 1, 1, alpha))
	game.draw_texture_rect_region(CASE, Rect2(loop - Vector2(16, 3), Vector2(32, 22)), Rect2(0, 0, 32, 22), Color(1, 1, 1, alpha))

func _draw_throw(px: float) -> void:
	if mode_time < THROWS or mode_time >= THROUGH: return
	var gone := clampf((mode_time - PUSH) / (THROUGH - PUSH), 0, 1)
	var to := Vector2(px + 4 + 16 * gone - 26, game.FLOOR - 48)
	var part := clampf((mode_time - THROWS) / (CATCHES - THROWS), 0, 1)
	var from := Vector2(game.view_x, game.y) + hand_in(["reach", 5])
	draw_packet(from.lerp(to, part) - Vector2(0, sin(part * PI) * 70), 1 - gone * gone)

## The lamps' light runs along the roof to Switch, one hand passes it on to the door, and closes it.
func _draw_gift(camera: float) -> void:
	var px := door_x - camera
	var hand_at := Vector2(game.view_x + 28, game.FLOOR - 48)
	if mode_time > PUSH - 0.15 and mode_time < CLOSES + CLOSE + 0.2:
		var there := clampf((mode_time - PUSH + 0.15) / 0.3, 0, 1)
		var left := clampf((mode_time - PUSH - 0.35) / 0.4, 0, 1)
		var from := lerpf(hand_at.x, px, left)
		for glow in [[12.0, 0.2], [6.0, 0.5], [2.0, 1.0]]: game.draw_rect(Rect2(from, hand_at.y - glow[0], maxf(0, lerpf(hand_at.x, px, there) - from), glow[0] * 2), Color(PALE, glow[1]))
		for ring in 3: game.draw_circle(hand_at, 5 + ring * 6, Color(GOLD, 0.16))
	var n := floori((camera - 160) / LAMP_EVERY)
	while n * LAMP_EVERY - camera < 1340:
		var x := n * LAMP_EVERY + 135 - camera
		n += 1
		var age := (mode_time - lamp_out(x - 45)) / RUNS
		if age < 0 or age > 1.2: continue
		var part := clampf(age, 0, 1)
		var fade := clampf((1.2 - age) / 0.2, 0, 1)
		var tip := lerpf(x, game.view_x, part * part * (3 - 2 * part))
		# All of it goes in. Nothing stays lying across the frame.
		var end := clampf((age - 0.3) / 0.8, 0, 1)
		var tail := lerpf(x, game.view_x, end * end * (3 - 2 * end))
		if not game.motion_enabled:
			tip = game.view_x
			tail = x
			fade *= 0.6
		for glow in [[16.0, 0.18], [8.0, 0.45], [3.0, 1.0]]:
			game.draw_rect(Rect2(minf(tip, tail), game.FLOOR - glow[0], absf(tip - tail), glow[0] + 2), Color(PALE, glow[1] * fade))
		if game.motion_enabled:
			for ring in 3: game.draw_circle(Vector2(tip, game.FLOOR - 8), 6 + ring * 7, Color(PALE, 0.25 * fade))
	if closed() > 0 and closed() < 1:
		for side in [-1, 1]:
			var leaf := Vector2(px + side * 47 * (1 - closed()), game.FLOOR - 92)
			game.draw_line(hand_at, leaf, Color(GOLD, 0.35), 5)
			game.draw_line(hand_at, leaf, Color(PALE, 0.9), 2)

## A line of light between the leaves, and what beats against it.
func _draw_seam(px: float) -> void:
	if closed() < 1: return
	var hit := knock()
	var alpha := 0.4 + 0.6 * hit if mode_time < stand.BURIES else hit
	if alpha <= 0: return
	var wide := 2 + roundf(4 * hit)
	game.draw_rect(Rect2(px - wide / 2, game.FLOOR - 180, wide, 180), Color(GOLD, alpha))
	game.draw_rect(Rect2(px - 44, game.FLOOR - 2, 88, 2), Color(GOLD, alpha * 0.7))
	if hit < 0.02: return
	for side in [-1, 1]:
		for ring in 2:
			var out := 16.0 + ring * 13 + (10 * (1 - hit) if game.motion_enabled else 0.0)
			game.draw_arc(Vector2(px, game.FLOOR - 74), out, (0.0 if side > 0 else PI) - 0.6, (0.0 if side > 0 else PI) + 0.6, 9, Color(PALE, hit * (0.8 - ring * 0.3)), 3)

## Draws the borrowed runners. In the dark each one gets a thin edge of light, and
## Switch can stand still, which no runner in this game has ever done.
class Borrowed extends "res://global/player/runner_art.gd":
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
			if level.holds_packet(): level.draw_packet(pos + level.hand_in(chosen), 0.55 if g.entangled_time > 0 else 1.0)
			return
		if level.stand.draws_switch(): return
		var chosen: Array = level.stand.pose()
		var area := region(chosen[0], chosen[1])
		pos.x += level.stand.shoved()
		glitch(g, SHEETS.switch, pos.round(), area, Color.WHITE.lerp(Color("8d95c8"), level.closed() * 0.6), g.clock if g.motion_enabled else 0.0, chosen[2])
		if level.holds_packet(): level.draw_packet(pos + level.hand_in(chosen) * Vector2(chosen[2], 1))

	func _rim(g: Node2D, id: String, pos: Vector2, area: Rect2, strength: float) -> void:
		for step in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, -1)]:
			g.draw_texture_rect_region(SHEETS[id], Rect2(pos.round() - FEET + step, CELL), area, Color(6, 6.5, 9, strength))
