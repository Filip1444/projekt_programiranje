extends "res://global/story/district.gd"
## District six: Skybridge. Parity walks home past its memorial lamps. Gates close
## ahead unless their lock is shot, and WARDEN is beaten through its open ribcage.

const SHEET := preload("res://c1/assets/bosses/warden_mk5.png")
const CELL := Vector2(328, 296)
## Row, frames and the first of them. The first twelve rows are four sets of three: the
## shield whole, bitten, bitten twice, and gone.
const MOVES := {"stand": [0, 8], "struck": [0, 4, 8], "cannon": [1, 6], "ram": [1, 6, 6], "cell": [2, 6], "open": [2, 4, 6], "rise": [2, 2, 10], "order": [12, 4], "kneel": [16, 12]}
const SET := 3
## "kneel" is the whole fall. The closing scene shows its last picture.
## Without the shield: takes hold of it, winds up low and high, lets go low and high, catches it, and six steps with an open hand.
const THROW_ROW := 13
const OVERLOAD_ROW := 15
const STRIKE := 0.25
## A beam or a wave is over this long after it stops hurting.
const RUNS_DRY := 0.12
const AHEAD := 610.0

# What gets harder with every piece of armor. One entry per piece.
const WARNINGS := [0.85, 0.8, 0.75, 0.7, 0.65, 0.62]
const PAUSES := [0.5, 0.4, 0.32, 0.26, 0.2, 0.15]
## Between two blows of one volley: a jump has to land before the next one, a slide is over at once.
const LOW_THEN_HIGH := [0.95, 0.88, 0.82, 0.79, 0.77, 0.76]
const HIGH_THEN_LOW := [0.9, 0.8, 0.72, 0.66, 0.63, 0.6]
const LOW_THEN_LOW := 1.0
const HIGH_THEN_HIGH := 0.6
## A feint: it raises an arm without any light in it, thinks better of it, and only then means it.
const FEINT := 0.5
## A mine is under the runner this long after it was dropped. The blow comes well before, with, or well after the jump.
const MINE_AT := {"before": 1.08, "with": 1.82, "after": 2.7}
const MINE_OVER := 2.3
const SINGLES := ["low", "high"]
const PAIRS := ["low high", "high low"]
const FEINTS := ["?low high", "?high low"]
const TRIPLES := ["low high low", "high low high", "high high low", "low low high"]
const MINES := ["high mine", "mine high", "mine low"]

## The ribs stand open this long: enough for four hits even with an empty gun. Then what is
## in there goes off.
const CHANCES := [3.5, 3.5, 3.5, 3.85, 3.85, 3.85]
const BONUS := 0.9
const CORE_HITS := [4, 4, 4, 5, 5, 5]
## The blast out of an unbroken core, low and then high, and from the fourth piece on low again.
## It gives less time between them than anything else WARDEN does.
const OVERLOAD := 0.7
const BLAST_GAP := 0.56
const BLAST_LAST := 0.66
## The six bars around the core. The last of them are white.
const BARS := 6
const CHARGE_BARS := [Rect2(64, 0, 64, 36), Rect2(64, 36, 64, 56), Rect2(64, 92, 64, 36), Rect2(0, 92, 64, 36), Rect2(0, 36, 64, 56), Rect2(0, 0, 64, 36)]
const LATE := 0.7

const ORDER_WARNINGS := [1.0, 1.0, 1.0, 1.0, 0.85, 0.75]
const ORDER := 1.0

## The shield, thrown along the deck or at the height of a head. It comes back.
const THROW_WARNINGS := [0.95, 0.95, 0.85, 0.78, 0.72, 0.68]
const DISC_SPEED := 610.0
const BACK_SPEED := 700.0
## Off the screen behind the runner, and how long the light at the edge warns of it.
const BEHIND := -430.0
const BACK_WARNING := 0.65
const DISC := Vector2(100, 100)
const DISC_LOW := 47.0
const DISC_HIGH := 95.0
const HALF_LOW := 41.0
const HALF_HIGH := 90.0
## Every hit throws it back a little.
const KNOCK := 90.0
const DISC_HITS := {"low": 3, "high": 2}
const ASIDE := 0.38
## Where its fist is while it throws, and where the light leaves the cannon, in the cell. The art script prints these.
const THROW_FIST := [Vector2(223, 133), Vector2(260, 247), Vector2(251, 67), Vector2(128, 254), Vector2(113, 196), Vector2(148, 147)]
const MUZZLE := [Vector2(40, 197), Vector2(41, 217), Vector2(40, 218), Vector2(63, 215), Vector2(54, 215), Vector2(43, 207)]
const SKY_MUZZLE := Vector2(101, 58)

const DOWN_TIME := 3.6
## When each picture of the fall begins.
const FALLS := [0.0, 0.2, 0.55, 0.95, 1.2, 1.5, 1.75, 2.1, 2.5, 2.62, 2.74, 2.9]
## How long the broken line takes to fly back into the lock.
const SNAP := 0.4
## How much closer WARDEN has the runner after a pull that worked.
const DRAG := 150.0
## Shots only count against things the player can see coming.
const IN_SIGHT := 900.0
## A gate starts to close this far away, and is shut 300 px later.
const GATE_CLOSES := 760.0
const GATE_LIFT := 112.0

## The cell: WARDEN calls it down over the runner and hauls it along behind it on a chain.
## The wall at the back closes in. The door has locks, and only the lit one gives: each takes
## another shot, from the slide, standing, or from the top of a jump. The last one sends the
## door the way WARDEN is pulling, and it takes that in the ribs.
const CALL := 1.0
const CELLS := [[["run"], ["slide"]], [["run", "jump"], ["jump", "run"], ["slide", "run"]], [["slide", "jump", "run"], ["jump", "slide", "run"], ["run", "slide", "jump"], ["run", "jump", "slide"]]]
## By the number of locks. There is always time to reload once.
const CLOSES := [0.0, 3.4, 4.8, 6.2]
const CELL_LOCK_AT := {"slide": 17.0, "run": 38.0, "jump": 160.0}
const CELL_LOCK := {"slide": Vector2(28, 20), "run": Vector2(28, 20), "jump": Vector2(28, 52)}
## From the runner, on the screen: the face of the door, and the teeth when they start and end.
const DOOR := 156.0
const TEETH := [-134.0, -16.0]
const CELL_TALL := 226.0
const DOOR_FLIES := 0.34
const STRUCK := 0.85
## Where its fist is in the cells of the hauling move. The art script prints these.
const FIST := [Vector2(216, 106), Vector2(213, 55), Vector2(140, 208), Vector2(151, 192), Vector2(159, 194), Vector2(143, 190)]

const CHAPTER := {
	"id": "skybridge", "district": 5, "title": "SKYBRIDGE", "runner": "parity", "play": "district", "script": "res://c1/districts/skybridge.gd",
	"boss": {"id": "warden_mk5", "name": "WARDEN", "color": Color("ff8fa6"), "sheet": "res://c1/assets/bosses/warden_mk5.png", "cell": Vector2(328, 296), "faces_left": true},
	"collected": "NAMES SPOKEN",
	"objective": "Walk Parity home across Skybridge and break WARDEN.",
	"edge": "SHELL PLATING  /  The first hit is absorbed.", "kit": [], "perks": ["plating"],
	"before": [
		["cinder", "So THIS is everybody! Look at us! I thought you'd be taller!"],
		["tether", "All of us on one bridge. Against every rule there is."],
		["cinder", "Hush... about the furnace", "sad"],
		["hush", "not yet... but you can sit here"],
		["vesper", "Okay who wants cake? Got paid in it, back on the Lowline. It's only a bit squashed"],
		["switch", "what's it l-like? cake"],
		["parity", "Sweet. Mostly air. Vesper gave me one crumb for analysis. He was very proud of it."],
		["switch", "sounds g-great. okay, I've got a joke. kn-knock knock"],
		["parity", "That was three knocks."],
		["cinder", "No no, go on! Who's there?!"],
		["switch", "...I f-forgot the rest"],
		["hush", "that is the best one i have heard in six years"],
		["vesper", "We're saving you a slice, Switch. For when you get out of wherever that is"],
		["tether", "Dispatch. Oren and Ines. Did you sign them?", "angry"],
		["dispatch", "I don't know. I had stopped reading the names.", "sad"],
		["hush", "and mine", "sad"],
		["dispatch", "...I don't remember.", "sad"],
		["tether", "We finish this. Then we talk."],
		["parity", "I was built on this bridge. I stopped two hundred and twelve couriers here. I kept their names, because no one else would."],
		["vesper", "And then one of them stuck you back together with gold solder! You're welcome, by the way"],
		["parity", "You used eleven grams too much. I have not removed it."],
		["dispatch", "Beyond that bridge there is nothing on any map. Six years ago a whole district just... went dark."],
		["switch", "it has a name. Bl-Blackout. that's where you need to take it", "sad"],
		["parity", "Then I will walk home first, and open the gates from the inside."]
	],
	"calls": [
		{"x": 1500, "who": "parity", "line": "I placed these lamps. One for each.\nI had a great deal of time."},
		{"x": 5600, "who": "parity", "line": "The drones are calling me a fault.\nThey are correct. I am enjoying it."},
		{"x": 11700, "who": "switch", "line": "every gate you sh-shoot, I can hold\nopen. for a second. maybe t— two"},
		{"x": 18200, "who": "dispatch", "mood": "panicked", "line": "Parity, The H.E.X.A's voice changed.\nIt sounds—it sounds nearly awake."},
		{"door": 28030, "who": "parity", "mood": "sad", "line": "Two hundred and twelve. That was the\nlast lamp. Thank you for waiting."},
		{"x": 31000, "who": "parity", "line": "WARDEN is ahead. It taught me to\nstand still. I was a poor student."},
		{"done": 3, "who": "parity", "mood": "angry", "line": "It is asking me to come home.\nI am home. It is the visitor."},
		{"last": 0, "clock": 3.4, "who": "parity", "mood": "surprised", "line": "I hear breathing. Some of the cells are\nstill occupied. I was not informed."},
		{"last": 4, "who": "parity", "line": "They are copying my steps exactly.\nI find that I do not mind."}
	],
	"after": [
		["warden_mk5", "UNIT... RETURN... UNIT... WHY..."],
		["parity", "Two hundred and twelve names. It did not understand the answer.", "sad"],
		["warden_mk5", "SEAT SEVEN... YOU ARE... STILL LOCKED..."],
		["vesper", "Uh... who's it talking to"],
		["switch", "me. there were s-seven Governors. six voted to erase people. I voted no", "sad"],
		["dispatch", "You're a GOVERNOR.", "angry"],
		["switch", "what's l-left of one. they locked me in Blackout and cast my vote for me. I'm sorry. I should've said", "sad"],
		["vesper", "You voted no though. That's good enough for me"],
		["switch", "Vesper that was the s— the sixth! it's whole now! get off the bridge, GET OFF THE BR—", "panicked"],
		["dispatch", "Vesper? Vesper, get up. Somebody get up. Please. I can't hear any of you, I can't h—", "panicked"]
	]
}

