extends "res://global/district.gd"
## District four: the Foundry. Cinder is armed, so scrap barricades are shot and
## CRUCIBLE is beaten by breaking its coolant tanks, then the fire inside it.

const SHEET := preload("res://chapter_1/assets/bosses/crucible.png")
const CELL := Vector2(304, 224)
const MOVES := {"stoke": [0, 6], "pour": [1, 4], "vent": [2, 4], "cracked": [3, 4], "down": [4, 2]}
## The sheet repeats the first three rows for one tank lost, two, and the fire showing.
const WORN := 5
## The furnace door in the three walking rows, then with its door open, measured in the cell.
const DOORS := {"stoke": [Vector2(124, 140), Vector2(124, 141), Vector2(124, 138), Vector2(124, 140), Vector2(124, 142), Vector2(124, 139)], "pour": [Vector2(123, 139), Vector2(125, 142), Vector2(126, 144), Vector2(126, 144)], "vent": [Vector2(123, 138), Vector2(123, 136), Vector2(123, 136), Vector2(123, 137)], "cracked": [Vector2(124, 140), Vector2(124, 140), Vector2(124, 162), Vector2(124, 162)]}
const WARNING := 0.95
const STRIKE := 0.25
const AHEAD := 610.0
const CHANCE := 2.5
const TANK_AHEAD := 450.0
const CORE_HITS := 3
const DOWN_TIME := 3.2
const SCRAP := Vector2(70, 164)
## Shots only count against things the player can see coming.
const IN_SIGHT := 900.0
const EMBER := Color("ff9a2a")

const CHAPTER := {
	"id": "foundry", "district": 3, "title": "THE FOUNDRY", "runner": "cinder", "play": "district", "script": "res://chapter_1/districts/foundry.gd",
	"boss": {"id": "crucible", "name": "CRUCIBLE", "color": Color("ffa04a"), "sheet": "res://chapter_1/assets/bosses/crucible.png", "cell": Vector2(304, 224), "faces_left": true},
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
		{"x": 4500, "who": "cinder", "line": "Scrap walls! One round each!\nGo on, don't be shy!"},
		{"x": 9300, "who": "cinder", "line": "That belt's tonight's batch! Grab\nwhat you can reach, go go GO!"},
		{"x": 17900, "who": "unknown", "mood": "panicked", "line": "...slowed the next cr-crusher down\ndon't thank me. don't st— stop"},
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
	[18200, "crusher"], [18620, "crusher"], [19000, "lift", 21050, [[19600, 20650, 20150]]], [19320, "ingots"],
	[21350, "crusher"],
	# Over the fire: holes in the gantry, thrown slag, drones and walls.
	[22450, "lift", 25350, [[22700, 23650, 23200], [24080, 25100, 24640]]], [23880, "scrap"],
	[25800, "snare"], [26250, "drone"], [26700, "crusher"], [27150, "gap", 180], [27700, "climb"], [28430, "door", 124],
	[29250, "scrap"], [29700, "snare"], [30150, "pad"], [30422, "door", 300], [30950, "gap", 180], [31400, "scrap"], [31850, "pipe"], [32300, "snare"]
]
## What CRUCIBLE does before each chance to hurt it. One entry per piece of armor.
const ROUNDS := [
	["low", "high", "low"],
	["high", "slag", "low", "high"],
	["low", "high", "slag", "high", "low"],
	["high", "low"],
	["low", "slag", "high"]
]
## Pause after an attack: shorter with every piece of armor.
const PAUSES := [1.3, 1.1, 0.95, 0.9, 0.7]
const SLAG_PAUSE := 2.3

var barricades: Array[Dictionary] = []
var distance := AHEAD
var attack := ""
var plan: Array = []
var wait := 0.0
var core := CORE_HITS
var flash := 0.0
var tank_fall := -1.0
var tank_x := 0.0

