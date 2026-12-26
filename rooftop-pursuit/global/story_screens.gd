extends RefCounted
## Story menu, dialogue scenes and the failed or paused chapter screen.

const CHAPTERS := preload("res://global/story_chapters.gd")
const ART := preload("res://global/runner_art.gd")
const RADIO := preload("res://global/mission_radio.gd")
const PORTRAITS := preload("res://global/portraits.gd")
## Room for a scene line. Two rows at most.
const WIDTH := 960.0
const MUTED := Color("91a8c6")
const BRIGHT := Color("e4eeff")
const CYAN := Color("3ef4f2")
const AMBER := Color("ffbe51")
const PIXELS := preload("res://global/pixel_text.gd")
const RANK := preload("res://global/rank.gd")
const FILE := preload("res://chapter_1/objectives/archive.gd")
var menu
var game
var living: Array[AtlasTexture] = []
var caption: Label
var speaking: AtlasTexture

## The rank screen: when each row appears, and when the letter hits the screen.
const ROWS_AT := [0.3, 0.6, 0.9]
const STAMP_AT := 1.4
const DROP := 0.16
var rank_shown := {}
var rank_from := 0.0
var rank_rows: Array[Control] = []
var rank_after: Array[Control] = []
var rank_stamp: Control
var rank_landed := 0

func _init(owner_menu) -> void:
	menu = owner_menu
	game = owner_menu.game

func animate(time: float) -> void:
	if game.state == "story_rank": _reveal()
	if game.state == "story_scene" and is_instance_valid(caption): caption.visible_characters = game.story.stage.typed()
	if game.state == "story_scene" and speaking != null and game.motion_enabled: speaking.region = PORTRAITS.area(game.story.line()[0], game.story.mood(), time)
	for texture in living: texture.region.position.x = ART.STAND.position.x + ART.CELL.x * posmod(int(time * 6), 6)

func picture(parent: Control, texture: Texture2D, area: Rect2, flip: bool = false, tint: Color = Color.WHITE) -> void:
	var view := TextureRect.new()
	view.texture = texture
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.flip_h = flip
	view.modulate = tint
	view.position = area.position
	view.size = area.size
	parent.add_child(view)

func is_boss(who: String) -> bool: return game.story.chapter().has("boss") and game.story.chapter().boss.id == who

func speaker_name(who: String) -> String:
	if RADIO.CHANNELS.has(who): return RADIO.CHANNELS[who].name
	if is_boss(who): return game.story.chapter().boss.name
	return ART.NAMES[who]

func speaker_color(who: String) -> Color:
	if RADIO.CHANNELS.has(who): return RADIO.CHANNELS[who].color
	if is_boss(who): return game.story.chapter().boss.color
	return ART.COLORS[who]

func menu_screen(panel: Control) -> void:
	var story = game.story
	menu.label_at(panel, "AGAINST THE CURRENT", Vector2(36, 52), 48)
	menu.label_at(panel, "CHAPTER 1.  One packet. Five runners. Nobody gets to look inside.", Vector2(40, 114), 20, MUTED)
	if story.pending_scene or not story.finished():
		var next: int = story.completed - 1 if story.pending_scene else story.completed
		var words: String = "BEGIN THE STORY" if not story.started() else "CONTINUE  /  " + CHAPTERS.LIST[next].title
		menu.button_at(panel, words, Vector2(14, 152), Vector2(560, 56), story.resume, true)
	else:
		menu.label_at(panel, "DELIVERED. Every district is open to replay.", Vector2(40, 165), 22, CYAN)
	for at in CHAPTERS.LIST.size():
		var level: Dictionary = CHAPTERS.LIST[at]
		var open: bool = story.unlocked(at)
		var pos := Vector2(40 + (at % 4) * 272, 232 + floori(at / 4.0) * 156)
		menu.rule_at(panel, pos, 246, ART.COLORS[level.runner] if open else Color("344355"))
		picture(panel, ART.portrait(level.runner), Rect2(pos + Vector2(0, 10), Vector2(60, 60)), false, Color.WHITE if open else Color("1c2740"))
		menu.label_at(panel, "DISTRICT %d" % (at + 1), pos + Vector2(72, 12), 15, MUTED if open else Color("627084"))
		menu.label_at(panel, ART.NAMES[level.runner] if open else "?", pos + Vector2(72, 34), 22, ART.COLORS[level.runner] if open else Color("627084"))
		var button: Button = menu.button_at(panel, level.title if open else "LOCKED", pos + Vector2(-26, 78), Vector2(262, 42), story.play_chapter.bind(at))
		button.disabled = not open
		button.set_meta("focus_id", "chapter:%d" % at)
		if open and story.rank.best_of(level.id) >= 0: _letter(panel, story.rank.best_of(level.id), pos + Vector2(228, 56), 40)
		if level.has("kept") and story.black_file:
			var file: Button = menu.button_at(panel, "BLACK FILE 7 / 7", pos + Vector2(124, 6), Vector2(148, 28), func(): game.state = "black_file"; menu.refresh())
			file.add_theme_font_size_override("font_size", 15)
			file.add_theme_color_override("font_color", AMBER)
			file.tooltip_text = "Read the seven names again."
		button.tooltip_text = level.objective if open else "Clear %s first." % CHAPTERS.LIST[maxi(0, at - 1)].title
	if story.started():
		menu.button_at(panel, "START OVER", Vector2(214, 535), Vector2(220, 42), func(): game.state = "story_reset"; menu.refresh())
	menu.button_at(panel, "BACK", Vector2(14, 535), Vector2(170, 42), game.show_menu)

