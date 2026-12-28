extends "res://global/district.gd"
## District two: the Span. Tether has a long cable and no gun, so GANTRY is
## beaten by swinging on its own hook until the bolts come out, and by getting out
## of the way of its loads until the last of them has come home into its cab.

const GANTRY_SHEET := preload("res://c1/assets/bosses/gantry.png")
const GRAPPLE := preload("res://global/grapple.gd")
const CELL := Vector2(352, 320)
## Row, frames and the first of them. The closing scene shows the last of the three "stagger" rows.
const MOVES := {"walk": [0, 8], "slam": [1, 8], "sweep": [2, 8], "haul": [3, 8], "struck": [4, 6], "strain": [4, 2, 6], "stagger": [17, 8], "fall": [18, 8], "wreck": [19, 8]}
## The first six rows come again with the cab hit once, and again with it stove in.
const SET := 6
## Where the boom begins in each cell, and from there to its end. The art script prints these.
const BOOMS := {
	"walk": [Rect2(228, 116, -167, -72), Rect2(229, 119, -166, -74), Rect2(228, 116, -164, -77), Rect2(226, 113, -163, -81), Rect2(224, 116, -163, -82), Rect2(223, 119, -164, -80), Rect2(224, 116, -165, -76), Rect2(226, 113, -166, -73)],
	"slam": [Rect2(225, 118, -164, -80), Rect2(232, 114, -163, -81), Rect2(240, 111, -162, -83), Rect2(241, 109, -163, -80), Rect2(218, 118, -163, -80), Rect2(208, 128, -171, -62), Rect2(215, 124, -165, -77), Rect2(226, 118, -165, -77)],
	"sweep": [Rect2(226, 117, -165, -77), Rect2(234, 114, -162, -82), Rect2(243, 112, -159, -88), Rect2(245, 112, -158, -91), Rect2(223, 118, -182, 9), Rect2(210, 124, -135, 122), Rect2(216, 122, -131, 126), Rect2(225, 118, -181, -19)],
	"haul": [Rect2(226, 116, -162, -83), Rect2(233, 119, -166, -75), Rect2(240, 123, -169, -69), Rect2(231, 123, -165, -77), Rect2(238, 122, -168, -69), Rect2(230, 123, -164, -78), Rect2(222, 123, -160, -87), Rect2(214, 122, -155, -95)],
	"struck": [Rect2(254, 116, -166, -74), Rect2(261, 123, -181, -22), Rect2(241, 125, -176, -47), Rect2(221, 130, -168, -71), Rect2(222, 125, -165, -76), Rect2(223, 121, -162, -83), Rect2(217, 124, -159, -88), Rect2(212, 126, -159, -88)],
	"stagger": [Rect2(244, 113, -156, -94), Rect2(254, 120, -149, -104), Rect2(232, 124, -168, -70), Rect2(209, 130, -179, -31), Rect2(224, 127, -178, -39), Rect2(239, 126, -176, -47), Rect2(232, 123, -171, -61), Rect2(226, 120, -166, -74)],
	"fall": [Rect2(246, 114, -158, -91), Rect2(230, 123, -169, -69), Rect2(214, 132, -177, -44), Rect2(209, 141, -180, -27), Rect2(203, 151, -181, -10), Rect2(198, 169, -181, 19), Rect2(202, 173, -180, 30), Rect2(205, 176, -177, 41)],
	"wreck": [Rect2(205, 176, -177, 41), Rect2(207, 177, -175, 49), Rect2(209, 178, -173, 56), Rect2(200, 187, -178, 41), Rect2(202, 184, -176, 44), Rect2(201, 187, -176, 44), Rect2(201, 187, -176, 44), Rect2(201, 187, -176, 44)],
}
const JIB := 30.0
## Seconds of warning before the boom and the leg, by stage().
const WARNINGS := [0.9, 0.78, 0.68, 0.62]
## A move it only pretends to make, and the warning of the real one after it.
const FEINT := 0.5
const AFTER_FEINT := 1.0
const STRIKE := 0.24
const RECOVER := 0.13
const REST := 620.0
const LEAD_IN := 800.0
## The hook is lowered this far ahead, from this far above its place.
const HOOK_AHEAD := 700.0
const HOOK_Y := 185.0
const HOOK_DROP := 330.0
const HOOK_TIME := 0.6
const DOWN_TIME := 3.7
## Its knees, everything above them, and the edge of the deck.
const KNEEL := 1.15
const CRUMPLE := 0.95
const EDGE_GOES := 2.55
## Its second pool: how often one of its own loads has to come home.
const HULL := 3
const CAB_COLOR := Color("8fb4d8")
## GANTRY's hoist: one cable over two pulleys, a steel wall on one end and a ring on the
## other. Tether on the ring outweighs the wall. Past the bottom of the swing it stays up
## until Tether is through; before that it comes down again, open at the foot.
const RING_AHEAD := 860.0
const RING_TO_WALL := 400.0
const RING_DROP := 90.0
const HOIST_Y := 84.0
const WALL := Vector2(40, 230)
const WALL_GAP := 38.0
const WALL_LIFT := 280.0
## How far ahead the wall is when GANTRY reels the empty ring in and sets it down.
const WALL_SEEN := 920.0
const WALL_PULL := 2600.0
## The angle of the rope from which the wall stays up: just before straight down.
const CARRY := -0.12

const CHAPTER := {
	"id": "span", "district": 1, "title": "THE SPAN", "runner": "tether", "play": "district", "script": "res://c1/districts/span.gd",
	"boss": {"id": "gantry", "name": "GANTRY", "color": Color("ffc94a"), "sheet": "res://c1/assets/bosses/gantry.png", "cell": Vector2(352, 320), "faces_left": true},
	"collected": "NAMES FOUND",
	"objective": "Cross the unfinished Span and pull GANTRY's bolts.",
	"edge": "LONG CABLE  /  The hook catches anchors from further away.", "kit": [], "perks": ["cable"],
	"before": [
		["tether", "Got the packet, Dispatch. Clean handover, nobody on my tail. Sent Vesper home to eat something."],
		["dispatch", "Tether, the Span is sealed. No roofs, no stairs. City records say nobody ever worked on that site."],
		["tether", "Records are rubbish. Six of us built it. Homes for four thousand people.", "angry"],
		["dispatch", "And the other five?"],
		["tether", "Went to Signal Ward. For a permit. I was late that day.", "sad"],
		["dispatch", "...Oh. Tether, I'm so—I'm sorry.", "sad"],
		["tether", "Don't. They left their anchors up. I'm using every last one."]
	],
	"calls": [
		{"x": 2250, "who": "tether", "line": "First anchor. Good steel, that. Hold\non, let go when it swings up."},
		{"x": 7700, "who": "tether", "line": "Oren's weld, that. Ugly as sin.\nIt'll outlive the lot of us."},
		{"x": 14950, "who": "dispatch", "mood": "angry", "line": "The records list this as finished.\nPeople are paying rent. On THIS."},
		{"x": 24200, "who": "tether", "mood": "sad", "line": "Two in a row. Ines hung these.\nNever missed. Not once."},
		{"x": 28950, "who": "dispatch", "mood": "panicked", "line": "Every lamp on that crane just blinked.\nThat—that wasn't me."},
		{"x": 33060, "who": "tether", "mood": "angry", "line": "It's moving. That's GANTRY. Bloody\nthing was built to HELP us."},
		{"done": 2, "who": "tether", "line": "Bolts, Dispatch. I know where every\nbolt is. Put 'em there myself."},
		{"last": 0, "clock": 3.4, "who": "tether", "mood": "angry", "line": "Took half the supports with it. Whole\ndeck's going. Not on my watch."},
		{"last": 3, "who": "tether", "mood": "sad", "line": "Oren's anchors. Ines's knots.\nStill holding. 'Course they are."}
	],
	"after": [
		["gantry", "STRUCTURE... COMPLETE... NO WORKERS... ON FILE..."],
		["tether", "Six workers. SIX. Write it down.", "angry"],
		["dispatch", "That is two Governors in one night. The H.E.X.A will be counting."],
		["tether", "Let it count. What happens to people, Dispatch? After the permit office."],
		["hush", "it copies the face. then it removes the original"],
		["tether", "Bloody hell! How long've you been stood there?", "surprised"],
		["hush", "part of me? six years... give me the packet. i know the way in"]
	]
}

