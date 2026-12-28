extends RefCounted
## The story menu: seven windows into the city, one for each district. The chosen one opens
## wide and shows the place, whoever runs there and what waits at the end. A Governor who
## has not been beaten yet is only a shape.

const CHAPTERS := preload("res://global/story/story_chapters.gd")
const ART := preload("res://global/player/runner_art.gd")
const PIXELS := preload("res://global/ui/pixel_text.gd")
const RANK := preload("res://global/story/rank.gd")
const HEADING: Font = preload("res://global/assets/vendor/rajdhani/Rajdhani-Bold.ttf")
const BODY: Font = preload("res://global/assets/vendor/rajdhani/Rajdhani-SemiBold.ttf")
const MUTED := Color("91a8c6")
const BRIGHT := Color("e4eeff")
const CYAN := Color("3ef4f2")
const AMBER := Color("ffbe51")
const NIGHT := Color("05070f")
const SHUT := Color("344355")
## All seven windows on the screen, what one takes up closed and open, and the room between them.
const AREA := Rect2(40, 118, 1200, 470)
## From the menu panel to the corner of the screen.
const SHIFT := Vector2(-64, -50)
const CLOSED := 92.0
const GAP := 8.0
const OPENED := AREA.size.x - 6 * (CLOSED + GAP)
## The roof inside a window, and how much of the scenery above it is cut off.
const FLOOR := 372.0
const CUT := 520.0 - FLOOR
const LAYERS := [["far", 0.02], ["mid", 0.13], ["near", 0.32]]
const SPEED := 70.0
const LOCK := ["..####..", ".#....#.", ".#....#.", "########", "###..###", "###..###", "########", "########"]

var menu
var game
var windows: Array[Control] = []
var buttons: Array[Button] = []
var back: Array[Button] = []
## How far each window is open, 0 to 1.
var open: Array[float] = []
var chosen := 0
var words: Label
var time := 0.0
## The pictures stay loaded once somebody has looked at them.
static var pictures := {}

func _init(owner_menu) -> void:
	menu = owner_menu
	game = owner_menu.game

static func picture(path: String) -> Texture2D:
	if not pictures.has(path): pictures[path] = load(path)
	return pictures[path]

## The district the story goes on with. Seven when it is over.
func next() -> int: return game.story.completed - 1 if game.story.pending_scene else game.story.completed
## Whoever has not been seen in a scene yet stays a shape. That is Switch, until the last district is done.
func known(at: int) -> bool: return game.story.unlocked(at) and (at < 6 or game.story.furthest > 6 or game.story.completed > 6)
func beaten(at: int) -> bool: return at < game.story.completed

func build(panel: Control) -> void:
	windows.clear()
	buttons.clear()
	back.clear()
	var story = game.story
	var shift := SHIFT
	chosen = clampi(next(), 0, 6)
	if game.menu.remembered_district >= 0 and story.unlocked(game.menu.remembered_district): chosen = game.menu.remembered_district
	menu.label_at(panel, "AGAINST THE CURRENT", shift + Vector2(40, 32), 46)
	menu.label_at(panel, "CHAPTER 1", shift + Vector2(42, 86), 18, MUTED)
	if story.finished():
		var done: Label = menu.paragraph_at(panel, "EVERY DISTRICT DELIVERED", shift + Vector2(840, 86), 400, 18, CYAN)
		done.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	open.assign(range(7).map(func(at: int) -> float: return 1.0 if at == chosen else 0.0))
	for at in 7:
		var window := Control.new()
		window.clip_contents = true
		window.mouse_filter = Control.MOUSE_FILTER_IGNORE
		window.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		window.draw.connect(_draw_window.bind(window, at))
		panel.add_child(window)
		windows.append(window)
	for at in 7:
		var going: bool = story.pending_scene and at == next()
		var button: Button = menu.button_at(panel, "", Vector2.ZERO, Vector2(CLOSED, AREA.size.y), story.resume if going else story.play_chapter.bind(at))
		button.self_modulate.a = 0
		button.disabled = not story.unlocked(at)
		button.tooltip_text = "" if story.unlocked(at) else "Clear %s first." % CHAPTERS.LIST[at - 1].title
		button.set_meta("focus_id", "chapter:%d" % at)
		button.set_meta("still", true)
		if not button.disabled:
			button.focus_entered.connect(choose.bind(at))
			button.mouse_entered.connect(button.grab_focus)
			button.focus_exited.connect(windows[at].queue_redraw)
		buttons.append(button)
	menu.first_button = buttons[chosen]
	words = menu.paragraph_at(panel, "", shift + Vector2(40, 612), 760, 21, BRIGHT)
	back.append(menu.button_at(panel, "BACK", shift + Vector2(14, 650), Vector2(150, 42), game.show_menu))
	if story.started(): back.append(menu.button_at(panel, "START OVER", shift + Vector2(170, 650), Vector2(200, 42), func(): game.state = "story_reset"; menu.refresh()))
	if story.black_file:
		var file: Button = menu.button_at(panel, "THE BLACK FILE", shift + Vector2(376, 650), Vector2(230, 42), func(): game.state = "black_file"; menu.refresh())
		file.add_theme_color_override("font_color", AMBER)
		file.tooltip_text = "Read the seven names again."
		back.append(file)
	choose(chosen)
	_lay_out(SHIFT)