const COURSE := [
	# The outer gate: every move once.
	[560, "door", 0], [950, "gate"], [1330, "gate"], [1800, "gap", 160], [2280, "block"], [2660, "crate"], [3100, "searchlight"],
	[3600, "pad"], [3872, "door", 300], [4400, "gap", 160], [4950, "gate"], [5450, "spikes"], [6000, "drone"], [6500, "gate"],
	[6950, "climb"], [8300, "pylon"], [8750, "crate"], [9200, "gate"], [9650, "drone"], [10100, "gap", 160], [10600, "block"],
	# Two hundred and twelve: the lamps stand close together.
	[11600, "block"], [12050, "gate"], [12500, "spikes"], [12950, "pylon"], [13450, "door", 0], [13900, "gap", 170],
	[14400, "pad"], [14672, "door", 300], [15250, "gate"], [15680, "spikes"], [16100, "gate"], [16600, "climb"], [16900, "door", 124], [17330, "door", 124],
	[17950, "drone"], 
	[18450, "convoy", 125, [[300, 30, 0.2], [300, 66, -0.2, true], [300, 30, 0.15], [300, 66, 0.0]]],
	[20650, "gate"], [21080, "spikes"], [21500, "gate"],
	# The last kilometre: mines, drones and one heavy.
	[22600, "gap", 170], [23100, "snare"], [23550, "gate"], [23980, "drone"], [24400, "snare"], [24850, "pad"], [25010, "gap", 280],
	[25800, "gate"], [26230, "snare"], [26750, "heavy"], [27300, "climb"], [28030, "door", 124], 
	[28650, "convoy", 135, [[300, 66, 0.3], [300, 30, -0.2, true], [300, 78, 0.25], [300, 30, 0.35], [300, 66, -0.2, true]]], [31450, "snare"], [31900, "searchlight"], [32350, "crate"]
]
## {obstacle, x, raised, shut}. shut runs from 0 (up) to 1 (down).
var gates: Array[Dictionary] = []
var distance := AHEAD
## The lane of the blow that is coming or landing.
var attack := ""
## What is left to do before the ribs open.
var plan: Array = []
var wait := 0.0
var core := 4
var flash := 0.0
var shield_fall := -1.0
var shield_x := 0.0
## The pull has had the runner in it, and how long ago a line that got nobody broke.
var dragged := false
var snapped := -1.0
var pull_time := ORDER
## Several blows in a row: {lanes, at, feint, core, hit, over}. at is when each lands, from the start of the mode.
var volley := {}
## The shield in the air: [{row, lane, back, at, back_at, x, y, hp, most, state, t, hit, from}]. x is ahead of the runner.
var discs: Array[Dictionary] = []
var throws := 0
var volleys := 0
## {locks, broken, state, t, x, hit}: state goes down, shut, then blown or lifted. x is where
## it stands in the world once nobody pulls it any more. hit is when a lock last broke.
var cage := {}
## What came off WARDEN: {art, x, y, vel, turn, spin, floor}
var pieces_off: Array[Dictionary] = []
## Where it lies, in the world, and how fast it is still going.
var wreck_x := -1.0
var wreck_speed := 0.0
var fall_step := 0
## A door in the ribs keeps them open longer.
var bonus := false
var chance := 3.2
var bars_heard := 0

func configure() -> void:
	folder = "res://c1/assets/districts/skybridge/"
	smoke = Color("8fb6b4")
	sections = [100.0, 11000.0, 22000.0, 33000.0]
	section_names = ["THE OUTER GATE", "TWO HUNDRED AND TWELVE", "THE LAST KILOMETRE", "WARDEN"]
	section_hints = ["Slide under the gates, or shoot the pink lock to raise them.", "Every dark lamp is a courier. Pass close to light it.", "Mines fall ahead. Jump them.", ""]
	course = COURSE
	low_skins = ["block", "spikes", "crate"]
	high_skins = ["gate", "searchlight", "pylon"]
	climb_skins = ["crate", "block", "spikes"]
	pad_sprite = "spring"
	tower_sprite = ""
	snare_skin = "mine"
	extra_sprites = ["carrier", "burner", "couriers", "arch", "frame", "lock", "lock_open", "deep", "beam", "beam_head", "beam_root", "wave", "pull", "disc", "charge", "ring", "barrel", "bar", "overhead", "column", "cell_bars", "cell_lid", "cell_door", "cell_wall", "cell_lock", "cell_lock_tall"]
	collect_name = "COURIERS"
	var hot := Color("ffe0e4")
	alive = {
		"block": [["drip", Vector2(40, 30), Color("8fb6bc"), 22.0, 1.9]],
		"spikes": [["glow", Rect2(22, 2, 4, 5), hot, 1.7], ["spark", Vector2(24, 26), AMBER, 3.7]],
		"crate": [["flicker", Rect2(17, 30, 15, 15), 0.35], ["blink", Rect2(23, 36, 3, 3), hot, 1.4]],
		"mine": [["blink", Rect2(22, 3, 4, 3), hot, 0.6], ["glow", Rect2(20, 24, 8, 8), Color.WHITE, 0.9], ["blink", Rect2(43, 15, 3, 3), hot, 0.9], ["blink", Rect2(3, 15, 3, 3), hot, 0.9]],
		"searchlight": [["flicker", Rect2(16, 90, 63, 64), 0.72], ["blink", Rect2(11, 90, 6, 3), hot, 1.1], ["blink", Rect2(77, 150, 6, 3), hot, 1.1], ["drip", Vector2(30, 165), Color("8fb6bc"), 40.0, 2.3]],
		"pylon": [["flicker", Rect2(10, 90, 32, 24), 0.4], ["flicker", Rect2(52, 128, 32, 26), 0.4], ["spark", Vector2(47, 74), Color("ffe0e4"), 2.3], ["drip", Vector2(20, 165), Color("8fb6bc"), 40.0, 2.7]],
		"gate": [["glow", Rect2(44, 111, 7, 7), Color.WHITE, 1.2], ["drip", Vector2(33, 165), Color("8fb6bc"), 36.0, 1.6], ["drip", Vector2(72, 163), Color("8fb6bc"), 36.0, 2.2]],
		"frame": [["blink", Rect2(15, 15, 10, 4), hot, 1.0], ["blink", Rect2(121, 15, 10, 4), hot, 1.0]],
		"lock": [["blink", Rect2(6, 33, 3, 3), hot, 0.6], ["blink", Rect2(18, 33, 3, 3), hot, 0.8]],
		"lock_open": [["glow", Rect2(6, 33, 14, 3), Color("d0fff0"), 1.0]],
		"spring": range(6).map(func(k: int) -> Array: return ["glow", Rect2(8 + k * 22, 16, 12, 3), Color("d0fff0"), 0.9 + k * 0.13])
	}
	stumble_words = "THE BRIDGE STOPPED YOU"
	armed = true
	boss_armor = 6
	boss_stumble = "WARDEN HELD YOU"
	ledge_post = Color("15242b")
	backdrop_fill = Color("070c10")
	late_tint = Color("8a9cae")
	roof_edge = Color("3f5962")
	hints = [
		[100, 600, "Pass close to a lamp to light it."], [620, 1450, "slide"], [1460, 1950, "Hold {jump} at the edge for a long jump."],
		[1970, 2360, "Press {jump} to vault the block."], [3200, 3800, "Jump onto the spring. It throws you high."],
		[4300, 5050, "Shoot the pink lock with {fire} to raise the gate."], [5600, 6050, "Shoot the drone with {fire}."],
		[6550, 7250, "Hold {jump} to run up the wall."], [18000, 18500, "Hold {jump} to leap from carrier to carrier."],
		[26200, 26800, "Three shots for the heavy one. Use {fire}."]
	]

