extends "res://global/district.gd"
## District three: Signal Ward. Scan beams walk towards the runner and stop just
## above the roof. The REGISTRAR sends back whatever Hush did when it looked,
## and breaks when its deep scan finds nobody there.

const REGISTRAR_SHEET := preload("res://chapter_1/assets/bosses/registrar.png")
const CELL := Vector2(240, 300)
const MOVES := {"hover": [0, 6], "scan": [1, 4], "stamp": [2, 4], "glitch": [3, 4], "down": [4, 2]}
const PALE := Color("e7daff")

# --- Sweepers. A beam's place depends only on how far the runner has come, so
# it always meets the runner at the x written in the course.
const WALK := 0.2
const BEAM_WIDTH := 20.0
const BEAM_GAP := 34.0
const BEAM_NOTICE := 1080.0

# --- The fight ---
const AHEAD := 620.0
const SCAN := 0.9
const COPY_SPEED := 150.0
const COPY_FROM := 540.0
const STAMP := 0.3
## Rows of a copy that are printed, and rows left out after them.
const COPY_LINES := 6
const COPY_GAP := 2
const BACKING := Color("0c0b16")
const COPY_EVERY := 1.15
const DEEP := 3.6
## It keeps scanning until Hush has had a fair chance to be ready again.
const DEEP_READY := 1.4
const FLASH := 0.25
## One round per piece of armor: exchanges before the deep scan, and moves copied in each.
const ROUNDS := [{"scans": 2, "copies": 1}, {"scans": 3, "copies": 1}, {"scans": 2, "copies": 2}, {"scans": 3, "copies": 2}]

