extends CanvasLayer

var game: Node
var screen: Control
var first_button: Button
var settings_origin := "menu"
var profile_origin := "menu"
var hero_view: TextureRect
var menu_time := 0.0
var hero_base_y := 125.0
var navigation: Array[Button] = []
var rendered_state := ""
var navigation_hint: Label
var volume_sliders := {}
const STATE := preload("res://game_state.gd")
const ACTION = preload("res://menu_action.gd")
const BODY: Font = preload("res://assets/vendor/rajdhani/Rajdhani-SemiBold.ttf")
const HEADING: Font = preload("res://assets/vendor/rajdhani/Rajdhani-Bold.ttf")

func open_settings() -> void:
	settings_origin = game.state
	if game.state == "paused": game.save_best()
	game.state = "settings"
	refresh()

func go_back() -> void:
	game.state = profile_origin if game.state == "profile" else ("settings" if game.state in ["credits", "controls", "accessibility"] else settings_origin)
	refresh()

func move_focus(direction: int) -> void:
	var enabled := navigation.filter(func(button: Button) -> bool: return not button.disabled)
	if enabled.is_empty(): return
	var index := enabled.find(get_viewport().gui_get_focus_owner())
	enabled[posmod(index + direction if index >= 0 else 0, enabled.size())].grab_focus()

func update_device_hint() -> void:
	if not is_instance_valid(navigation_hint): return
	navigation_hint.text = "D-PAD   NAVIGATE     A   SELECT     B   BACK" if game.controls.device == "pad" else "ARROWS / TAB   NAVIGATE     ENTER   SELECT     ESC   BACK"

func adjust_volume(direction: int) -> bool:
	var focused := get_viewport().gui_get_focus_owner()
	var slider: HSlider = volume_sliders.get(focused)
	if not is_instance_valid(slider): return false
	slider.value += direction * slider.step
	game.save_progress()
	return true

func hero_frame() -> Texture2D:
	return game.art.animations.run[posmod(int(menu_time * 10), 8)]

func open_profile() -> void:
	profile_origin = game.state
	if game.state == "paused": game.save_best()
	game.state = "profile"
	refresh()

func equip_style(index: int) -> void:
	if game.progress.select_style(index):
		game.save_progress()
		refresh()

func _init(owner_game: Node) -> void:
	game = owner_game

func _process(delta: float) -> void:
	if not game.motion_enabled: return
	menu_time += delta
	if is_instance_valid(hero_view):
		hero_view.texture = hero_frame()
		hero_view.position.y = hero_base_y + sin(menu_time * 2.5) * 3

func animate_button(button: Button, active: bool, pressed: bool = false) -> void:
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
	var run := button_at(parent, "RUN", Vector2(14, 225), Vector2(470, 62), func(): game.state = "difficulty_select"; refresh(), true)
	run.add_theme_font_size_override("font_size", 34)
	var quick := button_at(parent, "QUICK RUN  /  " + game.DIFFICULTIES[game.difficulty].name, Vector2(14, 284), Vector2(470, 44), game.start_run.bind(game.difficulty))
	quick.add_theme_font_size_override("font_size", 26)
	var combat := button_at(parent, "COMBAT", Vector2(14, 335), Vector2(470, 48), game.start_combat)
	combat.add_theme_font_size_override("font_size", 26)
	var operation := button_at(parent, "OPERATION MAP", Vector2(14, 391), Vector2(470, 48), game.show_operation_menu)
	operation.add_theme_font_size_override("font_size", 26)
	operation.tooltip_text = "Launch Blackout or board the armored engine in Freightline Rush."
	rule_at(parent, Vector2(40, 450), 440)
	button_at(parent, "PRACTICE", Vector2(14, 461), Vector2(470, 36), game.show_practice_menu)
	button_at(parent, "CHALLENGES + STYLE", Vector2(14, 502), Vector2(470, 36), open_profile)
	var first_delivery := button_at(parent, "FIRST DELIVERY", Vector2(14, 543), Vector2(223, 35), game.start_practice.bind("courier"))
	first_delivery.tooltip_text = "Learn the runner’s moves on your first courier job."
	button_at(parent, "DAILY RUN", Vector2(246, 543), Vector2(238, 35), game.challenge_modes.open_daily)
	var hero := TextureRect.new()
	hero.texture = hero_frame()
	hero.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero.position = Vector2(790, hero_base_y)
	hero.size = Vector2(245, 245)
	hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(hero)
	hero_view = hero
	rule_at(parent, Vector2(700, 389), 365, Color("3ef4f2"))
	label_at(parent, "SIGNAL", Vector2(700, 368), 18, Color("91a8c6"))
	label_at(parent, "PERSONAL RECORDS", Vector2(700, 405), 15, Color("8298af"))
	label_at(parent, game.DIFFICULTIES[game.difficulty].name + " / PURSUIT", Vector2(700, 438), 18, Color("3ef4f2"))
	label_at(parent, "%s m   /   %s PTS" % [int(game.best_for(game.difficulty)), game.score_best_for(game.difficulty)], Vector2(700, 466), 25)
	label_at(parent, "COMBAT", Vector2(700, 514), 18, Color("ffbe51"))
	label_at(parent, "%s m   /   %s PTS" % [int(game.best_by_difficulty.get("combat", 0)), int(game.progress.best_scores.get("combat", 0))], Vector2(700, 542), 25)
	label_at(parent, "NEXT PERSONAL GOAL  /  %d m" % game.next_milestone(), Vector2(700, 575), 17, Color("3ef4f2"))
	button_at(parent, "SETTINGS", Vector2(14, 585), Vector2(470, 36), open_settings)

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

