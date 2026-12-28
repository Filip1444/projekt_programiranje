extends Control
## What the program starts with: the window with its own title bar, the opening, and the game inside it.
## The game itself is main.tscn and knows nothing about any of this. Tests open it without the window.

const GAME := "res://global/app/main.tscn"
const VIEW := Vector2i(1280, 720)
## How wide the strip is that resizes the window.
const GRIP := 6
var game: Node2D
var world := SubViewportContainer.new()
var inside := SubViewport.new()
var opening: Control = preload("res://global/app/opening.gd").new()
var bar: Control = preload("res://global/app/title_bar.gd").new()
var grips: Array[Control] = []
## The size and place the window had before it filled the screen.
var last_window := Rect2i()
var framed := false
## The window was switched before there was a game to remember it.
var early_switch := false
## Unknown until the mouse moves, so the bar stays away from people who play without one.
var mouse_y := INF

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	# The bar is laid out in real pixels. The game has its own 1280 by 720 inside.
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var settings: ConfigFile = preload("res://global/app/save_store.gd").new(null).read()
	opening.moving = settings.get_value("settings", "motion", true) == true
	show_window(settings.get_value("settings", "windowed", false) != true)
	world.stretch = true
	world.texture_filter = TEXTURE_FILTER_NEAREST
	inside.size_2d_override = VIEW
	inside.size_2d_override_stretch = true
	inside.gui_embed_subwindows = true
	inside.gui_disable_input = true
	inside.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	world.add_child(inside)
	add_child(world)
	add_child(opening)
	add_child(bar)
	for edge in [DisplayServer.WINDOW_EDGE_TOP, DisplayServer.WINDOW_EDGE_LEFT, DisplayServer.WINDOW_EDGE_RIGHT, DisplayServer.WINDOW_EDGE_BOTTOM, DisplayServer.WINDOW_EDGE_TOP_LEFT, DisplayServer.WINDOW_EDGE_TOP_RIGHT, DisplayServer.WINDOW_EDGE_BOTTOM_LEFT, DisplayServer.WINDOW_EDGE_BOTTOM_RIGHT]: _add_grip(edge)
	bar.minimized.connect(func() -> void: get_window().mode = Window.MODE_MINIMIZED)
	bar.switched.connect(switch_display)
	bar.closed.connect(close)
	opening.started.connect(start)
	get_viewport().size_changed.connect(arrange)
	arrange()
	ResourceLoader.load_threaded_request(GAME)

func _process(_delta: float) -> void:
	if game == null: _load()
	_keep_out(game != null and game.state == "running")
	if not framed:
		# Out of the way until the mouse goes looking for it, and never during a run.
		var wanted: bool = mouse_y < (bar.size.y * 1.5 if bar.visible else 2.0) and get_window().has_focus() and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE
		if wanted != bar.visible: bar.visible = wanted

## The pointer is hidden during a run. It must not press the bar or take hold of an edge unseen.
func _keep_out(busy: bool) -> void:
	var filter := MOUSE_FILTER_IGNORE if busy else MOUSE_FILTER_STOP
	if bar.mouse_filter == filter: return
	bar.release()
	bar.mouse_filter = filter
	for grip in grips: grip.mouse_filter = filter

func _load() -> void:
	var part := []
	var status := ResourceLoader.load_threaded_get_status(GAME, part)
	if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		opening.loaded = part[0]
		return
	if status != ResourceLoader.THREAD_LOAD_LOADED:
		set_process(false)
		OS.alert("The game could not be loaded. Please unpack it again.", "BREAKLINE")
		get_tree().quit(1)
		return
	game = ResourceLoader.load_threaded_get(GAME).instantiate()
	inside.add_child(game)
	if early_switch:
		game.set_fullscreen(not framed)
		game.save_progress()
	game.display_changed.connect(show_window)
	game.menu.visible = false  # Only its city shows behind the title.
	opening.loaded = 1.0
	opening.play = game.play_sound

