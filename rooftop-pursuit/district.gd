extends RefCounted
## Base for story districts: sections with checkpoints, authored obstacles,
## collectables, three stumbles and a boss. See docs/chapters.md.
## A district extends this, fills in configure(), and overrides the boss hooks.

const BODY := preload("res://runner_body.gd")
const SET_PIECES := preload("res://set_pieces.gd")
const STRIKES := 3
const HURT_TIME := 1.0
const STUMBLE := 0.24
const BOUNCE := -1000.0
## Pad width, and how high its surface is above the roof.
const PAD := Vector2(150, 52)
const TOWER := Vector2(70, 230)
## Put a tower this far after a pad's left edge and any bounce clears it.
const TOWER_AFTER := 237.0
const SNARE_AHEAD := 640.0
const SNARE_FALL := 0.7
const AMBER := Color("ffbe51")
const DANGER := Color("ff4f7d")

## Checkpoint of the third objective, and where it starts when it is loaded.
const LAST := 7
const LAST_FROM := 52000.0

var game: Node2D

# --- Filled in by configure() ---
## Folder with this district's art, ending in "/".
var folder := ""
## Where each section starts. The last one is the boss.
var sections: Array = [100.0]
var section_names: Array = [""]
var section_hints: Array = [""]
## [x, kind, value]. Kinds are listed in docs/chapters.md.
var course: Array = []
## [from x, to x, text]. {jump} {slide} {phase} {grapple} {fire} become the player's keys.
var hints: Array = []
var low_skins: Array = []
var high_skins: Array = []
## One low skin per section, for the obstacle under each climb.
var climb_skins: Array = []
var pad_sprite := "awning"
var tower_sprite := "transformer"
var snare_skin := "net"
var extra_sprites: Array = []
var collect_name := "PARCELS"
var collect_words := "PARCEL DELIVERED"
var stumble_words := "THE PATROL CAUGHT YOU"
var armed := false
var boss_armor := 5
var boss_stumble := ["CAUGHT", "Watch the warnings."]
## How often each boss move is spelled out before the player has to read it alone.
var lessons := 2
## Shown once a move has been taught.
var boss_watch := "Watch how it moves."
## A boss that says nothing about what to do: no hints, no words on its lanes, no arrows.
var quiet_boss := false
var ledge_post := Color("241a33")
## Colour of the smoke below the roofs.
var smoke := Color("b89ac0")
var backdrop_fill := Color("0d0616")
## The sides of a gap.
var roof_edge := Color("5a3350")
## Backdrops shift towards this colour as the district goes on.
var late_tint := Color("8d86bd")

# --- State ---
var pieces: RefCounted
var life: RefCounted
## How often each boss move has been spelled out. Kept when the fight is retried.
var taught := {}
var section := 0
var strikes := STRIKES
var hurt_time := 0.0
var pads: Array[float] = []
var towers: Array[Dictionary] = []
var doors: Array[Dictionary] = []
var snares: Array[float] = []
var delivered := 0
var sprites := {}
var armor := 0
var mode := "away"
var mode_time := 0.0
## The third objective while it runs, from objectives/.
var last: RefCounted
var last_done := false

func _init(owner_game: Node2D) -> void:
	game = owner_game
	pieces = SET_PIECES.new(self)
	configure()
	life = preload("res://city_life.gd").new(game, folder.trim_suffix("/").get_file())
	armor = boss_armor
	for id in ["far", "mid", "near", "roof", "door", "door_lit", "parcel", "gantry", pad_sprite, tower_sprite, snare_skin] + low_skins + high_skins + extra_sprites:
		if not id.is_empty() and not sprites.has(id): sprites[id] = load(folder + id + ".png")

# --- Hooks to override ---------------------------------------------------

