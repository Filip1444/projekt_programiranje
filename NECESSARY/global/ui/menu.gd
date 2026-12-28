extends CanvasLayer

var game: Node
var screen: Control
var first_button: Button
var settings_origin := "menu"
var hero_view: TextureRect
var menu_time := 0.0
var hero_base_y := 89.0
var navigation: Array[Button] = []
var rendered_state := ""
var navigation_hint: Label
var volume_sliders := {}
var story_screens: RefCounted
## The district somebody looked at last in the story menu.
var remembered_district := -1
## The credits, which up and down scroll.
var scrolling: RichTextLabel
const STATE := preload("res://global/app/game_state.gd")
const ACTION = preload("res://global/ui/menu_action.gd")
const ICON = preload("res://global/run/upgrade_icon.gd")
const BODY: Font = preload("res://global/assets/vendor/rajdhani/Rajdhani-SemiBold.ttf")
const HEADING: Font = preload("res://global/assets/vendor/rajdhani/Rajdhani-Bold.ttf")

func open_settings() -> void:
	settings_origin = game.state
	if game.state == "paused": game.save_best()
	game.state = "settings"
	refresh()

func go_back() -> void:
	game.state = "settings" if game.state in ["credits", "controls", "accessibility"] else settings_origin
	refresh()

func move_focus(direction: int, vertical: bool = false) -> void:
	if game.state == "story_menu":
		if vertical: story_screens.picker.other_row()
		else: story_screens.picker.along(direction)
		return
	var enabled := navigation.filter(func(button: Button) -> bool: return not button.disabled)
	if enabled.is_empty(): return
	var index := enabled.find(get_viewport().gui_get_focus_owner())
	enabled[posmod(index + direction if index >= 0 else 0, enabled.size())].grab_focus()

func update_device_hint() -> void:
	if not is_instance_valid(navigation_hint) or game.state == "story_end" or game.state == "story_scene" and game.story.stage.card.busy(): return  # Nothing but the picture.
	navigation_hint.text = "D-PAD   NAVIGATE     A   SELECT     B   BACK" if game.controls.device == "pad" else "ARROWS / TAB   NAVIGATE     ENTER   SELECT     ESC   BACK"

func adjust_volume(direction: int) -> bool:
	var focused := get_viewport().gui_get_focus_owner()
	var slider: HSlider = volume_sliders.get(focused)
	if not is_instance_valid(slider): return false
	slider.value += direction * slider.step
	game.save_progress()
	return true

func hero_frame() -> Texture2D:
	return game.runner_art.still(game.roster.chosen, game.runner_art.region("run", game.runner_art.run_frame(menu_time)))

func _init(owner_game: Node) -> void:
	game = owner_game
	story_screens = preload("res://global/story/story_screens.gd").new(self)

func _process(delta: float) -> void:
	if is_instance_valid(scrolling): scrolling.get_v_scroll_bar().value += Input.get_axis("ui_up", "ui_down") * 420 * delta
	if not game.motion_enabled: return
	menu_time += delta
	story_screens.animate(menu_time)
	if is_instance_valid(hero_view):
		hero_view.texture = hero_frame()
		hero_view.position.y = hero_base_y + sin(menu_time * 2.5) * 3