const COURSE := [
	# The unfinished deck: one friendly anchor, then every move with room around it.
	[650, "gap", 160], [1150, "hookblock"], [1530, "girders"], [1930, "beam"], [2400, "barrel"], [3000, "anchor"], [3330, "door", 100],
	[3850, "netting"], [4300, "winch"], [4850, "pad"], [5122, "door", 300], [5600, "gap", 170], [6150, "beam"], [6600, "girders"],
	[7100, "climb"], [7400, "door", 124], [8650, "netting"], [9100, "barrel"], [9600, "gap", 180], [10150, "hookblock"], [10550, "winch"],
	# The crew's line: three anchors, with the ordinary moves strung between them.
	[11700, "girders"], [12100, "beam"], [12700, "anchor"], 
	[13550, "collapse", 130, [[240, 0], [240, 24], [230, 60], [230, 84], [240, 60], [240, 24]]], [16400, "anchor"], [16730, "door", 100], [17200, "winch"], [17600, "beam"],
	[18080, "hookblock"], [18560, "gap", 170], [19250, "climb"], [19980, "door", 124], [20900, "anchor"],
	# No ground: short decks, falling steel, and two pairs of anchors.
	[22400, "collapse", 145, [[220, 24], [210, 60], [200, 100], [220, 60], [210, 24]]], [24480, "netting"],
	[25000, "anchor"], [25750, "anchor"], [26080, "door", 100], [26550, "barrel"], [26970, "snare"], [27400, "beam"], [27830, "gap", 180],
	[28400, "pad"], [28560, "gap", 280], [28672, "door", 300], [29300, "hookblock"], [29720, "snare"],
	[30300, "anchor"], [31050, "anchor"], [31850, "girders"], [32250, "netting"]
]
## What an approach opens with, by stage(): one of these by chance. "rivet-low" is a stomp that
## comes just as the block has to be jumped, so one jump does for both. After a "feint" the
## next one is what it really does. Then comes the swing, as long as the cab can take one,
## and at the end its hook hangs free, as long as there are bolts in the boom.
const OPENINGS := [
	[["high", "low"], ["low", "high"]],
	[["low", "high", "rivet"], ["high", "rivet", "low"], ["rivet", "high", "low"]],
	[["low", "high", "rivet-low", "high"], ["feint-low", "high", "low", "rivet-low"], ["high", "feint-high", "low", "high"], ["rivet-low", "high", "low", "low"]],
	[["low", "high", "rivet-low", "feint-low", "high"], ["feint-high", "low", "high", "low", "rivet-low"], ["high", "low", "feint-low", "high", "low"], ["rivet-low", "high", "feint-high", "low", "high"]]
]
## The swing: GANTRY strides up and swings a whole flat at the runner on its cable, from the
## front and from behind, along the deck or at head height: the cable is reeled in or out
## while it turns round at the end of its way. The last pass is always from behind, so an
## odd number begins there. How many, how fast and how high is chance, and sometimes it holds
## the flat back at the end of its way. If nobody was in the way, the flat has all its force
## left and comes home into the cab. Anybody it hits takes that force out of it.
## The middle of it hangs from PIVOT (from the runner, on the screen) by this much cable.
const PIVOT := Vector2(30, 70)
const CABLE := 409.0
const REELED := 46.0
const WIDE := 0.92
const HALF := 1.5
const HAULS := [1.15, 1.05, 0.95, 0.9]
## How far it still swings after it has hit somebody. Not as far as the cab.
const SPENT := 0.6
const FLAT := Vector2(136, 76)
const HITS := Rect2(-54, -22, 108, 58)
## A block that falls into a pass is let go this long before it, and lies there in time.
const BLOCK_AHEAD := 1.05
## The angle at which its own cab is in the way.
const CAB := 0.8
const STRUCK := 1.05
## The end of the hoist's cable, from the wall to the cab.
const LASH := 0.26
## Where GANTRY stands far off, long before the fight.
const GLIMPSE := Vector2(28300, 30100)

var distance := REST
var attack := ""
var attacks: Array = []
var fight_from := 0.0
## What is left of the cab. The bolts are the armor.
var hull := HULL
## Approaches so far, and the one the hoist first comes in.
var rounds := 0
var hoist_round := 2
var wind := 0.9
var wary := false
## The block that is falling: {x, low}.
var block := {}
var lash := Vector2.ZERO
var fallen := 0
## GANTRY's anchor, the same dictionary the grapple uses.
var hook := {}
## The wall and its ring: {ring, x, lift (0 down, 1 up), reeled, carried, open, panel, fall, hit, left}
var hoist := {}
## The flat on the cable: {passes, hit, haul, heard}, or {}. hit holds the passes that got
## somebody. A pass is {lane, at, half, hold, rivet}: when it starts, how long it takes, how long it
## was held back before that, and whether a block falls into it.
var swung := {}
## What is left of it: {pos, vel, cell, t}, in the world.
var rubble: Array[Dictionary] = []
var bolts: Array[Dictionary] = []
## The end of the boom once its bolt is out: {from, to, since}, in the world.
var torn := {}
## Where along the boom the plate with the four bolts sits.
const PLATE_AT := 0.4
const BOLT_GAP := 22.0

func configure() -> void:
	folder = "res://c1/assets/districts/span/"
	smoke = Color("8fb0d8")
	sections = [100.0, 11000.0, 22000.0, 33000.0]
	section_names = ["THE UNFINISHED DECK", "THE CREW'S LINE", "NO GROUND", "GANTRY"]
	section_hints = ["Six names are welded to these posts. Find them.", "Their anchors still hold. Swing on every one.", "Steel is falling. Keep moving.", ""]
	course = COURSE
	low_skins = ["girders", "barrel", "winch"]
	high_skins = ["hookblock", "netting", "beam"]
	climb_skins = ["girders", "winch", "barrel"]
	pad_sprite = "tarp"
	tower_sprite = ""
	snare_skin = "rivet"
	extra_sprites = ["jib", "shock", "hoist_wall", "hoist_panel", "hoist_ring", "pulley", "flat", "flat_wreck", "ram"]
	alive = {
		"girders": [["glow", Rect2(24, 33, 7, 2), Color("ff9a3c"), 2.6], ["spark", Vector2(27, 33), AMBER, 5.3]],
		"barrel": [["drip", Vector2(24, 22), Color("ffd95c"), 28, 2.3], ["puff", Vector2(12, 19), Color(0.56, 0.69, 0.85, 0.3), 26, 3.4]],
		"winch": [["blink", Rect2(13, 4, 3, 3), Color("ffd95c"), 1.7], ["puff", Vector2(6, 1), Color(0.56, 0.69, 0.85, 0.35), 24, 2.4]],
		"rivet": [["glow", Rect2(21, 24, 5, 5), Color("ffe0e4"), 1.1]],
		"hookblock": [["sway", Rect2(32, 146, 32, 20), 3, 3.1]],
		"netting": [["sway", Rect2(0, 26, 94, 140), 3, 4.3], ["drip", Vector2(70, 160), Color("bcd2dd"), 60, 3.7]],
		"beam": [["sway", Rect2(0, 24, 94, 142), 2, 3.7], ["drip", Vector2(20, 164), Color("bcd2dd"), 56, 2.9]],
		"tarp": [["sway", Rect2(10, 16, 130, 29), 2, 2.7]]
	}
	collect_name = "BOLTS"
	stumble_words = "THE SPAN THREW YOU OFF"
	boss_armor = 4
	boss_stumble = "GANTRY KNOCKED YOU DOWN"
	ledge_post = Color("1d3354")
	backdrop_fill = Color("080e18")
	late_tint = Color("7f8fc4")
	roof_edge = Color("35527a")
	hints = [
		[100, 700, "Hold {jump} at the deck edge for a long jump."], [830, 1280, "slide"], [1290, 1600, "Press {jump} to vault the girders."],
		[2500, 3240, "Hold {grapple} near the anchor. Let go when the ring lights up."],
		[4400, 5050, "Jump onto the tarp. It throws you high."], [6700, 7400, "Hold {jump} to run up the wall."],
		[12200, 12940, "Hold {grapple} near the anchor. Let go when the ring lights up."],
		[24500, 26000, "Two anchors. Land, then catch the next one."], [29800, 31300, "Two anchors. Land, then catch the next one."]
	]