# --- Gates -----------------------------------------------------------------

func setup(from: int, carried: int) -> void:
	gates.clear()
	pieces_off.clear()
	wreck_x = -1
	super.setup(from, carried)

func place(item: Array) -> bool:
	if item[1] != "gate": return false
	gates.append({"obstacle": add_obstacle(float(item[0]), "gate"), "x": float(item[0]), "raised": false, "shut": 0.0})
	return true

func lock_rect(gate: Dictionary) -> Rect2: return Rect2(gate.x - 28, game.FLOOR - 60, 26, 40)

func raise_gate(gate: Dictionary) -> void:
	gate.raised = true
	game.obstacles.erase(gate.obstacle)
	game.play_sound("drone_down")
	game.burst(lock_rect(gate).get_center(), 12, Color("55dcc8"))

func update_extra(dt: float, _body: Rect2) -> void:
	for gate in gates:
		# A raised gate drops again once the runner is through.
		var want: float = 1.0 if game.x > gate.x + 170 else 0.0
		if not gate.raised: want = clampf((GATE_CLOSES - gate.x + game.x) / 300, 0, 1)
		gate.shut = move_toward(gate.shut, want, dt * 5)
	for piece in pieces_off:
		piece.x += piece.vel.x * dt
		piece.y += piece.vel.y * dt
		if piece.y < game.FLOOR - piece.floor or piece.vel.y < 0:
			piece.vel.y += 1500 * dt
			piece.turn += piece.spin * dt
			continue
		piece.y = game.FLOOR - piece.floor
		if piece.vel.y > 160: game.play_sound("land")
		piece.vel = Vector2(move_toward(piece.vel.x, 0, 420 * dt), -piece.vel.y * 0.35 if piece.vel.y > 160 else 0.0)
		# The ring rolls until it falls over. The rest lies as it fell.
		if piece.art == "ring": piece.turn += piece.vel.x * dt / 38
		elif piece.vel.y == 0: piece.turn = roundf(piece.turn / PI) * PI + (PI / 2 if piece.art == "bar" else 0.0)
	pieces_off = pieces_off.filter(func(piece: Dictionary) -> bool: return piece.x > game.x - 700)
	if wreck_x > 0 and wreck_x < game.x - 700: wreck_x = -1
	gates = gates.filter(func(gate: Dictionary) -> bool: return gate.x > game.x - 1200)

func shot_at(sweep: Rect2) -> bool:
	for gate in gates:
		if not gate.raised and gate.x - game.x < IN_SIGHT and sweep.intersects(lock_rect(gate)):
			raise_gate(gate)
			return true
	if not in_boss() or mode in ["away", "down"]: return false
	for part in discs:
		if part.state == "out" and part.x > 26 and sweep.intersects(disc_target(part)):
			_hit_disc(part)
			return true
	if caged():
		if sweep.intersects(cell_lock_rect()):
			_break_lock()
			return true
		if sweep.end.x >= game.x + DOOR and sweep.position.x < game.x + DOOR + 40:
			game.gunplay.fx.add("ricochet", Vector2(game.x + DOOR, sweep.get_center().y))
			game.play_sound("ricochet")
			return true
	if mode == "open" and sweep.intersects(core_rect()):
		_hit_core()
		return true
	# Everything else rings off the shell.
	if sweep.intersects(shell_rect()):
		game.gunplay.fx.add("ricochet", Vector2(shell_rect().position.x, sweep.get_center().y))
		game.play_sound("ricochet")
		return true
	return false

# --- WARDEN ----------------------------------------------------------------

func stage() -> int: return clampi(boss_armor - armor, 0, WARNINGS.size() - 1)
func bare() -> bool: return armor <= 3
## Hits it takes to break the core this time.
func core_most() -> int: return CORE_HITS[stage()]
func boss_x() -> float: return game.x + distance
## The light in the ribcage while it kneels with the bars open.
func core_rect() -> Rect2: return Rect2(boss_x() - 46, game.FLOOR - 112, 72, 84)
func shell_rect() -> Rect2: return Rect2(boss_x() - 50, game.FLOOR - 225, 110, 221)

func begin_boss() -> void:
	distance = 1150
	attack = ""
	core = core_most()
	flash = 0
	shield_fall = -1
	dragged = false
	snapped = -1
	volley = {}
	discs.clear()
	throws = 0
	volleys = 0
	cage = {}
	bonus = false
	chance = CHANCES[0]
	pieces_off.clear()
	wreck_x = -1
	fall_step = 0
	_new_round(1.5)

func setup_round() -> Array:
	var made: Array = []
	match stage():
		# Every blow by itself, then the two together.
		0: made = [deal("one", SINGLES), deal("one", SINGLES), deal("two", PAIRS), "cell"]
		1: made = [deal("two", PAIRS), "disc"]
		2: made = [deal("feint", FEINTS), deal("two", PAIRS), deal("special", ["cell", "disc"])]
		# The first time it asks Parity to come home.
		3: made = ["home", deal("three", TRIPLES + FEINTS), "disc"]
		4: made = [deal("three", TRIPLES), deal("mine", MINES), deal("special", ["cell", "home low"])]
		_: made = [deal("mine", MINES), deal("last", [["home", "disc"], ["cell", "home"], ["disc", "cell"]]), deal("feint", ["?low high low", "?high low high"])]
	var flat: Array = []
	for entry in made:
		if entry is Array: flat.append_array(entry)
		else: flat.append(entry)
	if stage() in [2, 4, 5]:
		# In any order.
		for at in range(flat.size() - 1, 0, -1):
			var other := dice.randi_range(0, at)
			var held: String = flat[at]
			flat[at] = flat[other]
			flat[other] = held
	return flat

func _new_round(pause: float) -> void:
	plan = setup_round()
	wait = pause
	set_mode("walk")

## A breath, never quite the same length.
func _rest(pause: float) -> void:
	wait = pause + dice.randf_range(0.0, 0.25)
	set_mode("walk")

func update_boss(dt: float, body: Rect2) -> void:
	flash = maxf(0, flash - dt)
	if shield_fall >= 0: shield_fall += dt
	if snapped >= 0: snapped += dt
	_update_cage(dt)
	var want := AHEAD
	match mode:
		"walk":
			if mode_time >= wait: _next()
		"volley":
			want = _update_volley(dt, body)
		"throw":
			want = AHEAD + 20
			_update_throw(dt, body)
		"order":
			if mode_time >= ORDER_WARNINGS[stage()]:
				set_mode("pull")
				pull_time = ORDER if stage() < 4 else dice.randf_range(0.75, 1.25)
				game.play_sound("phase")
		"pull":
			# Even a hit the shell takes is a pull that worked.
			if not dragged and body.intersects(lane_rect("high")):
				dragged = true
				hurt("PULLED IN")
			if dragged: want = AHEAD - DRAG
			if mode_time >= pull_time:
				if not dragged:
					snapped = 0
					game.play_sound("ricochet")
				if not plan.is_empty() and plan[0] == "after low":
					plan.pop_front()
					_start_volley("low")
				else: _rest(0.35)
		"open":
			if mode_time >= chance: _let_go()
			elif bars_lit() > bars_heard:
				bars_heard = bars_lit()
				if bars_heard >= BARS - 2: game.play_sound("ready")
			if is_late() and game.motion_enabled: game.shake = maxf(game.shake, 1.5)
		"cell":
			if mode_time >= CALL + CLOSES[cage.locks.size()]:
				cage.state = "lifted"
				cage.t = 0.0
				hurt("HELD IN THE CELL")
				game.play_sound("drone_down")
				_rest(0.55)
		"blown":
			if mode_time >= DOOR_FLIES: _door_hits()
		"struck":
			want = AHEAD + 46
			if mode_time >= STRUCK: _next()
		"stagger":
			want = AHEAD + 40
			if mode_time > (2.0 if shield_fall >= 0 and shield_fall < 2.1 else 1.0): _new_round(0.35)
		"down":
			_update_down(dt)
			return
	distance = lerpf(distance, want, minf(1, dt * (2.5 if mode == "walk" else 7.0)))

func _next() -> void:
	if plan.is_empty():
		chance = CHANCES[stage()] + (BONUS if bonus else 0.0)
		bonus = false
		core = core_most()
		bars_heard = 0
		set_mode("open")
		game.play_sound("phase")
		return
	var move: String = plan.pop_front()
	match move:
		"home", "home low":
			set_mode("order")
			if move == "home low": plan.push_front("after low")
			dragged = false
			snapped = -1
			game.announce("COME HOME", 2)
			game.play_sound("phase")
		"disc": _start_throw()
		"cell":
			cage = {"locks": deal("cell%d" % mini(stage(), 2), CELLS[mini(stage(), 2)]), "broken": 0, "state": "down", "t": 0.0, "x": 0.0, "hit": -9.0}
			set_mode("cell")
			game.play_sound("riser")
		_: _start_volley(move)

# --- Cannon and ram ----------------------------------------------------------

func warning() -> float: return WARNINGS[stage()]

func _between(first: String, second: String) -> float:
	if first == second: return LOW_THEN_LOW if first == "low" else HIGH_THEN_HIGH
	return LOW_THEN_HIGH[stage()] if first == "low" else HIGH_THEN_LOW[stage()]