func difficulty_screen(panel: Control) -> void:
	label_at(panel, "CHOOSE YOUR PURSUIT", Vector2(36, 69), 43)
	label_at(panel, "Endless routes, temporary builds, permanent mastery. Choose how hard the city pushes back.", Vector2(40, 131), 19)
	for index in 3:
		var profile: Dictionary = game.DIFFICULTIES[index]
		var pos := Vector2(40 + index * 335, 206)
		rule_at(panel, pos + Vector2(0, -16), 294, Color("ff4fa3") if index == 2 else Color("3ef4f2"))
		label_at(panel, profile.name, pos, 26, Color("ff8cc8") if index == 2 else Color("3ef4f2"))
		label_at(panel, profile.tag, pos + Vector2(0, 38), 18)
		label_at(panel, "DODGE WARNED HIGH / LOW SHOTS" if profile.shoots else ("FORGIVING / NO GUNFIRE" if index == 0 else "TIGHT PURSUIT / NO GUNFIRE"), pos + Vector2(0, 70), 14, Color("91a8c6"))
		label_at(panel, "BEST  %d m  /  %d PTS" % [int(game.best_for(index)), game.score_best_for(index)], pos + Vector2(0, 98), 15, Color("91a8c6"))
		var identities := ["LEARN THE LINE\nMore room to recover. Practice clean routes and build Flow.", "MASTER THE RHYTHM\nCloser pursuit and tighter routes. Keep clean moves connected.", "RUN UNDER FIRE\nJump low shots. Slide or jump high shots. Survive the sweeps."]
		paragraph_at(panel, identities[index], pos + Vector2(0, 206), 290, 18)
		var run_button := button_at(panel, "RUN " + profile.name, pos + Vector2(0, 128), Vector2(300, 54), game.start_run.bind(index), index == game.difficulty)
		if index == game.difficulty: first_button = run_button
	button_at(panel, "BACK", Vector2(14, 535), Vector2(155, 44), game.show_menu)

func settings_screen(panel: Control) -> void:
	label_at(panel, "SYSTEM SETTINGS", Vector2(36, 69), 50)
	label_at(panel, "Tune your signal.", Vector2(40, 131), 22, Color("91a8c6"))
	button_at(panel, "MASTER AUDIO: " + ("ON" if game.sound_enabled else "OFF"), Vector2(14, 205), Vector2(440, 48), game.toggle_sound, true)
	button_at(panel, "MUSIC: " + ("ON" if game.music_enabled else "OFF"), Vector2(14, 257), Vector2(440, 48), game.toggle_music)
	button_at(panel, "MOTION: " + ("FULL" if game.motion_enabled else "REDUCED"), Vector2(14, 309), Vector2(440, 48), toggle_motion)
	button_at(panel, "CREDITS    /    Creators & licenses", Vector2(14, 361), Vector2(440, 48), func(): game.state = "credits"; refresh())
	button_at(panel, "ROUTE GHOST: " + ("ON" if game.ghost.enabled else "OFF"), Vector2(14, 414), Vector2(440, 48), game.toggle_ghost)
	label_at(panel, "Best distance attempt / current session only", Vector2(40, 470), 16, Color("91a8c6"))
	label_at(panel, "MOVEMENT", Vector2(590, 210), 22, Color("3ef4f2"))
	var movement_keys := PackedStringArray()
	for action in ["jump", "slide", "phase", "reload", "pause", "menu"]:
		movement_keys.append(game.controls.caption(action).split(" / ")[0])
	label_at(panel, "\n".join(movement_keys), Vector2(590, 250), 19, Color("91a8c6"))
	label_at(panel, "Jump / tap again to wall-kick\nSlide / roll on landing\nPhase (stored, 5 seconds)\nReload in combat / retry otherwise\nPause\nMain menu", Vector2(760, 250), 19)
	label_at(panel, "PHASE: pass through obstacles and shots.\nGaps and drone capture are still dangerous.", Vector2(590, 433), 16, Color("91a8c6"))
	label_at(panel, "COMBAT: %s fires. %s reloads six rounds.\nJump low attacks. Slide under high attacks." % [game.controls.caption("fire"), game.controls.caption("reload")], Vector2(590, 491), 16, Color("3ef4f2"))
	button_at(panel, "BACK", Vector2(14, 535), Vector2(155, 44), go_back)
	button_at(panel, "CONTROLS", Vector2(590, 535), Vector2(200, 44), func(): game.state = "controls"; refresh())
	button_at(panel, "ACCESSIBILITY", Vector2(810, 535), Vector2(230, 44), func(): game.state = "accessibility"; refresh())

