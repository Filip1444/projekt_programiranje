extends "res://global/story/district.gd"
## District one: the Lowline. Vesper is unarmed, so TRACE is beaten by leading
## its charge into something heavy.

const TRACE_SHEET := preload("res://c1/assets/bosses/trace.png")
const CELL := Vector2(224, 144)
const MOVES := {"hover": [0, 6], "charge": [1, 4], "strike": [2, 4], "crash": [3, 4], "down": [4, 2], "high": [5, 6], "low": [6, 6], "aim": [7, 4], "fall": [8, 8]}
## Its claw in the two frames in which it waits, measured in the sheet.
const CLAWS := {"high": [Vector2(92, 38), Vector2(92, 35)], "low": [Vector2(56, 110), Vector2(58, 110)]}
## How long a claw is held back before it comes: shorter with every piece of armor.
const WARNINGS := [0.85, 0.8, 0.74, 0.68, 0.64]
## The second claw of two follows straight from the first.
const FOLLOW := 0.62
const STRIKE := 0.24
const RECOVER := 0.12
## Pretending: it lifts a claw that stays dark and scratches nothing, then uses the other one.
const FEINT := 0.55
## Whoever believed it and jumped has to be down again before the real one.
const AFTER_FEINT := 0.8
## Pursuit Lock: it follows how high Vesper is, takes a picture, and strikes exactly there.
## Whoever is on the roof is recorded low, whoever is in the air is recorded high.
const AIM := 1.0
const FIRST_AIM := 1.35
const LOCK := 0.9
const KNEE := 46.0
## Whoever was caught in the air has this long on the roof before the claw comes.
const SETTLE := 0.3
const REST := 470.0
## The other bosses sit here. In this fight TRACE has the room and Vesper is the one being chased.
const PREY := 820.0
## How long it stays in whatever it ran into.
const STUCK := 0.42
const COLD := Color("a497b4")
## Where Vesper is when old Mabel is in sight.
const MABEL := 7300.0
## The dive over the roofs of the permit line: when it begins, and how far Vesper runs meanwhile.
const DIVE := 16200.0
const DIVE_LONG := 1000.0
const PLATE := Vector2(34, 18)
const CLOSE := 128.0

const CHAPTER := {
	"id": "lowline", "district": 0, "title": "THE LOWLINE", "runner": "vesper", "play": "district", "script": "res://c1/districts/lowline.gd",
	"boss": {"id": "trace", "name": "TRACE", "color": Color("ff7a5c"), "sheet": "res://c1/assets/bosses/trace.png", "cell": Vector2(224, 144)},
	"collected": "PARCELS DELIVERED",
	"objective": "Carry the packet across the Lowline and survive TRACE.",
	"edge": "QUICK FEET  /  Vesper gets over an obstacle in less than half the time.", "kit": [], "perks": ["quick"],
	"before": [
		["dispatch", "Vesper, this is Dispatch. You're on the Lowline tonight, and you have two loads on your sheet."],
		["vesper", "Okay so parcels, got those. Medicine, letters, somebody's birthday cake, it's upright, don't worry. What's the other one"],
		["dispatch", "One packet, sealed. It goes to the next runner in the chain. There is one rule: never look inside."],
		["vesper", "I never do! The label says forty thousand though. Forty thousand what? And why are you whispering", "surprised"],
		["dispatch", "Because The H.E.X.A wants it. Nobody down here leaves their block without a permit, and The H.E.X.A decides who gets one."],
		["vesper", "And I don't get one cause I don't have a record. No name, no address, no face on file. Yeah... I know", "sad"],
		["dispatch", "That is also why it can't predict you. Visor down, stay on the roofs, and be gone before dark. Please."]
	],
	"calls": [
		{"x": 130, "who": "dispatch", "line": "A parcel over a door means somebody is\nwaiting. Some of them for years."},
		{"x": 6350, "who": "vesper", "line": "Aw, there's old Mabel! Six years stuck\nin that block and she always waves"},
		{"x": 11120, "who": "dispatch", "line": "Permit line. Every gate asks who you\nare. Don't be there to answer."},
		{"x": 16150, "who": "dispatch", "mood": "panicked", "line": "Down. Get DOWN! That's no patrol,\nthey don't make patrols that b—"},
		{"x": 18000, "who": "vesper", "mood": "panicked", "line": "It sliced the water tank! Half the\nmarket's coming at me, oh no oh no"},
		{"x": 22120, "who": "vesper", "line": "Aaand the lights are out. Cool. Great\nCan't see me either though, ha"},
		{"x": 28100, "who": "dispatch", "mood": "panicked", "line": "It's a Governor. TRACE. It runs this\ndistrict and it... Vesper, it knows you."},
		{"x": 29950, "who": "dispatch", "mood": "panicked", "line": "It's tearing the tanks down now.\nIt wants you off your feet!"},
		{"x": 33060, "who": "dispatch", "line": "You can't hurt it. But it is heavy, and\nit is angry. Make it hit something."},
		{"done": 3, "who": "vesper", "mood": "surprised", "line": "Oh! It turns super wide after a charge\nI can SO use that"},
		{"last": 0, "clock": 3.4, "who": "dispatch", "mood": "panicked", "line": "It got one last ping out. They're ALL\ncoming. Vesper, run. Just run!"},
		{"last": 0, "clock": 19, "who": "vesper", "line": "The market crew's holding the shutter\nfor me! Best people ever, honestly"}
	],
	"after": [
		["trace", "PERMIT... NOT... FOUND..."],
		["vesper", "Yeah, never had one"],
		["dispatch", "You broke a Governor. You... six years, Vesper. Nobody has ever broken a Governor.", "surprised"],
		["vesper", "It wasn't even after me though? It went for the packet, like, every single time"],
		["dispatch", "Then it can't stay on the Lowline. Go to the edge of the district. The next runner is waiting there."],
		["tether", "You Vesper? Heard you before I saw you. Dispatch never said who was coming. He never does."],
		["vesper", "Is that a welding plate? On your FACE? And a winch?? Okay that's so cool", "surprised"],
		["tether", "Breakline kit. Same as yours, look. Line on the visor. Now hand it over. Span's mine."],
		["vesper", "Okay but don't look inside"],
		["tether", "Never do."]
	]
}