func begin_boss() -> void:
	distance = 1150
	attack = ""
	hull = HULL
	rounds = 0
	hoist_round = 2 + dice.randi() % 2
	wary = false
	hook = {}
	hoist = {}
	torn = {}
	swung = {}
	block = {}
	rubble.clear()
	bolts.clear()
	set_mode("walk")
	_plan(game.x + LEAD_IN)

## 0 at first, 3 when only one of the two is left to break.
func stage() -> int:
	if armor <= 0 or hull <= 0: return 3
	return mini(2, (boss_armor - armor + HULL - hull + 1) / 2)

func _plan(from: float) -> void:
	fight_from = from
	rounds += 1
	attacks.clear()
	var at := stage()
	for move in deal("opening%d" % at, OPENINGS[at]): attacks.append([dice.randf_range(0, 0.12), move])
	if hoist_round == rounds:
		attacks.append([0.3, "hoist"])
		hoist_round += 2 + dice.randi() % 2
	if hull > 0: attacks.append([0.25, "swing", _passes(at)])
	else: for move in deal("opening%d" % at, OPENINGS[at]): attacks.append([dice.randf_range(0, 0.12), move])

func _passes(at: int) -> Array:
	if at == 0: return deal("first swing", [["low", "high"], ["high", "low"]])
	var made := []
	for k in deal("passes%d" % at, [2, 3] if at == 1 else [3, 4]):
		var lane: String = ["low", "high"][dice.randi() % 2]
		# Never three the same.
		if k > 1 and made[k - 1].lane == made[k - 2].lane: lane = "low" if made[k - 1].lane == "high" else "high"
		var held: bool = k > 0 and dice.randf() < 0.4
		made.append({"lane": lane, "half": deal("pace", [1.5, 1.38, 1.26] if at > 1 else [1.5, 1.4]), "hold": dice.randf_range(0.35, 0.8) if held else 0.0, "rivet": at > 1 and k > 0 and lane == "low" and dice.randf() < 0.5})
	return made

func second_bar() -> Dictionary: return {"now": hull, "most": HULL, "color": CAB_COLOR}

func beaten() -> bool: return armor <= 0 and hull <= 0

## One of its own loads has come home.
func _hurt_cab(at: Vector2) -> void:
	game.play_sound("slam")
	game.play_sound("drone_down")
	game.controls.rumble(0.2)
	if game.motion_enabled: game.shake = maxf(game.shake, 11)
	for burst in 4: game.burst(at + Vector2(0, -40 + burst * 26), 12, [CAB_COLOR, Color("e2e3da"), DANGER, Color.WHITE][burst])
	if hull > 0:
		hull -= 1
		# A block of its counterweight goes over the side.
		bolts.append({"pos": Vector2(game.x + distance + 90, game.FLOOR - 210), "vel": Vector2(game.SPEED + 120, -420), "weight": true})
	attacks.clear()
	_down_or("struck")

func _down_or(next: String) -> void:
	fallen = 0
	hoist = {} if beaten() else hoist
	set_mode("down" if beaten() else next)

## Lowers GANTRY's hook ahead of the runner: a grapple anchor with a deck and no gap.
func offer_hook() -> void:
	hook = {"x": game.x + HOOK_AHEAD, "y": HOOK_Y - HOOK_DROP, "used": false, "scored": false, "drill": true, "wallrun": false}
	game.grapple.anchors.append(hook)
	set_mode("offer")
	game.play_sound("phase")

## No pit under this one, and no deck behind it.
func begin_hoist() -> void:
	var ring := {"x": game.x + RING_AHEAD, "y": HOOK_Y, "used": false, "scored": false, "drill": true, "wallrun": false, "ring": true, "judged": true}
	game.grapple.anchors.append(ring)
	hoist = {"ring": ring, "x": ring.x + RING_TO_WALL, "lift": 1.0, "reeled": 0.0, "carried": false, "open": false, "panel": 0.0, "fall": 0.0, "hit": false, "left": -1.0}
	set_mode("hoist")
	game.play_sound("phase")

func wall_rect() -> Rect2: return Rect2(hoist.x - WALL.x / 2, game.FLOOR - WALL_GAP - WALL.y - WALL_LIFT * hoist.lift, WALL.x, WALL.y)

func _on_ring() -> bool: return game.grapple.active and is_same(game.grapple.anchor, hoist.ring)

## The foot of the wall breaks away: from here on there is a way under it.
func _open_wall() -> void:
	hoist.open = true
	game.play_sound("drone_down")
	game.burst(Vector2(hoist.x, game.FLOOR - WALL_GAP), 10, AMBER)

func _update_hoist(dt: float, body: Rect2) -> void:
	var ring: Dictionary = hoist.ring
	if hoist.open: hoist.panel += dt
	if hoist.reeled < 1:
		if hoist.x - game.x > WALL_SEEN: return
		# The empty ring goes up, so the wall comes down.
		hoist.reeled = minf(1, hoist.reeled + dt / 0.5)
		hoist.lift = 1 - hoist.reeled * hoist.reeled
		if hoist.reeled == 1: _wall_lands(4)
		return
	if hoist.carried:
		if game.x < hoist.x + WALL.x / 2 + 45: hoist.lift = move_toward(hoist.lift, 1, dt * 5)
		elif hoist.lift > 0:
			hoist.fall += dt
			hoist.lift = maxf(0, 1 - WALL_PULL * hoist.fall * hoist.fall / 2 / WALL_LIFT)
			if hoist.lift == 0:
				_wall_lands(9)
				hoist.left = 0.0
				if ring.get("let_go", "") != "timed":
					set_mode("walk")
					return
				# The wall is down, and what it pulled out of the beam goes to the cab.
				for spark in 3: game.burst(Vector2(hoist.x, HOIST_Y + spark * 30), 12, [AMBER, Color.WHITE, DANGER][spark])
				lash = Vector2(hoist.x, HOIST_Y)
				set_mode("lash")
		return
	if _on_ring():
		hoist.lift = move_toward(hoist.lift, clampf(inverse_lerp(-0.65, CARRY, game.grapple.angle), 0, 1), dt * 5)
		hoist.carried = game.grapple.angle >= CARRY
		return
	hoist.lift = move_toward(hoist.lift, 0, dt * 5)
	if hoist.reeled == 1 and not hoist.open and (ring.used or game.x > ring.x - GRAPPLE.MIN_APPROACH): _open_wall()
	if not hoist.hit and body.intersects(wall_rect()):
		hoist.hit = true
		hurt("HIT THE STEEL WALL")
	if game.x > hoist.x + 130:
		hoist.left = 0.0
		set_mode("walk")