func configure() -> void: pass
## Return true if this course entry was handled here.
func place(_item: Array) -> bool: return false
func begin_boss() -> void: pass
## Where on the screen the runner stands.
func view() -> float: return game.VIEW
func update_boss(_dt: float, _body: Rect2) -> void: pass
func boss_hint() -> String: return ""
## Runs every tick in every section, before the boss.
func update_extra(_dt: float, _body: Rect2) -> void: pass
## Behind the runner, after roofs and props / in front of obstacles.
func draw_extra(_camera: float) -> void: pass
## Over everything, the HUD included.
func draw_front() -> void: pass
func hides_hud() -> bool: return false
## True when a press means something else than a jump right now.
func takes_jump() -> bool: return false
func draw_boss(_camera: float) -> void: pass
## Player shots. Return true to use the shot up. `sweep` is its path this tick.
func shot_at(_sweep: Rect2) -> bool: return false
## Called by gunplay for each shot in flight.
func hit_shot(shot: Dictionary, sweep: Rect2, _before_x: float = INF) -> bool:
	if shot.get("spent", false) or not (last.shot_at(sweep) if last != null else shot_at(sweep)): return false
	shot.spent = true
	return true

## Whether the radio shows Switch as they are.
func unmasked() -> bool: return false
## Return true if a fall was dealt with here.
func fell() -> bool: return last != null and last.fell()

## Running speed multiplier.
func pace() -> float: return last.pace() if last != null else 1.0
func gravity() -> float: return pieces.gravity(game.GRAVITY)
func runner() -> String: return game.story.chapter().runner
## Return true to ignore a hit.
func shrug_off() -> bool: return last.over if last != null else mode == "down"

# --- Course --------------------------------------------------------------

func boss_section() -> int: return sections.size() - 1
func in_boss() -> bool: return section == boss_section() and last == null
func title() -> String: return last.name if last != null else section_names[section]
func door_total() -> int: return course.filter(func(item: Array) -> bool: return item[1] == "door").size()

func section_at(at_x: float) -> int:
	var found := 0
	for index in sections.size():
		if at_x >= sections[index]: found = index
	return found

func setup(from: int, carried: int) -> void:
	section = clampi(from, 0, boss_section())
	strikes = STRIKES
	hurt_time = 0
	delivered = maxi(0, carried)
	pads.clear()
	towers.clear()
	doors.clear()
	snares.clear()
	pieces.clear()
	game.x = sections[section]
	game.combat_mode = armed
	game.director.upgrades.assign(game.story.chapter().kit)
	armor = boss_armor
	mode = "away"
	mode_time = 0
	last = null
	last_done = false
	if from == LAST:
		game.x = LAST_FROM
		armor = 0
		begin_last()
		return
	for item in course:
		if item[0] > game.x: _place(item)
	if in_boss(): begin_boss()

## The boss is beaten. One more thing to do before the district is clear.
func begin_last() -> void:
	mode = "away"
	mode_time = 0
	strikes = STRIKES
	hurt_time = 0
	snares.clear()
	last = load("res://objectives/%s.gd" % game.story.chapter().id).new(self)
	game.story.reach_checkpoint(LAST, delivered)
	game.play_sound("pickup")
	last.start()

func objective_done() -> void:
	last = null
	last_done = true
	win()

func _place(item: Array) -> void:
	if place(item): return
	if item[1] in SET_PIECES.KINDS:
		pieces.add(item)
		return
	var at_x := float(item[0])
	match item[1]:
		"gap": game.gaps.append(Vector2(at_x, at_x + item[2]))
		"pad": pads.append(at_x)
		"tower": add_tower(at_x)
		"door": doors.append({"x": at_x, "base": game.FLOOR - item[2], "done": false})
		"snare": snares.append(at_x)
		"anchor": game.crossings.add_anchor(at_x, true)
		"panel": game.parkour.add_panel(at_x)
		"drone": game.gunplay.add_target("scout", at_x, game.FLOOR - 38, 0.0, true)
		"heavy": game.gunplay.add_target("heavy", at_x, game.FLOOR - 38, 0.0, true)
		"sealed":
			add_obstacle(at_x, high_skins[-1] if item.size() < 3 else item[2])["sealed"] = true
			add_obstacle(at_x + 23, climb_skins[mini(section_at(at_x), climb_skins.size() - 1)])["sealed"] = true
		"climb":
			game.first_branch = true
			game.generate_branch(at_x)
			for obstacle in game.obstacles:
				if not obstacle.has("skin"): obstacle["skin"] = climb_skins[section_at(at_x)]
		_: add_obstacle(at_x, item[1])