## words: lanes in their order. "?high low" is a feint and then the real one; "mine" drops one with it.
func _start_volley(words: String) -> void:
	var lanes: Array = Array(words.split(" "))
	volley = {"lanes": lanes, "at": [], "feint": "", "core": false, "hit": false, "over": 0.0}
	var first := warning()
	if words.begins_with("?"):
		volley.feint = lanes.pop_front().trim_prefix("?")
		first += FEINT
	if "mine" in lanes:
		var spot := lanes.find("mine")
		lanes.remove_at(spot)
		first = MINE_AT["before" if spot > 0 else ("with" if lanes[0] == "low" else "after")]
		volley.over = MINE_OVER
		drop_snare(game.x + SNARE_AHEAD)
	volley.at.append(first)
	for k in range(1, lanes.size()): volley.at.append(volley.at[-1] + _between(lanes[k - 1], lanes[k]))
	volleys += 1
	attack = volley.feint if volley.feint != "" else lanes[0]
	set_mode("volley")

## The core was left alone too long. All of it comes back, and out.
func _let_go() -> void:
	var lanes := ["low", "high"] if stage() < 3 else ["low", "high", "low"]
	volley = {"lanes": lanes, "at": [OVERLOAD, OVERLOAD + BLAST_GAP, OVERLOAD + BLAST_GAP + BLAST_LAST].slice(0, lanes.size()), "feint": "", "core": true, "hit": false, "over": 0.0}
	core = core_most()
	attack = "low"
	set_mode("volley")
	game.play_sound("riser")

func feinting() -> bool: return mode == "volley" and volley.feint != "" and mode_time < FEINT

## Which blow is next or landing right now.
func blow() -> int:
	for k in volley.at.size():
		if mode_time < volley.at[k] + STRIKE + 0.08: return k
	return volley.at.size() - 1

## The blows whose lane is shown right now: the next one, and the one after it.
func coming() -> Array:
	var warn: float = OVERLOAD if volley.core else warning()
	return range(volley.at.size()).filter(func(n: int) -> bool: return volley.at[n] > mode_time and volley.at[n] - mode_time < warn and n <= blow() + 1)

func _update_volley(dt: float, body: Rect2) -> float:
	attack = volley.feint if feinting() else volley.lanes[blow()]
	var want := AHEAD
	for k in volley.at.size():
		var since: float = mode_time - volley.at[k]
		if since < 0: continue
		var high: bool = volley.lanes[k] == "high"
		if since < dt:
			game.play_sound("drone_down" if high else "land")
			if volley.core: game.play_sound("slam")
			if game.motion_enabled and (volley.core or not high): game.shake = maxf(game.shake, 9 if volley.core else 5)
		if since >= STRIKE: continue
		want = AHEAD + (18 if high else -20)
		# One stumble is all that a volley can cost.
		if not volley.hit and body.intersects(lane_rect(volley.lanes[k])):
			volley.hit = true
			hurt("CAUGHT IN THE BLAST" if volley.core else ("HIT BY THE CANNON" if high else "HIT BY THE SHOCKWAVE"))
	if mode_time > maxf(volley.at[-1] + STRIKE + RUNS_DRY, volley.over):
		if volley.core: _new_round(0.6)
		else: _rest(PAUSES[stage()])
	return want

# --- The shield ----------------------------------------------------------------

## Whole while it still has it on its shoulder. After that it throws the two halves.
func _start_throw() -> void:
	var whole := not bare()
	# The first one goes where a standing shot meets it, and comes back the same way.
	var lanes: Array = [deal("throw", ["low", "high"]) if throws > 0 else "low"] if whole else deal("halves", [["low", "high"], ["high", "low"]])
	var returns: Array = lanes if throws == 0 else ([deal("return", ["low", "high"])] if whole else deal("returns", [["low", "high"], ["high", "low"], ["high", "high"]]))
	var due: float = THROW_WARNINGS[stage()]
	discs.clear()
	for k in lanes.size():
		if k > 0: due += maxf(_between(lanes[k - 1], lanes[k]), THROW_WARNINGS[stage()] + 0.05)
		var most: int = DISC_HITS[lanes[k]] if whole else 1
		discs.append({"row": 0 if whole else k + 1, "lane": lanes[k], "back": returns[k], "at": due, "back_at": -1.0, "x": distance, "y": 0.0, "hp": most, "most": most, "state": "held", "t": 0.0, "hit": -9.0, "from": Vector2.ZERO})
	throws += 1
	attack = lanes[0]
	set_mode("throw")

func disc_y(part: Dictionary, lane: String) -> float:
	var up: float = (DISC_HIGH if lane == "high" else DISC_LOW) if part.row == 0 else (HALF_HIGH if lane == "high" else HALF_LOW)
	return game.FLOOR - up

## What hurts. The high one stays clear of a slider's head, the low one leaves room above it.
func disc_rect(part: Dictionary) -> Rect2:
	var high: bool = (part.back if part.state == "back" else part.lane) == "high"
	var tall := 74.0 if part.row == 0 else 66.0
	return Rect2(game.x + part.x - 22, game.FLOOR - (HEAD_ROOM + 2 + tall if high else tall - 4), 44, tall if high else tall - 8)

## What a shot has to hit.
func disc_target(part: Dictionary) -> Rect2:
	var half := 34.0 if part.row == 0 else 28.0
	return Rect2(game.x + part.x - 34, part.y - half, 68, half * 2)

func _hit_disc(part: Dictionary) -> void:
	part.hp -= 1
	part.hit = game.clock
	part.x += KNOCK
	game.burst(Vector2(game.x + part.x, part.y), 10, AMBER)
	game.play_sound("ricochet")
	if part.hp > 0: return
	part.state = "aside"
	part.t = 0.0
	part.from = Vector2(part.x, part.y)
	game.play_sound("land")

func _update_throw(dt: float, body: Rect2) -> void:
	var left := 0
	for part in discs:
		part.t += dt
		match part.state:
			"held":
				if mode_time >= part.at:
					part.state = "out"
					part.t = 0.0
					part.x = distance - 70
					game.play_sound("jump")
					if game.motion_enabled: game.shake = maxf(game.shake, 4)
			"out", "back":
				var out: bool = part.state == "out"
				part.x += (-DISC_SPEED if out else BACK_SPEED) * dt
				var due := disc_y(part, part.lane if out else part.back)
				part.y = lerpf(due - 20, due, clampf(part.t / 0.15, 0, 1)) if out else due
				if body.intersects(disc_rect(part)):
					part.state = "spent"
					part.t = 0.0
					part.from = Vector2(part.x, part.y)
					hurt("HIT BY THE SHIELD")
				elif out and part.x < BEHIND:
					part.state = "away"
				elif not out and part.x > distance - 90:
					part.state = "caught"
					part.t = 0.0
					game.play_sound("land")
			"away":
				if part.back_at > 0 and mode_time >= part.back_at:
					part.state = "back"
					part.t = 0.0
					part.x = BEHIND
					game.play_sound("jump")
			"aside":
				if part.t >= ASIDE:
					part.state = "returned"
					part.t = 0.0
					_shield_hits()
			"spent":
				if part.t >= 0.6: part.state = "caught"
		if part.state in ["held", "out", "aside"]: left += 1
	if left > 0: return
	# All of them are behind the runner by now, or done with.
	var due := mode_time + BACK_WARNING
	var last_lane := ""
	for part in discs:
		if part.state != "away" or part.back_at > 0: continue
		if last_lane != "": due += maxf(0.8, _between(last_lane, part.back))
		part.back_at = due
		last_lane = part.back
		game.play_sound("riser")
	if discs.any(func(part: Dictionary) -> bool: return part.state in ["away", "back", "spent"]): return
	if discs.all(func(part: Dictionary) -> bool: return part.state == "returned"):
		bonus = true
		set_mode("struck")
	elif discs.any(func(part: Dictionary) -> bool: return part.t < 0.25): return
	else: _rest(0.15)

## Shot aside, straight into the one who threw it.
func _shield_hits() -> void:
	flash = 0.14
	var at := Vector2(boss_x() - 30, game.FLOOR - 120)
	for color in [AMBER, DANGER, Color.WHITE]: game.burst(at, 12, color)
	game.play_sound("slam")
	game.controls.rumble(0.2)
	if game.motion_enabled: game.shake = maxf(game.shake, 9)

## The door is shut and somebody is in it.
func caged() -> bool: return mode == "cell" and not cage.is_empty() and cage.state == "shut"
func lit_lock() -> String: return cage.locks[cage.broken] if caged() else ""

func cell_lock_rect() -> Rect2:
	var size: Vector2 = CELL_LOCK[lit_lock()]
	return Rect2(game.x + DOOR - 14, game.FLOOR - CELL_LOCK_AT[lit_lock()] - size.y / 2, size.x + 14, size.y)

## The points of the teeth, from the runner.
func teeth() -> float:
	if cage.is_empty() or mode != "cell": return TEETH[0]
	return lerpf(TEETH[0], TEETH[1], clampf((mode_time - CALL) / CLOSES[cage.locks.size()], 0, 1))

func _break_lock() -> void:
	var at := cell_lock_rect().get_center()
	cage.broken += 1
	cage.hit = game.clock
	game.burst(at, 14, Color("55dcc8"))
	game.play_sound("land")
	if cage.broken < cage.locks.size(): return
	# Nothing holds the door any more, and WARDEN is still pulling.
	cage.state = "blown"
	cage.t = 0.0
	cage.x = game.x
	cage["teeth"] = teeth()
	set_mode("blown")
	game.play_sound("slam")
	if game.motion_enabled: game.shake = maxf(game.shake, 6)