func configure() -> void:
	folder = "res://chapter_1/assets/districts/foundry/"
	smoke = Color("e08a56")
	sections = [100.0, 11000.0, 22000.0, 33000.0]
	section_names = ["THE LOADING BELTS", "THE CRUSHER LINE", "OVER THE FIRE", "CRUCIBLE"]
	section_hints = ["Every open hatch has a record you can still save.", "Slide under the presses. Shoot the walls.", "Mind the holes. It's a long way down.", ""]
	course = COURSE
	low_skins = ["ingots", "valve", "crate"]
	high_skins = ["crusher", "pipe", "hoist"]
	climb_skins = ["ingots", "valve", "crate"]
	pad_sprite = "bellows"
	tower_sprite = "chimney"
	snare_skin = "slag"
	extra_sprites = ["scrap", "rubble", "tank", "melt", "flame", "steam", "overhead", "column"]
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
		[6300, 7000, "Hold {jump} to run up the wall."], [8350, 8750, "Shoot the drone with {fire}."],
		[19400, 20300, "You weigh nothing while it falls. Hold {jump} at the cue to clear the stack."]
	]

# --- Barricades ------------------------------------------------------------

func setup(from: int, carried: int) -> void:
	barricades.clear()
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

func update_extra(_dt: float, body: Rect2) -> void:
	for wall in barricades:
		if wall.broken or game.entangled_time > 0 or not body.intersects(scrap_rect(wall)): continue
		break_wall(wall)
		hurt("HIT THE SCRAP WALL")
	barricades = barricades.filter(func(wall: Dictionary) -> bool: return wall.x > game.x - 1200)

func shot_at(sweep: Rect2) -> bool:
	for wall in barricades:
		if not wall.broken and wall.x - game.x < IN_SIGHT and sweep.intersects(scrap_rect(wall)):
			break_wall(wall)
			return true
	if not in_boss() or mode in ["away", "down"]: return false
	if mode == "tank" and sweep.intersects(tank_rect()):
		_break_tank()
		return true
	if mode == "open" and sweep.intersects(core_rect()):
		_hit_core()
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
func tank_rect() -> Rect2: return Rect2(game.x + TANK_AHEAD - 25, game.FLOOR - 92, 50, 70)
## The furnace door while it is kneeling and open.
func core_rect() -> Rect2: return Rect2(boss_x() - 62, game.FLOOR - 96, 70, 74)
func iron_rect() -> Rect2: return Rect2(boss_x() - 40, game.FLOOR - 170, 110, 166)

func begin_boss() -> void:
	distance = 1150
	attack = ""
	core = CORE_HITS
	flash = 0
	tank_fall = -1
	_new_round(1.6)

func _new_round(pause: float) -> void:
	plan = ROUNDS[stage()].duplicate()
	wait = pause
	set_mode("walk")

func update_boss(dt: float, body: Rect2) -> void:
	flash = maxf(0, flash - dt)
	if tank_fall >= 0: tank_fall += dt
	var want := AHEAD
	match mode:
		"walk":
			if mode_time >= wait: _next()
		"warn":
			if mode_time >= WARNING:
				set_mode("strike")
				game.play_sound("jump")
		"strike":
			want = AHEAD - 25
			if mode_time < STRIKE and body.intersects(lane_rect(attack)): hurt("BURNED BY THE FIRE" if attack == "low" else "SCALDED BY THE STEAM")
			if mode_time > STRIKE + 0.12:
				wait = PAUSES[stage()]
				set_mode("walk")
		"tank", "open":
			if mode_time >= CHANCE:
				_new_round(0.9)
		"stagger":
			want = AHEAD + 35
			if mode_time > 1.5: _new_round(0.6)
		"down":
			want = AHEAD - 60
			if mode_time > DOWN_TIME:
				win()
				return
	distance = lerpf(distance, want, minf(1, dt * (2.5 if mode in ["walk", "down"] else 7.0)))

func _next() -> void:
	if plan.is_empty():
		set_mode("open" if cracked() else "tank")
		game.play_sound("phase")
		return
	attack = plan.pop_front()
	if attack != "slag":
		set_mode("warn")
		return
	drop_snare(game.x + SNARE_AHEAD)
	wait = SLAG_PAUSE
	set_mode("walk")

func _break_tank() -> void:
	var at := tank_rect().get_center()
	break_armor(at)
	game.burst(at, 18, Color("c6dcd6"))
	tank_fall = 0
	tank_x = at.x
	core = CORE_HITS
	set_mode("stagger")

func _hit_core() -> void:
	core -= 1
	flash = 0.12
	var at := core_rect().get_center()
	game.burst(at, 10, AMBER)
	if core > 0:
		game.play_sound("land")
		return
	core = CORE_HITS
	break_armor(at)
	if armor > 0:
		set_mode("stagger")
		return
	set_mode("down")

