extends RefCounted
## The stage behind a story scene. It plays cutscene_scripts.gd in the district
## itself: runners, machines, props and a camera. story.gd still owns the lines.
##
## Places are scene pixels: 640 is the middle of the opening shot, the roof is
## game.FLOOR. Every line has its own cues; they start when the line does.

const SCRIPTS := preload("res://c1/scenes/cutscene_scripts.gd").SCENES
const ART := preload("res://global/player/runner_art.gd")
const RADIO := preload("res://global/story/mission_radio.gd")
const PORTRAITS := preload("res://global/story/portraits.gd")
const FRAGMENTS := preload("res://c1/hexa/fragments.gd")
const CASE := preload("res://global/assets/effects/packet.png")
## Where a hand holds the loop, inside a 32x22 cell.
const CASE_CELL := Vector2(32, 22)
const CASE_LOOP := Vector2(16, 3)
const HEXA := preload("res://c1/assets/bosses/hexa.png")
const HEXA_CELL := Vector2(360, 400)
## The top of the night sky, above every backdrop.
const SKY := Color("04050e")
## The head of a street lamp, from its foot.
const LAMP_HEAD := Vector2(20, -212)
const PACKET := Color("ffc85c")
const NAMES := ["OREN", "INES", "MARA V.", "TOMAS", "J. OKAFOR", "LENA", "DESMOND", "S. HALE", "IVY", "MILO", "ANA K.", "REMI", "EDITH", "YUSUF", "ELI", "NAOMI", "KOFI", "RUTH"]
const JOG := 230.0
const RUN := 345.0
const FALL := 1500.0
const TYPING := 55.0
const BAR := 548.0
const TOP := 64.0

var game: Node2D
var key := ""
var shown := -1
var time := 0.0
## Seconds since this line began.
var line_time := 0.0
var auto := true
var actors := {}
var order: Array[String] = []
var waiting: Array = []
var cam := Vector2(640, 1)
var goal := Vector2(640, 1)
var cam_speed := 2.2
var shake := 0.0
var flash := 0.0
var fade := 0.0
var dark := 0.0
var dark_goal := 0.0
var packet := {}
var sparks: Array[Dictionary] = []
var loom := -1.0
var sixths := 0
var screens := -1.0
var opened := -1.0
var embers := -1.0
## Since The H.E.X.A took the minds of whoever lies there, and since a radio voice was cut off.
var taken := -1.0
var cutoff := -1.0
var platform_end := INF
## Another district behind the scene, after a cut to a place outside this one.
var elsewhere: RefCounted
var other: Variant = null
var platform: Texture2D
var train := 0.0
var from := 0.0
var bottoms := {}
## The life of the city behind them, which can stop while they go on.
var scenery := 0.0
var frozen := false
## Seconds nobody says anything once this line is out, and whether Next was pressed too early.
var quiet := 0.0
var asked := false
## Somebody's introduction. While there is one, this line has not begun.
var card: RefCounted

func _init(owner_game: Node2D) -> void:
	game = owner_game
	card = preload("res://c1/scenes/introduction.gd").new(owner_game)

func floor_y() -> float: return game.FLOOR
func script_now() -> Dictionary: return SCRIPTS[game.story.chapter().id][game.story.scene]
## Where the roof is on the screen. Higher, when somebody's legs hang over the edge.
func line_y() -> float: return script_now().get("line", 520.0)
func still() -> bool: return not game.motion_enabled

# --- Playing ---------------------------------------------------------------

## Follows story.scene and story.beat. A jump in the story replays up to there.
func sync() -> void:
	var story = game.story
	if story.scene.is_empty(): return
	var now := "%d%s" % [story.index, story.scene]
	if now != key or story.beat < shown:
		key = now
		_clear()
		for cue in script_now().set: _start(cue)
		_settle()
	while shown < story.beat:
		if shown >= 0 and shown < story.beat - 1: _settle()
		shown += 1
		line_time = 0
		quiet = 0
		asked = false
		cutoff = -1
		_finish_waiting()
		card.clear()
		for cue in game.story.with_kept(script_now().cues, "cues")[shown]:
			if cue[0] is String and cue[0] == "still":
				if still(): break
				continue
			if cue.size() > 1 and cue[-2] is String and cue[-2] == "intro":
				if shown == story.beat: card.wait_for(cue[-1], float(cue[0]) if cue.size() > 2 and not still() else 0.0)
				continue
			if cue[0] is float or cue[0] is int: waiting.append([float(cue[0]), cue.slice(1)])
			else: _start(cue)
		_mark_blinks()
		if still() or shown < story.beat: _settle(shown == story.beat)