func _update_cage(dt: float) -> void:
	if cage.is_empty(): return
	cage.t += dt
	if cage.state == "down" and mode == "cell" and mode_time >= CALL:
		cage.state = "shut"
		cage.t = 0.0
		game.play_sound("slam")
		game.controls.rumble(0.15)
		if game.motion_enabled: game.shake = maxf(game.shake, 7)
	if cage.state in ["blown", "lifted"] and cage.t > 2.2: cage = {}

func _door_hits() -> void:
	bonus = true
	flash = 0.14
	var at := Vector2(boss_x() - 30, game.FLOOR - 120)
	for color in [AMBER, DANGER, Color.WHITE]: game.burst(at, 14, color)
	game.play_sound("slam")
	game.play_sound("drone_down")
	game.controls.rumble(0.2)
	if game.motion_enabled: game.shake = maxf(game.shake, 11)
	set_mode("struck")

## The clock around the open core: bars lit so far, and whether it is about to go off.
func bars_lit() -> int: return clampi(int(mode_time / chance * BARS) + 1, 0, BARS)
func is_late() -> bool: return mode == "open" and mode_time > chance * LATE

func _hit_core() -> void:
	core -= 1
	flash = 0.12
	var at := core_rect().get_center()
	game.burst(at, 10, DANGER)
	if core > 0:
		game.play_sound("land")
		return
	break_armor(at)
	core = core_most()
	if armor <= 0:
		set_mode("down")
		wreck_speed = game.SPEED
		wreck_x = boss_x()
		fall_step = 0
		return
	if armor == 3:
		shield_fall = 0
		shield_x = boss_x() + 56
	set_mode("stagger")

# --- The fall --------------------------------------------------------------------

func fall_frame() -> int:
	for k in range(FALLS.size() - 1, -1, -1):
		if mode_time >= FALLS[k]: return k
	return 0

func _come_off(art_: String, off: Vector2, vel: Vector2, spin: float, low: float) -> void:
	pieces_off.append({"art": art_, "x": wreck_x + off.x, "y": game.FLOOR + off.y, "vel": vel, "turn": 0.0, "spin": spin, "floor": low})

func _update_down(dt: float) -> void:
	# It keeps up for a few steps. Then the bridge takes it away from Parity.
	if mode_time > FALLS[5]: wreck_speed = move_toward(wreck_speed, 0, 460 * dt)
	wreck_x += wreck_speed * dt
	distance = wreck_x - game.x
	while fall_step < fall_frame():
		fall_step += 1
		var chest := Vector2(wreck_x, game.FLOOR - 120)
		match fall_step:
			1:
				for k in 5: _come_off("bar", Vector2(-50 + k * 14, -120 - k % 2 * 20), Vector2(wreck_speed - 330 + k * 130, -420 - k * 53 % 170), -9.0 + k * 4.5, 5)
				for color in [DANGER, Color.WHITE, AMBER]: game.burst(chest, 18, color)
				game.play_sound("slam")
				if game.motion_enabled: game.shake = maxf(game.shake, 12)
			2:
				game.play_sound("drone_down")
				if game.motion_enabled: game.shake = maxf(game.shake, 8)
			3: _come_off("ring", Vector2(0, -230), Vector2(wreck_speed - 90, -260), -3.0, 42)
			4:
				_come_off("barrel", Vector2(-70, -150), Vector2(wreck_speed - 190, -210), -5.0, 22)
				game.burst(chest + Vector2(-40, -20), 16, AMBER)
				game.play_sound("ricochet")
			6:
				game.play_sound("land")
				game.controls.rumble(0.2)
				if game.motion_enabled: game.shake = maxf(game.shake, 8)
			7: game.play_sound("phase")
			10:
				for k in 3: game.burst(Vector2(wreck_x - 90 + k * 80, game.FLOOR - 10), 12, Color("8fb6b4"))
				game.play_sound("slam")
				game.controls.rumble(0.35)
				if game.motion_enabled: game.shake = maxf(game.shake, 13)
	if mode_time > DOWN_TIME: win()

func boss_hint() -> String:
	match mode:
		"volley":
			if volley.core: return "It is letting go. Jump, and slide as soon as you land."
			return slide_words() if attack == "high" else "Press {jump} to jump the shockwave."
		"throw":
			# What comes first: a half still on its way here, one not thrown yet, then one on its way back.
			for part in discs:
				if part.state == "out" and part.x > -DISC.x / 2: return "The shield. " + (slide_words() if part.lane == "high" else "Press {jump} to jump it.") + " Or shoot its light with {fire}."
			for part in discs:
				if part.state in ["away", "back"] and (part.back_at > 0 and part.state == "away" or part.state == "back" and part.x < DISC.x / 2): return "It is coming back from behind. " + (slide_words() if part.back == "high" else "Press {jump}.")
			for part in discs:
				if part.state == "held": return "The shield. " + (slide_words() if part.lane == "high" else "Press {jump} to jump it.") + " Or shoot its light with {fire}."
			return "It caught the shield."
		"order", "pull": return "Do not go home. " + slide_words()
		"cell", "blown":
			var shot: Dictionary = {"slide": "The next one is low: slide and press {fire}.", "run": "Shoot it with {fire}.", "jump": "The next one is high: jump and press {fire}."}
			return "The cell is closing. Only the lit lock gives. " + (shot[lit_lock()] if caged() else shot[cage.locks[0]] if not cage.is_empty() else "")
		"struck": return "It took that in the ribs. Get ready to shoot."
		"open": return "The ribs are open. Break the light with {fire} before it goes off."
		"down": return "Keep running."
	return "Wait for the ribs to open."

# --- Drawing ---------------------------------------------------------------

func draw_extra(camera: float) -> void:
	var deep: Texture2D = sprites.deep
	for gap in game.gaps:
		var left := maxf(gap.x - camera, 0)
		var right := minf(gap.y - camera, 1280)
		var tile := floorf((left + camera) / 96) * 96 - camera
		while tile < right:
			var a := maxf(left, tile)
			var b := minf(right, tile + 96)
			if b > a: game.draw_texture_rect_region(deep, Rect2(a, game.FLOOR + 20, b - a, 180), Rect2(a - tile, 0, b - a, 180))
			tile += 96
		for edge in [gap.x - camera - 6, gap.y - camera]:
			if edge > -10 and edge < 1290 and right > left: game.draw_rect(Rect2(edge, game.FLOOR + 2, 6, 198), Color("22363e"))
	if game.motion_enabled:
		for drop in 54:
			var pace_: float = 780.0 + drop % 4 * 90
			var at := Vector2(fposmod(drop * 211.0 - camera * 0.7 - game.clock * 160, 1320.0) - 20, fposmod(drop * 97.0 + game.clock * pace_, 740.0) - 20)
			game.draw_line(at, at + Vector2(-5, 21), Color(0.75, 0.9, 0.92, 0.10 + drop % 3 * 0.04), 1)
		for splash in 12:
			var px := fposmod(splash * 173.0 + floorf(game.clock * 6 + splash * 0.4) * 311.0 - camera, 1280.0)
			game.draw_rect(Rect2(px, game.FLOOR - 3 - splash % 2 * 2, 3, 1), Color(0.8, 0.95, 0.95, 0.35))
	if wreck_x > 0 and mode != "down": _draw_wreck(camera)
	for gate in gates:
		var px: float = gate.x - camera
		if px < -160 or px > 1320: continue
		LIVELY.draw(game, sprites.frame, Vector2(px - 26, game.FLOOR - 240), 0.0, alive.frame, gate.x)
		if gate.raised: _draw_gate(px, gate.shut, gate.x)
		var spot := Vector2(px - 28, game.FLOOR - 60)
		if game.controls.contrast and not gate.raised: game.draw_rect(Rect2(spot - Vector2(3, 3), Vector2(32, 46)), Color.WHITE)
		var lock_id := "lock_open" if gate.raised else "lock"
		LIVELY.draw(game, sprites[lock_id], spot, 0.0, alive[lock_id], gate.x)
		if not gate.raised and gate.x > game.x + 40: game.markers.target(spot + Vector2(12, -20))

## The gate hangs behind its lintel until it comes down.
func _draw_gate(px: float, shut: float, seed_at: float) -> void:
	var up := roundf((1 - shut) * GATE_LIFT + HEAD_ROOM - 34)
	var hidden := maxf(0, up - 4)
	LIVELY.draw(game, sprites.gate, Vector2(px, game.FLOOR - 200 - up + hidden), hidden, alive.gate, seed_at)

func draw_obstacle(obstacle: Dictionary, ox: float) -> void:
	if obstacle.skin != "gate":
		super.draw_obstacle(obstacle, ox)
		return
	var shut := 1.0
	for gate in gates:
		if gate.x == obstacle.x: shut = gate.shut
	if game.controls.contrast:
		var foot: float = game.FLOOR - HEAD_ROOM + 4 - (1 - shut) * GATE_LIFT
		var top: float = maxf(game.FLOOR - 204, foot - 96)
		game.draw_rect(Rect2(ox - 4, top, 102, foot - top), Color.WHITE)
	_draw_gate(ox, shut, obstacle.x)
	game.markers.chevron(Vector2(ox + 47, game.FLOOR - 14), Vector2.DOWN, AMBER)