func boss_hint() -> String:
	match mode:
		"warn", "strike": return slide_words() if attack == "high" else "Press {jump} to jump the fire."
		"tank": return "Shoot the coolant tank with {fire}."
		"open": return "The door is open. Shoot the fire with {fire}."
		"down": return "Keep running."
	return "Jump the slag with {jump}." if attack == "slag" and mode == "walk" else "Wait for your chance."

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
	for wall in barricades:
		var px: float = wall.x - camera
		if px < -120 or px > 1300: continue
		if wall.broken:
			game.draw_texture(sprites.rubble, Vector2(px - 11, game.FLOOR - 20))
			continue
		if game.controls.contrast: game.draw_rect(Rect2(px - 4, game.FLOOR - SCRAP.y - 4, SCRAP.x + 8, SCRAP.y + 4), Color.WHITE)
		game.draw_texture(sprites.scrap, Vector2(px, game.FLOOR - SCRAP.y))
		if wall.x > game.x: game.markers.target(Vector2(px + 35, game.FLOOR - SCRAP.y - 24))

func _sprite(move: String, frame: float, pos: Vector2, tint: Color = Color.WHITE) -> void:
	var cell := int(frame) % int(MOVES[move][1])
	var hurt_by := mini(3, boss_armor - armor)
	var line: int = MOVES[move][0]
	if line < 3 and hurt_by > 0: line += WORN + (hurt_by - 1) * 3
	draw_cell(SHEET, CELL, line, cell, pos, tint)
	if cracked() and DOORS.has(move): _draw_locks((pos - CELL / 2 + DOORS[move][cell]).round(), tint)

## Three locks hold the furnace together. Each hit on the fire knocks one off, and
## it stays off while the door is shut. The second set is brass.
func _draw_locks(door: Vector2, tint: Color) -> void:
	for lock in CORE_HITS:
		var way := Vector2.from_angle([-2.5, -0.35, 1.75][lock])
		var side := way.orthogonal()
		var at := door + way * 33
		if lock >= core:
			# Torn out: a black socket with the fire behind it.
			game.draw_colored_polygon(PackedVector2Array([at - way * 7 - side * 8, at + way * 6 - side * 5, at + way * 8 + side * 6, at - way * 5 + side * 8]), Color("120807"))
			game.draw_line(at - way * 6 - side * 3, at + way * 6 + side * 2, EMBER * tint, 3)
			game.draw_line(at + way * 6 + side * 2, at + way * 17 - side * 3, EMBER * tint, 2)
			continue
		var plate := PackedVector2Array([at - way * 15 - side * 7, at + way * 9 - side * 10, at + way * 13, at + way * 9 + side * 10, at - way * 15 + side * 7])
		var border := plate.duplicate()
		border.append(plate[0])
		game.draw_colored_polygon(plate, (Color("9a7d6c") if armor == 2 else Color("e8a238")) * tint)
		game.draw_polyline(border, Color("150b0a"), 3)
		game.draw_rect(Rect2((at - Vector2(4, 4)).round(), Vector2(8, 8)), Color("150b0a"))
		game.draw_rect(Rect2((at - Vector2(2, 2)).round(), Vector2(4, 4)), (Color("f6e2c4") if armor == 2 else Color("fff0b0")) * tint)

## Fire or steam rolling from CRUCIBLE to the runner and past it.
func _blast(boss_at: float) -> void:
	var high := attack == "high"
	var texture: Texture2D = sprites.steam if high else sprites.flame
	var tall := 64.0 if high else 44.0
	var top: float = game.FLOOR - (99 if high else 42)
	var to := boss_at - (52 if high else 78)
	var from := maxf(0, to - 900 * clampf(mode_time / 0.08, 0.35, 1))
	var frame := int(game.clock * 16) % 4 if game.motion_enabled else 0
	var fade := 1.0 - clampf((mode_time - STRIKE) / 0.12, 0, 1)
	var right := to
	while right > from:
		var wide := minf(96, right - from)
		game.draw_texture_rect_region(texture, Rect2(right - wide, top, wide, tall), Rect2(96 - wide, frame * tall, wide, tall), Color(1, 1, 1, fade * 0.95))
		right -= wide
	if game.controls.contrast:
		var area := lane_rect(attack, -200, to - 340)
		area.position.x += 340 - game.x
		game.draw_rect(area, Color.WHITE, false, 3)