func _clear() -> void:
	shown = -1
	time = 0
	actors.clear()
	order.clear()
	waiting.clear()
	sparks.clear()
	packet = {}
	cam = Vector2(640, 1)
	goal = cam
	shake = 0
	flash = 0
	fade = 1.0
	dark = 0
	dark_goal = 0
	loom = -1
	sixths = 0
	screens = -1
	opened = -1
	embers = -1
	taken = -1
	cutoff = -1
	platform_end = INF
	platform = null
	train = 0
	scenery = 0
	frozen = false
	quiet = 0
	asked = false
	card.clear()
	from = script_now().get("from", 0.0)
	elsewhere = null
	# Loaded before the scene opens, so that the cut does not wait for it.
	if script_now().has("then_in") and (other == null or other.chapter != script_now().then_in): other = {"chapter": script_now().then_in, "level": load("res://c1/districts/%s.gd" % script_now().then_in).new(game)}

func _finish_waiting(keep_blinks: bool = false) -> void:
	for cue in waiting:
		if not (keep_blinks and cue[2]): _start(cue[1])
	waiting.assign(waiting.filter(func(cue: Array) -> bool: return keep_blinks and cue[2]))

## Marks every light that goes off and on again within this line. That is something being
## said, and not movement, so it keeps its time with reduced motion, and Next waits for it.
func _mark_blinks() -> void:
	for cue in waiting: cue.append(cue[1][0] == "swap" and waiting.filter(func(other: Array) -> bool: return other[1][0] == "swap" and other[1][1] == cue[1][1]).size() > 1)
func blinking() -> bool: return waiting.any(func(cue: Array) -> bool: return cue[2])

## Puts everything where its cues would end.
func _settle(keep_blinks: bool = false) -> void:
	_finish_waiting(keep_blinks)
	for id in order.duplicate():
		if not actors.has(id): continue
		var one: Dictionary = actors[id]
		if one.gone:
			_remove(id)
			continue
		one.x = one.to
		one.y = one.to_y
		one.lift = 0.0
		one.leap = 0.0
		one.alpha = one.to_alpha
		if one.has("then"): one.pose = one.then
		one.erase("then")
	packet.erase("pass")
	cam = goal
	dark = dark_goal
	shake = 0
	flash = 0
	fade = 0
	for name in ["loom", "screens", "opened", "embers", "taken", "cutoff"]:
		if get(name) >= 0: set(name, 99.0)

func _remove(id: String) -> void:
	actors.erase(id)
	order.erase(id)

func _add(id: String, kind: String, data: Dictionary) -> Dictionary:
	if not actors.has(id): order.append(id)
	actors[id] = {"kind": kind, "x": 0.0, "to": 0.0, "y": floor_y(), "to_y": floor_y(), "speed": 0.0, "face": 1, "pose": "idle", "lift": 0.0, "leap": 0.0, "alpha": 1.0, "to_alpha": 1.0, "gone": false, "since": time, "tint": Color.WHITE}
	actors[id].merge(data, true)
	return actors[id]