func _wall_lands(shake: float) -> void:
	game.play_sound("land")
	if game.motion_enabled: game.shake = maxf(game.shake, shake)
	for side in [-1, 1]: game.burst(Vector2(hoist.x + side * 24, game.FLOOR - 4), 8, Color("9db4d6"))

func begin_swing(passes: Array) -> void:
	var at := 0.0
	var made := []
	for one in passes:
		var next: Dictionary = {"lane": one, "half": HALF, "hold": 0.0, "rivet": false} if one is String else one.duplicate()
		next.at = at + next.hold
		at = next.at + next.half
		made.append(next)
	swung = {"passes": made, "hit": [], "heard": 0, "haul": HAULS[stage()]}
	set_mode("swing")
	game.play_sound("phase")

## Seconds since it let go of the flat.
func swing_time() -> float: return maxf(0, mode_time - swung.haul)
## The pass at that time. While it is held back, the one to come.
func pass_at(t: float) -> int:
	var k := 0
	while k + 1 < swung.passes.size() and t >= swung.passes[k].at + swung.passes[k].half: k += 1
	return k
func held() -> bool: return mode_time >= swung.haul and swing_time() < swung.passes[pass_at(swing_time())].at
## The next pass that has not come through yet: {lane, wait}, or {}.
func next_pass() -> Dictionary:
	if mode != "swing": return {}
	for one in swung.passes:
		var wait: float = swung.haul + one.at + one.half / 2 - mode_time
		if wait > -0.16: return {"lane": one.lane, "wait": wait}
	return {}

func swing_angle(t: float) -> float:
	var k := pass_at(t)
	var one: Dictionary = swung.passes[k]
	var side := 1.0 if (swung.passes.size() - k) % 2 == 0 else -1.0
	var angle := WIDE * side * cos(PI * clampf((t - one.at) / one.half, 0, 1))
	return angle * SPENT if k == swung.passes.size() - 1 and angle > 0 and not swung.hit.is_empty() else angle

## The middle of the flat on the screen, t seconds after it was let go.
func flat_at(t: float) -> Vector2:
	var k := pass_at(t)
	var one: Dictionary = swung.passes[k]
	var long := func(at: int) -> float: return CABLE - (REELED if swung.passes[at].lane == "high" else 0.0)
	var cable: float = lerpf(long.call(maxi(0, k - 1)), long.call(k), smoothstep(0.0, one.hold + one.half * 0.3, t - one.at + one.hold))
	return Vector2(game.view_x, 0) + PIVOT + Vector2(sin(swing_angle(t)), cos(swing_angle(t))) * cable

func flat_rect() -> Rect2:
	var at := flat_at(swing_time()) + Vector2(game.x - game.view_x, 0)
	return Rect2(at + HITS.position, HITS.size)

func _update_swing(body: Rect2) -> void:
	if mode_time < swung.haul: return
	var t := swing_time()
	var k := pass_at(t)
	var one: Dictionary = swung.passes[k]
	if k > swung.heard and t >= one.at:
		swung.heard = k
		game.play_sound("jump")  # On its way back
	var wait: float = one.at + one.half / 2 - t
	for next in swung.passes:
		var coming: float = next.at + next.half / 2 - t
		if not next.rivet or coming > BLOCK_AHEAD: continue
		# Down where the runner will be when the flat is: one jump for both.
		next.rivet = false
		if swung.hit.is_empty(): drop_snare(game.x + game.SPEED * coming - 24)
	if t >= one.at and k not in swung.hit and body.intersects(flat_rect()):
		swung.hit.append(k)
		game.burst(flat_at(t) + Vector2(game.x - game.view_x, 0), 12, Color("e2e3da"))
		hurt("HIT BY A WHOLE FLAT")
	if k < swung.passes.size() - 1 or wait > 0: return
	if swing_angle(t) >= CAB: _crash()
	elif t >= one.at + one.half: _fall_short()

## Back in its own cab.
func _crash() -> void:
	var at := flat_at(swing_time()) + Vector2(game.x - game.view_x, 0)
	for cell in 3: rubble.append({"pos": at + Vector2((cell - 1) * 34, 0), "vel": Vector2(-150 + cell * 170 + game.SPEED * 0.7, -330 + cell * 60), "cell": cell, "t": 0.0})
	swung = {}
	_hurt_cab(at + Vector2(50, 0))

## It has hit somebody and has no force left. GANTRY lets go of it.
func _fall_short() -> void:
	rubble.append({"pos": flat_at(swing_time()) + Vector2(game.x - game.view_x, 0), "vel": Vector2(game.SPEED + 60, -40), "cell": -1, "t": 0.0})
	swung = {}
	game.play_sound("land")
	set_mode("spent")

func _start(next: Array) -> void:
	var move: String = next[1]
	match move:
		"rivet", "rivet-low":
			block = {"x": game.x + SNARE_AHEAD, "low": move == "rivet-low"}
			drop_snare(block.x)
			set_mode("drop")
		"hoist": begin_hoist()
		"swing": begin_swing(next[2])
		"feint-high", "feint-low":
			attack = move.trim_prefix("feint-")
			wary = true
			set_mode("feint")
		_: _warn(move)

func _warn(lane: String) -> void:
	attack = lane
	wind = maxf(WARNINGS[stage()], AFTER_FEINT if wary else 0.0)
	wary = false
	set_mode("warn")

func update_boss(dt: float, body: Rect2) -> void:
	if not hoist.is_empty() and hoist.left >= 0:
		hoist.left += dt
		if hoist.x < game.x - 500: hoist = {}
	for bolt in bolts:
		bolt.vel.y += 1500 * dt
		bolt.pos += bolt.vel * dt
	bolts = bolts.filter(func(bolt: Dictionary) -> bool: return bolt.pos.y < 900)
	for part in rubble:
		part.t += dt
		part.vel.y += 1300 * dt
		part.pos += part.vel * dt
	rubble = rubble.filter(func(part: Dictionary) -> bool: return part.pos.y < 900)
	var want := REST - 22.0 * stage()
	match mode:
		"walk":
			if game.x < fight_from: pass
			elif not attacks.is_empty():
				if mode_time >= attacks[0][0]: _start(attacks.pop_front())
			elif armor > 0: offer_hook()
			else: _plan(game.x + 160)
		"drop":
			# Seconds until the runner is at the block.
			var ahead: float = (block.x + 24 - game.x) / game.SPEED
			var warned: float = WARNINGS[stage()]
			if block.low:
				if ahead <= warned + 0.12: _warn("low")
			elif ahead <= warned - 0.75: set_mode("walk")  # Down from the jump before the next one
		"feint":
			want += 25
			if mode_time >= FEINT: set_mode("walk")
		"warn":
			want += 25
			if mode_time >= wind:
				set_mode("strike")
				game.play_sound("land" if attack == "low" else "jump")
				if attack == "low" and game.motion_enabled: game.shake = 6
		"strike":
			want -= 70
			if mode_time < STRIKE and body.intersects(lane_rect(attack)): hurt("HIT BY THE BOOM" if attack == "high" else "KNOCKED DOWN BY THE STOMP")
			if mode_time > STRIKE + RECOVER: set_mode("walk")
		"hoist":
			want = 800.0
			_update_hoist(dt, body)
		"swing":
			# Close enough to reach the runner. It steps back from its own load, but not the last time.
			var final: Dictionary = swung.passes[-1]
			want = 391.0 if swung.hit.is_empty() and swing_time() > final.at + final.half * 0.4 else 445.0
			_update_swing(body)
		"lash":
			want = 640.0
			if mode_time > LASH: _hurt_cab(Vector2(game.x + distance - 40, game.FLOOR - 200))
		"struck":
			want = 520.0
			if mode_time > STRUCK: set_mode("walk")
		"spent":
			if mode_time > 0.5: set_mode("walk")
		"offer":
			want = 800.0
			hook.y = HOOK_Y - HOOK_DROP * pow(1.0 - clampf(mode_time / HOOK_TIME, 0, 1), 2)
			if hook.scored: _pull_bolt()
			elif game.x > hook.x + GRAPPLE.DECK_END + 40:
				set_mode("walk")
				_plan(game.x + 200)
		"stagger":
			want = 700.0
			if mode_time > 1.2: set_mode("walk")
		"down":
			# It slides on over the deck and comes to rest.
			want = 780.0 if mode_time < 0.8 else lerpf(780, 500, smoothstep(0.8, 2.9, mode_time))
			_fall_apart()
			if mode_time > DOWN_TIME:
				win()
				return
	distance = lerpf(distance, want, minf(1, dt * (12.0 if mode == "strike" else 4.0)))

