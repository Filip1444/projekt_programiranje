extends "res://global/district.gd"
## District two: the Span. Tether has a long cable and no gun, so GANTRY is
## beaten by swinging on its own hook until the bolts come out.

const GANTRY_SHEET := preload("res://chapter_1/assets/bosses/gantry.png")
const GRAPPLE := preload("res://global/grapple.gd")
const CELL := Vector2(320, 288)
const MOVES := {"walk": [0, 6], "slam": [1, 4], "sweep": [2, 4], "stagger": [3, 4], "fall": [4, 2]}
## Where the boom ends in the sheet's cells: raised, and swung down to the deck.
const TIP_UP := Vector2(50, 6)
const TIP_LOW := Vector2(75, 214)
const JIB := 30.0
const WARNING := 0.9
const STRIKE := 0.24
const RECOVER := 0.16
const REST := 620.0
const LEAD_IN := 800.0
## The hook is lowered this far ahead, from this far above its place.
const HOOK_AHEAD := 700.0
const HOOK_Y := 185.0
const HOOK_DROP := 330.0
const HOOK_TIME := 0.6
const DOWN_TIME := 3.0

const CHAPTER := {
	"id": "span", "district": 1, "title": "THE SPAN", "runner": "tether", "play": "district", "script": "res://chapter_1/districts/span.gd",
	"boss": {"id": "gantry", "name": "GANTRY", "color": Color("ffc94a"), "sheet": "res://chapter_1/assets/bosses/gantry.png", "cell": Vector2(320, 288), "faces_left": true},
	"collected": "NAMES FOUND",
	"objective": "Cross the unfinished Span and pull GANTRY's bolts.",
	"edge": "LONG CABLE  /  The hook catches anchors from further away.", "kit": [], "perks": ["cable"],
	"before": [
		["tether", "Clean handover. Nobody on your tail. Go home, Vesper. Eat something."],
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
## One entry per bolt. GANTRY attacks at these distances, then lowers its hook.
const FIGHT := [
	{"attacks": [[0, "high"], [620, "low"], [1240, "high"], [1860, "low"]], "hook": 2480},
	{"attacks": [[0, "low"], [560, "high"], [1120, "rivet"], [1900, "low"], [2460, "high"]], "hook": 3040},
	{"attacks": [[0, "high"], [500, "low"], [1000, "low"], [1500, "rivet"], [2280, "high"]], "hook": 2820},
	{"attacks": [[0, "low"], [470, "high"], [940, "high"], [1410, "rivet"], [2190, "low"], [2660, "high"]], "hook": 3180}
]
## Where GANTRY stands far off, long before the fight.
const GLIMPSE := Vector2(28300, 30100)

var distance := REST
var attack := ""
var attacks: Array = []
var fight_from := 0.0
var hook_at := 0.0
## GANTRY's anchor, the same dictionary the grapple uses.
var hook := {}
var bolts: Array[Dictionary] = []
## The end of the boom once its bolt is out: {from, to, since}, in the world.
var torn := {}
## Where along the boom the plate with the four bolts sits.
const PLATE_AT := 0.4
const BOLT_GAP := 22.0

func configure() -> void:
	folder = "res://chapter_1/assets/districts/span/"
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
	extra_sprites = ["jib", "shock"]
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
	hook = {}
	torn = {}
	bolts.clear()
	set_mode("walk")
	_plan(game.x + LEAD_IN)

func _plan(from: float) -> void:
	var leg: Dictionary = FIGHT[boss_armor - armor]
	fight_from = from
	attacks = leg.attacks.duplicate()
	hook_at = from + leg.hook

## Lowers GANTRY's hook ahead of the runner: a grapple anchor with a deck and no gap.
func offer_hook() -> void:
	hook = {"x": game.x + HOOK_AHEAD, "y": HOOK_Y - HOOK_DROP, "used": false, "scored": false, "drill": true, "wallrun": false}
	game.grapple.anchors.append(hook)
	set_mode("offer")
	game.play_sound("phase")

func update_boss(dt: float, body: Rect2) -> void:
	for bolt in bolts:
		bolt.vel.y += 1500 * dt
		bolt.pos += bolt.vel * dt
	bolts = bolts.filter(func(bolt: Dictionary) -> bool: return bolt.pos.y < 900)
	var want := REST - 22.0 * (boss_armor - armor)
	match mode:
		"walk":
			if not attacks.is_empty():
				if game.x >= fight_from + attacks[0][0]:
					attack = attacks.pop_front()[1]
					if attack == "rivet":
						drop_snare(game.x + SNARE_AHEAD)
						set_mode("drop")
					else: set_mode("warn")
			elif game.x >= hook_at: offer_hook()
		"drop":
			if mode_time > 0.6: set_mode("walk")
		"warn":
			want += 25
			if mode_time >= WARNING:
				set_mode("strike")
				game.play_sound("land" if attack == "low" else "jump")
				if attack == "low" and game.motion_enabled: game.shake = 6
		"strike":
			want -= 70
			if mode_time < STRIKE and body.intersects(lane_rect(attack)): hurt("HIT BY THE BOOM" if attack == "high" else "KNOCKED DOWN BY THE STOMP")
			if mode_time > STRIKE + RECOVER: set_mode("walk")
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
			want = 560.0
			if mode_time > DOWN_TIME:
				win()
				return
	distance = lerpf(distance, want, minf(1, dt * (12.0 if mode == "strike" else 4.0)))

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

## Tip, plate and foot of the boom on the screen while the hook is out.
func boom(camera: float) -> Array:
	var corner := Vector2(game.x + distance - camera, game.FLOOR - CELL.y / 2 + 3) - CELL / 2
	var tip := Vector2(hook.x - camera, hook.y - 92)
	var foot := corner + TIP_UP
	var pull := strain()
	var shake: float = sin(game.clock * 70) * 3 * pull if game.motion_enabled else 0.0
	return [tip, tip.lerp(foot, PLATE_AT) + Vector2(0, sag() + pull * 16 + shake), foot]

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
	if armor > 0:
		set_mode("stagger")
		_plan(hook.x + GRAPPLE.DECK_END + 260)
		return
	set_mode("down")

func boss_hint() -> String:
	match mode:
		"warn", "strike": return slide_words() if attack == "high" else "Press {jump} to jump the stomp."
		"drop": return "Falling steel. Press {jump} to jump it."
		"offer": return "Let go when the ring lights up." if hook.used else "Hold {grapple} near its hook. Let go when the ring lights up."
		"down": return "Keep running."
	return "It holds together with bolts. Wait for its hook."

# --- Drawing -------------------------------------------------------------

func draw_back(camera: float) -> void:
	super(camera)
	if section != 2 or game.x < GLIMPSE.x or game.x > GLIMPSE.y or game.state == "story_scene": return
	# GANTRY among the other cranes, lamps blinking, half sunk in cloud.
	var at := inverse_lerp(GLIMPSE.x, GLIMPSE.y, game.x)
	var lit: bool = not game.motion_enabled or int(game.clock * 5) % 4 != 0
	draw_cell(GANTRY_SHEET, CELL, 0, 0, Vector2(lerpf(1470, -190, at), 262), Color("52688c") if lit else Color("2c3d5a"))
	var offset := fposmod(camera * 0.32, 1280.0)
	var tint := Color.WHITE.lerp(late_tint, clampf(game.x / sections[-1], 0, 1) * 0.6)
	for copy in 2: game.draw_texture_rect(sprites.near, Rect2(roundf(copy * 1280.0 - offset), 0, 1280, 540), false, tint)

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
	draw_cell(GANTRY_SHEET, CELL, MOVES[move][0], int(frame) % MOVES[move][1], pos, tint)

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

func draw_boss(camera: float) -> void:
	if not in_boss() or mode == "away": return
	var pos := Vector2(game.x + distance - camera, game.FLOOR - CELL.y / 2 + 3)
	var corner := pos - CELL / 2
	var beat: float = game.clock * 9 if game.motion_enabled else 0.0
	var tint := Color.WHITE.lerp(Color("ffb09a"), float(boss_armor - armor) / boss_armor * 0.45)
	match mode:
		"walk": _sprite("walk", beat, pos, tint)
		"drop": _sprite("slam", 0 if mode_time < 0.3 else 3, pos, tint)
		"warn":
			if game.motion_enabled: pos.x += sin(game.clock * 50) * 2 * mode_time / WARNING
			_sprite("sweep" if attack == "high" else "slam", 0, pos, tint)
			draw_lane(attack, camera, -80, pos.x + camera - game.x - 125, mode_time / WARNING)
		"strike":
			var out := clampf(mode_time / 0.07, 0, 1) * clampf((STRIKE + RECOVER - mode_time) / RECOVER, 0, 1)
			if attack == "high":
				var low := mode_time < STRIKE + RECOVER * 0.6
				if low and mode_time > 0.03:
					var tip := corner + TIP_LOW
					tip.y = lane_rect("high").get_center().y
					var end := Vector2(lerpf(tip.x, 250, out), tip.y)
					draw_jib(tip, end)
					game.draw_rect(Rect2(end.x - 5, end.y - 20, 10, 40), DANGER if not game.controls.contrast else Color.WHITE)
				_sprite("sweep", 1 if mode_time < 0.03 else (2 if low else 3), pos, tint)
			else:
				_sprite("slam", 1 if mode_time < 0.03 else (2 if mode_time < STRIKE + 0.06 else 3), pos, tint)
				var from := corner.x + 60
				for i in int((from - 270) / 48):
					var rise := clampf(out * 1.4 - i * 0.05, 0, 1) * 26.0
					if rise > 1: game.draw_texture_rect_region(sprites.shock, Rect2(from - 48 * (i + 1), game.FLOOR - rise, 48, rise), Rect2(0, 0, 48, rise), Color.WHITE)
		"offer":
			_sprite("sweep", 0, pos, tint)
			var shape := boom(camera)
			draw_jib(shape[2], shape[1])
			draw_jib(shape[1], shape[0])
			_draw_plate(shape[1])
			if not hook.used: game.markers.target(Vector2(hook.x - camera, hook.y))
		"stagger": _sprite("stagger", clampf(mode_time / 1.2 * 4, 0, 3), pos, tint)
		"down":
			var drop := maxf(0, mode_time - 1.1)
			if game.motion_enabled and drop <= 0: pos.x += sin(game.clock * 45) * 3
			_sprite("fall", 0 if drop <= 0 else 1, pos + Vector2(50 * drop, 620 * drop * drop), Color("a9b4c8"))
	_draw_torn(camera)
	for bolt in bolts:
		var at := Vector2(bolt.pos.x - camera, bolt.pos.y)
		if bolt.get("big", false): _draw_bolt(at, 0, Color.WHITE if game.controls.contrast else AMBER)
		else: game.draw_texture(sprites.parcel, at)
	if armor <= 2 and mode != "down" and game.motion_enabled and int(game.clock * 20) % 6 == 0:
		game.particles.append({"pos": Vector2(pos.x + camera + 40, pos.y + 30), "vel": Vector2(60, -80), "life": 0.5, "color": AMBER})