func _start(cue: Array) -> void:
	match cue[0]:
		"at": _add(cue[1], "runner", {"x": float(cue[2]), "to": float(cue[2]), "face": cue[3] if cue.size() > 3 else 1, "sheet": cue[1]})
		"ghost": _add(cue[1], "runner", {"x": float(cue[3]), "to": float(cue[3]), "face": cue[4] if cue.size() > 4 else 1, "sheet": cue[2], "alpha": 0.0, "to_alpha": 0.72, "tint": Color(0.72, 0.95, 1.5)})
		"prop":
			var id: String = cue[4] if cue.size() > 4 else "%s@%d" % [cue[1], cue[2]]
			_add(id, "prop", {"x": float(cue[2]), "to": float(cue[2]), "y": floor_y() + float(cue[3] if cue.size() > 3 else 0), "to_y": floor_y() + float(cue[3] if cue.size() > 3 else 0), "art": _art(cue[1])})
		"swap": actors[cue[1]].art = _art(cue[2])
		"drone": _add(cue[1], "drone", {"x": float(cue[2]), "to": float(cue[2]), "y": float(cue[3]), "to_y": float(cue[3]), "sort": cue[4] if cue.size() > 4 else "scout"})
		"boss": _add("boss", "boss", {"x": float(cue[1]), "to": float(cue[1]), "face": -1, "pose": cue[2], "ground": cue.size() < 4, "y": float(cue[3]) if cue.size() > 3 else floor_y(), "to_y": float(cue[3]) if cue.size() > 3 else floor_y()})
		"go":
			var one: Dictionary = actors[cue[1]]
			one.to = float(cue[2])
			one.speed = float(cue[3]) if cue.size() > 3 else JOG
			if one.kind == "runner":
				if one.to != one.x: one.face = 1 if one.to > one.x else -1
				one.pose = "run"
				one["then"] = "idle"
		"leap":
			var one: Dictionary = actors[cue[1]]
			one.to = float(cue[2])
			one.speed = float(cue[4]) if cue.size() > 4 else RUN
			one.leap = 0.0001
			one["from"] = one.x
			one["high"] = float(cue[3])
			one.face = 1 if one.to >= one.x else -1
			one.pose = "jump"
			one["then"] = "idle"
		"drop":
			# Comes down from above the frame.
			var one: Dictionary = actors[cue[1]]
			one.lift = 420.0
			one["fall"] = 0.0
			one.pose = "jump"
			one["then"] = "idle"
		"glide":
			var one: Dictionary = actors[cue[1]]
			one.to = float(cue[2])
			one.to_y = float(cue[3])
			one["ease"] = float(cue[4]) if cue.size() > 4 else 2.0
		"pose":
			actors[cue[1]].pose = cue[2]
			actors[cue[1]].since = time
			actors[cue[1]].erase("then")
		"collapse", "wake":
			# Down like somebody who has lost, or up again the same way.
			actors[cue[1]].pose = cue[0]
			actors[cue[1]].since = time
			actors[cue[1]]["then"] = "lying" if cue[0] == "collapse" else "idle"
		"halt":
			# Stops dead, or at the end of the way if still coming in.
			var one: Dictionary = actors[cue[1]]
			one.pose = "idle" if one.x == one.to else "run"
			if one.x != one.to: one["then"] = "idle"
		"freeze": frozen = true
		"thaw": frozen = false
		"quiet": quiet = cue[1]
		"face": actors[cue[1]].face = cue[2]
		"fadein":
			actors[cue[1]].alpha = 0.0
			actors[cue[1]].to_alpha = cue[2] if cue.size() > 2 else 1.0
		"alpha": actors[cue[1]].to_alpha = cue[2]
		"vanish":
			actors[cue[1]].to_alpha = 0.0
			actors[cue[1]].gone = true
		"gone": _remove(cue[1])
		"tint": actors[cue[1]].tint = cue[2]
		"cam":
			goal = Vector2(cue[1], cue[2])
			cam_speed = cue[3] if cue.size() > 3 else 2.2
		"jumpcut":
			goal = Vector2(cue[1], cue[2])
			cam = goal
			fade = 1.0
		"elsewhere":
			elsewhere = other.level
			from = cue[1]
		"hold": packet = {"by": cue[1]}
		"put": packet = {"at": Vector2(cue[1], floor_y() - 14 + (cue[2] if cue.size() > 2 else 0))}
		"slip": packet = {"at": Vector2(cue[1], floor_y() - 14), "pass": 0.0, "start": _packet_place()}
		"pass": packet = {"by": cue[2], "pass": 0.0, "start": _packet_place()}
		"lose": packet = {}
		"open": opened = 0.0
		"close": opened = -1.0
		"shake":
			if not still(): shake = cue[1]
		"flash":
			if not still(): flash = 1.0
		"dark": dark_goal = cue[1]
		"sound": game.play_sound(cue[1])
		"sparks": _burst(cue[1], cue[2] if cue.size() > 2 else 18)
		"loom": loom = 0.0
		"sixths":
			sixths = cue[1]
		"screens": screens = 0.0
		"embers": embers = 0.0
		"taken": taken = 0.0
		"cutoff": cutoff = 0.0
		"platform":
			platform_end = float(cue[1])
			platform = _art(cue[2] + "/roof")
			train = float(cue[3])

func _art(name: String) -> Texture2D:
	var level = game.district_course
	if level.sprites.has(name): return level.sprites[name]
	return load((level.folder.trim_suffix("/").get_base_dir() + "/" if "/" in name else level.folder) + name + ".png")

func update(dt: float) -> void:
	sync()
	if game.story.scene.is_empty(): return
	if card.busy():
		card.update(dt)
		if not card.busy(): game.story._refresh()
		if card.showing(): return  # Everybody waits.
	else: line_time += dt
	time += dt
	if not frozen: scenery += dt
	for cue in waiting.duplicate():
		cue[0] -= dt
		if cue[0] <= 0:
			waiting.erase(cue)
			_start(cue[1])
	if still(): return
	cam = cam.lerp(goal, 1.0 - exp(-dt * cam_speed))
	dark = move_toward(dark, dark_goal, dt * 0.6)
	shake = maxf(0, shake - dt * 9)
	flash = maxf(0, flash - dt * 1.8)
	fade = maxf(0, fade - dt * 1.3)
	for name in ["loom", "screens", "opened", "embers", "taken", "cutoff"]:
		if get(name) >= 0: set(name, get(name) + dt)
	if packet.has("pass"):
		packet.pass += dt / 0.55
		if packet.pass >= 1: packet.erase("pass")
	for spark in sparks:
		spark.life -= dt
		spark.speed.y += 620 * dt
		spark.at += spark.speed * dt
		if spark.at.y > floor_y() - 2 and spark.speed.y > 0: spark.speed.y *= -0.35
	sparks = sparks.filter(func(spark: Dictionary) -> bool: return spark.life > 0)
	for id in order.duplicate(): _move(id, actors[id], dt)