## Everybody Vesper kept.
func file_screen(panel: Control) -> void:
	menu.label_at(panel, "THE BLACK FILE", Vector2(36, 42), 48)
	for at in FILE.NAMES.size():
		var who: String = FILE.NAMES[at][0]
		var y := 128 + at * 55
		menu.rule_at(panel, Vector2(40, y), 760)
		menu.label_at(panel, who, Vector2(40, y + 11), 26, AMBER)
		menu.label_at(panel, FILE.WHO[who], Vector2(210, y + 14), 21, BRIGHT)
	menu.button_at(panel, "BACK", Vector2(14, 535), Vector2(170, 42), game.story.open_menu, true)

func reset_screen(panel: Control) -> void:
	menu.label_at(panel, "START THE STORY OVER?", Vector2(36, 80), 48)
	menu.paragraph_at(panel, "This locks the districts after the first one again. Your runners, ranks and records are not affected.", Vector2(40, 158), 900, 22)
	menu.button_at(panel, "KEEP MY PROGRESS", Vector2(14, 250), Vector2(440, 58), game.story.open_menu, true)
	menu.button_at(panel, "START OVER", Vector2(14, 325), Vector2(440, 52), game.story.begin_new)

## The words over a cutscene. The pictures are in cutscene.gd.
func scene_screen(panel: Control) -> void:
	var story = game.story
	living.clear()
	story.stage.sync()
	if story.stage.card.busy():
		speaking = null
		menu.navigation_hint.text = ""
		_whole_screen(panel, story.advance)
		return
	var who: String = story.line()[0]
	menu.label_at(panel, "DISTRICT %d  /  %s" % [story.index + 1, story.chapter().title] + (", LATER" if story.scene == "roof" else ""), Vector2(14, -32), 20, MUTED)
	var note := ""
	var color := MUTED
	if story.scene == "before" and not story.chapter().edge.is_empty():
		note = story.chapter().edge
		color = ART.COLORS[story.runner()]
	if story.scene == "after" and story.chapter().has("collected") and story.parcels >= 0:
		note = "%s  %d / %d" % [story.chapter().collected, story.parcels, game.district_course.door_total()]
		color = Color("ffbe51")
	if story.scene == "after" and not story.joined.is_empty():
		note += ("     " if not note.is_empty() else "") + "%s UNLOCKED FOR RUN" % ART.NAMES[story.joined]
	var right: Label = menu.paragraph_at(panel, note, Vector2(438, -30), 700, 17, color)
	right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	speaking = null if is_boss(who) else PORTRAITS.picture(who, story.mood())
	picture(panel, PORTRAITS.governor(story.chapter().boss) if is_boss(who) else speaking, Rect2(40, 505, 96, 96))
	menu.label_at(panel, speaker_name(who), Vector2(146, 502), 20, speaker_color(who))
	caption = menu.paragraph_at(panel, story.line()[1], Vector2(146, 526), WIDTH, 28, BRIGHT)
	caption.visible_characters = story.stage.typed()
	var words := "NEXT"
	if story.last_line(): words = "RUN" if story.scene == "before" else "NEXT" if story.last_chapter() and story.scene == "after" else ("CLOSE" if story.replaying or story.finished() else "NEXT DISTRICT")
	menu.button_at(panel, words, Vector2(14, 612), Vector2(270, 44), story.advance, true)
	menu.button_at(panel, "SKIP SCENE", Vector2(290, 612), Vector2(190, 44), story.finish_scene)
	menu.button_at(panel, "AUTOPLAY: " + ("ON" if story.stage.auto else "OFF"), Vector2(486, 612), Vector2(210, 44), func():
		story.stage.auto = not story.stage.auto
		menu.refresh())