func controls_screen(panel: Control) -> void:
	var input = game.controls
	label_at(panel, "CONTROLS", Vector2(36, 69), 49)
	var hint: String = input.status if not input.status.is_empty() else "Select a binding to change it. Esc or B cancels capture."
	if not input.capture_action.is_empty():
		hint = "Press a new %s input for %s. %s" % ["controller" if input.capture_device == "pad" else "keyboard or mouse", input.capture_action.to_upper(), input.status]
	label_at(panel, hint, Vector2(40, 130), 18)
	label_at(panel, "KEYBOARD / MOUSE", Vector2(260, 174), 17, Color("3ef4f2"))
	label_at(panel, "CONTROLLER", Vector2(665, 174), 17, Color("3ef4f2"))
	for index in input.ACTIONS.size():
		var action: String = input.ACTIONS[index]
		var y: int = 198 + 41 * index
		label_at(panel, action.to_upper(), Vector2(40, y + 8), 18)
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

func profile_screen(panel: Control) -> void:
	label_at(panel, "RUNNER PROFILE", Vector2(36, 69), 48)
	label_at(panel, "Fresh challenges each run. Trail colors stay unlocked. %d completed." % game.progress.completed_total, Vector2(40, 131), 19, Color("91a8c6"))
	label_at(panel, "THIS RUN'S CHALLENGES", Vector2(40, 167), 18, Color("3ef4f2"))
	for index in game.progress.challenges.size():
		var goal: Dictionary = game.progress.challenges[index]
		var top: float = 204 + index * 67
		label_at(panel, goal.name, Vector2(40, top), 21, Color("3ef4f2") if goal.done else Color("e4eeff"))
		label_at(panel, "DONE" if goal.done else "%d / %d" % [goal.value, goal.target], Vector2(440, top), 18, Color("91a8c6"))
		var track := ColorRect.new()
		track.position = Vector2(40, top + 34)
		track.size = Vector2(490, 4)
		track.color = Color("28364e")
		track.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(track)
		var fill := ColorRect.new()
		fill.size = Vector2(490.0 * goal.value / goal.target, 4)
		fill.color = game.progress.color()
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		track.add_child(fill)
	label_at(panel, "NEON TRACE / MASTERY UNLOCKS", Vector2(610, 167), 18, Color("ff8cc8"))
	var record_id: String = game.current_record_id()
	if game.progress.best_builds.has(record_id):
		var record: Dictionary = game.progress.best_builds[record_id]
		var parts: PackedStringArray = []
		for id in record.get("upgrades", []): parts.append(game.director.upgrade_name(id))
		label_at(panel, "RECORD BUILD / " + record_id.to_upper(), Vector2(40, 418), 16, Color("3ef4f2"))
		paragraph_at(panel, "%d PTS  /  SEED %d\n%s" % [record.get("score", 0), record.get("seed", 0), " / ".join(parts) if not parts.is_empty() else "STANDARD KIT"], Vector2(40, 446), 490, 15)
	for index in game.progress.STYLES.size():
		var style: Dictionary = game.progress.STYLES[index]
		var unlocked: bool = game.progress.is_style_unlocked(index)
		var text: String = style.name + (" / EQUIPPED" if index == game.progress.selected_style else ("" if unlocked else " / LOCKED"))
		var top: float = 193 + index * 38
		var style_button := button_at(panel, text, Vector2(584, top), Vector2(450, 26), equip_style.bind(index), index == game.progress.selected_style)
		style_button.add_theme_font_size_override("font_size", 17)
		style_button.disabled = not unlocked
		if index == game.progress.selected_style and unlocked: first_button = style_button
		style_button.tooltip_text = game.progress.style_requirement(index)
		label_at(panel, game.progress.style_requirement(index), Vector2(610, top + 23), 12, Color("8298af"))
		var swatch := ColorRect.new()
		swatch.position = Vector2(1020, top + 8)
		swatch.size = Vector2(12, 12)
		swatch.color = style.color
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(swatch)
	button_at(panel, "BACK", Vector2(14, 535), Vector2(155, 44), go_back)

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
	credits.text = "[color=#3ef4f2][b]WARPED CITY — LUIS ZUNO / ANSIMUZ[/b][/color]\nCyberpunk characters, city layers, tiles, props and drone. Artwork: public domain / CC0.\nSource: https://opengameart.org/content/warped-city\n\n[color=#3ef4f2][b]MUSIC — PASCAL BELISLE / THETOADZ[/b][/color]\nTrack: sci_fi_platformer02, supplied in Warped City. Used with the author's permission for projects giving appropriate credit.\nhttps://www.patreon.com/thetoadz / https://www.soundcloud.com/thetoadz\n\n[color=#3ef4f2][b]KENNEY[/b][/color]\nFootsteps, impacts, interface sounds and music jingles. Creative Commons Zero (CC0).\nSource: https://kenney.nl/assets\n\n[color=#3ef4f2][b]RAJDHANI — INDIAN TYPE FOUNDRY[/b][/color]\nUI typeface. SIL Open Font License 1.1. Font license included with the game.\nSource: https://github.com/google/fonts/tree/main/ofl/rajdhani\n\n[color=#3ef4f2][b]GODOT ENGINE[/b][/color]\nCopyright (c) 2014-present Godot Engine contributors. Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur. MIT license.\nEngine license and third-party notices: https://godotengine.org/license/\n\n[color=#91a8c6]Original asset licenses are preserved in assets/vendor/. Character frames are cropped and scaled; environment tiles are composed and tinted for this game.[/color]"
	credits.text += "\n\n[color=#3ef4f2][b]WARDEN MECH — LUIS ZUNO / ANSIMUZ[/b][/color]\nMech Unit and Explosion, Sideview Sci-Fi Patreon Collection. CC0 / public domain.\nMirrored, scaled and animated with overdrive lighting for Breakline.\nhttps://opengameart.org/content/sideview-sci-fi-patreon-collection"
	credits.text += "\n\n[color=#3ef4f2][b]WARPED PORTRAITS — LUIS ZUNO / ANSIMUZ[/b][/color]\nRadio portraits for Dispatch and Switch. Public domain.\nhttps://ansimuz.itch.io/warped-character-portraits"
	panel.add_child(credits)
	button_at(panel, "BACK TO SETTINGS", Vector2(14, 535), Vector2(250, 44), go_back, true)