func _move(id: String, one: Dictionary, dt: float) -> void:
	one.alpha = move_toward(one.alpha, one.to_alpha, dt * 1.4)
	if one.gone and one.alpha <= 0:
		_remove(id)
		return
	if one.has("fall"):
		one.fall += FALL * dt
		one.lift -= one.fall * dt
		if one.lift <= 0:
			one.lift = 0.0
			one.erase("fall")
			_land(one)
		return
	if one.has("ease"):
		var part := 1.0 - exp(-dt * float(one.ease))
		one.x = lerpf(one.x, one.to, part)
		one.y = lerpf(one.y, one.to_y, part)
		return
	if one.leap > 0:
		var span := maxf(40, absf(one.to - one.from))
		one.leap = minf(1, one.leap + dt * one.speed / span)
		one.x = lerpf(one.from, one.to, one.leap)
		one.lift = sin(one.leap * PI) * one.high
		if one.leap >= 1:
			one.leap = 0.0
			one.lift = 0.0
			_land(one)
		return
	if one.pose == "land" and one.has("then") and time - one.since > 0.24:
		one.pose = one.then
		one.erase("then")
	if one.pose in ["collapse", "wake"] and time - one.since > ART.MOVES.defeat[1] / ART.DEFEAT_FPS:
		one.pose = one.then
		one.erase("then")
	if one.x != one.to and one.speed > 0:
		one.x = move_toward(one.x, one.to, one.speed * dt)
		if one.x == one.to and one.has("then"):
			one.pose = one.then
			one.erase("then")

func _land(one: Dictionary) -> void:
	one.pose = "land"
	one.since = time
	game.play_sound("land")

func _burst(id: String, count: int) -> void:
	if still() or not actors.has(id): return
	var one: Dictionary = actors[id]
	for i in count:
		var angle := randf_range(-PI, 0)
		sparks.append({"at": Vector2(one.x + randf_range(-60, 60), one.y - randf_range(30, 110) if one.kind != "drone" else one.y), "speed": Vector2(cos(angle), sin(angle)) * randf_range(80, 330), "life": randf_range(0.4, 1.1)})

## Seconds a line stays before the next one plays by itself.
func reading() -> float: return game.story.line()[1].length() * (1.0 / TYPING + 0.045) + 1.7 + quiet
func typed() -> int: return 0 if card.busy() else -1 if still() else int(line_time * TYPING)
## The last line waits: starting a level is always the player's choice.
func wants_next() -> bool:
	if card.busy() or blinking(): return false
	if asked: return (quiet <= 0 or line_time > quiet_until()) and not cutting() and (cutoff < 0 or cutoff > 0.5 or still())
	return auto and not game.story.last_line() and line_time > reading()
func quiet_until() -> float: return quiet + (0.0 if still() else game.story.line()[1].length() / TYPING)
## A voice that has not been cut off yet, although it is going to be.
func cutting() -> bool: return waiting.any(func(cue: Array) -> bool: return cue[1][0] == "cutoff")
## An early press waits for the silence to end. A second one goes on at once.
func keeps_quiet() -> bool:
	if shown != game.story.beat: return false
	if blinking():
		# The lights come at once, and nobody presses past them.
		if not asked:
			var first: float = waiting.filter(func(cue: Array) -> bool: return cue[2]).map(func(cue: Array) -> float: return cue[0]).min()
			for cue in waiting:
				if cue[2]: cue[0] -= maxf(0, first - 0.15)
		asked = true
		return true
	if cutting():
		# An early press is what cuts it off, so nobody misses that it was.
		var left: float = waiting.filter(func(cue: Array) -> bool: return cue[1][0] == "cutoff")[0][0]
		for cue in waiting: cue[0] -= maxf(0, left - 0.05)
		asked = true
		return true
	if quiet <= 0 or asked or line_time > quiet_until(): return false
	asked = true
	return true

# --- Drawing ---------------------------------------------------------------

func _px(x: float) -> float: return x - cam.x + 640

func draw() -> void:
	sync()
	_draw_scene()
	card.draw()

func _draw_scene() -> void:
	var level = elsewhere if elsewhere != null else game.district_course
	var zoom := cam.y
	var jolt := Vector2(sin(time * 110), cos(time * 91)) * shake if game.controls.use_shake else Vector2.ZERO
	# The roof stays on one line of the screen, however close the camera is.
	var origin := Vector2(640 - 640 * zoom, line_y() - floor_y() * zoom) + jolt
	game.draw_set_transform(origin, 0, Vector2(zoom, zoom))
	var world := from + cam.x - 640
	var high: float = script_now().get("high", 0.0)
	if high > 0:
		game.draw_rect(Rect2(-10, -10, 1300, 760), SKY)
		game.draw_set_transform(origin + Vector2(0, high * zoom), 0, Vector2(zoom, zoom))
	level.draw_back(world + (time * train * 0.4))
	game.draw_set_transform(origin, 0, Vector2(zoom, zoom))
	if loom >= 0: _draw_loom()
	if screens >= 0: _draw_screens()
	if platform != null: _draw_train(world)
	else: level.draw_roof(-2, 1284, world)
	if dark > 0: game.draw_rect(Rect2(-10, -10, 1300, 760), Color(0.01, 0.012, 0.04, dark))
	if script_now().get("lamplight", false): _draw_lamplight()
	for kind in ["prop", "boss", "drone", "runner"]:
		for id in order:
			if actors[id].kind == kind: _draw_actor(id, actors[id])
	if embers >= 0: _draw_embers()
	if taken >= 0: _draw_taken()
	_draw_packet()
	for spark in sparks:
		var at := Vector2(_px(spark.at.x), spark.at.y).round()
		game.draw_rect(Rect2(at, Vector2(3, 2)), Color("ffd06a") if spark.life > 0.4 else Color("ff7a3c"))
	game.draw_set_transform(Vector2.ZERO)
	if sixths > 0: _draw_sixths()
	_draw_call()
	if flash > 0: game.draw_rect(Rect2(0, 0, 1280, 720), Color(1, 0.93, 0.95, flash * 0.8))
	if fade > 0: game.draw_rect(Rect2(0, 0, 1280, 720), Color(0.01, 0.012, 0.03, minf(1, fade * 1.4)))
	game.draw_rect(Rect2(0, 0, 1280, TOP), Color("05070f"))
	game.draw_rect(Rect2(0, BAR, 1280, 720 - BAR), Color("05070f"))