const CHAPTER := {
	"id": "signal_ward", "district": 2, "title": "SIGNAL WARD", "runner": "hush", "play": "district", "script": "res://chapter_1/districts/signal_ward.gd",
	"boss": {"id": "registrar", "name": "REGISTRAR", "color": Color("d9ccff"), "sheet": "res://chapter_1/assets/bosses/registrar.png", "cell": Vector2(240, 300), "faces_left": true},
	"collected": "NAMES RECOVERED",
	"objective": "Recover the names in Signal Ward and show the REGISTRAR a blank row.",
	"edge": "ENTANGLEMENT  /  Hush can phase through solid things for 2 seconds.", "kit": [], "perks": [],
	"before": [
		["dispatch", "Hush, I need you to tell me what that ward does. Exactly, please. For the record."],
		["hush", "you sit. it copies your face. it asks your name, very politely"],
		["hush", "then it takes you off every list. job... door... bank... your friends' phones", "sad"],
		["dispatch", "...And you?", "sad"],
		["hush", "the power failed halfway. the city lost my face. i kept the rest... mostly"],
		["dispatch", "And the part you didn't keep?"],
		["hush", "erased. but since only part of me technically exists, i can enter a sort of superposition for a short time... it lets me phase right through things"],
		["dispatch", "Its archive will have a row for everybody it took. Find it. Please."],
		["hush", "i am in there somewhere... it will be strange to meet me", "sad"]
	],
	"calls": [
		{"x": 130, "who": "hush", "line": "walk softly... the beams look at\neverything taller than a cat"},
		{"x": 6700, "who": "hush", "line": "a closed gate. the erased half of me\nis already on the other side"},
		{"x": 8700, "who": "hush", "mood": "sad", "line": "oren... ines...\ntether will want these"},
		{"x": 11120, "who": "unknown", "line": "...cam-cameras on the next roof are\nlooking the oth— other way. go"},
		{"x": 13750, "who": "dispatch", "mood": "panicked", "line": "Who was that? That's not my channel.\nThat's—that's nobody's channel."},
		{"x": 18250, "who": "hush", "mood": "sad", "line": "forty thousand blank rows\ni found mine... it is number nine"},
		{"x": 26150, "who": "dispatch", "mood": "surprised", "line": "Every deletion is signed. Not by the\nward. By The H.E.X.A itself."},
		{"x": 33060, "who": "hush", "line": "it copies whatever i do\nso i will do... nothing at all"},
		{"last": 0, "clock": 3.4, "who": "hush", "mood": "surprised", "line": "wait... they are still here. all of them\nin the half where i do not exist"},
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
		["hush", "i am not giving it to them. i am putting it down", "angry"]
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
## What the REGISTRAR saw in this exchange: "run", "slide" or "jump".
var seen: Array[String] = []
var sent := 0
var scans_left := 0
var pause := 0.0
var flash := 0.0
var blank_flash := false

func configure() -> void:
	folder = "res://chapter_1/assets/districts/signal_ward/"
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

func place(item: Array) -> bool:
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
	for beam in sweepers:
		if not beam.seen and beam.meet - game.x < BEAM_NOTICE:
			beam.seen = true
			game.play_sound("phase")
		if not beam.hit and game.entangled_time <= 0 and body.intersects(beam_rect(beam)):
			beam.hit = true
			hurt("SCANNED")
	sweepers = sweepers.filter(func(beam: Dictionary) -> bool: return beam.meet > game.x - 500)

# --- REGISTRAR -----------------------------------------------------------

func begin_boss() -> void:
	copies.clear()
	seen.clear()
	flash = 0
	_new_round(1.8)

func _new_round(wait: float) -> void:
	scans_left = ROUNDS[boss_armor - armor].scans
	pause = wait
	set_mode("hover")

func copies_wanted() -> int: return ROUNDS[boss_armor - armor].copies
func boss_at() -> Vector2: return Vector2(game.x + AHEAD, game.FLOOR - 170)

func pose_now() -> String: return "jump" if not game.grounded else ("slide" if game.slide else "run")

func update_boss(dt: float, body: Rect2) -> void:
	for copy in copies:
		copy.x -= COPY_SPEED * dt
		if not copy.hit and body.intersects(copy_rect(copy)):
			copy.hit = true
			hurt("HIT BY YOUR OWN COPY")
	copies = copies.filter(func(copy: Dictionary) -> bool: return copy.x > game.x - 420)
	match mode:
		"hover":
			if mode_time < pause: return
			if scans_left > 0 or game.entangle_wait > DEEP_READY:
				scans_left = maxi(0, scans_left - 1)
				seen.clear()
				sent = 0
				set_mode("scan")
			else:
				set_mode("deep")
			game.play_sound("phase")
		"scan":
			if mode_time < SCAN: return
			seen.append(pose_now())
			flash = FLASH
			blank_flash = false
			game.play_sound("land")
			set_mode("scan" if seen.size() < copies_wanted() else "stamp")
		"stamp":
			if sent < seen.size() and mode_time >= STAMP + sent * COPY_EVERY:
				copies.append({"x": game.x + COPY_FROM, "move": seen[sent], "hit": false})
				sent += 1
				game.play_sound("jump")
			if sent == seen.size() and next_copy().is_empty():
				pause = 0.35
				set_mode("hover")
		"deep":
			if mode_time < DEEP: return
			flash = FLASH * 2
			if game.entangled_time > 0:
				blank_flash = true
				_blank_row()
			else:
				blank_flash = false
				hurt("THE DEEP SCAN READ YOU")
				_new_round(0.9)
		"glitch":
			if mode_time >= 1.5: _new_round(0.2)
		"down":
			if mode_time >= 3.0: win()

func _blank_row() -> void:
	break_armor(boss_at() + Vector2(-14, -70))
	if armor > 0:
		set_mode("glitch")
	else:
		copies.clear()
		set_mode("down")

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

func boss_hint() -> String:
	match mode:
		"scan": return "SCANNING. It copies what you do at the flash."
		"stamp":
			var move: String = next_copy().get("move", seen[mini(sent, seen.size() - 1)])
			return "You were in the air. " + slide_words() if move == "jump" else "You were on the roof. Press {jump} to clear the copy."
		"deep":
			if game.entangled_time > 0: return "There is nobody here to read."
			if DEEP - mode_time > game.ENTANGLED - 0.1: return "Deep scan. Wait until it has almost closed."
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

## The poses it has taken, waiting over the runner's head to be sent.
func _draw_taken(color: Color) -> void:
	var art: Object = game.runner_art
	for pip in copies_wanted():
		var box := Rect2(294 + pip * 48, 318, 40, 46)
		var gone := mode == "stamp" and pip < sent
		game.draw_rect(box, Color(BACKING, 0.85))
		game.draw_rect(box, Color(color, 0.35 if gone else 0.95), false, 2)
		if pip >= seen.size() or gone: continue
		var frame: int = art.MOVES.slide[1] - 1 if seen[pip] == "slide" else 2
		# Half size, cut to the middle of the cell.
		var area: Rect2 = Rect2(art.region(seen[pip], frame).position + Vector2(12, 20), Vector2(72, 84))
		game.draw_texture_rect_region(art.SHEETS["hush"], Rect2(box.position + Vector2(2, 2), Vector2(36, 42)), area, Color(9, 9, 9) if game.controls.contrast else Color(9, 1.6, 3))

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
	var pos := Vector2(roundf(copy.x - camera), game.FLOOR - (32 if move == "jump" else 0))
	var place_at := Rect2(pos - Vector2(art.CELL.x - art.FEET.x, art.FEET.y), Vector2(-art.CELL.x, art.CELL.y))
	var sheet: Texture2D = art.SHEETS["hush"]
	var fade := 0.35 if copy.hit else 1.0
	# A hard outline first, so a copy never reads as the real Hush.
	var rim := Color(9, 9, 9, fade) if game.controls.contrast else Color(9, 0.9, 2.2, fade)
	for step in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2)]: _printed(sheet, place_at, art.region(move, frame), step, rim)
	_printed(sheet, place_at, art.region(move, frame), Vector2.ZERO, Color(2.0, 0.8, 1.3, fade))
	if copy.hit or copy.x < game.x: return
	if move == "jump": game.markers.chevron(Vector2(pos.x, game.FLOOR - 12), Vector2.DOWN, AMBER)
	else: game.markers.chevron(Vector2(pos.x, game.FLOOR - (84 if move == "run" else 46)), Vector2.UP, AMBER)