func choose(at: int) -> void:
	chosen = at
	menu.remembered_district = at
	var level: Dictionary = CHAPTERS.LIST[at]
	words.text = level.objective
	for button in back:
		if not button.is_inside_tree() or not buttons[at].is_inside_tree(): continue
		button.focus_neighbor_top = button.get_path_to(buttons[at])
		button.focus_neighbor_bottom = button.get_path_to(buttons[at])
	if not game.motion_enabled:
		for k in 7: open[k] = 1.0 if k == at else 0.0
	if not windows.is_empty(): _lay_out(SHIFT)
	for window in windows: window.queue_redraw()

## Left and right go through the windows, down to the words below, up back to the window.
func link() -> void:
	var usable := buttons.filter(func(button: Button) -> bool: return not button.disabled)
	for at in usable.size():
		var button: Button = usable[at]
		button.focus_neighbor_left = button.get_path_to(usable[posmod(at - 1, usable.size())])
		button.focus_neighbor_right = button.get_path_to(usable[(at + 1) % usable.size()])
		button.focus_neighbor_bottom = button.get_path_to(back[0])
		button.focus_neighbor_top = button.get_path_to(back[0])
	for at in back.size():
		var button: Button = back[at]
		button.focus_neighbor_left = button.get_path_to(back[posmod(at - 1, back.size())])
		button.focus_neighbor_right = button.get_path_to(back[(at + 1) % back.size()])
		button.focus_neighbor_top = button.get_path_to(buttons[chosen])
		button.focus_neighbor_bottom = button.get_path_to(buttons[chosen])

func other_row() -> void:
	var here: bool = menu.get_viewport().gui_get_focus_owner() in back
	(buttons[chosen] if here else back[0]).grab_focus()

## One step to the side, in the row that has the focus.
func along(direction: int) -> void:
	var here: Control = menu.get_viewport().gui_get_focus_owner()
	var row: Array = back if here in back else buttons.filter(func(button: Button) -> bool: return not button.disabled)
	row[posmod(row.find(here) + direction, row.size()) if here in row else 0].grab_focus()

func animate(now: float) -> void:
	var dt := clampf(now - time, 0, 0.05)
	time = now
	if windows.is_empty() or not is_instance_valid(windows[0]): return
	for at in 7: open[at] = move_toward(open[at], 1.0 if at == chosen else 0.0, dt * 5)
	_lay_out(SHIFT)
	for window in windows: window.queue_redraw()

func _lay_out(shift: Vector2) -> void:
	# The buttons are where the windows are going, the windows on their way there.
	var eased := open.map(func(value: float) -> float: return 1 - pow(1 - value, 3))
	var total: float = maxf(0.001, eased.reduce(func(sum: float, value: float) -> float: return sum + value, 0.0))
	var x := AREA.position.x
	for at in windows.size():
		var wide: float = CLOSED + (OPENED - CLOSED) * eased[at] / total
		windows[at].position = shift + Vector2(roundf(x), AREA.position.y)
		windows[at].size = Vector2(roundf(x + wide) - roundf(x), AREA.size.y)
		x += wide + GAP
		if at < buttons.size():
			buttons[at].position = shift + AREA.position + Vector2(at * (CLOSED + GAP) + (OPENED - CLOSED if at > chosen else 0.0), 0)
			buttons[at].size = Vector2(OPENED if at == chosen else CLOSED, AREA.size.y)