func add_obstacle(at_x: float, skin: String) -> Dictionary:
	assert(skin in low_skins or skin in high_skins or skin == snare_skin, "Unknown course entry: " + skin)
	var made := {"x": at_x, "kind": "beam" if skin in high_skins else "crate", "skin": skin, "hit": false, "passed": false}
	game.obstacles.append(made)
	return made

func add_tower(at_x: float) -> Dictionary:
	var made := {"x": at_x, "hit": false}
	towers.append(made)
	return made

func append_platforms(platforms: Array[Rect2]) -> void:
	for at_x in pads: platforms.append(Rect2(at_x, game.FLOOR - PAD.y, PAD.x, 8))
	platforms.append_array(pieces.platforms())

func tower_rect(tower: Dictionary) -> Rect2: return Rect2(tower.x + 8, game.FLOOR - TOWER.y + 14, TOWER.x - 16, TOWER.y - 14)

## Called by the game for every hit. Returns whether it counts.
func take_hit() -> bool:
	if hurt_time > 0 or game.entangled_time > 0 or shrug_off(): return false
	hurt_time = HURT_TIME
	if game.story.absorb_hit(): return false
	strikes -= 1
	if last != null: last.hurt()
	return true

## Use this for every hit made by a district or boss.
func hurt(words: String) -> void:
	# The move that landed is explained once more.
	if in_boss() and not lesson().is_empty(): taught[lesson()] = lessons - 2
	game.take_hit(words, 0, STUMBLE)

func update(dt: float) -> void:
	hurt_time = maxf(0, hurt_time - dt)
	mode_time += dt
	if game.y > 850:
		if fell(): return
		fail("MISSED THE ROOF", "Jump at the marked edge. Hold %s for a longer jump." % game.controls.caption("jump"))
		return
	if game.grounded and is_equal_approx(game.y, game.FLOOR - PAD.y): bounce()
	var body: Rect2 = BODY.rect(game.x, game.y, game.slide)
	for tower in towers:
		if not tower.hit and not tower.get("broken", false) and body.intersects(tower_rect(tower)):
			tower.hit = true
			hurt("HIT THE TOWER")
	for door in doors:
		if not door.done and body.grow(10).intersects(Rect2(door.x - 26, door.base - 96, 52, 96)):
			door.done = true
			delivered += 1
			game.play_sound("pickup")
			game.announce("%s  %d / %d" % [collect_words, delivered, door_total()], 2)
	while not snares.is_empty() and game.x > snares[0] - SNARE_AHEAD: drop_snare(snares.pop_front())
	for obstacle in game.obstacles:
		if obstacle.has("fall"): obstacle.fall = maxf(0, obstacle.fall - dt)
	pads = pads.filter(func(at_x: float) -> bool: return at_x > game.x - 1200)
	towers = towers.filter(func(tower: Dictionary) -> bool: return tower.x > game.x - 1200)
	if section < boss_section() and game.x >= sections[section + 1]: _reach(section + 1)
	pieces.update(dt, body)
	update_extra(dt, body)
	if game.state == "running" and last != null: last.update(dt, body)
	elif game.state == "running" and in_boss(): update_boss(dt, body)
	if game.state == "running" and strikes <= 0:
		if last != null: fail("STOPPED ON THE LAST STRETCH", last.advice)
		elif in_boss(): fail(boss_stumble[0], boss_stumble[1])
		else: fail(stumble_words, "Three stumbles in one section. Watch the arrows on each obstacle.")

func fail(reason: String, advice: String) -> void: game.story.failed(reason, advice)
func win() -> void:
	if last_done: game.story.complete()
	elif last == null: begin_last()