func _frame(count: int, fps: float) -> int: return posmod(int(time * fps), count) if not still() else 0

func _draw_actor(id: String, one: Dictionary) -> void:
	var x := roundf(_px(one.x))
	if x < -400 or x > 1680: return
	var tint: Color = one.tint
	tint.a = one.alpha
	match one.kind:
		"prop": game.draw_texture(one.art, Vector2(x - one.art.get_width() / 2.0, one.y - one.art.get_height()).round(), tint)
		"drone":
			var bob: float = 0.0 if still() else sin(time * 3 + one.x * 0.01) * 5
			game.art.drone(game, Vector2(x, one.y + bob), time, one.sort)
		"boss": _draw_boss(x, one, tint)
		"runner": _draw_runner(id, x, one, tint)

## What a lit lamp throws on the roof under it, in hard steps.
func _draw_lamplight() -> void:
	for id in order:
		var one: Dictionary = actors[id]
		if one.kind != "prop" or one.art != _art("lamp_lit"): continue
		var head := Vector2(roundf(_px(one.x)), one.y) + LAMP_HEAD
		for step in 3:
			var wide := 62.0 - step * 14
			game.draw_colored_polygon(PackedVector2Array([head + Vector2(-9 + step * 2, 0), head + Vector2(9 - step * 2, 0), Vector2(head.x + wide, one.y), Vector2(head.x - wide, one.y)]), Color(PACKET, 0.10))
			game.draw_circle(head, 34 - step * 9, Color(PACKET, 0.08))
			game.draw_rect(Rect2(head.x - wide, one.y, wide * 2, 5), Color(PACKET, 0.22))

func _draw_runner(id: String, x: float, one: Dictionary, tint: Color) -> void:
	var move: String = one.pose
	var frame := 0
	match move:
		"idle": frame = _frame(6, 6.0)
		"run": frame = ART.run_frame(time * clampf(one.speed / RUN, 0.55, 1)) if not still() else 0
		"jump": frame = ART.air_frame(2 if one.has("fall") else (0 if one.leap < 0.35 else (1 if one.leap < 0.6 else 2)), 0.0 if still() else time)
		"land", "hurt": frame = mini(int((time - one.since) / 0.12), ART.MOVES[move][1] - 1)
		"crouch":
			move = "land"
			frame = 0
		"collapse", "wake", "lying":
			var last: int = ART.MOVES.defeat[1] - 1
			frame = last if move == "lying" else ART.defeat_frame(time - one.since)
			if move == "wake": frame = last - frame
			move = "defeat"
		"sit": frame = posmod(int(scenery * 5 + one.x * 0.07), 6) if not still() else 0  # Not all at once.
		_: frame = _frame(ART.MOVES[move][1], 10.0)
	var area := ART.region(move, frame)
	var foot := Vector2(x, roundf(one.y - one.lift))
	if move == "sit": foot.y += ART.SEAT
	elif one.lift <= 0 and one.kind == "runner": game.draw_rect(Rect2(x - 17, one.y - 1, 34, 3), Color(0, 0, 0, 0.35 * tint.a))
	var flicker: bool = one.sheet == "hush" and tint.a < 0.9 and not still()
	if flicker and int(time * 13) % 5 == 0: foot.x += 5
	if ART.RIMS.has(one.sheet): _stamp(ART.RIMS[one.sheet], foot, area, one.face, Color(tint, 0.8 * tint.a))
	# In the dark a thin edge of light keeps them readable.
	if dark > 0.2 or (elsewhere if elsewhere != null else game.district_course).backdrop_fill == Color("04050d"):
		for step in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, -1)]: _stamp(sheet_of(one.sheet), foot + step, area, one.face, Color(6, 6.5, 9, 0.4 * tint.a))
	if one.sheet == "switch": ART.glitch(game, ART.SHEETS.switch, foot, area, tint, 0.0 if still() else time, one.face)
	else: _stamp(sheet_of(one.sheet), foot, area, one.face, tint)
	if game.story.line()[0] == id and one.to_alpha > 0.5:
		_draw_voice(foot - Vector2(0, 88), ART.COLORS[id])
		_draw_mood(foot - Vector2(0, 88))

