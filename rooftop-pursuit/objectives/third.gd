extends RefCounted
## Base for a district's third objective: collect, beat the boss, then this.
## The course is laid ahead of the runner from rows until the goal is reached, so
## something missed comes round again. A fall costs one stumble, not the objective.
## See docs/chapters.md.

const PIXELS := preload("res://pixel_text.gd")
const LEAD_IN := 1000.0
const LAY_AHEAD := 1700.0
const SCREEN := 940.0
const CARD := 3.2
const OUTRO := 2.4
## Then the picture goes dark before the closing scene.
const LEAVE := 0.9
const RAIL := 204.0
const AMBER := Color("ffbe51")
const DANGER := Color("ff4f7d")
const DARK := Color("0a0d1b")

## Weak, because the district owns this.
var owner: WeakRef
var level: RefCounted:
	get: return owner.get_ref()
var game: Node2D

# --- Filled in by configure() ---
var name := ""
## What to do, on the card at the start.
var brief := ""
var advice := "Watch the arrows on each obstacle."
var done_words := "DONE"
var label := ""
var goal := 1
## [length, [[x in the row, kind, ...], ...]] with the kinds of a district's course.
var rows: Array = []

# --- State ---
var count := 0
var from := 0.0
var clock := 0.0
var cursor := 0.0
var row := 0
var over := false
var over_time := 0.0

func _init(owner_level: RefCounted) -> void:
	owner = weakref(owner_level)
	game = owner_level.game
	configure()

# --- Hooks ---
func configure() -> void: pass
func begin() -> void: pass
func step(_dt: float, _body: Rect2) -> void: pass
## Return true if this row entry was handled here.
func place(_item: Array) -> bool: return false
func hint() -> String: return brief
func pace() -> float: return 1.0
func shot_at(_sweep: Rect2) -> bool: return false
func hurt() -> void: pass
func bounced() -> void: pass
func progress() -> float: return clampf(count / float(goal), 0, 1)
func counter() -> String: return "%d / %d" % [count, goal]
func finish() -> void: level.objective_done()
func leave_time() -> float: return LEAVE
func veil() -> float: return clampf((over_time - OUTRO) / (LEAVE - 0.25), 0, 1) if over and leave_time() > 0 else 0.0
## Over the backdrop / behind the runner / in front of the obstacles.
func draw_back(_camera: float) -> void: pass
func draw_behind(_camera: float) -> void: pass
func draw_over(_camera: float) -> void: pass

# --- Running it ----------------------------------------------------------

func start() -> void:
	from = game.x
	cursor = from + LEAD_IN
	begin()

func update(dt: float, body: Rect2) -> void:
	clock += dt
	if over:
		over_time += dt
		step(dt, body)
		if over_time >= OUTRO + leave_time() and (game.grounded or veil() >= 1): finish()
		return
	while not rows.is_empty() and cursor < game.x + LAY_AHEAD: _lay()
	step(dt, body)
	if count >= goal: _complete()

func _lay() -> void:
	var made: Array = rows[row % rows.size()]
	for item in made[1]:
		var moved: Array = item.duplicate(true)
		moved[0] += cursor
		if not place(moved): level._place(moved)
	cursor += made[0]
	row += 1

func _complete() -> void:
	over = true
	# What is not on the screen yet never comes.
	var edge: float = game.x + SCREEN
	game.obstacles = game.obstacles.filter(func(o: Dictionary) -> bool: return o.x < edge)
	game.gaps = game.gaps.filter(func(gap: Vector2) -> bool: return gap.x < edge)
	game.grapple.anchors = game.grapple.anchors.filter(func(point: Dictionary) -> bool: return point.x < edge)
	game.gunplay.targets.clear()
	game.gunplay.hostile_shots.clear()
	level.pads = level.pads.filter(func(at_x: float) -> bool: return at_x < edge)
	level.towers = level.towers.filter(func(tower: Dictionary) -> bool: return tower.x < edge)
	level.snares.clear()
	level.pieces.list = level.pieces.list.filter(func(piece: Dictionary) -> bool: return piece.from < edge)
	if leave_time() <= 0: game.announce(done_words, 3)
	else: game.notice_time = 0
	game.play_sound("drone_down")