## Any key. The menu comes in from under the sheet that takes the title away.
func start(device: String) -> void:
	game.controls.device = device
	game.menu.visible = true
	game.menu.refresh()
	inside.gui_disable_input = false

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion: mouse_y = event.position.y
	# A click beside the picture is still a shot.
	if event is InputEventMouseButton and game != null and game.state == "running" and not world.get_rect().has_point(event.position):
		game._input(event)
		return
	if not inside.gui_disable_input: return
	if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_F11 or event.keycode == KEY_ENTER and event.alt_pressed): switch_display()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode not in [KEY_ALT, KEY_CTRL, KEY_SHIFT, KEY_META]: opening.press("key")
	elif event is InputEventJoypadButton and event.pressed: opening.press("pad")
	else: return
	get_viewport().set_input_as_handled()

# --- Window ----------------------------------------------------------------

func switch_display() -> void:
	if game != null:
		game.toggle_fullscreen()
		return
	early_switch = true
	show_window(framed)

func close() -> void:
	if game != null: game.quit_game()
	else: get_tree().quit()

func show_window(full: bool) -> void:
	framed = not full
	if DisplayServer.get_name() != "headless": _change_window(full)
	if is_node_ready(): arrange()

func _change_window(full: bool) -> void:
	var window := get_window()
	if full:
		if window.mode == Window.MODE_WINDOWED and window.borderless: last_window = Rect2i(window.position, window.size)
		window.mode = Window.MODE_FULLSCREEN
	else:
		var screen := DisplayServer.screen_get_usable_rect(window.current_screen)
		window.mode = Window.MODE_WINDOWED
		window.borderless = true
		window.min_size = Vector2i(640, 360 + int(bar.tall()))
		if not last_window.has_area():
			var room := Vector2i(screen.size.x, screen.size.y - int(bar.tall()))
			var scale_by: float = minf(bar.unit(), minf(room.x / float(VIEW.x), room.y / float(VIEW.y)) * 0.95)
			last_window.size = Vector2i(VIEW * scale_by) + Vector2i(0, int(bar.tall()))
			last_window.position = screen.position + (screen.size - last_window.size) / 2
		window.size = last_window.size
		window.position = last_window.position

## The game keeps its shape in whatever room there is under the bar.
func arrange() -> void:
	var all := get_viewport_rect().size
	bar.framed = framed
	bar.visible = framed
	bar.position = Vector2.ZERO
	bar.size = Vector2(all.x, bar.tall())
	var top: float = bar.tall() if framed else 0.0
	var fit: float = minf(all.x / VIEW.x, (all.y - top) / VIEW.y)
	world.size = (Vector2(VIEW) * fit).round()
	world.position = Vector2(roundf((all.x - world.size.x) / 2), top + roundf((all.y - top - world.size.y) / 2))
	opening.position = world.position
	opening.size = world.size
	var wide: Vector2 = Vector2(GRIP, GRIP) * bar.unit()
	for grip in grips:
		var side: Vector2 = grip.get_meta("side")
		grip.visible = framed and get_window().mode == Window.MODE_WINDOWED
		grip.size = Vector2(wide.x if side.x else all.x, wide.y if side.y else all.y)
		grip.position = Vector2(all.x - wide.x if side.x > 0 else 0.0, all.y - wide.y if side.y > 0 else 0.0)

func _add_grip(edge: DisplayServer.WindowResizeEdge) -> void:
	const SIDES := {
		DisplayServer.WINDOW_EDGE_TOP: [Vector2(0, -1), CURSOR_VSIZE], DisplayServer.WINDOW_EDGE_BOTTOM: [Vector2(0, 1), CURSOR_VSIZE],
		DisplayServer.WINDOW_EDGE_LEFT: [Vector2(-1, 0), CURSOR_HSIZE], DisplayServer.WINDOW_EDGE_RIGHT: [Vector2(1, 0), CURSOR_HSIZE],
		DisplayServer.WINDOW_EDGE_TOP_LEFT: [Vector2(-1, -1), CURSOR_FDIAGSIZE], DisplayServer.WINDOW_EDGE_BOTTOM_RIGHT: [Vector2(1, 1), CURSOR_FDIAGSIZE],
		DisplayServer.WINDOW_EDGE_TOP_RIGHT: [Vector2(1, -1), CURSOR_BDIAGSIZE], DisplayServer.WINDOW_EDGE_BOTTOM_LEFT: [Vector2(-1, 1), CURSOR_BDIAGSIZE]}
	var grip := Control.new()
	grip.set_meta("side", SIDES[edge][0])
	grip.mouse_default_cursor_shape = SIDES[edge][1]
	grip.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT: get_window().start_resize(edge))
	add_child(grip)
	grips.append(grip)