## The runners, and the five who built the Span with Tether.
func sheet_of(who: String) -> Texture2D: return ART.SHEETS[who] if ART.SHEETS.has(who) else ART.CREW[who]

## Mirrors around the feet, which are not in the middle of the cell.
func _stamp(sheet: Texture2D, foot: Vector2, area: Rect2, face: int, tint: Color) -> void:
	var left := ART.FEET.x if face > 0 else ART.CELL.x - ART.FEET.x
	game.draw_texture_rect_region(sheet, Rect2(foot - Vector2(left, ART.FEET.y), Vector2(ART.CELL.x * face, ART.CELL.y)), area, tint)

## Nobody here has a mouth to move, so three bars show who is talking.
func _draw_voice(at: Vector2, tint: Color) -> void:
	var talking: bool = not still() and typed() < game.story.line()[1].length()
	for i in 3:
		var tall := 3.0 + (absf(sin(time * 13 + i * 1.9)) * 8 if talking else 0.0)
		game.draw_rect(Rect2(at.x - 7 + i * 6, roundf(at.y - tall / 2), 3, roundf(tall)), tint)

## Their mood, over their head for the first moments of the line.
func _draw_mood(at: Vector2) -> void:
	var mood: String = game.story.mood()
	if mood == "calm" or (not still() and line_time > 2.2): return
	var pop := 0.0 if still() else 6.0 * maxf(0, 1 - line_time * 7)
	var area := PORTRAITS.area("vesper", mood, 0.0 if still() else line_time)
	# The marks sit in the upper left corner of their cells.
	game.draw_texture_rect_region(PORTRAITS.MARKS, Rect2(at + Vector2(-9, -26 + pop), Vector2(20, 24)), Rect2(area.position, Vector2(20, 24)))

func _draw_boss(x: float, one: Dictionary, tint: Color) -> void:
	var boss: Dictionary = game.story.chapter().boss
	var level = game.district_course
	# A Governor whose second stage has its own sheet says which one a pose is on.
	var own: Array = level.scene_move(one.pose) if level.has_method("scene_move") else [load(boss.sheet), level.MOVES[one.pose]]
	var sheet: Texture2D = own[0]
	var row: Array = own[1]
	var frame := _frame(row[1], 7.0)
	var first: int = row[2] if row.size() > 2 else 0
	if one.pose in ["down", "fall", "kneel", "out"]:
		# It goes down once and stays down. Whoever lay there when the scene began does not get up for it.
		frame = row[1] - 1 if still() or one.since < 0.1 else mini(row[1] - 1, int((time - one.since) / 0.16))
	var area := Rect2(Vector2(first + frame, row[0]) * boss.cell, boss.cell)
	var y: float = one.y
	if one.ground: y -= _bottom(sheet, Rect2(Vector2(first + row[1] - 1, row[0]) * boss.cell, boss.cell))
	else: y -= boss.cell.y / 2 - (0.0 if still() else sin(time * 2) * 6)
	game.draw_texture_rect_region(sheet, Rect2(Vector2(x - boss.cell.x / 2, y).round(), boss.cell), area, tint)
	if game.story.line()[0] == boss.id: _draw_voice(Vector2(x, y - 4), boss.color)
	if not still() and one.ground and posmod(int(time * 20), 23) < 2: _burst("boss", 3)

## Lowest painted row of a cell, so that wrecks lie on the roof.
func _bottom(sheet: Texture2D, area: Rect2) -> float:
	var id := "%s%s" % [sheet.resource_path, area]
	if not bottoms.has(id):
		var image := sheet.get_image()
		if image.is_compressed(): image.decompress()
		bottoms[id] = float(image.get_region(Rect2i(area)).get_used_rect().end.y)
	return bottoms[id]

func _packet_place() -> Vector2:
	if packet.has("at"): return packet.at
	if not packet.has("by") or not actors.has(packet.by): return Vector2(640, floor_y() - 260)
	var one: Dictionary = actors[packet.by]
	if one.kind == "drone": return Vector2(one.x, one.y + 14)
	if one.kind == "prop": return Vector2(one.x, one.y - one.art.get_height() - 14)
	# It hangs from the front hand, which swings in a run and drops in a crouch.
	var hand: Vector2 = ART.CARRY.get("land" if one.pose == "crouch" else one.pose, ART.CARRY.idle)
	if one.pose == "run": hand = ART.CARRY_RUN[ART.run_frame(time * clampf(one.speed / RUN, 0.55, 1)) if not still() else 0]
	return Vector2(one.x + hand.x * one.face, one.y + hand.y - one.lift)