const COURSE := [
	# The market: every move once, with room around it.
	[700, "stall"], [1300, "laundry"], [1900, "gap", 160], [2500, "stall"], [2950, "laundry"],
	[3500, "pad"], [3772, "door", 300], [4300, "gap", 160], [4850, "stall"], [5400, "climb"], [6130, "door", 124],
	[6950, "laundry"], [7400, "stall"], [7900, "gap", 180], [8450, "pad"], [8610, "gap", 280],
	[9350, "laundry"], [9800, "stall"], [10350, "door", 0],
	# The permit line: gates in pairs, then what TRACE knocks loose, and the first tower.
	[11700, "turnstile"], [12150, "scanner"], [12750, "scanner"], [13200, "turnstile"], [13700, "gap", 170],
	[14250, "scanner"], [14680, "turnstile"], [15100, "scanner"], [15600, "climb"], [15900, "door", 124], [17100, "scanner"], [17550, "pad"], [17822, "door", 300],
	[18400, "flood", 20700, [[18850, "stall"], [19230, "wreck"], [19960, "stall"], [20320, "wreck"]]], [19620, "scanner"], [21100, "pad"], [21337, "tower"],
	# The long drop: broken roofs, less room, and something dropping snares.
	[22600, "gap", 170], [23050, "aircon"], [23450, "gap", 170], [23950, "laundry"], [24450, "pad"], [24610, "gap", 280],
	[25400, "snare"], [25900, "aircon"], [26300, "laundry"], [26750, "gap", 180], [27300, "climb"], [28030, "door", 124],
	[28850, "snare"], [29300, "pad"], [29572, "door", 300], 
	[30050, "aircon"], [30600, "stall"], [31180, "gap", 160], [31340, "flood", 32700, [[31640, "aircon"], [32000, "wreck"]]], [32360, "laundry"]
]
## The chase, one entry per piece of armor. "one" and "two" are claws in a row, "fake" is a feint,
## "snare" a net with a claw over it. From the third on they come in any order.
const ROUNDS := [["one", "one"], ["one", "two", "one"], ["fake", "two", "one"], ["lock", "snare", "two"], ["three", "fake", "lock", "snare"]]
## Rest between two moves, in seconds.
const PAUSES := [0.85, 0.6, 0.5, 0.42, 0.34]
const FIRST_MOVE := 420.0
## How far it is to the trap when TRACE begins to charge, and from the thing it smashes on the way.
const CHARGE := 640.0
const SMASH := 430.0
const DOWN_TIME := 3.9
## When the claw closes on nothing, and when it hits the roof.
const MISSES := 1.5
const FALLS := 2.1
const CHASE_LEAD_IN := 1150.0

var distance := 700.0
var height := 150.0
var attack := ""
var attacks: Array = []
var chase_from := 0.0
var trap := {}
var trap_kind := "sign"
## Something in the way of its charge, or {}.
var smash := {}
var charge_at := 0.0
## Claws still to come in this move.
var claws: Array = []
var warning := 0.85
## The last claws, so that three alike never come in a row.
var recent: Array[String] = []
var seen := {}
var mode_was := ""
## The picture it took: {"y", "air", "strike"}, or {}.
var shot := {}
var frame_y := 0.0
## Where it lies once it is beaten, or INF.
var remains := INF
var roof_lit: Texture2D
## Armor it has lost in this fight, lying where it fell: {x, y, since}.
var plates: Array[Dictionary] = []