func bounce() -> void:
	game.vy = BOUNCE
	if last != null: last.bounced()
	game.grounded = false
	game.grace = 0
	game.slide = false
	game.jump_can_cut = false
	game.landing_squash = 0
	game.burst(Vector2(game.x, game.y), 8, AMBER)
	game.play_sound("jump")

func _reach(next: int) -> void:
	section = next
	strikes = STRIKES
	game.story.reach_checkpoint(next, delivered)
	game.announce("CHECKPOINT  /  " + title(), 3)
	game.play_sound("pickup")
	if in_boss(): begin_boss()

## A snare falls onto the roof at at_x and stays there as a low obstacle.
func drop_snare(at_x: float) -> void:
	add_obstacle(at_x, snare_skin)["fall"] = SNARE_FALL
	game.play_sound("phase")

# --- Boss helpers --------------------------------------------------------

## mode_time restarts at zero with every mode.
func set_mode(next: String) -> void:
	var before := lesson()
	mode = next
	mode_time = 0
	if not before.is_empty() and lesson() != before: taught[before] = taught.get(before, 0) + 1

const CHANCES := ["charge", "offer", "drop", "tank", "open", "deep", "scan", "stamp", "redact", "order", "pull", "lure", "hook", "row", "ribs", "guess", "answer", "hand"]

## Name of the boss move the player is dealing with right now, or "".
func lesson() -> String:
	var attack: Variant = get("attack")
	if mode in ["warn", "strike"] or (mode == "walk" and attack in ["slag", "mine"]): return str(attack)
	if mode == "answer": return "guess"
	return mode if mode in CHANCES else ""

## Whether that move still gets words. Its lights and arrows always stay.
func spelled_out() -> bool: return not (quiet_boss and in_boss()) and (lesson().is_empty() or taught.get(lesson(), 0) < lessons)

## One piece of armor breaks: sound, shake, sparks and one stumble back.
func break_armor(at: Vector2) -> void:
	armor -= 1
	strikes = mini(STRIKES, strikes + 1)
	game.level.completed = boss_armor - armor
	game.play_sound("drone_down")
	game.controls.rumble(0.2)
	if game.motion_enabled: game.shake = 9
	for ring in 3: game.burst(at + Vector2(0, -20 + ring * 20), 14, [AMBER, DANGER, Color.WHITE][ring])

## Danger area for a claw, beam or shot at the runner: "high" is slid under, "low" is jumped.
func lane_rect(lane: String, from_x: float = -200.0, to_x: float = 60.0) -> Rect2:
	var high := lane == "high"
	return Rect2(game.x + from_x, game.FLOOR - (96 if high else 22), to_x - from_x, 58 if high else 22)

func draw_lane(lane: String, camera: float, from_x: float, to_x: float, charge: float) -> void:
	var area := lane_rect(lane, from_x, to_x)
	area.position.x -= camera
	var y: float = area.get_center().y
	var color: Color = Color.WHITE if game.controls.contrast else Color(DANGER, 0.45 + 0.4 * clampf(charge, 0, 1))
	game.draw_rect(area, Color(DANGER, 0.10))
	for i in range(int(area.position.x) + 10, int(area.end.x), 24): game.draw_line(Vector2(i, y), Vector2(i + 12, y), color, 3)
	if spelled_out(): game.text_at("SLIDE" if lane == "high" else "JUMP", Vector2(game.view_x + 60, area.position.y - 8), 22, Color.WHITE if game.controls.contrast else Color("ffb3c6"))

## Draws one cell of a boss sheet, centred on a screen position.
func draw_cell(sheet: Texture2D, cell: Vector2, row: int, frame: int, pos: Vector2, tint: Color = Color.WHITE, size: float = 1.0) -> void:
	game.draw_texture_rect_region(sheet, Rect2((pos - cell * size / 2).round(), cell * size), Rect2(Vector2(frame, row) * cell, cell), tint)