func _sprite(move: String, frame: float, pos: Vector2, tint: Color = Color.WHITE) -> void:
	var row: Array = MOVES[move]
	draw_cell(SHEET, CELL, row[0] + (0 if row[0] >= SET * 4 else mini(3, boss_armor - armor) * SET), int(frame) % int(row[1]) + (row[2] if row.size() > 2 else 0), pos, tint)

## Cannon fire or a shockwave: out of `root` on the screen, over the runner and off the left edge.
## since: seconds since it was let go.
func _blast(lane: String, since: float, root: float) -> void:
	if since < 0 or since > STRIKE + RUNS_DRY: return
	var grown := clampf(since / 0.09, 0.12, 1)
	root = roundf(root)
	var front := roundf(lerpf(root, -80.0, grown))
	var turn := int(game.clock * 18) % 4 if game.motion_enabled else 0
	var dry := since > STRIKE
	if lane == "high":
		var top: float = game.FLOOR - HEAD_ROOM - 64
		var row := turn if not dry else (4 if since < STRIKE + RUNS_DRY / 2 else 5)
		var from := front
		if grown < 1:
			from = minf(root, front + 64)
			game.draw_texture_rect_region(sprites.beam_head, Rect2(roundf(front), top, 64, 64), Rect2(0, 0, 64, 64))
		var right := root
		while right > from:
			var wide := minf(96, right - from)
			game.draw_texture_rect_region(sprites.beam, Rect2(right - wide, top, wide, 64), Rect2(96 - wide, row * 64, wide, 64))
			right -= wide
		# What it comes out of, over the end of the beam.
		game.draw_texture_rect_region(sprites.beam_root, Rect2(roundf(root) - 58, top - 16, 72, 96), Rect2(72 * (turn % 2 if not dry else row - 2), 0, 72, 96))
	else:
		# In narrow strips: the front of it rises out of the deck, and at the end it sinks back.
		var sink := 1.0 - clampf((since - STRIKE) / RUNS_DRY, 0, 1)
		var px := front
		while px < root:
			var wide := minf(8, root - px)
			var tall := roundf(44 * sink * minf(clampf((px - front + 8) / 60, 0, 1) if grown < 1 else 1.0, clampf((root - px + 8) / 40, 0, 1)))
			var column := fposmod(px - front, 96)
			if tall > 0: game.draw_texture_rect_region(sprites.wave, Rect2(px, game.FLOOR + 2 - tall, wide, tall), Rect2(column, turn * 44, wide, tall))
			px += 8
	if game.controls.contrast and not dry: _white_box(lane, root)

func _white_box(lane: String, to: float) -> void:
	var area := lane_rect(lane, -game.view_x - 20, to - game.view_x)
	area.position.x += game.view_x - game.x
	game.draw_rect(area, Color.WHITE, false, 3)

## A blow that is meant: the whole lane lit from edge to edge. A feint: a few dim dashes and no light in it.
func _lane(lane: String, camera: float, to: float, charge: float) -> void:
	draw_lane(lane, camera, -game.view_x - 40, to - game.view_x, charge)

func _feint_lane(lane: String, camera: float, to: float) -> void:
	var area := lane_rect(lane, -game.view_x - 40, to - game.view_x)
	var y := area.get_center().y
	var left := 1 - clampf(mode_time / FEINT, 0, 1)
	var px := area.position.x - camera
	while px < to:
		if left > 0.35 or int(px / 96) % 2 == 0: game.draw_rect(Rect2(px, y - 1, 10, 3), Color(Color("9fb4b8"), 0.75 * left + 0.1))
		px += 48

func _pull(to: float) -> void:
	var texture: Texture2D = sprites.pull
	var slide_: float = fposmod(game.clock * 420, 96.0) if game.motion_enabled else 0.0
	var fade := clampf(minf(mode_time, pull_time - mode_time) / 0.1, 0, 1)
	var tile := slide_ - 96
	while tile < to:
		var a := maxf(0, tile)
		var b := minf(to, tile + 96)
		if b > a: game.draw_texture_rect_region(texture, Rect2(a, game.FLOOR - HEAD_ROOM - 64, b - a, 64), Rect2(a - tile, 0, b - a, 64), Color(1, 1, 1, fade))
		tile += 96
	if game.controls.contrast: _white_box("high", to)

## The order as a line: from Parity's chest to the lock in WARDEN's.
## Slack while it is given, tight while it pulls. It holds nobody who is braced.
func _draw_line(lock: Vector2) -> void:
	var chest := Vector2(game.view_x + 4, game.y - (18 if game.slide else 46))
	var pulling := mode == "pull"
	var braced: bool = pulling and not dragged and game.slide
	var color := Color.WHITE if game.controls.contrast else DANGER
	if snapped >= 0:
		if snapped > SNAP: return
		var back := snapped / SNAP if game.motion_enabled else 0.6
		chest = lock.lerp(chest, (1 - back) * 0.85)
		color.a = 1 - snapped / SNAP * 0.6
	var sag := 0.0 if pulling or snapped >= 0 else 70 * (1 - clampf(mode_time / ORDER_WARNINGS[stage()], 0, 1))
	var points := PackedVector2Array()
	for k in 17:
		var part := k / 16.0
		var at := chest.lerp(lock, part) + Vector2(0, sin(part * PI) * sag)
		if k > 0 and k < 16 and (braced or snapped >= 0): at.y += (5 if k % 2 else -5) * (1.0 if not game.motion_enabled or int(game.clock * 24) % 2 else -1.0)
		points.append(at.round())
	game.draw_polyline(points, Color(Color("0a1417"), color.a), 9 if pulling else 6)
	game.draw_polyline(points, color, 5 if pulling else 3)
	if braced: game.draw_polyline(points, Color(1, 1, 1, 0.9), 2)  # Stretched thin.
	if snapped < 0: game.draw_rect(Rect2(chest.round() - Vector2(5, 5), Vector2(10, 10)), color)
	if dragged:
		# Heels on the deck: Parity is going the wrong way.
		for mark in 3: game.draw_rect(Rect2(game.view_x - 40 - mark * 34, game.FLOOR - 4, 24, 4), Color(color, 0.9 - mark * 0.25))

func _draw_chain(from: Vector2, to: Vector2, size: float = 1.0) -> void:
	var way := from.direction_to(to)
	game.draw_line(from, to, Color("0a1417"), 4 * size)
	for k in int(from.distance_to(to) / (12 * size)):
		game.draw_rect(Rect2((from + way * (k * 12 + 4) * size - Vector2(3, 2) * size).round(), (Vector2(7, 4) if k % 2 else Vector2(5, 5)) * size), Color("829da0") if k % 2 else Color("334850"))

## The cell, what is left of it, and the chain it hangs on. fist: WARDEN's hand, on the screen.
func _draw_cage(camera: float, fist: Vector2) -> void:
	if cage.is_empty(): return
	var here: float = game.view_x
	var drop := 0.0
	match cage.state:
		"down":
			var part := clampf((mode_time - 0.45) / (CALL - 0.45), 0, 1)
			drop = -(1 - part * part) * 620
			# Where it is going to be.
			var known := clampf(mode_time / 0.35, 0, 1)
			var edge := Color.WHITE if game.controls.contrast else DANGER
			for side in [DOOR + 44 - 384, DOOR + 34]:
				for k in 10: game.draw_rect(Rect2(here + side, game.FLOOR - 12 - k * 23, 4, 12), Color(edge, known * (0.9 - k * 0.07)))
		"lifted":
			drop = -cage.t * cage.t * 900
		"blown": here = cage.x - camera
	var foot: float = game.FLOOR + drop
	if drop < -700 or here < -500: return
	var left: float = here + DOOR + 42 - 384
	var wall: float = here + (teeth() if cage.state == "shut" else cage.get("teeth", TEETH[1] if cage.state == "lifted" else TEETH[0])) - 54
	var top := foot - CELL_TALL
	if cage.state != "blown":
		# The chain it is hauled by, and in the air the one it comes down on.
		var eye := Vector2(left + 365, top - 27)
		if cage.state == "shut":
			_draw_chain(eye, fist, 1.6)
			if game.motion_enabled:
				for spark in 3:
					var px: float = left + [20, 180, 372][spark]
					if int(game.clock * 26 + spark * 3) % 4 == 0: game.draw_rect(Rect2(px - fposmod(game.clock * 300 + spark * 17, 34), game.FLOOR - 3 - spark * 3, 5, 2), AMBER)
		else: _draw_chain(Vector2(left + 190, -20), Vector2(left + 190, top - 26), 1.6)
	for tile in 8:
		var px := left + tile * 48
		game.draw_texture_rect_region(sprites.cell_bars, Rect2(px, top, 48, CELL_TALL), Rect2(0, 0, 48, CELL_TALL), Color(1, 1, 1, 0.92))
	game.draw_texture(sprites.cell_wall, Vector2(wall, top).round())
	if game.controls.contrast: game.draw_rect(Rect2(wall, top, 56, CELL_TALL), Color.WHITE, false, 3)
	if cage.state != "blown": _draw_door(Vector2(here + DOOR, top))
	game.draw_texture(sprites.cell_lid, Vector2(left, top - 36).round())