func configure() -> void:
	folder = "res://c1/assets/districts/lowline/"
	smoke = Color("d08aa0")
	sections = [100.0, 11000.0, 22000.0, 33000.0]
	section_names = ["THE MARKET ROOFS", "THE PERMIT LINE", "THE LONG DROP", "TRACE"]
	section_hints = ["A parcel over a door means somebody is waiting.", "No permit. Don't let the gates touch you.", "Something is dropping snares. Keep moving.", ""]
	course = COURSE
	low_skins = ["stall", "turnstile", "aircon", "wire", "net", "wreck"]
	# Fruit, stone and rubble lie still; everything with a wire, a cloth or a lamp does not.
	alive = {
		"stall": [["flag", Rect2(9, 35, 12, 7), 2.0, 1.9]],
		"turnstile": [["flicker", Rect2(22, 17, 21, 24), 0.35], ["glow", Rect2(12, 14, 3, 4), Color("ff9ab0"), 1.7]],
		"aircon": [["blink", Rect2(35, 41, 3, 2), Color("fff0a0"), 1.3], ["puff", Vector2(43, 15), Color(0.8, 0.75, 0.85, 0.3), 16.0, 1.9]],
		"wire": [["spark", Vector2(45, 14), Color("ffe38a"), 1.7], ["flicker", Rect2(18, 20, 10, 12), 0.45]],
		"net": [["blink", Rect2(3, 6, 3, 3), DANGER, 0.8], ["blink", Rect2(43, 6, 3, 3), DANGER, 0.8], ["flicker", Rect2(19, 41, 10, 10), 0.4]],
		"wreck": [["drip", Vector2(24, 50), Color("7fb2c9"), 6.0, 1.3], ["flag", Rect2(29, 5, 10, 12), 2.0, 1.6]],
		"laundry": [["sway", Rect2(1, 77, 33, 89), 5.0, 2.9], ["sway", Rect2(34, 77, 26, 89), 4.0, 2.4], ["sway", Rect2(60, 77, 34, 89), 5.0, 3.3]],
		"sign": [["flicker", Rect2(30, 96, 34, 23), 0.35], ["flicker", Rect2(19, 121, 57, 33), 0.55], ["blink", Rect2(7, 162, 3, 2), Color("8a5a2a"), 0.9], ["blink", Rect2(39, 162, 3, 2), Color("8a5a2a"), 0.9], ["blink", Rect2(71, 162, 3, 2), Color("8a5a2a"), 0.9]],
		"scanner": [["glow", Rect2(45, 115, 6, 6), Color("ffffff"), 1.4], ["flicker", Rect2(3, 158, 88, 8), 0.6], ["blink", Rect2(8, 130, 4, 3), Color("5b1c38"), 1.1], ["blink", Rect2(81, 130, 4, 3), Color("ff4f7d"), 1.1]],
		"awning": [["sway", Rect2(1, 27, 148, 13), 2.0, 2.6], ["sway", Rect2(39, 40, 13, 15), 2.0, 2.2], ["sway", Rect2(98, 40, 13, 15), 2.0, 2.5]],
		"transformer": [["flicker", Rect2(20, 1, 30, 14), 0.4], ["spark", Vector2(35, 6), Color("ffe38a"), 2.3], ["glow", Rect2(49, 179, 5, 3), Color("ff8fa8"), 1.6]]
	}
	roof_lit = load(folder + "roof.png")
	extra_sprites = ["far_dark", "mid_dark", "near_dark", "roof_dark", "mabel", "watertank", "swell", "wash", "foam", "bore", "spray", "loose", "market_back", "market_front", "market_shutter"]
	high_skins = ["laundry", "sign", "scanner"]
	climb_skins = ["stall", "turnstile", "aircon"]
	boss_stumble = "TRACE CAUGHT YOU"
	hints = [
		[100, 760, "Press {jump} to vault the stall."], [900, 1420, "slide"], [1500, 2100, "Hold {jump} at the roof edge for a long jump."],
		[3000, 3700, "Jump onto the awning. It throws you high."], [4950, 5700, "Hold {jump} to run up the wall."],
		[18050, 18400, "The water brings the market with it. Jump whatever floats."],
		[20750, 21450, "Jump onto the awning. It throws you high."]
	]

## Back to the usual place once TRACE has dropped out of the picture.
## How much of the light has gone. It fails at THE LONG DROP, trying twice to come back,
## and stays away for the rest of the night.
func outage() -> float:
	if game.state == "story_scene": return 1.0 if game.story.scene == "after" else 0.0
	if section < 2: return 0.0
	var since: float = (game.x - sections[2]) / 345.0
	if not game.motion_enabled: return clampf(since / 0.6, 0, 1)
	for step in [[0.12, 1.0], [0.3, 0.35], [0.42, 1.0], [0.75, 0.55]]:
		if since < step[0]: return step[1]
	return 1.0

func draw_layer(layer: String, offset: float, camera: float) -> void:
	var gone := outage()
	if gone > 0:
		for copy in 2: game.draw_texture_rect(sprites[layer + "_dark"], Rect2(roundf(copy * 1280.0 - offset), 0, 1280, 540), false, Color(1, 1, 1, gone))
	if layer != "near" or section > 0 or game.state == "story_scene": return
	# Mabel, two metres under the edge of a roof, just as Vesper says so.
	var home: Vector2 = life.stand(MABEL)
	var at := Vector2(home.x - camera * life.NEAR - 26, home.y + 12).round()
	if at.x > -60 and at.x < 1290: game.draw_texture_rect_region(sprites.mabel, Rect2(at, Vector2(52, 64)), Rect2(([0, 1, 2, 3][int(game.clock * 6) % 4] if game.motion_enabled else 2) * 26, 0, 26, 32))