## What gives way on the way down, one after another.
func _fall_apart() -> void:
	const BEATS := [0.35, 0.85, KNEEL + 0.3, KNEEL + 0.65, EDGE_GOES, 3.3]
	if fallen >= BEATS.size() or mode_time < BEATS[fallen]: return
	var at := Vector2(game.x + distance, game.FLOOR)
	if fallen in [0, 2]:
		# The bolts of the chassis go, and what is left of the counterweight.
		for i in 3: bolts.append({"pos": at + Vector2(-60 + i * 50, -120), "vel": Vector2(game.SPEED * 0.6 - 160 + i * 130, -380 - (i % 2) * 120)})
	if fallen == 1: bolts.append({"pos": at + Vector2(90, -170), "vel": Vector2(game.SPEED, -260), "weight": true})
	if game.motion_enabled: game.shake = maxf(game.shake, [5, 10, 6, 12, 10, 4][fallen])
	game.play_sound(["ricochet", "slam", "drone_down", "slam", "drone_down", "boom"][fallen])
	if fallen < 5: for side in [-110, -30, 50, 120]: game.burst(at + Vector2(side, -8), 7, [AMBER, Color("9db4d6"), AMBER, Color("9db4d6"), Color("9db4d6")][fallen])
	fallen += 1

## How far the bolt is out: held by the cable, half out after a good release, and back in
## if the runner then misses the deck.
func strain() -> float:
	if mode != "offer" or hook.is_empty(): return 0.0
	if game.grapple.active and is_same(game.grapple.anchor, hook):
		return 0.5 * clampf(inverse_lerp(-0.65, GRAPPLE.RELEASE_ANGLE, game.grapple.angle), 0, 1)
	if hook.get("let_go", "") != "timed": return 0.0
	if game.grapple.released: return 1.0
	return 0.0

## The boom hangs lower at the plate with every bolt that is gone.
func sag() -> float: return [0.0, 14.0, 34.0, 60.0][clampi(boss_armor - armor, 0, 3)]

func wear() -> int: return clampi(HULL - hull, 0, 2)

## Tip, plate and foot of the boom on the screen while the hook is out.
func boom(camera: float) -> Array:
	var corner := Vector2(game.x + distance - camera, game.FLOOR - CELL.y / 2 + 3) - CELL / 2
	var tip := Vector2(hook.x - camera, hook.y - 92)
	var foot: Vector2 = corner + _tip(holds())
	var pull := strain()
	var shake: float = sin(game.clock * 70) * 3 * pull if game.motion_enabled else 0.0
	return [tip, tip.lerp(foot, PLATE_AT) + Vector2(0, sag() + pull * 16 + shake), foot]

## The move and the frame it stands in while something hangs on its boom.
func holds() -> Array:
	if mode == "swing":
		if mode_time < swung.haul: return ["haul", mini(3, int(mode_time / swung.haul * 4))]
		return ["haul", 4 + clampi(int((1 - swing_angle(swing_time()) / WIDE) * 2), 0, 3)]
	if mode == "offer" and strain() > 0 and strain() < 1: return ["strain", int(game.clock * 14) % 2 if game.motion_enabled else 0]
	return ["haul", 3]
func _tip(pose: Array) -> Vector2: return BOOMS.struck[6 + pose[1]].end if pose[0] == "strain" else BOOMS[pose[0]][pose[1]].end

func bolt_place(plate: Vector2, index: int) -> Vector2: return plate + Vector2((index - 1.5) * BOLT_GAP, 0)

func _pull_bolt() -> void:
	var camera: float = game.x - game.view_x
	var shape := boom(camera)
	torn = {"from": shape[0] + Vector2(camera, 0), "to": shape[1] + Vector2(camera, 0), "since": game.clock}
	var at := bolt_place(shape[1], boss_armor - armor) + Vector2(camera, 0)
	break_armor(at)
	# One bolt for one landing. The last one takes the plate with it.
	bolts.append({"pos": at, "vel": Vector2(300, -520), "big": true})
	if armor == 0:
		for i in 4: bolts.append({"pos": at + Vector2(-60 + i * 26, 0), "vel": Vector2(200 + i * 70, -360 - (i % 3) * 110)})
	_down_or("stagger")
	if mode == "stagger": _plan(hook.x + GRAPPLE.DECK_END + 200)

func boss_hint() -> String:
	match mode:
		"warn", "strike": return slide_words() if attack == "high" else "Press {jump} to jump the stomp."
		"feint": return "It is only pretending. The real one comes next."
		"swing":
			var next := next_pass()
			if next.is_empty(): return "It swung too far."
			return "If the flat never touches you, it comes home into GANTRY's cab. " + (slide_words() if next.lane == "high" else "Press {jump} to jump it.")
		"lash", "struck": return "Hit by its own load."
		"spent": return "It hit you and lost its force. Stay clear of the next one."
		"drop": return "Falling steel. Press {jump} to jump it."
		"hoist":
			if hoist.open: return slide_words()
			if _on_ring(): return "Let go of {grapple} now." if game.grapple.can_release else "Let go when the ring lights up."
			return "Keep running." if hoist.carried else "The ring and the wall hang on one cable. Hold {grapple} at the ring."
		"offer": return "Let go when the ring lights up." if hook.used else "Hold {grapple} near its hook. Let go when the ring lights up."
		"down": return "Keep running."
	if armor <= 0: return "The bolts are out. Now its own loads have to finish the cab."
	if hull <= 0: return "The cab is done for. Wait for its hook."
	return "The bolts come out on its hook. The cab breaks under its own loads."

# --- Drawing -------------------------------------------------------------

func draw_back(camera: float) -> void:
	super(camera)
	if in_boss() and mode == "down" and mode_time >= EDGE_GOES: _draw_over_the_edge(camera)
	if section != 2 or game.x < GLIMPSE.x or game.x > GLIMPSE.y or game.state == "story_scene": return
	# GANTRY among the other cranes, lamps blinking, half sunk in cloud.
	var at := inverse_lerp(GLIMPSE.x, GLIMPSE.y, game.x)
	var lit: bool = not game.motion_enabled or int(game.clock * 5) % 4 != 0
	draw_cell(GANTRY_SHEET, CELL, 0, 0, Vector2(lerpf(1470, -190, at), 246), Color("52688c") if lit else Color("2c3d5a"))
	var offset := fposmod(camera * 0.32, 1280.0)
	var tint := Color.WHITE.lerp(late_tint, clampf(game.x / sections[-1], 0, 1) * 0.6)
	for copy in 2: game.draw_texture_rect(sprites.near, Rect2(roundf(copy * 1280.0 - offset), 0, 1280, 540), false, tint)