func run_screen(panel: Control) -> void:
	var title := "CATCH YOUR BREATH."
	var detail := "%s fires. %s reloads. Jump low attacks and slide under high fire." % [game.controls.caption("fire"), game.controls.caption("reload")] if game.combat_mode else "Resume when you’re ready."
	if game.state == "dead":
		title = game.message.split("|")[0]
		detail = game.message.split("|")[1]
	label_at(panel, title, Vector2(36, 86), 48)
	paragraph_at(panel, detail, Vector2(40, 158), 1000, 20, Color("e4eeff"))
	rule_at(panel, Vector2(620, 219), 430, game.progress.color())
	label_at(panel, "THIS RUN  /  " + ("COMBAT" if game.combat_mode else game.mode_name()), Vector2(620, 234), 17, Color("91a8c6"))
	label_at(panel, "%d" % int(game.progress.score), Vector2(620, 265), 52, game.progress.color())
	label_at(panel, "STYLE POINTS", Vector2(620, 326), 15, Color("91a8c6"))
	label_at(panel, "%d m   /   %d MOVE BEST FLOW" % [int(game.x / 10), game.progress.best_combo], Vector2(620, 365), 23)
	var stats := "DRONES DOWN  %d\nARMOR  %d / 3\nHIGH ROUTES  %d" % [game.gunplay.kills, game.gunplay.health, game.routes_taken] if game.combat_mode else "HIGH ROUTES  %d\nSHOTS DODGED  %d\nPHASED OBSTACLES  %d" % [game.routes_taken, game.shots_dodged, game.phased_obstacles]
	label_at(panel, stats.replace("\n", "   /   "), Vector2(620, 398), 13, Color("91a8c6"))
	label_at(panel, "SIGNALS %d  /  TRAILS %d  /  STREAK %d" % [game.signals.collected, game.signals.completed, game.signals.streak], Vector2(620, 420), 13, Color("ffbe51"))
	var last_break := label_at(panel, "LAST BREAK  /  " + (game.last_break_reason if not game.last_break_reason.is_empty() else "No broken Flow"), Vector2(620, 447), 14, Color("91a8c6"))
	last_break.clip_text = true
	last_break.size.x = 430
	last_break.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	last_break.tooltip_text = game.last_break_reason
	label_at(panel, "BEST CLEAN  /  %d m   NEXT GOAL  /  %d m" % [int(game.best_clean_distance / 10), game.next_milestone()], Vector2(620, 481), 15, Color("91a8c6"))
	label_at(panel, "ROUTE SEED  /  %d" % game.course_seed, Vector2(620, 508), 15, Color("3ef4f2"))
	paragraph_at(panel, "BUILD  /  " + game.director.build_text(), Vector2(620, 534), 430, 15)
	if game.state == "paused":
		button_at(panel, "RESUME", Vector2(14, 229), Vector2(440, 58), game.resume_run, true)
	else:
		button_at(panel, "RUN AGAIN", Vector2(14, 229), Vector2(440, 58), game.restart_run, true)
	if game.state == "paused":
		button_at(panel, "NEW ATTEMPT", Vector2(14, 298), Vector2(440, 52), game.restart_run)
	else:
		button_at(panel, "DIFFICULTY", Vector2(14, 298), Vector2(440, 52), func(): game.state = "difficulty_select"; refresh())
	button_at(panel, "RETRY THIS ROUTE", Vector2(14, 358), Vector2(440, 48), game.retry_route)
	button_at(panel, "MAIN MENU", Vector2(14, 415), Vector2(440, 48), game.show_menu)
	rule_at(panel, Vector2(40, 472), 414)