# --- Text ----------------------------------------------------------------

func with_keys(words: String) -> String:
	for id in ["jump", "slide", "phase", "grapple", "fire"]:
		if ("{%s}" % id) in words: words = words.replace("{%s}" % id, game.controls.caption(id))
	return words

func slide_words() -> String:
	return with_keys("Tap {slide}, then tap again to stand." if game.controls.toggle_slide else "Hold {slide} to slide under.")

func hint() -> String:
	if last != null: return "" if last.over else with_keys(last.hint())
	if in_boss() and quiet_boss: return ""
	if in_boss(): return with_keys(boss_hint()) if spelled_out() else boss_watch
	if not pieces.hint().is_empty(): return with_keys(pieces.hint())
	for zone in hints:
		if game.x >= zone[0] and game.x <= zone[1]: return slide_words() if zone[2] == "slide" else with_keys(zone[2])
	return with_keys(section_hints[section])

## True while the hint on screen is about a jump, so its timing is shown too.
func teaching_jump() -> bool:
	if in_boss() or last != null: return false
	for zone in hints:
		if game.x >= zone[0] and game.x <= zone[1]: return "{jump}" in zone[2]
	return false

# --- Drawing -------------------------------------------------------------

func draw_back(camera: float) -> void:
	var late := clampf(game.x / sections[-1], 0, 1) if game.state != "story_scene" else 0.0
	game.draw_rect(Rect2(0, 0, 1280, 720), backdrop_fill)
	for layer in [["far", 0.02], ["mid", 0.13], ["near", 0.32]]:
		var offset := fposmod(camera * layer[1], 1280.0)
		var tint := Color.WHITE.lerp(late_tint, late * 0.6)
		if layer[0] == "near": life.draw_middle(camera, tint)
		for copy in 2: game.draw_texture_rect(sprites[layer[0]], Rect2(roundf(copy * 1280.0 - offset), 0, 1280, 540), false, tint)
		if layer[0] == "far": life.draw_far(camera, tint)
		if layer[0] == "near": life.draw_near(camera, tint)

func draw_roof(left: float, width: float, camera: float) -> void:
	var from := maxf(left, -2)
	var to := minf(left + width, 1282)
	if to <= from: return
	var texture: Texture2D = sprites.roof
	var step := float(texture.get_width())
	var tile := floorf((from + camera) / step) * step - camera
	while tile < to:
		var a := maxf(from, tile)
		var b := minf(to, tile + step)
		if b > a: game.draw_texture_rect_region(texture, Rect2(a, game.FLOOR, b - a, 200), Rect2(a - tile, 0, b - a, 200))
		tile += step
	for edge in [left, left + width]:
		if edge > 0 and edge < 1280: game.draw_line(Vector2(edge, game.FLOOR), Vector2(edge, 720), roof_edge, 3)

func draw_ledge(px: float, platform: Rect2) -> void:
	var step := float(sprites.roof.get_width())
	var at := 0.0
	while at < platform.size.x:
		var wide := minf(step, platform.size.x - at)
		game.draw_texture_rect_region(sprites.roof, Rect2(px + at, platform.position.y, wide, 16), Rect2(0, 0, wide, 16))
		at += step
	for post in [20.0, platform.size.x - 26]: game.draw_rect(Rect2(px + post, platform.position.y + 16, 6, game.FLOOR - platform.position.y + 190), ledge_post)