## The far edge of the deck breaks off under it. Behind the deck, so it goes out of sight.
func _draw_over_the_edge(camera: float) -> void:
	var t := mode_time - EDGE_GOES
	var at := Vector2(game.x + distance - camera, game.FLOOR - CELL.y / 2 + 3)
	for i in 5:
		var wide := 40.0 + i % 2 * 24
		game.draw_set_transform((Vector2(at.x - 150 + i * 72, game.FLOOR + 6) + Vector2((i - 2) * 30 * t, (420 + i % 3 * 90) * t * t)).round(), roundf((i - 2) * t * 6) * PI / 24)
		game.draw_texture_rect_region(sprites.roof, Rect2(-wide / 2, -9, wide, 18), Rect2(0, 0, wide, 18))
	game.draw_set_transform((at + Vector2(30 * t, 560 * t * t)).round(), roundf(t * 9) * PI / 60)
	draw_cell(GANTRY_SHEET, CELL, MOVES.wreck[0], 7, Vector2.ZERO, Color("8d9ab4"))
	game.draw_set_transform(Vector2.ZERO)

func draw_ledge(px: float, platform: Rect2) -> void:
	if not in_boss() or hook.is_empty() or absf(platform.position.x - hook.x - GRAPPLE.DECK_START) > 1:
		super(px, platform)
		return
	# The deck GANTRY lowers with its hook hangs from cables.
	var y: float = platform.position.y + hook.y - HOOK_Y
	for side in [14.0, platform.size.x - 16]:
		game.draw_line(Vector2(px + side, y), Vector2(px + platform.size.x / 2, y - 420), Color("070b14"), 4)
		game.draw_line(Vector2(px + side, y), Vector2(px + platform.size.x / 2, y - 420), Color("7089a0"), 2)
	var at := 0.0
	while at < platform.size.x:
		var wide := minf(96, platform.size.x - at)
		game.draw_texture_rect_region(sprites.roof, Rect2(px + at, y, wide, 18), Rect2(0, 0, wide, 18))
		at += wide

## A length of telescopic boom between two screen positions.
func draw_jib(from: Vector2, to: Vector2) -> void:
	var length := from.distance_to(to)
	if length < 4: return
	var along := (to - from) / length
	var side := along.orthogonal() * JIB / 2
	if side.y > 0: side = -side
	var at := 0.0
	while at < length:
		var wide := minf(64, length - at)
		var a := from + along * at
		var b := from + along * (at + wide)
		game.draw_polygon(PackedVector2Array([a + side, b + side, b - side, a - side]), PackedColorArray([Color.WHITE]), PackedVector2Array([Vector2(0, 0), Vector2(wide / 64, 0), Vector2(wide / 64, 1), Vector2(0, 1)]), sprites.jib)
		at += wide

func _sprite(move: String, frame: float, pos: Vector2, tint: Color) -> void:
	var row: Array = MOVES[move]
	var cell: int = int(frame) % int(row[1]) + (row[2] if row.size() > 2 else 0)
	var from: int = 5 if move == "stagger" else row[0]
	draw_cell(GANTRY_SHEET, CELL, from + (SET * wear() if from < SET else 0), cell, pos, tint)
	if mode != "offer" and BOOMS.has("struck" if move == "strain" else move): _draw_joint((pos - CELL / 2).round(), BOOMS["struck" if move == "strain" else move][cell])

## The plate with the four bolts near the end of the boom. It hangs by a corner when all are out.
func _draw_joint(corner: Vector2, line: Rect2) -> void:
	var lean: float = (-line.size).angle()
	var loose := armor <= 0
	if loose: lean += 0.9 + (sin(game.clock * 5) * 0.12 if game.motion_enabled else 0.0)
	game.draw_set_transform((corner + line.position + line.size * 0.8).round(), lean)
	var from := Vector2(-4 if loose else -30, -11)
	game.draw_rect(Rect2(from, Vector2(60, 22)), Color("0b1220"))
	game.draw_rect(Rect2(from + Vector2(2, 2), Vector2(56, 18)), Color("40587a"))
	game.draw_rect(Rect2(from + Vector2(2, 2), Vector2(56, 3)), Color("7d9cc0"))
	for i in boss_armor:
		var at := from + Vector2(9 + i * 14, 11)
		game.draw_rect(Rect2(at - Vector2(5, 5), Vector2(10, 10)), Color("0b1220"))
		if i >= boss_armor - armor: game.draw_rect(Rect2(at - Vector2(3, 3), Vector2(7, 7)), Color.WHITE if game.controls.contrast else AMBER)
	game.draw_set_transform(Vector2.ZERO)

## A steel plate over the joint in the boom, and what still holds it.
func _draw_plate(at: Vector2) -> void:
	at = at.round()
	var wide := BOLT_GAP * 4 + 12
	game.draw_rect(Rect2(at - Vector2(wide / 2, 19), Vector2(wide, 38)), Color("0b1220"))
	game.draw_rect(Rect2(at - Vector2(wide / 2 - 3, 16), Vector2(wide - 6, 32)), Color("40587a"))
	game.draw_rect(Rect2(at - Vector2(wide / 2 - 3, 16), Vector2(wide - 6, 4)), Color("7d9cc0"))
	var next: int = boss_armor - armor
	for i in boss_armor:
		var place := bolt_place(at, i).round()
		game.draw_rect(Rect2(place - Vector2(8, 8), Vector2(16, 16)), Color("0b1220"))
		if i < next: continue
		var out := strain() if i == next else 0.0
		if i == next and out >= 1:
			# The seam opens where it is coming out.
			game.draw_rect(Rect2(place + Vector2(-11, -21), Vector2(22, 42)), Color("fff2c4"))
			game.draw_rect(Rect2(place + Vector2(-7, -19), Vector2(14, 38)), Color("0b1220"))
		_draw_bolt(place - Vector2(0, roundf(out * 15)), out, (Color.WHITE if game.controls.contrast else AMBER) if i == next else Color("a9bdd6"))

func _draw_bolt(at: Vector2, out: float, tint: Color) -> void:
	at = at.round()
	if out > 0: game.draw_rect(Rect2(at + Vector2(-3, 4), Vector2(6, 4 + roundf(out * 15))), Color("d9e6f5"))
	var turn: bool = int(out * 8) % 2 == 1
	game.draw_rect(Rect2(at - Vector2(9, 9), Vector2(18, 18)), Color("0b1220"))
	game.draw_rect(Rect2(at - (Vector2(7, 4) if turn else Vector2(4, 7)), Vector2(14, 8) if turn else Vector2(8, 14)), tint)
	game.draw_rect(Rect2(at - (Vector2(4, 7) if turn else Vector2(7, 4)), Vector2(8, 14) if turn else Vector2(14, 8)), tint)
	game.draw_rect(Rect2(at - Vector2(2, 2), Vector2(4, 4)), Color("0b1220"))

## The front of the boom comes off, drops, and stays where it fell.
func _draw_torn(camera: float) -> void:
	if torn.is_empty(): return
	if torn.to.x < camera - 40: return
	var t: float = game.clock - torn.since if game.motion_enabled else 9.0
	var ground: float = game.FLOOR - JIB / 2
	draw_jib(Vector2(torn.to.x - camera, minf(ground, torn.to.y + 900 * t * t)), Vector2(torn.from.x - camera, minf(ground, torn.from.y + 1200 * t * t)))