func draw_back(camera: float) -> void:
	sprites.roof = sprites.roof_dark if outage() > 0.5 else roof_lit
	smoke = Color("d08aa0").lerp(Color("56649a"), outage())
	late_tint = Color("8d86bd").lerp(Color("5a6390"), outage())
	super(camera)

func view() -> float: return PREY if in_boss() and not (mode == "down" and mode_time > DOWN_TIME - 0.6) else game.VIEW

func begin_boss() -> void:
	distance = 1000
	plates.clear()
	recent.clear()
	seen.clear()
	claws.clear()
	shot = {}
	smash = {}
	remains = INF
	height = 150
	attack = ""
	mode = "hover"
	mode_time = 0
	# The market sign comes first, and never twice running.
	trap_kind = "sign"
	dealt["trap"] = 0
	_plan(game.x + CHASE_LEAD_IN - FIRST_MOVE)

func chase() -> int: return clampi(boss_armor - armor, 0, ROUNDS.size() - 1)

## High or low by chance, but never the same three times.
func _lane() -> String:
	var lane := "high" if dice.randf() < 0.5 else "low"
	if recent.size() >= 2 and recent[-1] == lane and recent[-2] == lane: lane = other(lane)
	recent.append(lane)
	return lane

static func other(lane: String) -> String: return "low" if lane == "high" else "high"

## One move of a round as TRACE will do it: ["claw", lanes], ["fake", lane], ["snare"] or ["lock"].
func _move(kind: String) -> Array:
	match kind:
		"one": return ["claw", [_lane()]]
		"two", "three":
			var row := [_lane()]
			for more in (1 if kind == "two" else 2): row.append(other(row[-1]))
			recent.append(row[-1])
			return ["claw", row]
		"fake": return ["fake", [_lane()]]
		"snare": return ["snare", ["high"]]
	return ["lock", []]

## How long a move takes, in seconds.
func _takes(move: Array) -> float:
	var claw: float = WARNINGS[chase()] + STRIKE + RECOVER
	match move[0]:
		"claw": return claw + (move[1].size() - 1) * (FOLLOW + STRIKE + RECOVER)
		"fake": return FEINT + AFTER_FEINT + STRIKE + RECOVER
		"snare": return SNARE_AHEAD / game.SPEED
	return FIRST_AIM + LOCK + STRIKE + RECOVER + 0.3

func _plan(from: float) -> void:
	var kinds: Array = ROUNDS[chase()].duplicate()
	if chase() >= 2:
		for at in range(kinds.size() - 1, 0, -1):
			var with := dice.randi_range(0, at)
			var held: String = kinds[at]
			kinds[at] = kinds[with]
			kinds[with] = held
	chase_from = from
	attacks = []
	var at_x := FIRST_MOVE
	for kind in kinds:
		var move := _move(kind)
		attacks.append([at_x, move])
		at_x += (_takes(move) + PAUSES[chase()] * dice.randf_range(0.85, 1.5)) * game.SPEED
	# Room for the last jump to come down, then the charge.
	_set_trap(from + at_x + 60)

## Lays the trap for a charge that begins at `charge_from`.
func _set_trap(charge_from: float) -> void:
	charge_at = charge_from
	smash = {}
	var at_x := charge_from + CHARGE
	var first := at_x - (TOWER_AFTER if trap_kind == "tower" else 0.0)
	if chase() >= 2:
		# Something stands in the way first. Vesper gets past it; TRACE goes through.
		var gap := maxf(0, charge_from + 230 - (first - SMASH))
		at_x += gap
		smash = add_obstacle(first + gap - SMASH, deal("smash", ["stall", "laundry", "aircon"]))
	if trap_kind == "tower":
		pads.append(at_x - TOWER_AFTER)
		trap = add_tower(at_x)
	else: trap = add_obstacle(at_x, trap_kind)

func trap_name() -> String: return trap.get("skin", "tower")
func trap_width() -> float: return 48.0 if trap_name() == "wire" else (TOWER.x if trap_name() == "tower" else 94.0)