func _draw_scan(lens: Vector2) -> void:
	var t := clampf(mode_time / SCAN, 0, 1)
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
	var t := clampf(mode_time / DEEP, 0, 1)
	var middle := 298.0
	var reach := (middle - 76) * t
	game.draw_rect(Rect2(0, 0, 1280, reach + 76), danger(0.06 + 0.12 * t))
	game.draw_rect(Rect2(0, game.FLOOR - reach, 1280, reach), danger(0.06 + 0.12 * t))
	# The closing lines turn mint once Entanglement would outlast them.
	var edge: Color = game.MINT if DEEP - mode_time < game.ENTANGLED and game.entangle_ready() else danger(0.9)
	for side in [76 + reach, game.FLOOR - reach]:
		game.draw_line(Vector2(0, side), Vector2(1280, side), edge, 4)
		game.draw_line(Vector2(0, side), Vector2(1280, side), Color(1, 0.92, 0.95, 0.9), 1)
	for row in range(1, 9):
		var off := reach * row / 9
		for y in [76 + off, game.FLOOR - off]: game.draw_line(Vector2(0, y), Vector2(1280, y), danger(0.10 + 0.16 * t), 1)
	for ring in 3: game.draw_arc(lens, 30 + ring * 16 + 20 * t, 0, TAU, 6, danger(0.7 - ring * 0.2), 3)

func _sprite(move: String, frame_time: float, pos: Vector2, tint: Color = Color.WHITE) -> void:
	draw_cell(REGISTRAR_SHEET, CELL, MOVES[move][0], int(frame_time) % MOVES[move][1], pos, tint)

func draw_boss(camera: float) -> void:
	for beam in sweepers: _draw_beam(beam, camera)
	if not in_boss() or mode == "away": return
	var pos: Vector2 = boss_at() - Vector2(camera, 0)
	var beat: float = game.clock * 9 if game.motion_enabled else 0.0
	if mode == "hover" and armor == boss_armor and pause > 1: pos.x += 420 * pow(1.0 - clampf(mode_time / 1.3, 0, 1), 2)
	if game.motion_enabled and mode != "down": pos.y += sin(game.clock * 2.4) * 7
	var tint := Color.WHITE.lerp(Color("ffb7cf"), float(boss_armor - armor) / boss_armor * 0.6)
	var lens := pos + Vector2(-15, -50)
	if mode == "deep": _draw_deep(lens)
	if mode == "scan": _draw_scan(lens)
	if mode in ["scan", "stamp"]:
		_draw_taken(danger(0.95))
		_draw_contact()
	match mode:
		"hover": _sprite("hover", beat, pos, tint)
		"scan": _sprite("scan", minf(3, mode_time / SCAN * 4), pos, tint)
		"deep": _sprite("scan", beat if game.motion_enabled else 1.0, pos, tint)
		"stamp":
			# Raise, slam as the copy leaves, hold, lift.
			var part := fposmod(mode_time, COPY_EVERY)
			if sent == seen.size() and part > 0.75 or mode_time > STAMP + (seen.size() - 1) * COPY_EVERY + 0.8: _sprite("hover", beat, pos, tint)
			else: _sprite("stamp", 0 if part < STAMP - 0.06 else (1 if part < STAMP else (2 if part < STAMP + 0.22 else 3)), pos, tint)
		"glitch": _sprite("glitch", minf(3, mode_time / 1.5 * 4) if not game.motion_enabled else mode_time * 9, pos, tint)
		"down":
			# It sinks behind the roof edge, still asking.
			var fall := mode_time * mode_time * 26
			_sprite("down", 0 if mode_time < 0.8 else 1, pos + Vector2(mode_time * 40, fall), Color("a79cc0").lerp(Color(0.65, 0.61, 0.75, 0), clampf((mode_time - 2.0) / 0.9, 0, 1)))
			if game.motion_enabled and int(game.clock * 20) % 4 == 0: game.particles.append({"pos": Vector2(pos.x + camera + 30, pos.y + fall - 40), "vel": Vector2(-90, -120), "life": 0.7, "color": PALE})
	for copy in copies: _draw_copy(copy, camera)
	if flash > 0:
		var power := clampf(flash / FLASH, 0, 1)
		if mode in ["scan", "stamp"]:
			game.draw_rect(Rect2(280, 412, 120, game.FLOOR - 412), Color(1, 0.94, 0.97, 0.3 * power))
			_draw_sample(lens)
		else: game.draw_rect(Rect2(0, 0, 1280, game.FLOOR), Color(PALE if blank_flash else Color("ff9ab4"), (0.45 if game.motion_enabled else 0.25) * power))