func fell() -> bool:
	if not over:
		level.hurt_time = 0
		level.hurt("MISSED THE ROOF")
		if level.strikes <= 0: return false
	var back: float = game.x + 60
	for gap in game.gaps:
		if game.x >= gap.x - 20 and game.x <= gap.y + 20: back = gap.y + 50
	game.grapple.cancel()
	game.x = back
	game.y = game.FLOOR
	game.vy = 0
	game.grounded = true
	return true

func one_more(words: String) -> void:
	count += 1
	game.play_sound("pickup")
	if count < goal: game.announce("%s  %d / %d" % [words, count, goal], 2)

# --- Shared drawing ------------------------------------------------------

func time() -> float: return game.clock if game.motion_enabled else 0.0
func tint(color: Color) -> Color: return Color(1, 1, 1, color.a) if game.controls.contrast else color

func draw_card() -> void:
	if game.state != "running": return
	if over and leave_time() > 0:
		_card("DISTRICT CLEAR", game.story.chapter().title, done_words, clampf((over_time - 0.45) / 0.2, 0, 1), over_time)
		if veil() > 0: game.draw_rect(Rect2(0, 0, 1280, 720), Color(0.01, 0.012, 0.03, veil()))
	elif clock <= CARD: _card("OBJECTIVE 3", name, level.with_keys(brief), clampf(clock / 0.2, 0, 1) * clampf((CARD - clock) / 0.4, 0, 1), clock)

func _card(small: String, big: String, below: String, shown: float, age: float) -> void:
	if shown <= 0: return
	var size := 40
	var wide := PIXELS.width(big, size)
	game.draw_rect(Rect2(0, 158, 1280, 118), Color(DARK, 0.82 * shown))
	game.draw_rect(Rect2(0, 158, 1280, 3), Color(AMBER, shown))
	game.draw_rect(Rect2(0, 273, 1280, 3), Color(AMBER, shown))
	_centered(small, 183, 17, Color(AMBER, shown))
	PIXELS.draw(game, Vector2(roundf(640 - wide / 2), 226), big, size, Color(1, 0.96, 0.9, shown), Color(0.42, 0.16, 0.36, shown), 1, age, 0.12 if age < 0.7 and game.motion_enabled else 0.0)
	_centered(below, 259, 20, Color(0.9, 0.94, 1, shown))

func _centered(words: String, y: float, size: int, color: Color) -> void:
	game.text_at(words, Vector2(640 - game.font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2, y), size, color)

## A rail over the whole objective, on columns, for things that hang.
func draw_rail(camera: float) -> void:
	var beam: Texture2D = level.sprites.overhead
	var column: Texture2D = level.sprites.column
	var start := roundf(from + LEAD_IN - 500 - camera)
	var x := -fposmod(camera, 960.0)
	while x < 1300:
		if x > start and game.has_roof(x + camera): game.draw_texture(column, Vector2(roundf(x) - 14, game.FLOOR - 308))
		x += 960
	x = -fposmod(camera, 96.0)
	while x < 1280:
		if x >= start: game.draw_texture(beam, Vector2(roundf(x), RAIL))
		x += 96

## A bar under the status strip. It turns red past `alarm`.
func draw_gauge(words: String, part: float, color: Color, alarm: bool) -> void:
	if clock < CARD: return
	var area := Rect2(460, 158, 360, 14)
	var face := tint(DANGER if alarm else color)
	if alarm and game.motion_enabled and int(game.clock * 6) % 2: face = Color("ffd0dc")
	_centered(words, 150, 15, face)
	game.draw_rect(area.grow(3), DARK)
	game.draw_rect(area, Color("263651"))
	game.draw_rect(Rect2(area.position, Vector2(area.size.x * clampf(part, 0, 1), area.size.y)), face)
	for notch in range(1, 10): game.draw_rect(Rect2(area.position.x + notch * 36, area.position.y, 2, area.size.y), DARK)