func update_boss(dt: float, body: Rect2) -> void:
	var want := REST - 45.0 * (STRIKES - strikes)
	var level := 118.0
	match mode:
		"hover":
			if not attacks.is_empty() and game.x >= chase_from + attacks[0][0]: _begin(attacks.pop_front()[1])
			elif attacks.is_empty() and game.x >= charge_at:
				set_mode("charge")
				game.play_sound("phase")
		"feint":
			# As high as it would be for the claw it only pretends to use.
			level = level_of(other(attack))
			want += 25
			if mode_time >= FEINT: _warn(attack, maxf(AFTER_FEINT, WARNINGS[chase()]))
		"aim":
			level = 112.0
			want -= 30
			frame_y = lerpf(frame_y, game.y, minf(1, dt * 16))
			if mode_time >= (AIM if seen.has("lock") else FIRST_AIM): _take_picture()
		"lock":
			level = level_of(attack)
			# The picture stays as it is. Only the landing is waited for.
			if shot.air and game.grounded and shot.landed < 0: shot.landed = mode_time
			var ready: float = LOCK if not shot.air else (maxf(LOCK, shot.landed + SETTLE) if shot.landed >= 0 else 9.0)
			if mode_time >= minf(ready, LOCK + 0.7): _swipe()
		"warn":
			level = level_of(attack)
			want += 25
			if mode_time >= warning: _swipe()
		"strike":
			level = level_of(attack)
			want = 100.0
			if mode_time < STRIKE and body.intersects(lane_rect(attack)):
				hurt("CAUGHT BY A CLAW")
				# Whoever is caught gets the rest of the row spared.
				claws.clear()
			if mode_time > STRIKE + RECOVER:
				shot = {}
				if claws.is_empty(): set_mode("hover")
				else: _warn(claws.pop_front(), FOLLOW)
		"charge":
			level = 92.0
			want = lerpf(REST, CLOSE, clampf(1.0 - (trap.x - game.x) / CHARGE, 0, 1))
			if not smash.is_empty() and not smash.get("broken", false) and game.x - distance + 100 > smash.x: _smash()
			if game.x > trap.x + trap_width() + 34:
				if trap.hit: _dodge()
				else: _crash()
		"crash" when mode_time < STUCK:
			# It is in there. The runner leaves, and it does not.
			distance += game.SPEED * pace() * (0.4 if game.stumble > 0 else 1.0) * dt
			height = lerpf(height, 78.0, minf(1, dt * 9))
			return
		"dodge", "crash":
			want = REST + 110 if mode == "crash" else REST + 40
			level = 250.0 if mode == "dodge" else 60.0
			if mode_time > (0.95 if mode == "crash" else 0.7):
				set_mode("hover")
				if armor < boss_armor and mode_was == "crash": trap_kind = deal("trap", ["sign", "wire", "tower"])
				_plan(game.x - FIRST_MOVE + 170)
		"down":
			_fall(dt)
			return
	# The thing it is about to hit starts to shake.
	trap["shudder"] = mode == "charge" and game.x > trap.x - 130
	var speed := 14.0 if mode in ["strike", "charge"] else (9.0 if mode in ["lock", "warn"] else 5.0)
	distance = lerpf(distance, want, minf(1, dt * speed))
	height = lerpf(height, level, minf(1, dt * speed))

## How high it flies for a claw. Low enough to drag it along the roof.
func level_of(lane: String) -> float: return 92.0 if lane == "high" else 63.0

func _begin(move: Array) -> void:
	claws = move[1].duplicate()
	match move[0]:
		"lock":
			set_mode("aim")
			frame_y = game.y
			game.play_sound("phase")
			return
		"fake":
			attack = claws.pop_front()
			set_mode("feint")
			return
		"snare": drop_snare(game.x + SNARE_AHEAD)
	_warn(claws.pop_front(), WARNINGS[chase()])

func _warn(lane: String, time: float) -> void:
	attack = lane
	warning = time
	set_mode("warn")

func _take_picture() -> void:
	var air: bool = game.FLOOR - game.y > KNEE
	attack = "high" if air else "low"
	shot = {"y": game.y, "air": air, "slide": game.slide, "landed": -1.0}
	seen["lock"] = true
	set_mode("lock")
	game.play_sound("land")

func _swipe() -> void:
	set_mode("strike")
	game.play_sound("jump")

func _smash() -> void:
	smash["broken"] = true
	smash["broke_at"] = game.clock
	game.play_sound("slam")
	if game.motion_enabled: game.shake = maxf(game.shake, 5)
	game.burst(Vector2(smash.x + 24, game.FLOOR - (30 if smash.kind == "crate" else 90)), 12, AMBER)

## Its last seconds: stuck, then after him once more, a claw that closes on nothing, and the roof.
func _fall(dt: float) -> void:
	var ran: float = game.SPEED * pace() * dt
	if mode_time < STUCK:
		distance += ran
		height = lerpf(height, 84.0, minf(1, dt * 9))
	elif mode_time < MISSES + 0.2:
		distance = lerpf(distance, 118.0, minf(1, dt * 4.5))
		height = lerpf(height, 88.0, minf(1, dt * 6))
	else:
		# It loses its footing first, then all of its speed.
		distance += ran * clampf((mode_time - MISSES - 0.2) / 0.9, 0.1, 1)
		height = move_toward(height, 60.0, 190 * dt * (0.3 if mode_time < FALLS - 0.2 else 1.0))
	for moment in [[0.2, "drone_down", 6.0], [FALLS, "slam", 11.0], [FALLS + 0.95, "land", 0.0]]:
		if mode_time >= moment[0] and mode_time - dt < moment[0]:
			game.play_sound(moment[1])
			if game.motion_enabled: game.shake = maxf(game.shake, moment[2])
			if moment[0] == 0.2: _shed()
			if moment[0] == FALLS: game.burst(Vector2(game.x - distance + 60, game.FLOOR - 6), 16, AMBER)
	remains = game.x - distance
	if mode_time > DOWN_TIME: win()