# --- One window -------------------------------------------------------------

func _draw_window(window: Control, at: int) -> void:
	var level: Dictionary = CHAPTERS.LIST[at]
	var wide := window.size.x
	var usable: bool = game.story.unlocked(at)
	var focus: float = open[at]
	var color: Color = ART.COLORS[level.runner] if known(at) else MUTED
	var light := lerpf(0.42, 1.7 if at == 6 else 1.0, focus) if usable else 0.13
	_scenery(window, at, wide, Color(light, light, light * 1.05 if light < 1 else 1.0))
	if usable:
		# What waits there, on the right, and the runner on the way to it.
		if focus > 0.3: _boss(window, at, wide, clampf((focus - 0.3) / 0.5, 0, 1))
		_runner(window, at, roundf(lerpf(CLOSED / 2, 150, focus)), focus)
	else: _lock(window, Vector2(roundf(wide / 2), 214))
	# The words stand on plain dark, above and below the picture.
	for step in 4: window.draw_rect(Rect2(0, 0, wide, 34 + step * 14), Color(NIGHT, 0.2))
	window.draw_rect(Rect2(0, FLOOR + 14, wide, AREA.size.y - FLOOR), Color(NIGHT, 0.88))
	window.draw_string(HEADING, Vector2(16, 40), str(at + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, color if usable else SHUT)
	var best: int = game.story.rank.best_of(level.id)
	if focus > 0.55:
		var clear := clampf((focus - 0.55) / 0.35, 0, 1)
		PIXELS.draw(window, Vector2(46, 42), level.title, 40, Color(BRIGHT, clear), Color(NIGHT, clear), 1, time, 0.02 if game.motion_enabled else 0.0, at)
		window.draw_string(HEADING, Vector2(20, FLOOR + 48), ART.NAMES[level.runner] if known(at) else "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(color, clear))
		window.draw_string(BODY, Vector2(20, FLOOR + 76), level.boss.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(level.boss.color if beaten(at) else MUTED, clear))
		var act := "CONTINUE" if at == next() and game.story.started() else ("BEGIN" if at == next() else "RUN IT AGAIN")
		window.draw_string(HEADING, Vector2(wide - 320, FLOOR + 64), act, HORIZONTAL_ALIGNMENT_RIGHT, 200 if best >= 0 else 300, 26, Color(CYAN if buttons[at].has_focus() else BRIGHT, clear))
		if best >= 0: _letter(window, best, Vector2(wide - 62, FLOOR + 56), 60, clear)
	elif best >= 0: _letter(window, best, Vector2(roundf(wide / 2), FLOOR + 56), 40, 1.0 - clampf(focus / 0.3, 0, 1))
	# The road so far: lit under everything delivered, broken where it goes on.
	var line := AREA.size.y - 6
	if beaten(at): window.draw_rect(Rect2(0, line, wide, 6), color)
	elif at == next():
		var gone: float = fposmod(time * 40, 24) if game.motion_enabled else 0.0
		var x := -gone
		while x < wide:
			window.draw_rect(Rect2(x, line, 14, 6), AMBER)
			x += 24
	else: window.draw_rect(Rect2(0, line, wide, 6), Color(SHUT, 0.6))
	if buttons[at].has_focus(): window.draw_rect(Rect2(Vector2(2, 2), window.size - Vector2(4, 12)), CYAN, false, 4)

func _scenery(window: Control, at: int, wide: float, tint: Color) -> void:
	var folder := "res://c1/assets/districts/%s/" % CHAPTERS.LIST[at].id
	var camera: float = 260.0 + at * 90 + (time * SPEED if game.motion_enabled and open[at] > 0 else 0.0)
	window.draw_rect(Rect2(0, 0, wide, AREA.size.y), NIGHT)
	for layer in LAYERS:
		var texture := picture(folder + layer[0] + ".png")
		var offset := roundf(fposmod(camera * layer[1] + 300, 1280.0))
		for copy in 2:
			if copy * 1280 - offset < wide and copy * 1280 - offset > -1280: window.draw_texture_rect(texture, Rect2(copy * 1280 - offset, -CUT, 1280, 540), false, tint)
	var roof := picture(folder + "roof.png")
	var x := -roundf(fposmod(camera, 96.0))
	while x < wide:
		window.draw_texture(roof, Vector2(x, FLOOR), tint)
		x += 96

func _runner(window: Control, at: int, x: float, focus: float) -> void:
	var who: String = CHAPTERS.LIST[at].runner
	var running: bool = focus > 0.5 and game.motion_enabled
	var region := ART.region("run", ART.run_frame(time)) if running else ART.region("idle", 0)
	var tint := Color.WHITE if focus > 0.5 else Color(0.75, 0.75, 0.8)
	var area := Rect2(Vector2(x, FLOOR) - Vector2(50, 98), ART.CELL)
	if known(at): window.draw_texture_rect_region(ART.SHEETS[who], area, region, tint)
	else: _shape(window, shape(ART.SHEETS[who], Rect2i(Vector2i.ZERO, ART.SHEETS[who].get_size()), "shape:" + who), area, region, MUTED)

func _boss(window: Control, at: int, wide: float, here: float) -> void:
	var boss: Dictionary = CHAPTERS.LIST[at].boss
	var cell: Vector2 = boss.cell
	var middle := wide - maxf(150, cell.x / 2 - 24)
	var area := Rect2(roundf(middle - cell.x / 2), FLOOR - cell.y + 6, cell.x, cell.y)
	if not boss.get("faces_left", false): area.size.x = -cell.x  # Mirrored, in the same place.
	var region := Rect2(Vector2.ZERO, cell)
	if beaten(at): window.draw_texture_rect_region(picture(boss.sheet), area, region, Color(1, 1, 1, here))
	else: _shape(window, shape(picture(boss.sheet), Rect2i(region), "shape:" + boss.id), area, region, Color(boss.color, here))

## The outline of one picture, in white.
static func shape(texture: Texture2D, region: Rect2i, name: String) -> Texture2D:
	if not pictures.has(name):
		var cut := texture.get_image().get_region(region)
		if cut.is_compressed(): cut.decompress()
		cut.convert(Image.FORMAT_RGBA8)
		var white := Image.create_empty(region.size.x, region.size.y, false, Image.FORMAT_RGBA8)
		white.fill(Color.WHITE)
		var out := Image.create_empty(region.size.x, region.size.y, false, Image.FORMAT_RGBA8)
		out.blit_rect_mask(white, cut, Rect2i(Vector2i.ZERO, region.size), Vector2i.ZERO)
		pictures[name] = ImageTexture.create_from_image(out)
	return pictures[name]

## Somebody who is only a shape yet, with a thin line of light around them.
func _shape(window: Control, white: Texture2D, area: Rect2, region: Rect2, color: Color) -> void:
	for side in [Vector2(2, 0), Vector2(-2, 0), Vector2(0, -2)]: window.draw_texture_rect_region(white, Rect2(area.position + side, area.size), region, Color(color, 0.75 * color.a))
	window.draw_texture_rect_region(white, area, region, Color(0.02, 0.02, 0.05, color.a))

func _lock(window: Control, middle: Vector2) -> void:
	for row in LOCK.size():
		for column in LOCK[row].length():
			if LOCK[row][column] == "#": window.draw_rect(Rect2(middle + Vector2(column - 4, row - 4) * 4, Vector2(4, 4)), Color("627084"))

func _letter(window: Control, rank: int, middle: Vector2, size: int, clear: float) -> void:
	var letter: String = RANK.LETTERS[rank]
	var unit := PIXELS.dot(size)
	var pen := Vector2(roundf(middle.x - PIXELS.width(letter, size) / 2), middle.y + 7 * unit)
	PIXELS.draw(window, pen, letter, size, Color(RANK.COLORS[rank], clear), Color(RANK.COLORS[rank].darkened(0.65), clear), 1, time, 0.0)