func upgrade_screen(panel: Control) -> void:
	label_at(panel, "BUILD YOUR NEXT DISTRICT", Vector2(36, 78), 42)
	label_at(panel, game.director.district_name() + "  /  CHOOSE ONE TEMPORARY UPGRADE", Vector2(40, 143), 20, Color("3ef4f2"))
	paragraph_at(panel, "The run is frozen. Pick a tool for the road ahead. Your build resets each new run.", Vector2(40, 184), 1000, 20)
	for index in game.director.offers.size():
		var id: String = game.director.offers[index]
		var pos := Vector2(40 + index * 535, 272)
		rule_at(panel, pos + Vector2(0, -24), 470, game.progress.color())
		button_at(panel, game.director.upgrade_name(id).to_upper(), pos - Vector2(26, 0), Vector2(495, 64), func(): game.director.choose_upgrade(id), index == 0)
		paragraph_at(panel, game.director.upgrade_description(id), pos + Vector2(0, 83), 465, 23, Color("e4eeff"))
	paragraph_at(panel, "CURRENT BUILD  /  " + game.director.build_text(), Vector2(40, 470), 1000, 18)

func practice_select_screen(panel: Control) -> void:
	label_at(panel, "FIND YOUR TIMING", Vector2(36, 69), 48)
	label_at(panel, "Three clean repetitions. Real movement. No pursuit or ranked progress.", Vector2(40, 136), 20, Color("91a8c6"))
	var ids := ["jump", "slide", "upper", "billboard", "panel", "crane"]
	for index in ids.size():
		var id: String = ids[index]
		var pos := Vector2(40 + (index % 3) * 340, 190 + floori(index / 3.0) * 143)
		rule_at(panel, pos - Vector2(0, 15), 300, Color("3ef4f2"))
		label_at(panel, game.practice.NAMES[id], pos, 25)
		paragraph_at(panel, game.practice.HINTS[id], pos + Vector2(0, 35), 290, 17)
		button_at(panel, "START DRILL", pos + Vector2(-26, 77), Vector2(320, 36), game.start_practice.bind(id), index == 0)
	rule_at(panel, Vector2(40, 461), 980, Color("ffbe51"))
	label_at(panel, game.practice.NAMES.grapple, Vector2(40, 476), 25, Color("ffbe51"))
	paragraph_at(panel, game.practice.HINTS.grapple, Vector2(260, 474), 440, 18)
	button_at(panel, "START DRILL", Vector2(694, 472), Vector2(320, 42), game.start_practice.bind("grapple"))
	button_at(panel, "BACK", Vector2(14, 535), Vector2(170, 44), game.show_menu)

func radio_debrief(panel: Control, pos: Vector2) -> void:
	if not game.radio.debrief: return
	var portrait := TextureRect.new()
	portrait.texture = game.radio.portrait
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.position = pos
	portrait.size = Vector2(68, 68)
	panel.add_child(portrait)
	label_at(panel, game.radio.speaker, pos + Vector2(82, 0), 16, game.radio.accent)
	paragraph_at(panel, game.radio.message, pos + Vector2(82, 24), 335, 19, Color("e4eeff"))

func opening_result_screen(panel: Control) -> void:
	var result: bool = game.state == "practice_result"
	var success: bool = game.practice.success
	label_at(panel, game.message.split("|")[0] if result else "DELIVERY PAUSED", Vector2(36, 80), 48)
	paragraph_at(panel, game.message.split("|")[1] if result else game.practice.hint(), Vector2(40, 158), 990, 22)
	label_at(panel, "%d / 4 SKILLS COMPLETE" % game.practice.completed, Vector2(620, 250), 27, Color("3ef4f2"))
	paragraph_at(panel, "Jump the gap. Slide the beam. Run the wall. Phase the scanner.", Vector2(620, 300), 410, 20)
	if not result: button_at(panel, "RESUME DELIVERY", Vector2(14, 240), Vector2(440, 58), game.resume_run, true)
	if success:
		radio_debrief(panel, Vector2(620, 352))
		button_at(panel, "START A RUN", Vector2(14, 240), Vector2(440, 58), game.start_run.bind(game.practice.previous_difficulty), true)
	button_at(panel, "REPLAY DELIVERY" if success else "RETRY DELIVERY", Vector2(14, 310 if not result or success else 240), Vector2(440, 58), game.restart_run, result and not success)
	button_at(panel, "MAIN MENU", Vector2(14, 395), Vector2(440, 52), game.show_menu)

func contract_select_screen(panel: Control) -> void:
	var modes = game.challenge_modes
	label_at(panel, "%s CONTRACTS" % modes.OPERATIONS[modes.contract_operation], Vector2(36, 69), 47)
	paragraph_at(panel, "Choose one optional restriction for the full operation. Each first completion earns one credit toward Trail colors.", Vector2(40, 136), 1050, 20)
	for index in modes.CONTRACTS.keys().size():
		var id: String = modes.CONTRACTS.keys()[index]
		var item: Dictionary = modes.CONTRACTS[id]
		var pos := Vector2(40 + index * 345, 240)
		rule_at(panel, pos - Vector2(0, 24), 302, Color("ffbe51"))
		label_at(panel, item.name, pos, 29)
		paragraph_at(panel, modes.contract_rule(id), pos + Vector2(0, 48), 295, 20)
		label_at(panel, "REWARD CLAIMED" if modes.contract_claimed(id) else "REWARD / +1 STYLE CREDIT", pos + Vector2(0, 111), 16, Color("ffbe51"))
		button_at(panel, "ACCEPT CONTRACT", pos + Vector2(-26, 154), Vector2(305, 56), modes.accept_contract.bind(id), index == 0)
	button_at(panel, "OPERATION MAP", Vector2(14, 535), Vector2(285, 43), game.show_operation_menu)