## Everything that was left on its back.
func _shed() -> void:
	for k in 5: plates.append({"x": game.x - distance - 40 + k * 22, "y": game.FLOOR - height - 34, "since": game.clock, "vx": -90.0 + k * 52, "up": 60.0 + k * 31 % 50})

func _dodge() -> void:
	# Hitting your own trap saves TRACE. The same trap comes round again.
	mode_was = "dodge"
	set_mode("dodge")

func _crash() -> void:
	break_armor(Vector2(game.x - distance + 50, game.FLOOR - height))
	trap["broken"] = true
	trap["broke_at"] = game.clock
	plates.append({"x": game.x - distance + 40, "y": game.FLOOR - height - 30, "since": game.clock})
	mode_was = "crash"
	set_mode("crash" if armor > 0 else "down")

## Less road is visible in this fight, so what is coming shows at the right edge first.
func incoming() -> Dictionary:
	var edge: float = game.x + 1280 - game.view_x
	var found := {}
	var things: Array = game.obstacles.map(func(o: Dictionary) -> Dictionary: return {"x": o.x, "up": o.kind != "beam", "art": o.skin})
	for tower in towers: things.append({"x": tower.x, "up": true, "art": tower_sprite})
	for thing in things:
		if thing.x > edge - 20 and thing.x < edge + 420 and (found.is_empty() or thing.x < found.x): found = thing
	return found

## A picture of the thing, not an arrow: arrows are for what has to be done now.
func _draw_incoming() -> void:
	if mode == "down": return
	var next := incoming()
	if next.is_empty(): return
	var tint: Color = Color.WHITE if game.controls.contrast else Color("8fa3c8")
	var box: Rect2 = game.markers.beyond(game.FLOOR - (74 if next.up else 122), 1 - (next.x - game.x - 1280 + game.view_x) / 420.0, tint)
	var art: Texture2D = sprites[next.art]
	var size := art.get_size() * minf(1, minf(74 / art.get_size().x, 72 / art.get_size().y))
	game.draw_texture_rect(art, Rect2((box.get_center() - size / 2 - Vector2(0, 2)).round(), size.round()), false, Color(1.25, 1.25, 1.35))

func trap_text() -> String:
	match trap_name():
		"sign": return "It's charging! " + slide_words()
		"wire": return "It's charging! Jump the live box with {jump}."
	return "It's charging! Jump on the awning to clear the tower."

func boss_hint() -> String:
	if mode == "aim": return "It strikes where it sees you. Stay on the roof and it goes low."
	if mode in ["warn", "strike", "lock"]: return slide_words() if attack == "high" else "Press {jump} to jump the claw."
	if mode == "charge": return trap_text()
	return "Keep running." if mode == "down" else "You can't fight it. Make it crash."

## One plate off its back for each piece of armor: it drops, jumps once and stays on the roof.
func _draw_plates(camera: float) -> void:
	for plate in plates:
		var t: float = game.clock - plate.since
		var ground: float = game.FLOOR - PLATE.y
		var fall := 0.32
		var y: float = ground
		var flight := 0.5 if plate.has("vx") else fall
		if plate.has("vx") and game.motion_enabled and t < flight: y = lerpf(plate.y, ground, t / flight) - plate.up * sin(t / flight * PI)
		elif plate.has("vx"): y = ground
		elif game.motion_enabled and t < fall: y = lerpf(plate.y, ground, (t / fall) * (t / fall))
		elif game.motion_enabled and t < fall + 0.3: y = ground - 26 * sin((t - fall) / 0.3 * PI)
		var at := Vector2(plate.x + plate.get("vx", 0.0) * minf(t, flight) - camera, y).round()
		if at.x < -60 or at.x > 1300: continue
		if game.controls.contrast: game.draw_rect(Rect2(at - Vector2(3, 3), PLATE + Vector2(6, 6)), Color.WHITE)
		for part in [[0, 6, 34, 12, "1a0f24"], [4, 0, 24, 8, "1a0f24"], [2, 8, 30, 8, "5b3a6e"], [6, 2, 20, 8, "7d4f94"], [8, 2, 14, 2, "b58ad0"], [4, 14, 26, 2, "34213f"], [26, 8, 4, 4, "ff9a5c"]]:
			game.draw_rect(Rect2(at + Vector2(part[0], part[1]), Vector2(part[2], part[3])), Color(part[4]))