## The picture is in chapter_end.gd.
func end_screen(panel: Control) -> void: _whole_screen(panel, game.story.ending.press)

## The whole screen is one button that nobody sees.
func _whole_screen(panel: Control, action: Callable) -> void:
	var button: Button = menu.button_at(panel, "", -panel.position, Vector2(1280, 720), action, true)
	button.self_modulate.a = 0
	button.mouse_default_cursor_shape = Control.CURSOR_ARROW

# --- Rank ----------------------------------------------------------------

## One rank letter around a point. The perfect one sits on a gold plate.
func _letter(parent: Control, rank: int, middle: Vector2, size: int, stamped: bool = false) -> Control:
	var view := Control.new()
	view.position = middle
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	view.draw.connect(func() -> void: _draw_letter(view, rank, size, _rank_age() - STAMP_AT if stamped else 99.0))
	parent.add_child(view)
	return view

func _draw_letter(view: Control, rank: int, size: int, age: float) -> void:
	if age < 0: return
	var real := size
	# It falls onto the screen from very close, in whole pixel sizes.
	if age < DROP: real += 20 * roundi((1 - age / DROP) * 10)
	var unit := PIXELS.dot(real)
	var words: String = RANK.LETTERS[rank]
	var color: Color = RANK.COLORS[rank]
	var wide: float = PIXELS.width(words, real)
	var pen := Vector2(roundf(-wide / 2), 7 * unit)
	var face := color
	var side := color.darkened(0.65)
	if rank == RANK.PERFECT:
		view.draw_rect(Rect2(pen.x - 3 * unit, -10 * unit, wide + 5 * unit, 20 * unit), color)
		face = Color("2a1606")
		side = Color("c8873a")
	var tears := 0.0 if age > 60 or not game.motion_enabled else (0.3 if age < 0.6 else 0.02)
	PIXELS.draw(view, pen, words, real, Color(face, clampf(age / DROP, 0.3, 1)), side, 1, age, tears, size)

func _rank_age() -> float: return menu.menu_time - rank_from if game.motion_enabled else 99.0

func _reveal() -> void:
	var age := _rank_age()
	for at in rank_rows.size(): rank_rows[at].visible = age >= ROWS_AT[at]
	for view in rank_after: view.visible = age >= STAMP_AT + DROP
	rank_stamp.queue_redraw()
	var due := ROWS_AT.filter(func(at: float) -> bool: return age >= at).size() + int(age >= STAMP_AT + DROP)
	if due > rank_landed:
		game.play_sound("land" if due > ROWS_AT.size() else "click")
		if due > ROWS_AT.size() and game.story.rank.result.rank == RANK.PERFECT: game.play_sound("pickup")
	rank_landed = due

## The first press only shows everything, so that a late jump cannot skip the rank.
func _rank_press(action: Callable) -> void:
	if _rank_age() < STAMP_AT + DROP:
		rank_from = menu.menu_time - STAMP_AT - DROP
		_reveal()
	else: action.call()

