extends RefCounted
## Story menu, dialogue scenes and the failed or paused chapter screen.

const CHAPTERS := preload("res://story_chapters.gd")
const ART := preload("res://runner_art.gd")
const RADIO := preload("res://mission_radio.gd")
const PORTRAITS := preload("res://portraits.gd")
## Room for a scene line. Two rows at most.
const WIDTH := 960.0
const MUTED := Color("91a8c6")
const BRIGHT := Color("e4eeff")
const CYAN := Color("3ef4f2")
const AMBER := Color("ffbe51")
const FILE := preload("res://objectives/archive.gd")
var menu
var game
var living: Array[AtlasTexture] = []
var caption: Label
var speaking: AtlasTexture

func _init(owner_menu) -> void:
	menu = owner_menu
	game = owner_menu.game

func animate(time: float) -> void:
	if game.state == "story_scene" and is_instance_valid(caption): caption.visible_characters = game.story.stage.typed()
	if game.state == "story_scene" and speaking != null and game.motion_enabled: speaking.region = PORTRAITS.area(game.story.line()[0], game.story.mood(), time)
	for texture in living: texture.region.position.x = 24 + ART.CELL.x * posmod(int(time * 6), 6)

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
	menu.label_at(panel, "THE RELAY", Vector2(36, 52), 48)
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
	menu.paragraph_at(panel, "This locks the districts after the first one again. Your runners and records are not affected.", Vector2(40, 158), 900, 22)
	menu.button_at(panel, "KEEP MY PROGRESS", Vector2(14, 250), Vector2(440, 58), game.story.open_menu, true)
	menu.button_at(panel, "START OVER", Vector2(14, 325), Vector2(440, 52), game.story.begin_new)

## The words over a cutscene. The pictures are in cutscene.gd.
func scene_screen(panel: Control) -> void:
	var story = game.story
	living.clear()
	story.stage.sync()
	var who: String = story.line()[0]
	menu.label_at(panel, "DISTRICT %d  /  %s" % [story.index + 1, story.chapter().title], Vector2(14, -32), 20, MUTED)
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
	if story.last_line(): words = "RUN" if story.scene == "before" else ("CLOSE" if story.replaying or story.finished() else "NEXT DISTRICT")
	menu.button_at(panel, words, Vector2(14, 612), Vector2(270, 44), story.advance, true)
	menu.button_at(panel, "SKIP SCENE", Vector2(290, 612), Vector2(190, 44), story.finish_scene)
	menu.button_at(panel, "AUTOPLAY: " + ("ON" if story.stage.auto else "OFF"), Vector2(486, 612), Vector2(210, 44), func():
		story.stage.auto = not story.stage.auto
		menu.refresh())

## The picture is in chapter_end.gd.
func end_screen(panel: Control) -> void:
	menu.button_at(panel, "STORY MENU", Vector2(306, 558), Vector2(260, 50), game.story.open_menu, true)
	menu.button_at(panel, "MAIN MENU", Vector2(586, 558), Vector2(260, 50), game.show_menu)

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
	picture(panel, texture, Rect2(Vector2(620, 215), Vector2(64, 76) * 3))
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