func draw_props(camera: float) -> void:
	for door in doors:
		var at := Vector2(door.x - 32 - camera, door.base - 96)
		if at.x < -100 or at.x > 1330: continue
		if door.base < game.FLOOR - 200:
			game.draw_texture_rect_region(sprites.roof, Rect2(at.x - 14, door.base, 92, 8), Rect2(0, 0, 92, 8))
			for post in [4, 55]: game.draw_rect(Rect2(at.x + post, door.base + 8, 5, 600), ledge_post)
		game.draw_texture(sprites.door_lit if door.done else sprites.door, at)
		if not door.done:
			var bob: float = sin(game.clock * 4) * 4 if game.motion_enabled else 0.0
			game.draw_texture(sprites.parcel, at + Vector2(32 - sprites.parcel.get_width() / 2.0, -26 + bob))
	for at_x in pads: game.draw_texture(sprites[pad_sprite], Vector2(at_x - camera, game.FLOOR - sprites[pad_sprite].get_height()))
	for tower in towers:
		var tint := Color("6d6480") if tower.get("broken", false) else Color.WHITE
		game.draw_texture(sprites[tower.get("sprite", tower_sprite)], Vector2(tower.x - camera, game.FLOOR - TOWER.y), tint)
	draw_extra(camera)
	if last != null: last.draw_behind(camera)
	pieces.draw(camera)

func draw_obstacle(obstacle: Dictionary, ox: float) -> void:
	if obstacle.get("covered", false): return  # In REDACTOR's folder.
	var skin: String = obstacle.skin
	var low: bool = obstacle.kind == "crate"
	var top: float = game.FLOOR - (53 if low else 200)
	var area := Rect2(ox, game.FLOOR - (53 if low else 122), 48 if low else 94, 53 if low else 88)
	if obstacle.get("fall", 0.0) > 0:
		var left: float = obstacle.fall / SNARE_FALL
		game.draw_line(Vector2(ox - 4, game.FLOOR - 2), Vector2(ox + 52, game.FLOOR - 2), DANGER, 4)
		top -= 420.0 * left * left
	if not low: game.draw_texture(sprites.gantry, Vector2(ox - 28, game.FLOOR - 216))
	if game.controls.contrast: game.draw_rect(area.grow(4), Color.WHITE)
	game.draw_texture(sprites[skin], Vector2(ox, top), Color("6d6480") if obstacle.get("broken", false) else Color.WHITE)
	if obstacle.get("broken", false): return
	if obstacle.get("sealed", false): return  # Neither a jump nor a slide helps.
	if obstacle.get("quiet", false) or (quiet_boss and in_boss()): return
	if low: game.markers.chevron(Vector2(ox + 24, game.FLOOR - 66), Vector2.UP, AMBER)
	else: game.markers.chevron(Vector2(ox + 47, game.FLOOR - 14), Vector2.DOWN, AMBER)

## Label, pieces left and pieces in all.
func armor_bar() -> Array: return ["ARMOR", armor, boss_armor]

func draw_status() -> void:
	if armed:
		var gun = game.gunplay
		game.hud_text("RELOAD" if gun.reload_timer > 0 else "AMMO", Vector2(915, 24), 14, AMBER if gun.reload_timer > 0 else game.hud.MUTED)
		for i in gun.MAGAZINE_SIZE: game.draw_rect(Rect2(915 + i * 16, 36, 10, 18), game.MINT if i < gun.ammo else game.hud.DIM)
	game.hud_text("STUMBLES LEFT", Vector2(1040, 24), 14, game.hud.MUTED)
	for i in STRIKES: game.draw_rect(Rect2(1040 + i * 31, 36, 26, 18), (game.MINT if strikes > 1 else Color("ff876b")) if i < strikes else game.hud.DIM)
	if last != null:
		game.hud_text(last.label, Vector2(1160, 24), 14, game.hud.MUTED)
		game.hud_text(last.counter(), Vector2(1160, 56), 22, AMBER)
	elif not in_boss():
		game.hud_text(collect_name, Vector2(1175, 24), 14, game.hud.MUTED)
		game.hud_text("%d / %d" % [delivered, door_total()], Vector2(1175, 56), 22, AMBER)
	else:
		var bar := armor_bar()
		game.hud_text(bar[0], Vector2(1175, 24), 14, game.hud.MUTED)
		for i in int(bar[2]): game.draw_rect(Rect2(1175 + i * 80.0 / bar[2], 36, 80.0 / bar[2] - 4, 18), DANGER if i < bar[1] else game.hud.DIM)