## The cable, dark with light strands that run along it as it moves.
func _draw_cable(from: Vector2, to: Vector2, run: float) -> void:
	var length := from.distance_to(to)
	if length < 2: return
	var along := (to - from) / length
	game.draw_line(from, to, Color("070b14"), 7)
	game.draw_line(from, to, Color("7089a0"), 3)
	var at := fposmod(run, 24.0)
	while at < length:
		game.draw_line(from + along * at, from + along * minf(length, at + 9), Color.WHITE if game.controls.contrast else Color("ffd95c"), 3)
		at += 24

func _draw_hoist(camera: float) -> void:
	if hoist.is_empty(): return
	var ring: Dictionary = hoist.ring
	var beaten: bool = hoist.left >= 0 and hoist.carried and ring.get("let_go", "") == "timed"
	var gone: float = maxf(0, hoist.left) if game.motion_enabled else (9.0 if hoist.left >= 0 else 0.0)
	# Afterwards the beam comes down with a crash, or GANTRY takes it back up.
	var y := HOIST_Y + (minf(game.FLOOR - JIB / 2 - HOIST_Y, 1100 * gone * gone) if beaten else -700 * gone * gone)
	var a := Vector2(ring.x - camera, y)
	var b := Vector2(hoist.x - camera, y)
	var wall := wall_rect()
	wall.position.x -= camera
	var low: float = RING_DROP * (1 - hoist.reeled) - 340 * pow(1 - clampf(mode_time / 0.4, 0, 1), 2) if mode == "hoist" and game.motion_enabled else 0.0
	var eye := Vector2(a.x, ring.y + low)
	var run: float = hoist.lift * WALL_LIFT
	if not beaten and hoist.left < 0 or gone == 0:
		_draw_cable(eye - Vector2(0, 38), a, -run)
		_draw_cable(a - Vector2(0, 18), b - Vector2(0, 18), -run)
		_draw_cable(b, Vector2(b.x, wall.position.y + 6), -run)
	draw_jib(a - Vector2(46, 0), b + Vector2(46, 0))
	for at in [a, b]:
		game.draw_set_transform((at as Vector2).round(), roundf(run / 18 / (PI / 12)) * PI / 12)
		game.draw_texture(sprites.pulley, Vector2(-20, -20))
		game.draw_set_transform(Vector2.ZERO)
	if hoist.left < 0 or not beaten: game.draw_texture(sprites.hoist_ring, (eye - Vector2(26, 38 + 700 * gone * gone)).round())
	if not ring.used and hoist.reeled >= 1 and ring.x > game.x:
		var beat: float = fposmod(game.clock * 1.6, 1) if game.motion_enabled else 0.4
		game.draw_arc(eye, 26 + 16 * beat, 0, TAU, 24, Color(Color.WHITE if game.controls.contrast else AMBER, 1 - beat * 0.8), 3)
	if game.controls.contrast and not hoist.hit and not hoist.carried: game.draw_rect(wall.grow(5), Color.WHITE)
	var tint := Color("6d6480") if hoist.hit else Color.WHITE
	game.draw_texture(sprites.hoist_wall, Vector2(roundf(wall.position.x) - 4, roundf(wall.position.y)), tint)
	if not hoist.open: game.draw_texture(sprites.hoist_panel, Vector2(roundf(wall.position.x) - 4, roundf(wall.end.y)), tint)
	elif hoist.panel < 0.6 and game.motion_enabled:
		# Off its catches and away over the edge.
		var t: float = hoist.panel
		game.draw_set_transform(Vector2(b.x + 150 * t, wall.end.y + 19 - 260 * t + 900 * t * t).round(), t * 5)
		game.draw_texture(sprites.hoist_panel, Vector2(-24, -19), Color(1, 1, 1, 1 - t / 0.6))
		game.draw_set_transform(Vector2.ZERO)
	if hoist.open and not hoist.hit and hoist.x > game.x: game.markers.chevron(Vector2(b.x, game.FLOOR - 14), Vector2.DOWN, AMBER)

## The flat on its four slings, where it is going, and what to do about it.
func _draw_flat(foot: Vector2) -> void:
	if swung.is_empty(): return
	var out := smoothstep(0.0, 0.55, mode_time / swung.haul)
	var pivot := foot.lerp(Vector2(game.view_x, 0) + PIVOT, out)
	draw_jib(foot, pivot)
	var t := swing_time()
	var at := flat_at(t)
	var lean := swing_angle(t)
	if mode_time < swung.haul:
		# Up from behind the deck and back, as far as it goes. High over the runner, if it starts behind.
		var up := smoothstep(0.1, 0.95, mode_time / swung.haul)
		var from := Vector2(foot.x + 40, foot.y + 330)
		if lean < 0: at = from.lerp(Vector2(foot.x + 20, 60), up).lerp(Vector2(foot.x + 20, 60).lerp(at, up), up)
		else: at = from.lerp(at, up)
		lean *= up
	var next := next_pass()
	var stopped := held()
	if not next.is_empty() and next.wait > 0:
		if not stopped: for k in 9:
			# The way it is about to go.
			var dot := flat_at(maxf(0, t + 0.1 + k * 0.085 if mode_time >= swung.haul else k * 0.085)) + Vector2(0, FLAT.y / 2 - 6 if next.lane == "high" else -FLAT.y / 2 + 6)
			game.draw_rect(Rect2(dot.round() - Vector2(3, 3), Vector2(6, 6)), Color(Color.WHITE if game.controls.contrast else DANGER, (0.9 - k * 0.08) * minf(1, mode_time / swung.haul)))
		if next.wait < 1.0: draw_lane(next.lane, game.x - game.view_x, -230, 230, 1 - next.wait)
	var turn := roundf(-lean / (PI / 45)) * PI / 45
	var block := at - Vector2(sin(lean), cos(lean)) * (FLAT.y / 2 + 34)
	_draw_cable(pivot, block, mode_time * (90 if mode_time < swung.haul else 0))
	game.draw_set_transform(at.round(), turn)
	for corner in [-62.0, -26.0, 26.0, 62.0]:
		game.draw_line(Vector2(0, -FLAT.y / 2 - 30), Vector2(corner, -FLAT.y / 2 + 3), Color("070b14"), 4)
		game.draw_line(Vector2(0, -FLAT.y / 2 - 30), Vector2(corner, -FLAT.y / 2 + 3), Color("aec4d0"), 2)
	game.draw_rect(Rect2(-13, -FLAT.y / 2 - 46, 26, 18), Color("0b1220"))
	# Its brake is on: held back.
	game.draw_rect(Rect2(-11, -FLAT.y / 2 - 44, 22, 14), (Color.WHITE if game.controls.contrast else DANGER) if stopped else Color("ecb524"))
	game.draw_rect(Rect2(-11, -FLAT.y / 2 - 38, 22, 3), Color("0b1220"))
	if game.controls.contrast: game.draw_rect(Rect2(-FLAT / 2, FLAT).grow(5), Color.WHITE)
	game.draw_texture(sprites.flat, -FLAT / 2, Color.WHITE if swung.hit.is_empty() else Color("8f8a9c"))
	game.draw_set_transform(Vector2.ZERO)
	if next.is_empty(): return
	if next.lane == "low": game.markers.chevron(at + Vector2(0, -FLAT.y / 2 - 60 if absf(lean) > 0.4 else -FLAT.y / 2 - 14), Vector2.UP, AMBER)
	else: game.markers.chevron(at + Vector2(0, FLAT.y / 2 + 18), Vector2.DOWN, AMBER)

func _draw_rubble(camera: float) -> void:
	for part in rubble:
		game.draw_set_transform((part.pos - Vector2(camera, 0)).round(), roundf(part.t * (part.cell - 1.4 if part.cell >= 0 else 0.5) * 14) * PI / 16)
		if part.cell < 0: game.draw_texture(sprites.flat, -FLAT / 2, Color("8f8a9c"))
		else: game.draw_texture_rect_region(sprites.flat_wreck, Rect2(-FLAT / 2 - Vector2((part.cell - 1) * 40, 0), FLAT), Rect2(part.cell * FLAT.x, 0, FLAT.x, FLAT.y))
		game.draw_set_transform(Vector2.ZERO)