## The door and its locks: broken ones, the lit one, and the ones still waiting.
func _draw_door(at: Vector2) -> void:
	game.draw_texture(sprites.cell_door, at.round())
	if game.controls.contrast: game.draw_rect(Rect2(at, Vector2(40, CELL_TALL)), Color.WHITE, false, 3)
	for k in cage.locks.size():
		var lane: String = cage.locks[k]
		var size: Vector2 = CELL_LOCK[lane]
		var state := 2 if k < cage.broken else (1 if k == cage.broken and cage.state == "shut" else 0)
		var spot := Vector2(at.x - 6, at.y + CELL_TALL - CELL_LOCK_AT[lane] - size.y / 2)
		game.draw_texture_rect_region(sprites.cell_lock_tall if lane == "jump" else sprites.cell_lock, Rect2(spot.round(), size), Rect2(state * 28, 0, size.x, size.y))
		if state != 1: continue
		game.markers.target(spot + size / 2 - Vector2(1, 0))
		# How to get there: down on the deck, or up.
		var nudge := Vector2(game.view_x + 62, game.FLOOR - (26 if lane == "slide" else 128))
		if lane != "run": game.markers.chevron(nudge, Vector2.DOWN if lane == "slide" else Vector2.UP, AMBER)

## On its way to WARDEN, end over end, and then off it.
func _draw_blown_door(camera: float) -> void:
	if cage.is_empty() or cage.state != "blown": return
	var from := Vector2(cage.x + DOOR + 20 - camera, game.FLOOR - CELL_TALL / 2)
	var hit := Vector2(boss_x() - camera - 58, game.FLOOR - 128)
	var at := from.lerp(hit, minf(1, cage.t / DOOR_FLIES))
	var turn: float = minf(cage.t, DOOR_FLIES) * 13
	if cage.t > DOOR_FLIES:
		var after: float = cage.t - DOOR_FLIES
		at += Vector2(-190 * after, -330 * after + 900 * after * after)
		turn -= after * 7
	if at.y > 900: return
	game.draw_set_transform(at.round(), roundf(turn / (PI / 16)) * PI / 16)
	game.draw_texture(sprites.cell_door, Vector2(-20, -CELL_TALL / 2))
	game.draw_set_transform(Vector2.ZERO)

## A frame of the rows that are not part of the four sets.
func _frame(row: int, frame: int, pos: Vector2, tint: Color = Color.WHITE) -> void: draw_cell(SHEET, CELL, row, frame, pos, tint)

func _turned(texture: Texture2D, at: Vector2, turn: float, tint: Color = Color.WHITE) -> void:
	game.draw_set_transform(at.round(), roundf(turn / (PI / 8)) * PI / 8)
	game.draw_texture(texture, (-texture.get_size() / 2).round(), tint)
	game.draw_set_transform(Vector2.ZERO)

func _draw_disc(row: int, at: Vector2, spin: float, tint: Color = Color.WHITE) -> void:
	game.draw_texture_rect_region(sprites.disc, Rect2((at - DISC / 2).round(), DISC), Rect2(Vector2(posmod(int(spin), 8), row) * DISC, DISC), tint)

## The shield on its way: out, back from behind, or shot aside.
func _draw_discs(camera: float) -> void:
	var beat: float = game.clock * 26 if game.motion_enabled else 0.0
	for part in discs:
		var at := Vector2(game.view_x + part.x, part.y)
		var tint := Color(1.8, 1.6, 1.6) if game.clock - part.hit < 0.07 else Color.WHITE
		match part.state:
			"out", "back":
				var out: bool = part.state == "out"
				for ghost in (2 if game.motion_enabled else 0): _draw_disc(part.row, at + Vector2((44 + ghost * 40) * (1 if out else -1), 0), beat - ghost - 1, Color(1, 0.6, 0.7, 0.3 - ghost * 0.14))
				_draw_disc(part.row, at, beat if out else -beat, tint)
				var low: bool = (part.lane if out else part.back) == "low"
				if low and game.motion_enabled:
					for k in 5: game.draw_rect(Rect2(at.x + (20 + fposmod(game.clock * 380 + k * 23, 90)) * (1 if out else -1), game.FLOOR - 4 - posmod(k * 7 + int(beat), 18), 6, 2), AMBER)
				if game.controls.contrast:
					var box := disc_rect(part)
					box.position.x -= camera
					game.draw_rect(box, Color.WHITE, false, 3)
				if out and part.x > 90:
					game.markers.target(at)
					game.markers.pips(at - Vector2(0, 66 if part.row == 0 else 56), part.hp, part.most, AMBER)
			"away":
				# It is on its way back: the lane lights up, and so does the edge it comes from.
				if part.back_at < 0 or mode_time < part.back_at - BACK_WARNING: continue
				var part_: float = 1 - (part.back_at - mode_time) / BACK_WARNING
				_lane(part.back, camera, game.view_x + distance - 90, part_)
				var y := disc_y(part, part.back)
				var edge := Color.WHITE if game.controls.contrast else DANGER
				game.draw_rect(Rect2(0, y - 34, 6 + roundf(part_ * 5) * 2, 68), edge)
				for k in 3:
					if not game.motion_enabled or int(game.clock * 10) % 3 >= k: game.markers.chevron(Vector2(44 + k * 20, y), Vector2.RIGHT, edge)
			"aside":
				var p: float = part.t / ASIDE
				var from := Vector2(game.view_x + part.from.x, part.from.y)
				_draw_disc(part.row, from.lerp(Vector2(boss_x() - camera - 30, game.FLOOR - 128), p) - Vector2(0, sin(p * PI) * 46), -beat * 1.4, tint)
			"returned":
				if part.t < 0.5 and part.row > 0: _draw_disc(part.row, Vector2(boss_x() - camera + 20 + part.t * 160, game.FLOOR - 140 - part.t * 420 + part.t * part.t * 900), beat)
			"spent":
				var p: float = part.t / 0.6
				_draw_disc(part.row, Vector2(game.view_x + part.from.x, part.from.y).lerp(Vector2(boss_x() - camera, game.FLOOR - 150), p) - Vector2(0, sin(p * PI) * 170), beat)

func _draw_throw(camera: float, pos: Vector2, beat: float, tint: Color) -> void:
	var row := THROW_ROW + (1 if bare() else 0)
	var frame := 6 + posmod(int(beat), 6)
	for part in discs:
		var to_go: float = part.at - mode_time
		var lead: float = THROW_WARNINGS[stage()]
		if part.state == "held" and to_go < lead:
			var high: bool = part.lane == "high"
			frame = 0 if to_go > lead - 0.16 else (2 if high else 1)
			if frame > 0 and to_go < 0.3 and game.motion_enabled: pos.x += float(posmod(int(game.clock * 40), 2)) * 2
			_lane(part.lane, camera, pos.x - 60, 1 - to_go / lead)
			_frame(row, frame, pos, tint)
			# In its fist, turning faster and faster.
			var fist: Vector2 = pos - CELL / 2 + THROW_FIST[frame] + Vector2(6, -6)
			_draw_disc(part.row, fist, (1 - to_go / lead) * (1 - to_go / lead) * 14 if game.motion_enabled else 0.0)
			return
		if part.state in ["out", "aside"] and part.t < 0.24 and part.hp > 0: frame = 4 if part.lane == "high" else 3
		if part.state == "back" and part.x > distance - 260 or part.state == "caught" and part.t < 0.3: frame = 5
	_frame(row, frame, pos, tint)

## The clock around the core, and what it draws in from all sides.
func _draw_charge(mid: Vector2, lit: int, late: bool) -> void:
	var white: bool = late and (not game.motion_enabled or int(mode_time * 12) % 2 == 0)
	for k in BARS:
		var kind := 0 if k >= lit else (2 if white or game.controls.contrast else 1)
		# Each bar is a sixth of the picture, cut out as a small box around it.
		var box: Rect2 = CHARGE_BARS[k]
		game.draw_texture_rect_region(sprites.charge, Rect2((mid - Vector2(64, 64)).round() + box.position, box.size), Rect2(box.position + Vector2(kind * 128, 0), box.size))
	if not game.motion_enabled: return
	for k in 6 + lit * 4:
		var age := fposmod(game.clock * (1.2 + lit * 0.12) + k * 0.381, 1.0)
		var way := Vector2.from_angle(k * 2.399)
		var size := 5.0 if k % 3 == 0 else 3.0
		game.draw_rect(Rect2((mid + way * lerpf(132, 34, age)).round(), Vector2(size, size)), Color(Color("ffe0e4") if late else DANGER, age))

func _pips(mid: float, now: int, most: int) -> void:
	for pip in most: game.draw_rect(Rect2(mid - most * 8.5 + pip * 17, game.FLOOR - 212, 13, 7), AMBER if pip < now else Color("22363e"))

## The last shot of its cannon goes into the clouds, in steps rather than as a turned picture.
func _sky_shot(from: Vector2, since: float) -> void:
	var fade := clampf((since - 0.2) / 0.15, 0, 1)
	for layer in [[46.0, Color("c51f55")], [36.0, DANGER], [24.0, Color("ff86a0")], [12.0, Color.WHITE]]:
		var wide: float = layer[0] * (1 - fade)
		if wide < 2: continue
		for step in int(clampf(since / 0.08, 0.2, 1) * (from.y + 20) / 8):
			game.draw_rect(Rect2(roundf((from.x - step * 3.2 - wide / 2) / 2) * 2, from.y - step * 8 - 8, roundf(wide), 8), layer[1])

func _draw_pieces(camera: float) -> void:
	for piece in pieces_off: _turned(sprites[piece.art], Vector2(piece.x - camera, piece.y), piece.turn)

