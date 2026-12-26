extends "res://global/district.gd"
## District six: Skybridge. Parity walks home past its memorial lamps. Gates close
## ahead unless their lock is shot, and WARDEN is beaten through its open ribcage.

const SHEET := preload("res://chapter_1/assets/bosses/warden_mk5.png")
const CELL := Vector2(304, 264)
## Row and frames. The second set is WARDEN without its shield.
const MOVES := {"stand": [0, 6], "cannon": [1, 4], "ram": [2, 4], "open": [3, 4], "kneel": [4, 2]}
const BARE := 5
## Rows with the shield already bitten: one plate of armor gone, then two.
const WORN := 9
const WARNING := 0.95
const STRIKE := 0.25
const AHEAD := 610.0
const CHANCE := 2.4
const CORE_HITS := 4
const ORDER_WARNING := 1.0
const ORDER := 1.0
const DOWN_TIME := 3.2
## How long the broken line takes to fly back into the lock.
const SNAP := 0.4
## How much closer WARDEN has the runner after a pull that worked.
const DRAG := 150.0
## Shots only count against things the player can see coming.
const IN_SIGHT := 900.0
## A gate starts to close this far away, and is shut 300 px later.
const GATE_CLOSES := 760.0
const GATE_LIFT := 112.0

const CHAPTER := {
	"id": "skybridge", "district": 5, "title": "SKYBRIDGE", "runner": "parity", "play": "district", "script": "res://chapter_1/districts/skybridge.gd",
	"boss": {"id": "warden_mk5", "name": "WARDEN", "color": Color("ff8fa6"), "sheet": "res://chapter_1/assets/bosses/warden_mk5.png", "cell": Vector2(304, 264), "faces_left": true},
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
		["parity", "Sweet. Mostly air. I was given one crumb for analysis."],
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
		{"x": 28150, "who": "parity", "mood": "sad", "line": "Two hundred and twelve. That was the\nlast lamp. Thank you for waiting."},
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
		["switch", "Vesper that was the s— the sixth! it's whole now! get off the bridge, GET OFF THE BR—", "panicked"]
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
## What WARDEN does before each opening. One entry per piece of armor.
const ROUNDS := [
	["high", "low"], ["low", "high"], ["low", "low"],
	["high", "low", "mine", "high", "home"], ["low", "mine", "high", "low", "home"], ["high", "high", "mine", "low", "home"]
]
const PAUSES := [1.35, 1.2, 1.05, 1.05, 0.9, 0.8]
const MINE_PAUSE := 2.3

## {obstacle, x, raised, shut}. shut runs from 0 (up) to 1 (down).
var gates: Array[Dictionary] = []
var distance := AHEAD
var attack := ""
var plan: Array = []
var wait := 0.0
var core := CORE_HITS
var flash := 0.0
var shield_fall := -1.0
var shield_x := 0.0
## The pull has had the runner in it, and how long ago a line that got nobody broke.
var dragged := false
var snapped := -1.0

func configure() -> void:
	folder = "res://chapter_1/assets/districts/skybridge/"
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
	extra_sprites = ["carrier", "arch", "frame", "lock", "lock_open", "deep", "beam", "wave", "pull", "shield", "overhead", "column"]
	collect_name = "COURIERS"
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
	gates = gates.filter(func(gate: Dictionary) -> bool: return gate.x > game.x - 1200)

func shot_at(sweep: Rect2) -> bool:
	for gate in gates:
		if not gate.raised and gate.x - game.x < IN_SIGHT and sweep.intersects(lock_rect(gate)):
			raise_gate(gate)
			return true
	if not in_boss() or mode in ["away", "down"]: return false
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

func stage() -> int: return clampi(boss_armor - armor, 0, ROUNDS.size() - 1)
func bare() -> bool: return armor <= 3
func boss_x() -> float: return game.x + distance
## The light in the ribcage while it kneels with the bars open.
func core_rect() -> Rect2: return Rect2(boss_x() - 46, game.FLOOR - 112, 72, 84)
func shell_rect() -> Rect2: return Rect2(boss_x() - 50, game.FLOOR - 225, 110, 221)

func begin_boss() -> void:
	distance = 1150
	attack = ""
	core = CORE_HITS
	flash = 0
	shield_fall = -1
	dragged = false
	snapped = -1
	_new_round(1.6)

func _new_round(pause: float) -> void:
	plan = ROUNDS[stage()].duplicate()
	wait = pause
	set_mode("walk")

func _rest(pause: float) -> void:
	wait = pause
	set_mode("walk")

func update_boss(dt: float, body: Rect2) -> void:
	flash = maxf(0, flash - dt)
	if shield_fall >= 0: shield_fall += dt
	if snapped >= 0: snapped += dt
	var want := AHEAD
	match mode:
		"walk":
			if mode_time >= wait: _next()
		"warn":
			if mode_time >= WARNING:
				set_mode("strike")
				game.play_sound("drone_down" if attack == "high" else "land")
				if attack == "low" and game.motion_enabled: game.shake = maxf(game.shake, 5)
		"strike":
			want = AHEAD + (18 if attack == "high" else -20)
			if mode_time < STRIKE and body.intersects(lane_rect(attack)): hurt("HIT BY THE CANNON" if attack == "high" else "HIT BY THE SHOCKWAVE")
			if mode_time > STRIKE + 0.12: _rest(PAUSES[stage()])
		"order":
			if mode_time >= ORDER_WARNING:
				set_mode("pull")
				game.play_sound("phase")
		"pull":
			# Even a hit the shell takes is a pull that worked.
			if body.intersects(lane_rect("high")):
				dragged = true
				hurt("PULLED IN")
			if dragged: want = AHEAD - DRAG
			if mode_time >= ORDER:
				if not dragged:
					snapped = 0
					game.play_sound("ricochet")
				_rest(0.35)
		"open":
			if mode_time >= CHANCE:
				_new_round(0.9)
		"stagger":
			want = AHEAD + 40
			if mode_time > (2.2 if shield_fall >= 0 and shield_fall < 2.3 else 1.4): _new_round(0.6)
		"down":
			want = AHEAD - 70
			if mode_time > DOWN_TIME:
				win()
				return
	distance = lerpf(distance, want, minf(1, dt * (2.5 if mode in ["walk", "down"] else 7.0)))

func _next() -> void:
	if plan.is_empty():
		set_mode("open")
		game.play_sound("phase")
		return
	attack = plan.pop_front()
	match attack:
		"mine":
			drop_snare(game.x + SNARE_AHEAD)
			_rest(MINE_PAUSE)
		"home":
			set_mode("order")
			dragged = false
			snapped = -1
			game.announce("COME HOME", 2)
			game.play_sound("phase")
		_: set_mode("warn")

func _hit_core() -> void:
	core -= 1
	flash = 0.12
	var at := core_rect().get_center()
	game.burst(at, 10, DANGER)
	if core > 0:
		game.play_sound("land")
		return
	core = CORE_HITS
	break_armor(at)
	if armor <= 0:
		set_mode("down")
		return
	if armor == 3:
		shield_fall = 0
		shield_x = boss_x() + 56
	set_mode("stagger")

func boss_hint() -> String:
	match mode:
		"warn", "strike": return slide_words() if attack == "high" else "Press {jump} to jump the shockwave."
		"order", "pull": return "Do not go home. " + slide_words()
		"open": return "The ribs are open. Shoot the light with {fire}."
		"down": return "Keep running."
	return "Jump the mine with {jump}." if attack == "mine" and mode == "walk" else "Wait for the ribs to open."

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
	for gate in gates:
		var px: float = gate.x - camera
		if px < -160 or px > 1320: continue
		game.draw_texture(sprites.frame, Vector2(px - 26, game.FLOOR - 240))
		if gate.raised: _draw_gate(px, gate.shut, Color.WHITE)
		var spot := Vector2(px - 28, game.FLOOR - 60)
		if game.controls.contrast and not gate.raised: game.draw_rect(Rect2(spot - Vector2(3, 3), Vector2(32, 46)), Color.WHITE)
		game.draw_texture(sprites.lock_open if gate.raised else sprites.lock, spot)
		if not gate.raised and gate.x > game.x + 40: game.markers.target(spot + Vector2(12, -20))

## The gate hangs behind its lintel until it comes down.
func _draw_gate(px: float, shut: float, tint: Color) -> void:
	var up := roundf((1 - shut) * GATE_LIFT)
	var hidden := maxf(0, up - 4)
	game.draw_texture_rect_region(sprites.gate, Rect2(px, game.FLOOR - 200 - up + hidden, 94, 166 - hidden), Rect2(0, hidden, 94, 166 - hidden), tint)

func draw_obstacle(obstacle: Dictionary, ox: float) -> void:
	if obstacle.skin != "gate":
		super.draw_obstacle(obstacle, ox)
		return
	var shut := 1.0
	for gate in gates:
		if gate.x == obstacle.x: shut = gate.shut
	if game.controls.contrast:
		var foot: float = game.FLOOR - 30 - (1 - shut) * GATE_LIFT
		var top: float = maxf(game.FLOOR - 204, foot - 96)
		game.draw_rect(Rect2(ox - 4, top, 102, foot - top), Color.WHITE)
	_draw_gate(ox, shut, Color.WHITE)
	game.markers.chevron(Vector2(ox + 47, game.FLOOR - 14), Vector2.DOWN, AMBER)

func _sprite(move: String, frame: float, pos: Vector2, tint: Color = Color.WHITE) -> void:
	var row: int = MOVES[move][0] + (0 if move == "kneel" else (BARE if bare() else (0 if armor >= boss_armor else WORN + (boss_armor - 1 - armor) * 4)))
	draw_cell(SHEET, CELL, row, int(frame) % MOVES[move][1], pos, tint)

## Cannon fire or a shockwave, from WARDEN to the runner and past it.
func _blast(boss_at: float) -> void:
	var high := attack == "high"
	var texture: Texture2D = sprites.beam if high else sprites.wave
	var tall := 64.0 if high else 44.0
	var top: float = game.FLOOR - (99 if high else 42)
	var to := boss_at - (112 if high else 74)
	var from := maxf(0, to - 900 * clampf(mode_time / 0.08, 0.35, 1))
	var frame := int(game.clock * 18) % 4 if game.motion_enabled else 0
	var fade := 1.0 - clampf((mode_time - STRIKE) / 0.12, 0, 1)
	var right := to
	while right > from:
		var wide := minf(96, right - from)
		game.draw_texture_rect_region(texture, Rect2(right - wide, top, wide, tall), Rect2(96 - wide, frame * tall, wide, tall), Color(1, 1, 1, fade))
		right -= wide
	if game.controls.contrast: _white_box(attack, to)

func _white_box(lane: String, to: float) -> void:
	var area := lane_rect(lane, -200, to - 340)
	area.position.x += 340 - game.x
	game.draw_rect(area, Color.WHITE, false, 3)

func _pull(to: float) -> void:
	var texture: Texture2D = sprites.pull
	var slide_: float = fposmod(game.clock * 420, 96.0) if game.motion_enabled else 0.0
	var fade := clampf(minf(mode_time, ORDER - mode_time) / 0.1, 0, 1)
	var tile := slide_ - 96
	while tile < to:
		var a := maxf(0, tile)
		var b := minf(to, tile + 96)
		if b > a: game.draw_texture_rect_region(texture, Rect2(a, game.FLOOR - 99, b - a, 64), Rect2(a - tile, 0, b - a, 64), Color(1, 1, 1, fade))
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
	var sag := 0.0 if pulling or snapped >= 0 else 70 * (1 - clampf(mode_time / ORDER_WARNING, 0, 1))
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

func draw_boss(camera: float) -> void:
	if not in_boss() or mode == "away": return
	var pos := Vector2(boss_x() - camera, game.FLOOR - CELL.y / 2 + 2)
	var beat: float = game.clock * 8 if game.motion_enabled else 0.0
	var tint := Color(1.7, 1.5, 1.55) if flash > 0 else Color.WHITE
	match mode:
		"warn":
			_sprite("cannon" if attack == "high" else "ram", clampf(mode_time / WARNING, 0, 0.99) * 2, pos, tint)
			draw_lane(attack, camera, -260, pos.x + camera - game.x - (116 if attack == "high" else 70), mode_time / WARNING)
		"strike":
			_sprite("cannon" if attack == "high" else "ram", 2 + clampf(mode_time / STRIKE, 0, 0.99) * 2, pos, tint)
			_blast(pos.x)
		"order":
			_sprite("open", 0, pos, tint)
			draw_lane("high", camera, -260, pos.x + camera - game.x - 40, mode_time / ORDER_WARNING)
		"pull":
			_pull(pos.x - 34)
			_sprite("open", 1, pos, tint)
		"open": _sprite("open", 1.0 if mode_time < 0.12 or mode_time > CHANCE - 0.12 else 2.0 + int(mode_time * 6) % 2, pos, tint)
		"stagger":
			if game.motion_enabled: pos.x += roundf(sin(mode_time * 50) * 4 * maxf(0, 1 - mode_time))
			_sprite("open" if mode_time < 0.7 else "stand", 0, pos, Color("ffc2cc") if mode_time < 0.3 else Color.WHITE)
		"down":
			_sprite("kneel", 0.0 if mode_time < 0.8 else 1.0, pos, Color.WHITE.lerp(Color("76828c"), clampf(mode_time / 2.5, 0, 1)))
			if game.motion_enabled and int(mode_time * 60) % 8 == 0: game.particles.append({"pos": Vector2(boss_x() - 70 + fposmod(mode_time * 517, 150), game.FLOOR - 50 - fposmod(mode_time * 331, 120)), "vel": Vector2(-60, -140), "life": 0.7, "color": AMBER})
		_: _sprite("stand", beat, pos, tint)
	if mode in ["order", "pull"] or snapped >= 0: _draw_line(Vector2(core_rect().get_center().x - camera, core_rect().get_center().y))
	if mode == "open":
		var heart := core_rect()
		var mid := heart.get_center().x - camera
		if game.controls.contrast: game.draw_rect(Rect2(heart.position - Vector2(camera, 0), heart.size), Color.WHITE, false, 3)
		game.markers.target(Vector2(mid - 2, heart.get_center().y))
		for pip in CORE_HITS: game.draw_rect(Rect2(mid - 34 + pip * 17, game.FLOOR - 212, 13, 7), AMBER if pip < core else Color("22363e"))
	if shield_fall >= 0 and shield_fall < 3:
		# It lands on the deck, tips over and is left behind.
		var texture: Texture2D = sprites.shield
		var fall := minf(1, shield_fall / 0.5)
		var lean := clampf((shield_fall - 0.4) / 0.35, 0, 1)
		game.draw_set_transform(Vector2(shield_x - camera, lerpf(game.FLOOR - 175, game.FLOOR - lerpf(56, 38, lean), fall * fall)), lean * lean * 1.5)
		game.draw_texture(texture, -texture.get_size() / 2)
		game.draw_set_transform(Vector2.ZERO)