func daily_screen(panel: Control) -> void:
	var modes = game.challenge_modes
	var result: bool = game.state == "daily_result"
	var paused: bool = game.state == "paused"
	var date: String = modes.daily_date if result or paused else modes.today()
	var heading: String = game.message.get_slice("|", 0) if result else ("DAILY PAUSED" if paused else "DAILY CHALLENGE")
	label_at(panel, heading, Vector2(36, 69), 48)
	label_at(panel, "%s UTC  /  SEED %d" % [date, modes.daily_seed(date)], Vector2(40, 137), 21, Color("72caff"))
	paragraph_at(panel, game.message.get_slice("|", 1) if result and modes.daily_medal == 0 else "Reach extraction at 900 m. Chain clean moves and collect signals for a higher medal.", Vector2(40, 174), 1030, 20)
	if result:
		label_at(panel, "%d PTS  /  %s" % [int(game.progress.score), modes.MEDALS[modes.daily_medal] if modes.daily_medal else "NO MEDAL"], Vector2(40, 247), 27, Color("ffbe51"))
	else:
		label_at(panel, "BRONZE  Finish   /   SILVER  %d   /   GOLD  %d" % [modes.SILVER_SCORE, modes.GOLD_SCORE], Vector2(40, 247), 21, Color("ffbe51"))
	var record: Dictionary = modes.record_for(date)
	var best_time: float = record.get("best_time", 0.0)
	label_at(panel, "TIME %.2f s / PB %s" % [game.clock if result or paused else 0.0, "%.2f s" % best_time if best_time > 0 else "--"], Vector2(40, 329), 19, Color("72caff"))
	var shown_splits: Array = modes.splits if result or paused else record.get("splits", [])
	for index in shown_splits.size():
		var delta := ""
		if (result or paused) and modes.reference_splits.size() > index:
			delta = " / %+.2f s" % (float(shown_splits[index]) - float(modes.reference_splits[index]))
		label_at(panel, "%d m / %.2f s%s" % [(index + 1) * 300, shown_splits[index], delta], Vector2(620, 508 + index * 26), 18, Color("72caff"))
	label_at(panel, "BEST  /  %d PTS  /  %d m" % [record.score, int(record.distance)], Vector2(40, 296), 20, Color("72caff"))
	var start_title: String = "RETRY SAME DATE" if result else ("RESUME DAILY" if paused else "RUN TODAY’S COURSE")
	var start_action: Callable = game.restart_run if result else (game.resume_run if paused else modes.start_daily.bind(date))
	button_at(panel, start_title, Vector2(14, 358), Vector2(450, 61), start_action, true)
	if result or paused: button_at(panel, "DAILY BRIEFING", Vector2(14, 438), Vector2(450, 48), modes.open_daily)
	button_at(panel, "MAIN MENU", Vector2(14, 535), Vector2(245, 42), game.show_menu)
	label_at(panel, "RECENT MEDALS", Vector2(620, 248), 23, Color("ffbe51"))
	rule_at(panel, Vector2(620, 280), 420)
	var entries: Array = game.progress.daily_history.keys()
	entries.sort()
	entries.reverse()
	var row := 0
	for day in entries:
		var entry: Dictionary = modes.record_for(day)
		if int(entry.medal) == 0: continue
		var medal_score: int = modes.medal_score(entry)
		var points := "    %d PTS" % medal_score if medal_score > 0 else ""
		label_at(panel, "%s    %s%s" % [day, modes.MEDALS[entry.medal], points], Vector2(620, 299 + row * 31), 19)
		row += 1
		if row == 6: break
	if row == 0: label_at(panel, "Finish a daily route to earn your first medal.", Vector2(620, 299), 18, Color("91a8c6"))

func practice_run_screen(panel: Control) -> void:
	var result: bool = game.state == "practice_result"
	label_at(panel, game.message.split("|")[0] if result else "PRACTICE PAUSED.", Vector2(36, 80), 48)
	paragraph_at(panel, game.message.split("|")[1] if result else game.practice.hint(), Vector2(40, 158), 1000, 21)
	label_at(panel, game.practice.title(), Vector2(620, 255), 28, Color("3ef4f2"))
	label_at(panel, "%d / 3 CLEAN REPETITIONS" % game.practice.completed, Vector2(620, 310), 24)
	paragraph_at(panel, "Practice stays separate from your records, challenges and mastery unlocks.", Vector2(620, 365), 430, 20)
	if not result: button_at(panel, "RESUME", Vector2(14, 240), Vector2(440, 58), game.resume_run, true)
	button_at(panel, "RETRY DRILL", Vector2(14, 310 if not result else 240), Vector2(440, 58), game.restart_run, result)
	button_at(panel, "CHOOSE DRILL", Vector2(14, 380), Vector2(440, 52), game.show_practice_menu)
	button_at(panel, "MAIN MENU", Vector2(14, 445), Vector2(440, 52), game.show_menu)