func animate_button(button: Button, active: bool, pressed: bool = false) -> void:
	if button.has_meta("still"): return
	var previous = button.get_meta("motion_tween") if button.has_meta("motion_tween") else null
	if previous is Tween and previous.is_valid(): previous.kill()
	button.pivot_offset = button.size * 0.5
	var target := Vector2.ONE * (0.97 if pressed else (1.025 if active else 1.0))
	if not game.motion_enabled:
		button.scale = Vector2.ONE
		return
	var tween := button.create_tween()
	button.set_meta("motion_tween", tween)
	tween.tween_property(button, "scale", target, 0.10 if pressed else 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func toggle_motion() -> void:
	game.motion_enabled = not game.motion_enabled
	game.save_progress()
	refresh()

func label_at(parent: Control, words: String, pos: Vector2, size: int, color: Color = Color("e4eeff")) -> Label:
	var label := Label.new()
	label.text = words
	label.position = pos
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_font_override("font", HEADING if size > 30 else BODY)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func paragraph_at(parent: Control, words: String, pos: Vector2, width: float, size: int = 18, color: Color = Color("91a8c6")) -> Label:
	# Set wrapping before text so the initial unwrapped minimum width cannot
	# expand this Control beyond its column.
	var label := label_at(parent, "", pos, size, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size.x = width
	label.text = words
	return label

func button_at(parent: Control, words: String, pos: Vector2, size: Vector2, action: Callable, primary: bool = false) -> Button:
	var button := ACTION.new()
	button.primary = primary
	button.text = words
	button.position = pos
	button.size = size
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size", 24 if primary else 20)
	button.add_theme_font_override("font", BODY)
	for variant in ["normal", "hover", "pressed", "focus", "disabled"]:
		var style := StyleBoxEmpty.new()
		style.content_margin_left = 26
		style.content_margin_right = 16
		button.add_theme_stylebox_override(variant, style)
	button.add_theme_color_override("font_color", Color("e4eeff") if primary else Color("acbbcf"))
	button.add_theme_color_override("font_hover_color", Color("3ef4f2"))
	button.add_theme_color_override("font_focus_color", Color("3ef4f2"))
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_color_override("font_disabled_color", Color("627084"))
	button.pressed.connect(func(): game.play_sound("click"); action.call())
	button.mouse_entered.connect(func(): animate_button(button, true))
	button.mouse_exited.connect(func(): animate_button(button, button.has_focus()))
	button.focus_entered.connect(func(): animate_button(button, true))
	button.focus_exited.connect(func(): animate_button(button, button.is_hovered()))
	button.button_down.connect(func(): animate_button(button, true, true))
	button.button_up.connect(func(): animate_button(button, button.is_hovered() or button.has_focus()))
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	parent.add_child(button)
	navigation.append(button)
	if first_button == null: first_button = button
	return button

func rule_at(parent: Control, pos: Vector2, width: float, color: Color = Color("344355")) -> void:
	var line := Line2D.new()
	line.points = PackedVector2Array([pos, pos + Vector2(width, 0)])
	line.width = 1
	line.default_color = color
	parent.add_child(line)

func backdrop() -> void:
	if game.state in ["story_scene", "story_end"]: return  # The picture is the backdrop.
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.47, 1.0])
	gradient.colors = PackedColorArray([
		Color(0.015, 0.023, 0.045, 0.98),
		Color(0.015, 0.023, 0.045, 0.92),
		Color(0.015, 0.023, 0.045, 0.30)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 1280
	texture.height = 1
	var shade := TextureRect.new()
	shade.texture = texture
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(shade)
	if game.state != "menu":
		var dim := ColorRect.new()
		dim.color = Color(0.015, 0.023, 0.045, 0.65)
		dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		screen.add_child(dim)

func home(parent: Control) -> void:
	var logo := TextureRect.new()
	logo.name = "NightVelocityLogo"
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	logo.texture = game.logo
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	logo.position = Vector2(12, 50)
	logo.size = Vector2(610, 130)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(logo)
	var story := button_at(parent, "STORY", Vector2(14, 226), Vector2(470, 74), game.story.open_menu, true)
	story.add_theme_font_size_override("font_size", 42)
	story.tooltip_text = "Seven districts, five runners, one packet."
	var run := button_at(parent, "RUN", Vector2(14, 310), Vector2(470, 66), open_run)
	run.add_theme_font_size_override("font_size", 38)
	run.tooltip_text = "Choose a runner and see how far you get."
	rule_at(parent, Vector2(40, 398), 440)
	button_at(parent, "SETTINGS", Vector2(14, 414), Vector2(470, 42), open_settings)
	button_at(parent, "QUIT", Vector2(14, 460), Vector2(470, 42), game.quit_game)
	label_at(parent, str(ProjectSettings.get_setting("application/config/version")).to_upper(), Vector2(40, 560), 14, Color("627084"))
	var hero := TextureRect.new()
	hero.texture = hero_frame()
	hero.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero.position = Vector2(732, hero_base_y)
	hero.size = game.runner_art.CELL * 3
	hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(hero)
	hero_view = hero
	rule_at(parent, Vector2(700, 389), 365, Color("3ef4f2"))
	label_at(parent, game.runner_art.NAMES[game.roster.chosen], Vector2(700, 362), 20, game.runner_color())
	label_at(parent, "BEST RUNS", Vector2(700, 405), 15, Color("8298af"))
	for index in game.DIFFICULTIES.size():
		var row: int = 434 + index * 36
		label_at(parent, game.DIFFICULTIES[index].name, Vector2(700, row + 3), 18, Color("3ef4f2") if index == game.difficulty else Color("91a8c6"))
		label_at(parent, "%d m   /   %d PTS" % [int(game.best_for(index)), game.score_best_for(index)], Vector2(810, row), 22)

func open_run() -> void:
	game.state = "difficulty_select"
	refresh()

func link_navigation() -> void:
	var enabled: Array[Button] = []
	for button in navigation:
		if not button.disabled: enabled.append(button)
	for index in enabled.size():
		var button := enabled[index]
		var previous := button.get_path_to(enabled[posmod(index - 1, enabled.size())])
		var next := button.get_path_to(enabled[(index + 1) % enabled.size()])
		button.focus_previous = previous
		button.focus_next = next
		button.focus_neighbor_top = previous
		button.focus_neighbor_bottom = next
		button.focus_neighbor_left = previous
		button.focus_neighbor_right = next

## Pick a runner, then a difficulty.
func run_setup_screen(panel: Control) -> void:
	label_at(panel, "RUN", Vector2(36, 22), 48)
	label_at(panel, "Only Hush can use Entanglement. The others run the same. Clear a runner's story district to unlock them.", Vector2(40, 84), 19, Color("91a8c6"))
	for index in game.roster.RUNNERS.size():
		var id: String = game.roster.RUNNERS[index]
		var open: bool = game.roster.unlocked(id)
		var chosen: bool = id == game.roster.chosen
		var pos := Vector2(40 + index * 208, 132)
		var color: Color = game.runner_art.COLORS[id]
		rule_at(panel, pos, 184, color if open else Color("344355"))
		if chosen:
			var glow := ColorRect.new()
			glow.color = Color(color, 0.13)
			glow.position = pos
			glow.size = Vector2(184, 152)
			glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			panel.add_child(glow)
		story_screens.picture(panel, game.runner_art.still(id, story_screens.WHOLE), Rect2(pos + Vector2(22, -36), story_screens.WHOLE.size * 2), false, Color.WHITE if open else Color("1c2740"))
		var title: String = game.runner_art.NAMES[id] if open else "LOCKED"
		var pick := button_at(panel, title, pos + Vector2(-26, 156), Vector2(204, 38), game.choose_runner.bind(id), chosen)
		pick.disabled = not open
		pick.set_meta("focus_id", "runner:" + id)
		var note := ("SELECTED" if chosen else "AVAILABLE") if open else "CLEAR DISTRICT %d" % (game.roster.chapter_of(id) + 1)
		label_at(panel, note, pos + Vector2(0, 196), 14, color if chosen else Color("8298af"))
	for index in game.DIFFICULTIES.size():
		var profile: Dictionary = game.DIFFICULTIES[index]
		var pos := Vector2(40 + index * 347, 372)
		var tint := Color("ff8cc8") if index == 2 else Color("3ef4f2")
		rule_at(panel, pos, 320, tint)
		var run_button := button_at(panel, "RUN " + profile.name, pos + Vector2(-26, 8), Vector2(346, 52), game.start_run.bind(index), index == game.difficulty)
		if index == game.difficulty: first_button = run_button
		label_at(panel, profile.tag, pos + Vector2(0, 66), 18)
		label_at(panel, ["MORE ROOM TO RECOVER", "TIGHT PURSUIT", "TIGHT PURSUIT AND GUNFIRE"][index], pos + Vector2(0, 92), 14, Color("91a8c6"))
		label_at(panel, "BEST  %d m  /  %d PTS" % [int(game.best_for(index)), game.score_best_for(index)], pos + Vector2(0, 114), 15, Color("91a8c6"))
	button_at(panel, "BACK", Vector2(14, 535), Vector2(155, 44), game.show_menu)

func settings_screen(panel: Control) -> void:
	label_at(panel, "SYSTEM SETTINGS", Vector2(36, 69), 50)
	label_at(panel, "Tune your signal.", Vector2(40, 131), 22, Color("91a8c6"))
	button_at(panel, "MASTER AUDIO: " + ("ON" if game.sound_enabled else "OFF"), Vector2(14, 176), Vector2(440, 46), game.toggle_sound, true)
	button_at(panel, "MUSIC: " + ("ON" if game.music_enabled else "OFF"), Vector2(14, 226), Vector2(440, 46), game.toggle_music)
	button_at(panel, "DISPLAY: " + ("FULLSCREEN" if game.fullscreen else "WINDOW") + "    /    F11", Vector2(14, 276), Vector2(440, 46), game.toggle_fullscreen).set_meta("focus_id", "display")
	button_at(panel, "MOTION: " + ("FULL" if game.motion_enabled else "REDUCED"), Vector2(14, 326), Vector2(440, 46), toggle_motion)
	button_at(panel, "CREDITS    /    Creators & licenses", Vector2(14, 376), Vector2(440, 46), func(): game.state = "credits"; refresh())
	button_at(panel, "ROUTE GHOST: " + ("ON" if game.ghost.enabled else "OFF"), Vector2(14, 426), Vector2(440, 46), game.toggle_ghost)
	label_at(panel, "Best distance on the same route / this session only", Vector2(40, 476), 16, Color("91a8c6"))
	label_at(panel, "MOVEMENT", Vector2(590, 180), 22, Color("3ef4f2"))
	var movement_keys := PackedStringArray()
	for action in ["jump", "slide", "grapple", "phase", "reload", "pause", "menu"]:
		movement_keys.append(game.controls.caption(action).split(" / ")[0])
	label_at(panel, "\n".join(movement_keys), Vector2(590, 214), 19, Color("91a8c6"))
	label_at(panel, "Jump / tap again to wall-kick\nSlide / roll on landing\nHold near an anchor to swing\nEntanglement (Hush only)\nReload when armed / retry otherwise\nPause\nMain menu", Vector2(760, 214), 19)
	label_at(panel, "ENTANGLEMENT: for 2 seconds everything passes through Hush.\nThen 12 seconds of rest. Gaps are still dangerous.", Vector2(590, 433), 16, Color("91a8c6"))
	label_at(panel, "ARMED STORY RUNNERS: %s fires. %s reloads.\nJump low attacks. Slide under high attacks." % [game.controls.caption("fire"), game.controls.caption("reload")], Vector2(590, 491), 16, Color("3ef4f2"))
	button_at(panel, "BACK", Vector2(14, 535), Vector2(155, 44), go_back)
	button_at(panel, "CONTROLS", Vector2(590, 535), Vector2(200, 44), func(): game.state = "controls"; refresh())
	button_at(panel, "ACCESSIBILITY", Vector2(810, 535), Vector2(230, 44), func(): game.state = "accessibility"; refresh())

func controls_screen(panel: Control) -> void:
	var input = game.controls
	label_at(panel, "CONTROLS", Vector2(36, 69), 49)
	var hint: String = input.status if not input.status.is_empty() else "Select a binding to change it. Esc or B cancels capture."
	if not input.capture_action.is_empty():
		hint = "Press a new %s input for %s. %s" % ["controller" if input.capture_device == "pad" else "keyboard or mouse", input.title(input.capture_action), input.status]
	label_at(panel, hint, Vector2(40, 130), 18)
	label_at(panel, "KEYBOARD / MOUSE", Vector2(260, 174), 17, Color("3ef4f2"))
	label_at(panel, "CONTROLLER", Vector2(665, 174), 17, Color("3ef4f2"))
	for index in input.ACTIONS.size():
		var action: String = input.ACTIONS[index]
		var y: int = 198 + 41 * index
		label_at(panel, input.title(action), Vector2(40, y + 8), 18)
		for family in ["key", "pad"]:
			var binding := button_at(panel, input.caption(action, family), Vector2(230 if family == "key" else 635, y), Vector2(365, 40), begin_binding.bind(action, family))
			# Captions change after a rebind and can repeat, so focus follows this instead.
			binding.set_meta("focus_id", "binding:%s:%s" % [action, family])
	button_at(panel, "BACK", Vector2(14, 535), Vector2(155, 44), go_back)
	button_at(panel, "RESTORE DEFAULT BINDINGS", Vector2(228, 535), Vector2(366, 44), func(): input.defaults(); input.status = "Default bindings restored"; game.save_progress(); refresh())
	button_at(panel, "VIBRATION: " + ["OFF", "LOW", "MEDIUM", "HIGH"][input.vibration], Vector2(635, 535), Vector2(365, 44), func(): input.vibration = (input.vibration + 1) % 4; input.rumble(0.12); game.save_progress(); refresh())

func begin_binding(action: String, family: String) -> void:
	game.controls.capture_action = action
	game.controls.capture_device = family
	game.controls.status = ""
	refresh()

func accessibility_screen(panel: Control) -> void:
	var input = game.controls
	label_at(panel, "ACCESSIBILITY", Vector2(36, 69), 49)
	label_at(panel, "Use left and right to adjust a selected volume.", Vector2(40, 130), 17, Color("91a8c6"))
	for entry in [["master_volume", "MASTER VOLUME"], ["music_volume", "MUSIC VOLUME"], ["effects_volume", "EFFECTS VOLUME"], ["flash_strength", "HIT FLASH"], ["hud_size", "HUD TEXT SIZE"]]:
		var index := ["master_volume", "music_volume", "effects_volume", "flash_strength", "hud_size"].find(entry[0])
		var current: float = input.get(entry[0])
		var options := [0.85, 1.0, 1.2] if entry[0] == "hud_size" else [0.0, 0.25, 0.5, 0.75, 1.0]
		var title: String = entry[1]
		var id: String = entry[0]
		var at_y := 165 + 64 * index
		var button := button_at(panel, "%s: %d%%" % [title, roundi(current * 100)], Vector2(20, at_y), Vector2(268 if index < 3 else 470, 54), cycle_accessibility.bind(id, options))
		if index < 3:
			var slider := HSlider.new()
			slider.position = Vector2(309, at_y + 20)
			slider.size.x = 174
			slider.focus_mode = Control.FOCUS_NONE
			slider.scrollable = false
			slider.min_value = 0.0
			slider.max_value = 1.0
			slider.step = 0.05
			slider.value = current
			slider.value_changed.connect(func(value: float):
				input.set(id, value)
				button.text = "%s: %d%%" % [title, roundi(value * 100)]
			)
			slider.drag_ended.connect(func(changed: bool):
				if changed: game.save_progress()
			)
			panel.add_child(slider)
			volume_sliders[button] = slider
	for entry in [["use_shake", "CAMERA SHAKE", ["OFF", "ON"]], ["contrast", "HAZARD OUTLINES", ["STANDARD", "HIGH CONTRAST"]], ["toggle_slide", "SLIDE INPUT", ["HOLD", "TOGGLE"]]]:
		var index := ["use_shake", "contrast", "toggle_slide"].find(entry[0])
		button_at(panel, "%s: %s" % [entry[1], entry[2][int(input.get(entry[0]))]], Vector2(555, 165 + 64 * index), Vector2(480, 54), cycle_accessibility.bind(entry[0], [false, true]))
	button_at(panel, "BACK", Vector2(14, 535), Vector2(155, 44), go_back)

func cycle_accessibility(id: String, options: Array) -> void:
	var current: Variant = game.controls.get(id)
	var next := (options.find(current) + 1) % options.size()
	if id.ends_with("_volume"):
		next = (floori(float(current) * 4.0 + 0.001) + 1) % options.size()
	game.controls.set(id, options[next])
	if id == "toggle_slide": game.controls.slide_latched = false
	game.save_progress()
	refresh()

func credits_screen(panel: Control) -> void:
	label_at(panel, "CREDITS", Vector2(36, 60), 48)
	var credits := RichTextLabel.new()
	credits.position = Vector2(40, 127)
	credits.size = Vector2(1000, 360)
	credits.bbcode_enabled = true
	credits.add_theme_font_override("normal_font", BODY)
	credits.add_theme_font_override("bold_font", HEADING)
	credits.add_theme_font_size_override("normal_font_size", 19)
	credits.add_theme_color_override("default_color", Color("d3e1f6"))
	credits.text = "[color=#3ef4f2][b]CHARACTERS[/b][/color]\nVesper, Tether, Hush, Cinder, Parity, Dispatch and Switch are original characters made for Breakline.\n\n[color=#3ef4f2][b]CITY[/b][/color]\nThe endless city, the story districts, bosses and drones are original art made for Breakline.\n\n[color=#3ef4f2][b]WARPED CITY — LUIS ZUNO / ANSIMUZ[/b][/color]\nShot, impact and explosion frames, and two sound effects. Artwork: public domain / CC0.\nSource: https://opengameart.org/content/warped-city\n\n[color=#3ef4f2][b]MUSIC — PASCAL BELISLE / THETOADZ[/b][/color]\nTrack: sci_fi_platformer02, supplied in Warped City. Used with the author's permission for projects giving appropriate credit.\nhttps://www.patreon.com/thetoadz / https://www.soundcloud.com/thetoadz\n\n[color=#3ef4f2][b]KENNEY[/b][/color]\nFootsteps, impacts, interface sounds and music jingles. Creative Commons Zero (CC0).\nSource: https://kenney.nl/assets\n\n[color=#3ef4f2][b]RAJDHANI — INDIAN TYPE FOUNDRY[/b][/color]\nUI typeface. SIL Open Font License 1.1. Font license included with the game.\nSource: https://github.com/google/fonts/tree/main/ofl/rajdhani\n\n[color=#3ef4f2][b]GODOT ENGINE[/b][/color]\nCopyright (c) 2014-present Godot Engine contributors. Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur. MIT license.\nEngine license and third-party notices: https://godotengine.org/license/\n\n[color=#91a8c6]Original asset licenses are included with the game.[/color]"
	credits.text += "\n\n[color=#3ef4f2][b]WARDEN MECH — LUIS ZUNO / ANSIMUZ[/b][/color]\nMech Unit and Explosion, Sideview Sci-Fi Patreon Collection. CC0 / public domain.\nMirrored, scaled and animated with overdrive lighting for Breakline.\nhttps://opengameart.org/content/sideview-sci-fi-patreon-collection"
	panel.add_child(credits)
	scrolling = credits
	button_at(panel, "BACK TO SETTINGS", Vector2(14, 535), Vector2(250, 44), go_back, true)

## 1234567 becomes 1,234,567.
func grouped(value: int) -> String:
	var words := str(value)
	var at := words.length() - 3
	while at > 0:
		words = words.insert(at, ",")
		at -= 3
	return words

func stat_at(parent: Control, title: String, value: String, y: float, color: Color = Color("e4eeff")) -> void:
	label_at(parent, title, Vector2(620, y), 18, Color("91a8c6"))
	var right := paragraph_at(parent, value, Vector2(850, y - 2), 200, 21, color)
	right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

func run_screen(panel: Control) -> void:
	var dead: bool = game.state == "dead"
	label_at(panel, game.message.split("|")[0] if dead else "PAUSED", Vector2(36, 86), 48)
	if dead: paragraph_at(panel, game.message.split("|")[1], Vector2(40, 158), 560, 20, Color("e4eeff"))
	var metres := int(game.x / 10)
	var record: bool = game.run_best_distance > 0 and game.x / 10 > game.run_best_distance
	label_at(panel, "%s  /  %s" % [game.runner_art.NAMES[game.runner_id()], game.mode_name()], Vector2(620, 96), 18, Color("91a8c6"))
	label_at(panel, grouped(int(game.progress.score)), Vector2(620, 118), 60, game.runner_color())
	label_at(panel, "POINTS", Vector2(620, 188), 18, Color("91a8c6"))
	rule_at(panel, Vector2(620, 229), 430, game.runner_color())
	stat_at(panel, "DISTANCE", grouped(metres) + " m", 246)
	stat_at(panel, "NEW BEST" if record else "BEST", grouped(maxi(metres, int(game.run_best_distance))) + " m", 280, Color("ffbe51") if record else Color("e4eeff"))
	stat_at(panel, "LONGEST FLOW", "%d moves" % game.progress.best_combo, 314)
	stat_at(panel, "SPEED", "x%.1f" % game.tempo_at(game.x), 348)
	if not game.director.upgrades.is_empty():
		rule_at(panel, Vector2(620, 392), 430)
		owned_upgrades(panel, Vector2(620, 410), 2)
	if game.state == "paused":
		button_at(panel, "RESUME", Vector2(14, 229), Vector2(440, 58), game.resume_run, true)
	else:
		button_at(panel, "RUN AGAIN", Vector2(14, 229), Vector2(440, 58), game.restart_run, true)
	if game.state == "paused":
		button_at(panel, "NEW ROUTE", Vector2(14, 298), Vector2(440, 52), game.restart_run)
	else:
		button_at(panel, "RUNNER + DIFFICULTY", Vector2(14, 298), Vector2(440, 52), open_run)
	button_at(panel, "RETRY THIS ROUTE", Vector2(14, 358), Vector2(440, 48), game.retry_route)
	button_at(panel, "MAIN MENU", Vector2(14, 415), Vector2(440, 48), game.show_menu)
	rule_at(panel, Vector2(40, 472), 414)

## What this run has picked up so far. Used up ones are dark until the next district.
func owned_upgrades(panel: Control, at: Vector2, columns: int) -> void:
	for index in game.director.upgrades.size():
		var id: String = game.director.upgrades[index]
		var pos := at + Vector2((index % columns) * 220, floori(index / float(columns)) * 36)
		var ready: bool = game.director.charged(id)
		panel.add_child(ICON.new(id, pos, 2, game.runner_color() if ready else Color("526579")))
		label_at(panel, game.director.upgrade_name(id), pos + Vector2(34, -2), 18, Color("e4eeff") if ready else Color("627084"))

func upgrade_screen(panel: Control) -> void:
	label_at(panel, game.director.district_name(), Vector2(40, 52), 20, Color("3ef4f2"))
	label_at(panel, "CHOOSE AN UPGRADE", Vector2(36, 76), 48)
	for index in game.director.offers.size():
		var id: String = game.director.offers[index]
		var pos := Vector2(40 + index * 370, 180)
		rule_at(panel, pos, 320, game.runner_color())
		panel.add_child(ICON.new(id, pos + Vector2(0, 26), 7, game.runner_color()))
		button_at(panel, game.director.upgrade_name(id), pos + Vector2(-26, 122), Vector2(346, 56), func(): game.director.choose_upgrade(id), true)
		paragraph_at(panel, game.director.upgrade_description(id), pos + Vector2(0, 192), 320, 22, Color("e4eeff"))
	if game.director.upgrades.is_empty(): return
	rule_at(panel, Vector2(40, 486), 1060)
	owned_upgrades(panel, Vector2(40, 506), 5)

func focus_id(button: Button) -> String:
	return button.get_meta("focus_id", button.text.split(":")[0].split(" / ")[0].strip_edges())

func refresh() -> void:
	# Keep the active setting/style focused when its label changes after a toggle.
	var focused_action := ""
	if rendered_state == game.state:
		for button in navigation:
			if is_instance_valid(button) and button.has_focus():
				focused_action = focus_id(button)
	var same_scene: bool = game.state == "story_scene" and rendered_state == game.state
	rendered_state = game.state
	if is_instance_valid(screen):
		remove_child(screen)
		screen.queue_free()
		screen = null
	first_button = null
	navigation.clear()
	volume_sliders.clear()
	hero_view = null
	scrolling = null
	if game.state in STATE.ACTIVE or game.defeat.playing(): return
	screen = Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(screen)
	backdrop()
	# A transparent layout root also keeps entrance animation separate from the backdrop.
	var panel := Panel.new()
	panel.position = Vector2(64, 50)
	panel.size = Vector2(1152, 620)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	screen.add_child(panel)
	navigation_hint = label_at(screen, "", Vector2(766, 681), 13, Color("8298af"))
	update_device_hint()
	if game.state == "menu":
		home(panel)
	elif game.state == "story_menu":
		story_screens.menu_screen(panel)
	elif game.state == "story_reset":
		story_screens.reset_screen(panel)
	elif game.state == "black_file":
		story_screens.file_screen(panel)
	elif game.state == "story_scene":
		story_screens.scene_screen(panel)
	elif game.state == "story_rank":
		story_screens.rank_screen(panel)
	elif game.state == "story_end":
		story_screens.end_screen(panel)
	elif game.story.active and game.state in ["paused", "story_result"]:
		story_screens.run_screen(panel)
	elif game.state == "difficulty_select":
		run_setup_screen(panel)
	elif game.state == "settings":
		settings_screen(panel)
	elif game.state == "controls":
		controls_screen(panel)
	elif game.state == "accessibility":
		accessibility_screen(panel)
	elif game.state == "credits":
		credits_screen(panel)
	elif game.state == "upgrade_select":
		upgrade_screen(panel)
	else:
		run_screen(panel)
	if game.state not in ["menu", "difficulty_select", "settings", "credits", "controls", "accessibility", "upgrade_select", "story_scene", "story_reset", "story_end", "story_rank", "black_file", "story_menu"]:
		var settings_x := 14 if game.state in ["paused", "dead", "story_result"] else 870
		button_at(panel, "SETTINGS", Vector2(settings_x, 535), Vector2(170, 35), open_settings)
	link_navigation()
	if game.state == "story_menu": story_screens.picker.link()
	if not focused_action.is_empty():
		for button in navigation:
			if not button.disabled and focus_id(button) == focused_action:
				first_button = button
				break
	if first_button: first_button.grab_focus()
	if game.motion_enabled and not same_scene:
		panel.pivot_offset = panel.size * 0.5
		panel.scale = Vector2(0.96, 0.96)
		panel.position.y += 18
		panel.modulate.a = 0
		var entrance := panel.create_tween().set_parallel()
		entrance.tween_property(panel, "scale", Vector2.ONE, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		entrance.tween_property(panel, "position:y", 50.0, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		entrance.tween_property(panel, "modulate:a", 1.0, 0.2)
