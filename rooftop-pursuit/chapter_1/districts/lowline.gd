extends "res://global/district.gd"
## District one: the Lowline. Vesper is unarmed, so TRACE is beaten by leading
## its charge into something heavy.

const TRACE_SHEET := preload("res://chapter_1/assets/bosses/trace.png")
const CELL := Vector2(224, 144)
const MOVES := {"hover": [0, 6], "charge": [1, 4], "strike": [2, 4], "crash": [3, 4], "down": [4, 2]}
const WARNING := 0.85
const STRIKE := 0.24
const REST := 470.0
## The other bosses sit here. In this fight TRACE has the room and Vesper is the one being chased.
const PREY := 820.0
## How long it stays in whatever it ran into.
const STUCK := 0.42
const PLATE := Vector2(34, 18)
const CLOSE := 128.0

const CHAPTER := {
	"id": "lowline", "district": 0, "title": "THE LOWLINE", "runner": "vesper", "play": "district", "script": "res://chapter_1/districts/lowline.gd",
	"boss": {"id": "trace", "name": "TRACE", "color": Color("ff7a5c"), "sheet": "res://chapter_1/assets/bosses/trace.png", "cell": Vector2(224, 144)},
	"collected": "PARCELS DELIVERED",
	"objective": "Carry the packet across the Lowline and survive TRACE.",
	"edge": "QUICK FEET  /  Vesper gets over an obstacle in less than half the time.", "kit": [], "perks": ["quick"],
	"before": [
		["dispatch", "Vesper, this is Dispatch. You're on the Lowline tonight, and you have two loads on your sheet."],
		["vesper", "Okay so parcels, got those. Medicine, letters, somebody's birthday cake, it's upright, don't worry. What's the other one"],
		["dispatch", "One packet, sealed. It goes to the next runner in the chain. There is one rule: never look inside."],
		["vesper", "I never do! Wait, why are you whispering", "surprised"],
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
		["tether", "You Vesper? Heard you before I saw you. Dispatch never said who was coming."],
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
## The chase, one entry per piece of armor. TRACE attacks, then charges at the trap.
const CHASE := [
	{"attacks": [[500, "high"], [1150, "low"]], "trap": "sign", "at": 2100},
	{"attacks": [[350, "low"], [900, "high"], [1450, "net"]], "trap": "wire", "at": 2900},
	{"attacks": [[350, "high"], [850, "high"], [1350, "low"]], "trap": "tower", "at": 2450},
	{"attacks": [[300, "net"], [1050, "high"], [1550, "low"], [2050, "high"]], "trap": "sign", "at": 3050},
	{"attacks": [[300, "low"], [800, "high"], [1300, "low"], [1800, "high"]], "trap": "tower", "at": 2900}
]
const CHASE_LEAD_IN := 700.0

var distance := 700.0
var height := 150.0
var attack := ""
var attacks: Array = []
var chase_from := 0.0
var trap := {}
var down_x := 0.0
## Armor it has lost in this fight, lying where it fell: {x, y, since}.
var plates: Array[Dictionary] = []

func configure() -> void:
	folder = "res://chapter_1/assets/districts/lowline/"
	smoke = Color("d08aa0")
	sections = [100.0, 11000.0, 22000.0, 33000.0]
	section_names = ["THE MARKET ROOFS", "THE PERMIT LINE", "THE LONG DROP", "TRACE"]
	section_hints = ["A parcel over a door means somebody is waiting.", "No permit. Don't let the gates touch you.", "Something is dropping snares. Keep moving.", ""]
	course = COURSE
	low_skins = ["stall", "turnstile", "aircon", "wire", "net", "wreck"]
	extra_sprites = ["watertank", "swell", "wash", "foam", "bore", "spray", "loose", "market_back", "market_front", "market_shutter"]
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
func view() -> float: return PREY if in_boss() and not (mode == "down" and mode_time > 1.6) else game.VIEW

func begin_boss() -> void:
	distance = 1000
	plates.clear()
	height = 150
	attack = ""
	mode = "hover"
	mode_time = 0
	_plan(game.x + CHASE_LEAD_IN)

func _plan(from: float) -> void:
	var leg: Dictionary = CHASE[boss_armor - armor]
	chase_from = from
	attacks = leg.attacks.duplicate()
	var at_x: float = from + leg.at
	if leg.trap == "tower":
		pads.append(at_x - TOWER_AFTER)
		trap = add_tower(at_x)
	else: trap = add_obstacle(at_x, leg.trap)

func trap_name() -> String: return trap.get("skin", "tower")
func trap_width() -> float: return 48.0 if trap_name() == "wire" else (TOWER.x if trap_name() == "tower" else 94.0)

func update_boss(dt: float, body: Rect2) -> void:
	var want := REST - 45.0 * (STRIKES - strikes)
	var level := 118.0
	match mode:
		"hover":
			if not attacks.is_empty() and game.x >= chase_from + attacks[0][0]:
				var kind: String = attacks.pop_front()[1]
				if kind == "snare": drop_snare(game.x + SNARE_AHEAD)
				else:
					attack = kind
					set_mode("warn")
			elif trap.x - game.x < 640:
				attacks.clear()
				set_mode("charge")
				game.play_sound("phase")
		"warn":
			level = 92.0 if attack == "high" else 50.0
			want += 25
			if mode_time >= WARNING:
				set_mode("strike")
				game.play_sound("jump")
		"strike":
			level = 92.0 if attack == "high" else 50.0
			want = 100.0
			if mode_time < STRIKE and body.intersects(lane_rect(attack)): hurt("CAUGHT BY A CLAW")
			if mode_time > STRIKE + 0.12: set_mode("hover")
		"charge":
			level = 92.0
			want = lerpf(REST, CLOSE, clampf(1.0 - (trap.x - game.x) / 640.0, 0, 1))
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
			if mode_time > (1.2 if mode == "crash" else 0.7):
				set_mode("hover")
				_plan(game.x + 150)
		"down":
			want = distance + 70 * dt
			level = height - 60 * dt - 340 * dt * mode_time
			if game.x > down_x:
				win()
				return
	# The thing it is about to hit starts to shake.
	trap["shudder"] = mode == "charge" and game.x > trap.x - 130
	var speed := 14.0 if mode in ["strike", "charge"] else 5.0
	distance = want if mode == "down" else lerpf(distance, want, minf(1, dt * speed))
	height = level if mode == "down" else lerpf(height, level, minf(1, dt * speed))

func _dodge() -> void:
	# Hitting your own trap saves TRACE. The same trap comes round again.
	set_mode("dodge")

func _crash() -> void:
	break_armor(Vector2(game.x - distance + 50, game.FLOOR - height))
	trap["broken"] = true
	trap["broke_at"] = game.clock
	plates.append({"x": game.x - distance + 40, "y": game.FLOOR - height - 30, "since": game.clock})
	if armor > 0:
		set_mode("crash")
		return
	set_mode("down")
	down_x = game.x + 1250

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
	if mode in ["warn", "strike"]: return slide_words() if attack == "high" else "Press {jump} to jump the claw."
	if mode == "charge": return trap_text()
	return "Keep running." if mode == "down" else "You can't fight it. Make it crash."

## One plate off its back for each piece of armor: it drops, jumps once and stays on the roof.
func _draw_plates(camera: float) -> void:
	for plate in plates:
		var t: float = game.clock - plate.since
		var ground: float = game.FLOOR - PLATE.y
		var fall := 0.32
		var y: float = ground
		if game.motion_enabled and t < fall: y = lerpf(plate.y, ground, (t / fall) * (t / fall))
		elif game.motion_enabled and t < fall + 0.3: y = ground - 26 * sin((t - fall) / 0.3 * PI)
		var at := Vector2(plate.x - camera, y).round()
		if at.x < -60 or at.x > 1300: continue
		if game.controls.contrast: game.draw_rect(Rect2(at - Vector2(3, 3), PLATE + Vector2(6, 6)), Color.WHITE)
		for part in [[0, 6, 34, 12, "1a0f24"], [4, 0, 24, 8, "1a0f24"], [2, 8, 30, 8, "5b3a6e"], [6, 2, 20, 8, "7d4f94"], [8, 2, 14, 2, "b58ad0"], [4, 14, 26, 2, "34213f"], [26, 8, 4, 4, "ff9a5c"]]:
			game.draw_rect(Rect2(at + Vector2(part[0], part[1]), Vector2(part[2], part[3])), Color(part[4]))

func draw_extra(camera: float) -> void:
	if in_boss(): _draw_plates(camera)
	# TRACE passes overhead once, long before the chase.
	var at: float = (game.x - 16100.0) / 1500.0
	if section != 1 or at < 0 or at > 1: return
	var pos := Vector2(lerpf(-160, 1440, at), 190)
	game.draw_colored_polygon(PackedVector2Array([pos + Vector2(40, 30), pos + Vector2(190, 330), pos + Vector2(20, 330)]), Color(1, 0.3, 0.45, 0.10))
	_sprite("hover", 0.0, pos, Color("6a4f77"), 0.7)

func _sprite(move: String, frame_time: float, pos: Vector2, tint: Color = Color.WHITE, size: float = 1.0) -> void:
	draw_cell(TRACE_SHEET, CELL, MOVES[move][0], int(frame_time) % MOVES[move][1], pos, tint, size)

func draw_boss(camera: float) -> void:
	if not in_boss() or mode == "away": return
	var pos := Vector2(game.x - distance - camera, game.FLOOR - height)
	var beat: float = game.clock * 10 if game.motion_enabled else 0.0
	if game.motion_enabled and mode in ["hover", "warn"]: pos.y += sin(game.clock * 3) * 6
	var tint := Color.WHITE.lerp(Color("ff9c8a"), float(boss_armor - armor) / boss_armor * 0.55)
	match mode:
		"hover", "dodge": _sprite("hover", beat, pos, tint)
		"warn":
			_sprite("strike", 0, pos, tint)
			draw_lane(attack, camera, pos.x + camera + 90 - game.x, pos.x + camera + 560 - game.x, mode_time / WARNING)
		"strike": _sprite("strike", 1 + clampf(mode_time / STRIKE, 0, 1) * 2, pos, tint)
		"charge": _sprite("charge", beat, pos, tint)
		"crash": _sprite("crash", clampf(mode_time / 1.2 * 4, 0, 3), pos, tint)
		"down": _sprite("down", beat * 0.6, pos, Color("a08aa8"))
	if armor <= 2 and mode != "down" and game.motion_enabled and int(game.clock * 20) % 5 == 0:
		game.particles.append({"pos": Vector2(pos.x + camera - 40, pos.y - 20), "vel": Vector2(-120, -60), "life": 0.5, "color": AMBER})
	_draw_incoming()
	if mode == "charge": game.markers.target(Vector2(trap.x - camera + trap_width() / 2, game.FLOOR - (TOWER.y + 26 if trap_name() == "tower" else (90 if trap_name() == "wire" else 226))))