func medal_text() -> String:
	var medals: Dictionary = game.progress.operation.medals
	var names: PackedStringArray = []
	for id in ["bronze", "silver", "gold"]:
		if medals.get(id, false): names.append(id.to_upper())
	return " / ".join(names) if not names.is_empty() else "NO MEDALS YET"

func operation_map_screen(panel: Control) -> void:
	label_at(panel, "OPERATIONS", Vector2(36, 60), 48)
	label_at(panel, "BLACKOUT", Vector2(40, 129), 22, Color("91a8c6"))
	var names := ["SIGNAL WARD", "THE FOUNDRY", "SKYBRIDGE", "THE WARDEN"]
	var details := ["LINK 3 UPLINKS", "DESTROY 3 POWER UNITS", "COLLECT 2 BRIDGE KEYS\nDESTROY 2 SENTRIES", "DEFEAT THE WARDEN"]
	for index in 4:
		var pos := Vector2(40 + index * 260, 191)
		var unlocked: bool = index <= int(game.progress.operation.unlocked) and (index == 0 or game.progress.operation.checkpoints.has(str(index)))
		rule_at(panel, pos - Vector2(0, 20), 230, Color("72caff") if unlocked else Color("344355"))
		label_at(panel, "%02d / %s" % [index + 1, names[index]], pos, 23, Color("e4eeff") if unlocked else Color("627084"))
		label_at(panel, details[index], pos + Vector2(0, 48), 17, Color("91a8c6"))
		var title := "BEGIN OPERATION" if index == 0 else ("FIGHT WARDEN" if index == 3 else "REPLAY DISTRICT")
		var action := button_at(panel, title if unlocked else "LOCKED", pos + Vector2(-26, 136), Vector2(250, 43), game.start_operation.bind(index), index == 0)
		action.add_theme_font_size_override("font_size", 18)
		action.disabled = not unlocked
	var medals := label_at(panel, medal_text(), Vector2(40, 381), 17, Color("ffbe51"))
	medals.mouse_filter = Control.MOUSE_FILTER_PASS
	medals.tooltip_text = "Bronze: defeat the Warden. Silver: full run with up to 3 hits. Gold: full run without taking a hit. Silver and Gold require no retries."
	var best_time: float = game.progress.operation.best_time
	if best_time > 0: label_at(panel, "BEST FULL CLEAR / %.1f s" % best_time, Vector2(810, 381), 18, Color("72caff"))
	var modes = game.get("challenge_modes")
	if modes != null:
		button_at(panel, "BLACKOUT CONTRACTS", Vector2(502, 379), Vector2(250, 32), modes.open_contracts.bind(0, "blackout"))
	rule_at(panel, Vector2(40, 428), 1010, Color("a86b5c"))
	label_at(panel, "FREIGHTLINE RUSH", Vector2(40, 440), 30, Color("ffbe51"))
	label_at(panel, "DROP CARGO TO BRIDGE THE COUPLER\nDESTROY THE ENGINE", Vector2(40, 480), 17, Color("91a8c6"))
	var freight_best: float = game.progress.freightline.best_time
	if freight_best > 0: label_at(panel, "BEST CLEAR / %.1f s" % freight_best, Vector2(40, 530), 17, Color("72caff"))
	button_at(panel, "BEGIN FREIGHTLINE", Vector2(620, 459), Vector2(400, 48), game.start_operation.bind(0, "freightline"))
	if modes != null:
		button_at(panel, "FREIGHTLINE CONTRACTS", Vector2(620, 518), Vector2(245, 35), modes.open_contracts.bind(0, "freightline"))
	button_at(panel, "BACK", Vector2(14, 569), Vector2(170, 42), game.show_menu)