func draw_extra(camera: float) -> void:
	if in_boss(): _draw_plates(camera)
	if last != null and remains - camera > -140: _sprite("fall", 7, Vector2(remains - camera, game.FLOOR - 60), COLD)
	# TRACE passes overhead once, long before the chase.
	var at: float = (game.x - DIVE) / DIVE_LONG
	if section != 1 or at < 0 or at > 1: return
	# Out of the sky, low over the roofs ahead, and away: never behind the radio.
	var pos := Vector2(lerpf(600, 1480, at), 310 - (430 * pow(1 - at / 0.42, 2) if at < 0.42 else 170 * pow((at - 0.42) / 0.58, 2)))
	var there := 1.0
	if not game.motion_enabled:
		# It only appears there, and is gone again.
		pos = Vector2(970, 310)
		there = clampf(minf(at - 0.15, 0.8 - at) / 0.08, 0, 1)
	game.draw_colored_polygon(PackedVector2Array([pos + Vector2(80, -4), Vector2(pos.x + 90, game.FLOOR), Vector2(pos.x + 270, game.FLOOR)]), Color(1, 0.3, 0.45, 0.14 * there))
	_sprite("hover", game.clock * 10 if game.motion_enabled else 0.0, pos, Color(Color("c9a8d8"), there), 0.9)

## Three talons' worth of scratches from its claw along the way it will take. High they cut the air
## over the roof, low they run along it.
func _draw_scratch(lane: String, claw: Vector2, charge: float) -> void:
	var white: bool = game.controls.contrast
	var tint := Color.WHITE if white else DANGER
	var heights := [-88.0, -70.0, -54.0] if lane == "high" else [-17.0, -9.0, -2.0]
	var ends: float = game.view_x + 110
	var tick := int(game.clock * 24) if game.motion_enabled else 0
	for talon in 3:
		var middle: float = game.FLOOR + heights[1]
		var y: float = game.FLOOR + heights[talon]
		var from := claw + Vector2(8, (talon - 1) * 6)
		var x := claw.x + 26 + talon * 7
		var front := lerpf(x + 60, ends - absf(talon - 1) * 22, clampf(charge * 1.5, 0, 1))
		if lane == "high": game.draw_line(from, Vector2(x, y), Color(tint, 0.35 + 0.4 * charge), 2)
		var k := 0
		while x < front:
			# Torn, not dotted: long and short pieces, thinner towards the end.
			var long: float = 15 + posmod(k * 37 + talon * 23, 5) * 9
			# The three draw together towards the end, like one stroke of a hand.
			y = roundf(middle + (heights[talon] - heights[1]) * lerpf(1.15, 0.4, (x - claw.x) / (ends - claw.x)))
			var thick := 4.0 if x < lerpf(claw.x, ends, 0.6) else 2.0
			game.draw_rect(Rect2(roundf(x), y - thick / 2, minf(long, front - x), thick), Color(tint, 1.0 if white else 0.45 + 0.5 * charge))
			x += long + 5 + posmod(k * 13 + talon * 7, 3) * 5
			k += 1
		if front < ends or posmod(tick + talon, 3) != 0:
			for bit in 3: game.draw_rect(Rect2((Vector2(front + bit * 5, y - 2 - posmod(tick * 7 + bit * 5 + talon * 3, 11))).round(), Vector2(3, 3)), Color("fff0b0") if not white else Color.WHITE)
	# The claw itself is hot.
	var big := 4 + roundf(3 * charge)
	for ray in 6:
		var way := Vector2.from_angle(ray * PI / 3 + PI / 6)
		game.draw_line((claw + way * (big + 3)).round(), (claw + way * (big + 5 + 9 * charge)).round(), Color(tint, 0.5 + 0.5 * charge), 2)
	game.draw_rect(Rect2((claw - Vector2.ONE * big).round(), Vector2.ONE * big * 2), tint)
	game.draw_rect(Rect2((claw - Vector2.ONE * (big - 3)).round(), Vector2.ONE * (big - 3) * 2), Color("fff0ea"))

## The claw on its way: the scratches tear open and are gone.
func _draw_slash(lane: String, pos: Vector2, part: float) -> void:
	if part >= 1: return
	var heights := [-88.0, -70.0, -54.0] if lane == "high" else [-17.0, -9.0, -2.0]
	for talon in 3:
		var from := lerpf(pos.x - 30, pos.x + 170, part)
		var to: float = pos.x + 190 - absf(talon - 1) * 26
		if to > from:
			game.draw_rect(Rect2(roundf(from), game.FLOOR + heights[talon] - 3, to - from, 5), Color.WHITE if game.controls.contrast else DANGER)
			game.draw_rect(Rect2(roundf(from), game.FLOOR + heights[talon] - 1, to - from, 2), Color("fff0ea"))

## The finder: four corners that follow Vesper, then shut on where he was.
func _draw_finder(feet: float, shut: float, lens: Vector2) -> void:
	var tint: Color = Color.WHITE if game.controls.contrast else DANGER
	var middle := Vector2(game.view_x, feet - lerpf(60, 44, shut))
	var half := Vector2(34, 42) + Vector2(16, 14) * (1 - shut)
	for side in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var corner: Vector2 = (middle + half * side).round()
		var arm := 12.0 if shut < 1 else 18.0
		for line in [Rect2(corner - Vector2(arm if side.x > 0 else 0.0, 2), Vector2(arm, 4)), Rect2(corner - Vector2(2, arm if side.y > 0 else 0.0), Vector2(4, arm))]:
			game.draw_rect(line.grow(2), Color("12081c"))
			game.draw_rect(line, tint)
	if shut < 1:
		# Where it looks from.
		for bit in 9:
			var at := lens.lerp(middle - Vector2(half.x, 0), (bit + 0.5) / 9)
			game.draw_rect(Rect2(at.round(), Vector2(6, 2)), Color(tint, 0.65))