func _draw_packet() -> void:
	if packet.is_empty(): return
	var place := _packet_place()
	if packet.has("pass"):
		place = packet.start.lerp(place, packet.pass)
		place.y -= sin(packet.pass * PI) * 46
	var at := Vector2(_px(place.x), place.y).round()
	var pulse: float = 0.5 if still() else 0.5 + 0.3 * sin(time * 4)
	# `at` is the loop; the seal is 8 pixels below it.
	var seal := at + Vector2(0, 8)
	for ring in 3: game.draw_circle(seal, 5 + ring * 4, Color(PACKET, 0.09 * pulse))
	if opened >= 0: _draw_names(seal)
	var frame := 0 if opened < 0 else (1 if opened < 0.25 else 2)
	game.draw_texture_rect_region(CASE, Rect2(at - CASE_LOOP, CASE_CELL), Rect2(Vector2(CASE_CELL.x * frame, 0), CASE_CELL))

## The voters' roll: every name in it rises out of the open packet.
func _draw_names(at: Vector2) -> void:
	var out := clampf(opened / 1.2, 0, 1)
	game.draw_colored_polygon(PackedVector2Array([at + Vector2(-6, -5), at + Vector2(6, -5), at + Vector2(120 * out + 7, -260 * out - 6), at + Vector2(-120 * out - 7, -260 * out - 6)]), Color(PACKET, 0.13))
	for i in 26:
		var rise := fposmod(i * 0.137 + (0.0 if still() else time * 0.11), 1.0)
		if rise > out: continue
		var side := (fposmod(i * 0.381, 1.0) - 0.5) * 2
		var pos := at + Vector2(side * (12 + 86 * rise) - 14, -14 - 236 * rise)
		game.text_at(NAMES[i % NAMES.size()], pos.round(), 8, Color(1, 0.9, 0.62, sin(rise * PI)))

## A voice on the radio stands over the scene as a projected screen.
func _draw_call() -> void:
	var who: String = game.story.line()[0]
	if not RADIO.CHANNELS.has(who) or script_now().get("hide", "") == who: return
	var channel: Dictionary = RADIO.CHANNELS[who]
	var grow := 1.0 if still() else clampf(line_time / 0.22, 0, 1)
	if cutoff >= 0: grow *= 1 - cutoff / 0.18
	if grow <= 0: return
	var host := Vector2(640, line_y() - 60 * cam.y)
	for id in order:
		if actors[id].kind != "runner" or actors[id].to_alpha < 0.5: continue
		var x: float = 640 + (actors[id].x - cam.x) * cam.y
		if x < 90 or x > 1190: continue
		host = Vector2(x + 12 * cam.y * actors[id].face, line_y() - 40 * cam.y)
		break
	var side := 192.0
	var middle := Vector2(clampf(host.x, 200, 1080), TOP + 24 + side / 2)
	var card := Rect2(middle - Vector2(side, side * grow) / 2, Vector2(side, side * grow)).abs()
	var wave: float = 1.0 if still() else 0.85 + 0.15 * sin(time * 31)
	game.draw_colored_polygon(PackedVector2Array([host, Vector2(card.position.x, card.end.y), card.end]), Color(channel.color, 0.10 * wave))
	game.draw_circle(host, 5, Color(channel.color, 0.8))
	var tint := Color(1, 1, 1, 0.94 * wave)
	game.draw_rect(card.grow(4), Color("070b19"))
	game.draw_texture_rect_region(PORTRAITS.SHEETS[who], card, PORTRAITS.area(who, game.story.mood(), 0.0 if still() else line_time), tint)
	for y in range(int(card.position.y), int(card.end.y), 4): game.draw_rect(Rect2(card.position.x, y, side, 1), Color(0.02, 0.03, 0.08, 0.35))
	game.draw_rect(card.grow(3), Color(channel.color, 0.9), false, 2)

## The train and the platform next to it.
func _draw_train(world: float) -> void:
	var edge := _px(platform_end)
	var car := _art("archive/car")
	var offset := fposmod(world + time * train, 208.0)
	var x := -offset
	while x < 1290:
		if x + 192 > edge - 20: game.draw_texture(car, Vector2(roundf(x), floor_y()))
		x += 208
	if edge <= 0: return
	var step := float(platform.get_width())
	var tile := -fposmod(world, step)
	while tile < edge:
		var wide := minf(step, edge - tile)
		game.draw_texture_rect_region(platform, Rect2(roundf(tile), floor_y(), wide, 200), Rect2(0, 0, wide, 200))
		tile += step
	game.draw_rect(Rect2(edge - 4, floor_y(), 4, 200), Color("05070f"))