func operation_run_screen(panel: Control) -> void:
	var is_break: bool = game.state == "operation_break"
	var paused: bool = game.state == "paused"
	label_at(panel, "OPERATION PAUSED" if paused else game.campaign.result_title, Vector2(36, 69), 42)
	paragraph_at(panel, game.campaign.objective_text() if paused else game.campaign.result_detail, Vector2(40, 139), 1000, 20)
	if is_break:
		for index in game.campaign.offers.size():
			var id: String = game.campaign.offers[index]
			var pos := Vector2(40 + index * 535, 257)
			rule_at(panel, pos - Vector2(0, 20), 470, Color("72caff"))
			button_at(panel, game.director.upgrade_name(id), pos - Vector2(26, 0), Vector2(490, 64), func(): game.campaign.choose_upgrade(id), index == 0)
			paragraph_at(panel, game.director.upgrade_description(id), pos + Vector2(0, 85), 460, 21)
		paragraph_at(panel, "CHECKPOINT SAVED / " + game.director.build_text(), Vector2(40, 456), 1000, 18)
		button_at(panel, "OPERATION MAP", Vector2(14, 535), Vector2(300, 42), game.show_operation_menu)
		return
	label_at(panel, "STAGE %d / %s" % [game.campaign.stage + 1, game.campaign.stage_name()], Vector2(620, 235), 24, Color("72caff"))
	label_at(panel, "%.1f s  /  %d HITS  /  %d RETRIES" % [game.campaign.total_time, game.campaign.damage_events, game.campaign.retries], Vector2(620, 290), 21)
	label_at(panel, "%d STYLE POINTS" % int(game.progress.score), Vector2(620, 332), 24)
	paragraph_at(panel, "BUILD / " + game.director.build_text(), Vector2(620, 385), 430, 18)
	if game.campaign.operation_id == "blackout":
		label_at(panel, medal_text(), Vector2(620, 472), 18, Color("ffbe51"))
		paragraph_at(panel, "WARDEN BLUE unlocked. Equip it in Challenges + Style." if game.progress.is_style_unlocked(8) else "Defeat the Warden to unlock WARDEN BLUE in Challenges + Style.", Vector2(620, 510), 430, 17)
	elif game.campaign.victory_recorded:
		radio_debrief(panel, Vector2(620, 436))
	var modes = game.get("challenge_modes")
	if modes != null:
		var status: String = modes.contract_status()
		if not status.is_empty(): paragraph_at(panel, status, Vector2(620, 557), 430, 16, Color("72caff"))
	if paused: button_at(panel, "RESUME", Vector2(14, 235), Vector2(440, 58), game.resume_run, true)
	button_at(panel, "RETRY CHECKPOINT", Vector2(14, 305 if paused else 235), Vector2(440, 58), game.campaign.retry, not paused)
	button_at(panel, "OPERATION MAP", Vector2(14, 380), Vector2(440, 52), game.show_operation_menu)
	button_at(panel, "MAIN MENU", Vector2(14, 445), Vector2(440, 52), game.show_menu)

func focus_id(button: Button) -> String:
	return button.get_meta("focus_id", button.text.split(":")[0].split(" / ")[0].strip_edges())

func refresh() -> void:
	# Keep the active setting/style focused when its label changes after a toggle.
	var focused_action := ""
	if rendered_state == game.state:
		for button in navigation:
			if is_instance_valid(button) and button.has_focus():
				focused_action = focus_id(button)
	rendered_state = game.state
	if is_instance_valid(screen):
		remove_child(screen)
		screen.queue_free()
		screen = null
	first_button = null
	navigation.clear()
	volume_sliders.clear()
	hero_view = null
	if game.state in STATE.ACTIVE: return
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
	elif game.state == "contract_select":
		contract_select_screen(panel)
	elif game.state in ["daily_briefing", "daily_result"] or (game.challenge_modes.daily_active and game.state == "paused"):
		daily_screen(panel)
	elif game.state == "operation_map":
		operation_map_screen(panel)
	elif game.campaign.active and game.state in ["operation_break", "operation_result", "paused"]:
		operation_run_screen(panel)
	elif game.state == "practice_select":
		practice_select_screen(panel)
	elif game.practice.active and game.state in ["paused", "practice_result"]:
		if game.practice.is_opening(): opening_result_screen(panel)
		else: practice_run_screen(panel)
	elif game.state == "difficulty_select":
		difficulty_screen(panel)
	elif game.state == "settings":
		settings_screen(panel)
	elif game.state == "controls":
		controls_screen(panel)
	elif game.state == "accessibility":
		accessibility_screen(panel)
	elif game.state == "profile":
		profile_screen(panel)
	elif game.state == "credits":
		credits_screen(panel)
	elif game.state == "upgrade_select":
		upgrade_screen(panel)
	else:
		run_screen(panel)
	if game.state in ["paused", "dead"] and not game.practice.active and not game.campaign.active and not game.challenge_modes.daily_active:
		button_at(panel, "CHALLENGES + STYLE", Vector2(14, 477), Vector2(460, 42), open_profile)
	if game.state not in ["menu", "settings", "credits", "controls", "accessibility", "upgrade_select", "operation_break"]:
		var settings_x := 200 if game.state == "profile" else (14 if game.state in ["paused", "dead"] else 870)
		button_at(panel, "SETTINGS", Vector2(settings_x, 535), Vector2(170, 35), open_settings)
	link_navigation()
	if not focused_action.is_empty():
		for button in navigation:
			if not button.disabled and focus_id(button) == focused_action:
				first_button = button
				break
	if first_button: first_button.grab_focus()
	if game.motion_enabled:
		panel.pivot_offset = panel.size * 0.5
		panel.scale = Vector2(0.96, 0.96)
		panel.position.y += 18
		panel.modulate.a = 0
		var entrance := panel.create_tween().set_parallel()
		entrance.tween_property(panel, "scale", Vector2.ONE, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		entrance.tween_property(panel, "position:y", 50.0, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		entrance.tween_property(panel, "modulate:a", 1.0, 0.2)