func rank_screen(panel: Control) -> void:
	var story = game.story
	var result: Dictionary = story.rank.result
	if not is_same(result, rank_shown):
		rank_shown = result
		rank_from = menu.menu_time
		rank_landed = 0
	rank_rows.clear()
	rank_after.clear()
	menu.label_at(panel, "DISTRICT %d" % (story.index + 1), Vector2(40, 52), 20, MUTED)
	menu.label_at(panel, story.chapter().title, Vector2(36, 74), 52)
	var parts := [[game.district_course.collect_name, "%d / %d" % [result.found, result.total]], ["STUMBLES", str(result.hits)], ["RETRIES", str(result.retries)]]
	for at in parts.size():
		var row := Control.new()
		row.position = Vector2(40, 178 + at * 74)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(row)
		menu.rule_at(row, Vector2.ZERO, 500)
		menu.label_at(row, parts[at][0], Vector2(0, 21), 22, MUTED)
		menu.label_at(row, parts[at][1], Vector2(250, 14), 30, BRIGHT)
		_letter(row, result.grades[at], Vector2(470, 37), 40)
		rank_rows.append(row)
	rank_stamp = _letter(panel, result.rank, Vector2(850, 270), 280, true)
	var note := ""
	if result.before >= 0 and result.rank > result.before: note = "NEW BEST"
	elif result.before > result.rank: note = "BEST  " + RANK.LETTERS[result.before]
	var words: Label = menu.paragraph_at(panel, note, Vector2(650, 446), 400, 24, AMBER if result.rank > result.before else MUTED)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank_after.append(words)
	menu.button_at(panel, "STORY MENU" if story.last_chapter() else "CONTINUE", Vector2(14, 430), Vector2(440, 58), _rank_press.bind(story.leave_rank), true)
	menu.button_at(panel, "RUN IT AGAIN", Vector2(14, 494), Vector2(440, 52), _rank_press.bind(story.run_again))
	_reveal()

func run_screen(panel: Control) -> void:
	var story = game.story
	var paused: bool = game.state == "paused"
	var level: Dictionary = story.chapter()
	menu.label_at(panel, "RUN PAUSED" if paused else story.title, Vector2(36, 69), 46)
	if paused: menu.paragraph_at(panel, story.hint(), Vector2(40, 139), 1000, 21)
	if paused: menu.button_at(panel, "RESUME", Vector2(14, 225), Vector2(440, 58), game.resume_run, true)
	menu.button_at(panel, "RETRY FROM CHECKPOINT" if story.checkpoint > 0 else "RETRY DISTRICT", Vector2(14, 286 if paused else 225), Vector2(440, 58), story.retry, not paused)
	menu.button_at(panel, "STORY MENU", Vector2(14, 350 if paused else 300), Vector2(440, 52), story.open_menu)
	menu.button_at(panel, "MAIN MENU", Vector2(14, 408 if paused else 365), Vector2(440, 52), game.show_menu)
	if story.checkpoint > 0: menu.button_at(panel, "RESTART DISTRICT", Vector2(14, 466 if paused else 430), Vector2(440, 52), story.restart_chapter)
	living.clear()
	var texture := ART.still(level.runner)
	living.append(texture)
	picture(panel, texture, Rect2(Vector2(620, 188), ART.STAND.size * 3))
	menu.label_at(panel, "DISTRICT %d  /  %s" % [story.index + 1, level.title], Vector2(840, 235), 19, MUTED)
	menu.label_at(panel, ART.NAMES[level.runner], Vector2(840, 266), 34, ART.COLORS[level.runner])
	menu.paragraph_at(panel, level.objective, Vector2(840, 318), 290, 18, BRIGHT)
	# The third stays a question mark until the boss is down.
	var course: RefCounted = game.district_course
	var fighting: bool = course.in_boss()
	var final: bool = course.last != null or course.last_done
	for step in [["1   %s  %d / %d" % [course.collect_name, course.delivered, course.door_total()], fighting or final, not fighting and not final],
			["2   %s" % (level.boss.name if fighting or final else "?"), final, fighting], ["3   %s" % (course.last.name if course.last != null else "?"), false, final]]:
		var row: int = int(step[0].left(1)) - 1
		menu.label_at(panel, step[0], Vector2(840, 384 + row * 24), 16, CYAN if step[2] else (Color("6f8fa8") if step[1] else MUTED))
	if not level.edge.is_empty(): menu.paragraph_at(panel, level.edge, Vector2(620, 472), 500, 17, ART.COLORS[level.runner])