func _draw_wreck(camera: float) -> void:
	_frame(MOVES.kneel[0], 11, Vector2(wreck_x - camera, game.FLOOR - CELL.y / 2 + 2), Color("9aa6ae"))
	_draw_pieces(camera)
	_smoulder()

func _smoulder() -> void:
	if game.motion_enabled and int(game.clock * 60) % 9 == 0: spray({"pos": Vector2(wreck_x - 60 + fposmod(game.clock * 517, 120), game.FLOOR - 60 - fposmod(game.clock * 331, 40)), "vel": Vector2(20, -120), "life": 0.8, "color": AMBER if int(game.clock * 7) % 3 == 0 else Color("6d8a90")})

func _draw_down(camera: float, pos: Vector2) -> void:
	var frame := fall_frame()
	var t := mode_time
	if frame == 7 and t < FALLS[7] + 0.28: frame = 6 if int(t * 22) % 2 == 0 else 7  # The light goes, comes back, and goes
	if game.motion_enabled and frame in [1, 3, 4]: pos.x += roundf(sin(t * 55) * 4)
	_frame(MOVES.kneel[0], frame, pos, Color(1.6, 1.5, 1.5) if t < 0.08 or t > FALLS[1] and t < FALLS[1] + 0.06 else Color.WHITE.lerp(Color("9aa6ae"), clampf((t - FALLS[7]) / 1.0, 0, 1)))
	if frame <= 1:
		# Light out of every gap of it.
		var mid := pos + Vector2(-4, 14)
		for k in 10:
			var way := Vector2.from_angle(k * TAU / 10 + 0.2)
			var long := lerpf(40, 230, clampf(t / 0.5, 0, 1)) * (1.0 if k % 2 else 0.6)
			for step in range(4, int(long / 9)): game.draw_rect(Rect2((mid + way * step * 9).round() - Vector2(4, 4), Vector2(8, 8) if step < 14 else Vector2(5, 5)), Color(Color.WHITE if step % 3 == 0 else Color("ff86a0"), 0.9 - t))
	if frame == 2: _sky_shot(pos - CELL / 2 + SKY_MUZZLE, t - FALLS[2])
	_draw_pieces(camera)
	if t > FALLS[4]: _smoulder()

## It drops off, breaks on the deck, and WARDEN pulls both halves up behind its back.
func _draw_shield_fall(camera: float) -> void:
	var t := shield_fall
	var at := Vector2(shield_x - camera, game.FLOOR - 50)
	if t < 0.45:
		_draw_disc(0, Vector2(at.x + t * 40, lerpf(game.FLOOR - 170, at.y, (t / 0.45) * (t / 0.45))), 0)
		return
	var up := clampf((t - 1.25) / 0.45, 0, 1)
	if up >= 1: return
	for side in 2:
		var hop := clampf((t - 0.45) / 0.45, 0, 1)
		var spot := at + Vector2((-44 if side == 0 else 62) * hop + 18, 14 - sin(hop * PI) * 58)
		var back := Vector2(boss_x() - camera + 34, game.FLOOR - 170)
		_draw_disc(side + 1, spot.lerp(back, up * up), hop * (3 if side else -3) if game.motion_enabled else 0.0, Color(1, 1, 1, 1 - maxf(0, up - 0.8) * 5))

func _draw_volley(camera: float, pos: Vector2, beat: float, tint: Color) -> void:
	var k := blow()
	var lane: String = volley.lanes[k]
	var to_go: float = volley.at[k] - mode_time
	var warn: float = OVERLOAD if volley.core else warning()
	var part := 1 - to_go / warn
	if volley.core:
		if k > 0: part = clampf(part, 0, 1)
		var frame := (0 if part < 0.35 and k == 0 else 1) if to_go > 0 else 2
		if game.motion_enabled and to_go > 0: pos.x += float(posmod(int(game.clock * 40), 2)) * 3
		_frame(OVERLOAD_ROW, mini(3, boss_armor - armor) * 3 + frame, pos, Color(1.25, 1.1, 1.15) if to_go > 0 and int(mode_time * 14) % 2 == 0 else tint)
		for n in volley.at.size():
			var ahead: float = volley.at[n] - mode_time
			if ahead > 0 and ahead < warn and n <= k + 1: _lane(volley.lanes[n], camera, pos.x - 60, 1 - ahead / warn)
		_draw_charge(Vector2(pos.x - 10, game.FLOOR - 70), BARS, true)
		for n in volley.at.size(): _blast(volley.lanes[n], mode_time - volley.at[n], pos.x - 20)
		_pips(pos.x - 12, int(clampf(mode_time / 0.5, 0, 1) * core_most()), core_most())
		return
	if feinting():
		# Half way up and no light in it.
		_sprite("cannon" if volley.feint == "high" else "ram", 5 if volley.feint == "high" else 0, pos, tint)
		_feint_lane(volley.feint, camera, pos.x - 90)
		return
	var high := lane == "high"
	var row := "cannon" if high else "ram"
	if to_go > warn: _sprite("stand", beat, pos, tint)
	elif to_go > 0:
		# Up, and then held there.
		if game.motion_enabled and part > 0.55: pos.x += float(posmod(int(game.clock * 40), 2)) * 2
		var frame := 0 if part < 0.2 else (1 if part < 0.5 else 2)
		_sprite(row, frame, pos, tint)
		_lane(lane, camera, pos.x - CELL.x / 2 + (MUZZLE[2].x if high else 100.0), part)
	else: _sprite(row, 3 if to_go > -0.12 else 4, pos, tint)
	# The next one is announced for its whole warning, also while this one is still in the air.
	for n in coming():
		if n > k: _lane(volley.lanes[n], camera, pos.x - CELL.x / 2 + (MUZZLE[2].x if volley.lanes[n] == "high" else 100.0), 1 - (volley.at[n] - mode_time) / warn)
	# Whatever has been let go is still there while the next one is raised.
	for n in volley.at.size():
		var since: float = mode_time - volley.at[n]
		var frame := 3 if since < 0.12 else 4
		_blast(volley.lanes[n], since, pos.x - CELL.x / 2 + (MUZZLE[frame].x if volley.lanes[n] == "high" else 96.0))

func draw_boss(camera: float) -> void:
	if not in_boss() or mode == "away": return
	var fist := Vector2.ZERO
	var pos := Vector2(boss_x() - camera, game.FLOOR - CELL.y / 2 + 2)
	var beat: float = game.clock * 11 if game.motion_enabled else 0.0
	var tint := Color(1.7, 1.5, 1.55) if flash > 0 else Color.WHITE
	match mode:
		"volley": _draw_volley(camera, pos, beat, tint)
		"throw": _draw_throw(camera, pos, beat, tint)
		"order":
			_sprite("order", minf(1, mode_time * 5), pos, tint)
			_lane("high", camera, pos.x - 40, mode_time / ORDER_WARNINGS[stage()])
		"pull":
			_pull(pos.x - 34)
			_sprite("order", 2 + (int(mode_time * 8) % 2 if game.motion_enabled else 0), pos, tint)
		"open":
			if is_late() and game.motion_enabled: pos.x += float(posmod(int(game.clock * 36), 3) - 1) * 2
			_sprite("open", 0 if mode_time < 0.08 else (1 if mode_time < 0.18 else 2 + int(mode_time * (14 if is_late() else 6)) % 2), pos, tint)
			_draw_charge(Vector2(pos.x - 10, game.FLOOR - 70), bars_lit(), is_late())
		"cell":
			var pull_ := mode_time - CALL
			var frame := (0 if mode_time < 0.15 else 1) if mode_time < CALL - 0.12 else (2 if pull_ < 0.12 else 3 + (int(pull_ * 9) % 3 if game.motion_enabled else 0))
			fist = pos - CELL / 2 + FIST[frame]
			_sprite("cell", frame, pos, tint)
		"blown": _sprite("cell", 2, pos, tint)
		"struck":
			if game.motion_enabled: pos.x += roundf(sin(mode_time * 52) * 5 * maxf(0, 1 - mode_time * 1.8))
			_sprite("struck", 0 if mode_time < 0.09 else (1 if mode_time < 0.42 else (2 if mode_time < 0.7 else 3)), pos, tint)
		"stagger":
			if game.motion_enabled: pos.x += roundf(sin(mode_time * 50) * 4 * maxf(0, 1 - mode_time))
			var shade := Color("ffc2cc") if mode_time < 0.3 else Color.WHITE
			if mode_time < 0.55: _sprite("rise", 0 if mode_time < 0.35 else 1, pos, shade)
			elif mode_time < 0.95: _sprite("struck", 2 if mode_time < 0.75 else 3, pos, shade)
			else: _sprite("stand", beat, pos, shade)
		"down": _draw_down(camera, pos)
		_: _sprite("stand", beat, pos, tint)
	_draw_cage(camera, fist)
	_draw_blown_door(camera)
	if mode in ["throw", "struck"]: _draw_discs(camera)
	if mode in ["order", "pull"] or snapped >= 0: _draw_line(Vector2(core_rect().get_center().x - camera, core_rect().get_center().y))
	if mode == "open":
		var heart := core_rect()
		var mid := heart.get_center().x - camera
		if game.controls.contrast: game.draw_rect(Rect2(heart.position - Vector2(camera, 0), heart.size), Color.WHITE, false, 3)
		game.markers.target(Vector2(mid - 2, heart.get_center().y))
		_pips(mid, core, core_most())
	if shield_fall >= 0: _draw_shield_fall(camera)