func draw_boss(camera: float) -> void:
	if not in_boss() or mode == "away": return
	var pos := Vector2(game.x + distance - camera, game.FLOOR - CELL.y / 2 + 3)
	var corner := pos - CELL / 2
	var beat: float = game.clock * 10 if game.motion_enabled else 0.0
	var tint := Color.WHITE.lerp(Color("ffb09a"), stage() / 3.0 * 0.3)
	match mode:
		"walk": _sprite("walk", beat, pos, tint)
		"drop": _sprite("slam", clampf(mode_time / 0.6, 0, 0.99) * 8, pos, tint)
		"feint":
			# Half raised, and let down again. No tremor, and only a thin pale line for its lane.
			_sprite("sweep" if attack == "high" else "slam", sin(mode_time / FEINT * PI) * 2.4, pos, tint)
			var y: float = lane_rect(attack).get_center().y
			for i in range(int(game.view_x) - 70, int(pos.x) - 125, 48): game.draw_line(Vector2(i, y), Vector2(i + 8, y), Color(0.75, 0.85, 1, 0.5), 2)
		"warn":
			# Raised, then held there, trembling.
			var part := clampf(mode_time / wind, 0, 1)
			if game.motion_enabled and part > 0.6: pos.x += float(posmod(int(game.clock * 40), 2)) * 2
			_sprite("sweep" if attack == "high" else "slam", minf(3, part * 6), pos, tint)
			draw_lane(attack, camera, -80, pos.x + camera - game.x - 125, part)
		"strike":
			var out := clampf(mode_time / 0.07, 0, 1) * clampf((STRIKE + RECOVER - mode_time) / RECOVER, 0, 1)
			if attack == "high":
				var frame := 4 if mode_time < 0.03 else (5 if mode_time < STRIKE else (6 if mode_time < STRIKE + RECOVER * 0.6 else 7))
				if frame in [5, 6]:
					var from: Vector2 = corner + BOOMS.sweep[frame].end
					var y: float = lane_rect("high").get_center().y - 2
					var end := Vector2(lerpf(from.x, 250, out), y)
					draw_jib(Vector2(from.x + 8, y), end)
					if game.controls.contrast: game.draw_rect(Rect2(end.x - 30, y - 34, 40, 68), Color.WHITE)
					game.draw_texture(sprites.ram, Vector2(end.x - 26, y - 30).round())
					if out > 0.9: for streak in 5: game.draw_rect(Rect2(end.x + 20 + streak * 44, y - 26 + streak % 3 * 24, 60, 2), Color(1, 1, 1, 0.35))
				_sprite("sweep", frame, pos, tint)
			else:
				_sprite("slam", 4 if mode_time < 0.03 else (5 if mode_time < STRIKE else (6 if mode_time < STRIKE + 0.08 else 7)), pos, tint)
				var from := corner.x + 80
				for i in int((from - 270) / 48):
					var rise := clampf(out * 1.4 - i * 0.05, 0, 1) * 26.0
					if rise > 1: game.draw_texture_rect_region(sprites.shock, Rect2(from - 48 * (i + 1), game.FLOOR - rise, 48, rise), Rect2(0, 0, 48, rise), Color.WHITE)
		"swing":
			var pose := holds()
			_sprite(pose[0], pose[1], pos, tint)
			_draw_flat(corner + _tip(pose))
		"struck":
			if game.motion_enabled: pos.x += roundf(sin(mode_time * 55) * 5 * maxf(0, 1 - mode_time * 1.6))
			_sprite("struck", clampf(mode_time / STRUCK, 0, 0.99) * 6, pos, Color(1.7, 1.5, 1.4).lerp(tint, clampf(mode_time / 0.2, 0, 1)))
		"spent": _sprite("haul", 3 - mini(3, int(mode_time / 0.5 * 4)), pos, tint)
		"lash":
			_sprite("haul", 7, pos, tint)
			var from := Vector2(lash.x - camera, lash.y)
			var at := from.lerp(pos + Vector2(-40, -40), clampf(mode_time / LASH, 0, 1))
			_draw_cable(from, at, 0)
			game.draw_texture(sprites.pulley, (at - Vector2(20, 20)).round())
		"hoist":
			_sprite("haul", 3, pos, tint)
			var root: Vector2 = corner + _tip(["haul", 3])
			draw_jib(root, Vector2(clampf(root.x - 60, hoist.ring.x - camera, hoist.x - camera), HOIST_Y))
		"offer":
			var pose := holds()
			_sprite(pose[0], pose[1], pos, tint)
			var shape := boom(camera)
			draw_jib(shape[2], shape[1])
			draw_jib(shape[1], shape[0])
			_draw_plate(shape[1])
			if not hook.used: game.markers.target(Vector2(hook.x - camera, hook.y))
		"stagger": _sprite("stagger", clampf(mode_time / 1.2, 0, 0.99) * 8, pos, tint)
		"down":
			# Down on its knees, then the mast and the cab, then a last look, and the deck lets go of it.
			if game.motion_enabled and mode_time < KNEEL + CRUMPLE: pos.x += roundf(sin(game.clock * 45) * 2)
			var part := (mode_time - KNEEL) / CRUMPLE
			if part < 0: _sprite("fall", mode_time / KNEEL * 7.99, pos, Color(1.6, 1.5, 1.4).lerp(Color.WHITE, clampf(mode_time / 0.2, 0, 1)))
			elif mode_time < EDGE_GOES: _sprite("wreck", minf(1, part) * 7.99, pos, Color.WHITE.lerp(Color("8d9ab4"), clampf(part - 0.4, 0, 1)))
			if mode_time > 0.8 and mode_time < EDGE_GOES and int(mode_time * 30) % 3 == 0:
				# Sliding on its knees.
				for foot in [-120, 90]: spray({"pos": Vector2(pos.x + camera + foot, game.FLOOR - 4), "vel": Vector2(-140, -120 - posmod(int(mode_time * 90), 90)), "life": 0.4, "color": AMBER})
	_draw_hoist(camera)
	_draw_torn(camera)
	_draw_rubble(camera)
	for bolt in bolts:
		var at := Vector2(bolt.pos.x - camera, bolt.pos.y)
		if bolt.get("weight", false):
			game.draw_rect(Rect2((at - Vector2(9, 24)).round(), Vector2(18, 48)), Color("0b111d"))
			game.draw_rect(Rect2((at - Vector2(7, 22)).round(), Vector2(14, 44)), Color("455c74"))
			game.draw_rect(Rect2((at - Vector2(7, 22)).round(), Vector2(14, 3)), Color("7089a0"))
		elif bolt.get("big", false): _draw_bolt(at, 0, Color.WHITE if game.controls.contrast else AMBER)
		else: game.draw_texture(sprites.parcel, at)
	if mode == "down" and mode_time >= EDGE_GOES: return
	# Smoke out of a hit cab, sparks out of a loose boom.
	var beat_at := int(game.clock * 20)
	if hull <= 1 and beat_at % (3 if hull == 0 else 6) == 0: spray({"pos": Vector2(pos.x + camera + 24, pos.y - 74), "vel": Vector2(30, -70 - beat_at % 4 * 12), "life": 0.7, "color": Color("5a6b80") if beat_at % 2 or hull > 0 else DANGER})
	if armor <= 2 and beat_at % 7 == 0: spray({"pos": Vector2(pos.x + camera + 6, pos.y - 76), "vel": Vector2(-60, -60), "life": 0.5, "color": AMBER})