func draw_boss(camera: float) -> void:
	if not in_boss() or mode == "away": return
	var pos := Vector2(boss_x() - camera, game.FLOOR - CELL.y / 2 + 1)
	var beat: float = game.clock * 9 if game.motion_enabled else 0.0
	var tint := Color.WHITE.lerp(Color("ffb59a"), float(boss_armor - armor) / boss_armor * 0.4)
	if flash > 0: tint = Color(1.8, 1.6, 1.4)
	match mode:
		"warn":
			_sprite("pour" if attack == "low" else "vent", clampf(mode_time / WARNING, 0, 0.99) * 2, pos, tint)
			draw_lane(attack, camera, -260, pos.x + camera - game.x - (80 if attack == "low" else 56), mode_time / WARNING)
		"strike":
			_sprite("pour" if attack == "low" else "vent", 2 + clampf(mode_time / STRIKE, 0, 0.99) * 2, pos, tint)
			_blast(pos.x)
		"open": _sprite("cracked", 2 + int(mode_time * 6) % 2, pos, tint)
		"stagger":
			if game.motion_enabled: pos.x += roundf(sin(mode_time * 50) * 4 * maxf(0, 1 - mode_time))
			_sprite("vent", 0, pos, tint if cracked() else Color("ffb090"))
		"down":
			pos.y += minf(8, mode_time * 4)
			_sprite("down", 0.0 if mode_time < 0.7 else 1.0, pos, Color.WHITE.lerp(Color("7d6a68"), clampf(mode_time / 2.5, 0, 1)))
			if game.motion_enabled and int(mode_time * 60) % 9 == 0: game.particles.append({"pos": Vector2(boss_x() - 60 + fposmod(mode_time * 517, 150), game.FLOOR - 60 - fposmod(mode_time * 331, 110)), "vel": Vector2(-60, -140), "life": 0.7, "color": AMBER})
		_:
			_sprite("stoke", beat, pos, tint)
	if cracked() and mode != "down" and game.motion_enabled and int(game.clock * 20) % 5 == 0:
		game.particles.append({"pos": Vector2(boss_x() + 10, game.FLOOR - 130), "vel": Vector2(-90, -120), "life": 0.6, "color": EMBER})
	if mode == "open":
		var heart := core_rect()
		game.markers.target(Vector2(heart.get_center().x - camera - 2, heart.get_center().y - 7))
	_draw_tank(camera, pos)

func _draw_tank(camera: float, boss: Vector2) -> void:
	var texture: Texture2D = sprites.tank
	if tank_fall >= 0 and tank_fall < 0.7:
		game.draw_set_transform(Vector2(tank_x - camera, game.FLOOR - 57 + 260 * tank_fall * tank_fall), -tank_fall * 2.4)
		game.draw_texture(texture, -texture.get_size() / 2, Color("8a7a78", 1 - tank_fall / 0.7))
		game.draw_set_transform(Vector2.ZERO)
	if mode != "tank": return
	# Swung out on a boom: down in 0.25 s, back up in the last 0.25 s.
	var out := minf(1, minf(mode_time, CHANCE - mode_time) / 0.25)
	var at := Vector2(game.x + TANK_AHEAD - camera, game.FLOOR - 94 - 110 * (1 - out))
	var arm := Vector2(at.x, game.FLOOR - 212)
	var root := boss + Vector2(-6, -52)
	for stroke in [[Color("150b0a"), 13.0], [Color("4c3730"), 9.0], [Color("a58d7c"), 2.0]]:
		game.draw_line(root, arm, stroke[0], stroke[1])
	game.draw_rect(Rect2(arm - Vector2(9, 8), Vector2(18, 16)), Color("150b0a"))
	game.draw_rect(Rect2(arm - Vector2(7, 6), Vector2(14, 12)), Color("a64d24"))
	for link in range(int(arm.y) + 8, int(at.y), 8): game.draw_rect(Rect2(at.x - 2, link, 4, 6), Color("82634f"))
	if game.controls.contrast: game.draw_rect(Rect2(at.x - 29, at.y - 3, 58, 80), Color.WHITE)
	game.draw_texture(texture, Vector2(at.x - 25, at.y))
	game.markers.target(Vector2(at.x, at.y + 38))