## HEXA getting up behind the skyline.
func loom_up() -> float: return 1.0 - pow(1.0 - clampf(loom / 3.4, 0, 1), 3)
func loom_middle() -> Vector2: return Vector2(_px(1000) * 0.6 + 640 * 0.4, floor_y() + 210 - 420 * loom_up())
func _draw_loom() -> void:
	var up := loom_up()
	var size := HEXA_CELL * 1.15
	var middle := loom_middle()
	for ring in 6: game.draw_circle(middle, 150 + ring * 34, Color(1, 0.16, 0.36, 0.05 * up))
	game.draw_texture_rect_region(HEXA, Rect2((middle - size / 2).round(), size), Rect2(Vector2(_frame(6, 6.0), 0) * HEXA_CELL, HEXA_CELL), Color(0.72, 0.55, 0.75))
	if still(): return
	for i in 24:
		var part := fposmod(time * 0.35 + i * 0.137, 1.0)
		var angle := i * 2.4
		var at := middle + Vector2(cos(angle), sin(angle)) * (320 * (1 - part) + 90)
		FRAGMENTS.tumble(game, at + Vector2(12, 12), i, part * 2 + i * 0.17, Color(1, 1, 1, sin(part * PI)), 0.7)

## What it takes of them: a string of lights in their own colour, from where they lie into its mask.
func _draw_taken() -> void:
	if still(): return
	var to := loom_middle() - Vector2(0, 40)
	for k in order.size():
		var one: Dictionary = actors[order[k]]
		if one.kind != "runner" or one.pose not in ["collapse", "lying"]: continue
		var start := Vector2(_px(one.x) + 14, one.y - 18)
		for i in 12:
			var part := (taken - 0.25 - k * 0.09 - i * 0.05) / 1.1
			if part <= 0 or part >= 1: continue
			var at := start.lerp(to, part * part) - Vector2(0, sin(part * PI) * 60)
			var wide := 6.0 - floorf(i / 3.0)
			game.draw_rect(Rect2((at - Vector2(wide, wide) / 2).round(), Vector2(wide, wide)), Color(ART.COLORS[order[k]], 1 - i * 0.06))

## People's names on every wall of the city. No faces up close, only their light.
func _draw_screens() -> void:
	var names := ["OREN", "INES", "MARA", "TOMAS", "ELI", "RUTH", "KOFI", "NAOMI"]
	for i in names.size():
		var on := clampf((screens - i * 0.22) / 0.35, 0, 1)
		if on <= 0: continue
		var tall := 150.0 + (i * 37) % 60
		var area := Rect2(roundf(_px(i * 205 - 60) * 0.7 + 110), 92.0 + (i * 53) % 90, 104, tall)
		if on < 1 and int(screens * 30) % 3 == 0: continue
		for glow in 3: game.draw_rect(area.grow(8 * (glow + 1)), Color(1, 0.75, 0.3, 0.05))
		game.draw_rect(area.grow(3), Color("0b0d16"))
		game.draw_rect(area, Color("8a4a1c"))
		var head := Vector2(area.get_center().x, area.position.y + tall * 0.36)
		game.draw_circle(head, 21, Color("ffd98a"))
		game.draw_rect(Rect2(head.x - 8, head.y + 16, 16, 14), Color("ffd98a"))
		game.draw_colored_polygon(PackedVector2Array([head + Vector2(-13, 28), head + Vector2(13, 28), head + Vector2(38, 44), Vector2(head.x + 40, area.end.y - 26), Vector2(head.x - 40, area.end.y - 26), head + Vector2(-38, 44)]), Color("ffd98a"))
		game.draw_rect(Rect2(area.position.x, area.end.y - 26, 104, 26), Color("2a1608"))
		var wide: float = game.font.get_string_size(names[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		game.text_at(names[i], Vector2(head.x - wide / 2, area.end.y - 7), 18, Color("ffe9b0"))
		for y in range(int(area.position.y), int(area.end.y), 4): game.draw_rect(Rect2(area.position.x, y, 104, 1), Color(0.2, 0.08, 0.02, 0.35))

## Six sides around one mind. Switch shows how many have gone home.
func _draw_sixths() -> void:
	var middle := Vector2(640, 178) if game.story.line()[0] not in ["switch", "unknown"] else Vector2(930, 178)
	for i in 6:
		var angle := -PI / 2 + i * PI / 3
		var at := middle + Vector2(cos(angle), sin(angle)) * 62
		var on := i < sixths and (still() or line_time > i * 0.3)
		var points := PackedVector2Array()
		for k in 7: points.append(at + Vector2(sin(k * PI / 3), cos(k * PI / 3)) * 31)
		game.draw_colored_polygon(points.slice(0, 6), Color("5c0f36") if on else Color("10142a"))
		game.draw_polyline(points, Color("ff3566") if on else Color("40386e"), 3)
		if on: game.draw_circle(at, 7, Color("ffc4ce"))

func _draw_embers() -> void:
	if still(): return
	for i in 34:
		var part := fposmod(time * (0.12 + i % 5 * 0.02) + i * 0.173, 1.0)
		var at := Vector2(fposmod(i * 97.0 + sin(time + i) * 14, 1280), floor_y() - part * 420)
		game.draw_rect(Rect2(at.round(), Vector2(3, 3)), Color(1, 0.5 + 0.3 * sin(i), 0.15, sin(part * PI) * minf(1, embers)))