func _draw_picture() -> void:
	var foot := Vector2(game.view_x, shot.y)
	var art: RefCounted = game.runner_art
	var region: Rect2 = art.region("slide" if shot.slide else ("jump" if shot.air else "run"), 2)
	var tint := Color(9, 9, 9, 0.8) if game.controls.contrast else Color(3.0, 0.7, 1.1, 0.5)
	game.draw_texture_rect_region(art.SHEETS[game.runner_id()], Rect2(foot.round() - art.FEET, art.CELL), region, tint)
	_draw_finder(shot.y, 1.0, foot)

func _sprite(move: String, frame_time: float, pos: Vector2, tint: Color = Color.WHITE, size: float = 1.0) -> void:
	draw_cell(TRACE_SHEET, CELL, MOVES[move][0], int(frame_time) % MOVES[move][1], pos, tint, size)

func _draw_fall(pos: Vector2) -> void:
	var frame := 0
	for at in [0.2, STUCK + 0.06, MISSES, MISSES + 0.25, FALLS, FALLS + 0.5, FALLS + 0.95]: frame += int(mode_time >= at)
	# The scanner looks once more, then it is dark.
	if frame == 6 and game.motion_enabled and int(mode_time * 18) % 3 == 0: frame = 7
	_sprite("fall", frame, pos, Color.WHITE if frame < 7 else COLD)
	if frame in [2, 4, 5] and int(mode_time * 60) % 4 == 0: spray({"pos": Vector2(game.x - distance + (70 if frame > 2 else -20), game.FLOOR - (4 if frame > 2 else height)), "vel": Vector2(-60, -150), "life": 0.5, "color": AMBER})
	var after := mode_time - FALLS - 0.95
	if after > 0 and game.motion_enabled:
		# What drove it does not stay: one small light, straight up.
		var light := (pos + Vector2(8, -14 - 420 * after * after)).round()
		var sides := PackedVector2Array()
		for k in 6: sides.append(light + Vector2.from_angle(k * PI / 3 + PI / 6) * 9)
		game.draw_colored_polygon(sides, DANGER)
		game.draw_rect(Rect2(light - Vector2(3, 3), Vector2(6, 6)), Color("fff0ea"))
		for k in 4: game.draw_rect(Rect2(light + Vector2(-1, 14 + k * 11), Vector2(3, 6)), Color(DANGER, 0.7 - k * 0.16))

func draw_boss(camera: float) -> void:
	if not in_boss() or mode == "away": return
	var pos := Vector2(game.x - distance - camera, game.FLOOR - height)
	var beat: float = game.clock * 10 if game.motion_enabled else 0.0
	if game.motion_enabled and mode in ["hover", "aim"]: pos.y += sin(game.clock * 3) * 6
	var tint := Color.WHITE.lerp(Color("ff9c8a"), float(boss_armor - armor) / boss_armor * 0.55)
	match mode:
		"hover", "dodge": _sprite("hover", beat, pos, tint)
		"feint":
			# The other claw comes up, dark. Nothing glows and nothing is scratched.
			_sprite(other(attack), clampf(mode_time / 0.2, 0, 1) if mode_time < FEINT - 0.12 else 0.0, pos, tint.darkened(0.12))
		"aim":
			_sprite("aim", mode_time * 9 if game.motion_enabled else 2.0, pos, tint)
			_draw_finder(frame_y, 0.0, pos + Vector2(84, -10))
		"warn", "lock":
			var long: float = warning if mode == "warn" else LOCK
			var frame := 0 if mode_time < 0.12 else 1 + (posmod(int(game.clock * 22), 2) if game.motion_enabled else 0)
			_sprite(attack, frame, pos, tint)
			if mode == "lock": _draw_picture()
			if frame > 0: _draw_scratch(attack, (pos - CELL / 2 + CLAWS[attack][frame - 1]).round(), clampf(mode_time / long, 0, 1))
		"strike":
			_draw_slash(attack, pos, mode_time / STRIKE)
			_sprite(attack, 3 + clampf(mode_time / (STRIKE + RECOVER), 0, 0.99) * 3, pos, tint)
		"charge": _sprite("charge", beat, pos, tint)
		"crash": _sprite("crash", clampf(mode_time / 0.95 * 4, 0, 3), pos, tint)
		"down": _draw_fall(pos)
	if armor <= 2 and mode != "down" and game.motion_enabled and int(game.clock * 20) % 5 == 0:
		spray({"pos": Vector2(pos.x + camera - 40, pos.y - 20), "vel": Vector2(-120, -60), "life": 0.5, "color": AMBER})
	_draw_incoming()
	if mode == "charge": game.markers.target(Vector2(trap.x - camera + trap_width() / 2, game.FLOOR - (TOWER.y + 26 if trap_name() == "tower" else (90 if trap_name() == "wire" else 226))))
