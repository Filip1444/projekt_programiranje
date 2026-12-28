extends Control
## The window's own title bar, in square pixels like everything else.
## In fullscreen it only comes out when the mouse touches the top of the screen.

signal minimized
signal switched
signal closed

const PIXELS := preload("res://global/ui/pixel_text.gd")
const TALL := 30
const WIDE := 44
const NIGHT := Color("080b18")
const EDGE := Color("28344e")
const LIGHT := Color("3ef4f2")
const PALE := Color("91a8c6")
const STOP := Color("ff4f78")
## Pictures of the buttons, ten squares wide.
const SIGNS := {
	"minimize": ["", "", "", "", "", "", "", "", "XXXXXXXXXX", ""],
	"window": ["", "  XXXXXXXX", "  X      X", "XXXXXXXX X", "X      X X", "X      X X", "X      XXX", "X      X", "XXXXXXXX", ""],
	"fill": ["XXXX  XXXX", "X        X", "X        X", "", "", "", "", "X        X", "X        X", "XXXX  XXXX"],
	"close": ["XX      XX", " XX    XX ", "  XX  XX  ", "   XXXX   ", "    XX    ", "    XX    ", "   XXXX   ", "  XX  XX  ", " XX    XX ", "XX      XX"]}
## Around a window, not laid over a full screen.
var framed := true
var over := -1
var down := -1
var held := false

func _init() -> void:
	texture_filter = TEXTURE_FILTER_NEAREST
	mouse_exited.connect(func() -> void: over = -1; queue_redraw())

## Whole steps only, so the squares stay square. Larger on screens with small pixels.
func unit() -> int: return 1 if DisplayServer.get_name() == "headless" else maxi(1, roundi(DisplayServer.screen_get_dpi() / 96.0))
func tall() -> float: return TALL * unit()

func button_rect(index: int) -> Rect2: return Rect2(size.x - (3 - index) * WIDE * unit(), 0, WIDE * unit(), size.y)

func _button_under(at: Vector2) -> int:
	for index in 3:
		if button_rect(index).has_point(at): return index
	return -1

## Lets go of whatever was being pressed.
func release() -> void:
	over = -1
	down = -1
	held = false
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var now := _button_under(event.position)
		if now != over: queue_redraw()
		over = now
		if held and framed:
			held = false
			get_window().start_drag()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var hit := _button_under(event.position)
		if event.pressed:
			down = hit
			held = hit < 0
			if hit < 0 and event.double_click:
				held = false
				switched.emit()
		else:
			held = false
			if hit >= 0 and hit == down: [minimized, switched, closed][hit].emit()
			down = -1
		queue_redraw()
	accept_event()

func _draw() -> void:
	var one := unit()
	draw_rect(Rect2(Vector2.ZERO, size), NIGHT)
	# The broken line, along the bottom and as the mark in front of the name.
	draw_rect(Rect2(0, size.y - one, size.x, one), EDGE)
	draw_rect(Rect2(0, size.y - one, 96 * one, one), LIGHT)
	draw_rect(Rect2(108 * one, size.y - one, 30 * one, one), LIGHT)
	for row in 14:
		if row in [6, 7]: continue
		var lean := (13 - row) / 2 + (3 if row < 6 else 0)
		draw_rect(Rect2((12 + lean) * one, (8 + row) * one, 3 * one, one), LIGHT)
	PIXELS.draw(self, Vector2(32, 22) * one, "BREAKLINE", 20 * one, Color("e4eeff"), NIGHT, 0, 0, 0)
	for index in 3:
		var rect := button_rect(index)
		var on := index == over
		if on: draw_rect(Rect2(rect.position, rect.size - Vector2(0, one)), STOP if index == 2 else Color("1a2440"))
		var picture: Array = SIGNS[["minimize", "fill" if framed else "window", "close"][index]]
		var corner := (rect.position + (rect.size - Vector2(10, 10) * one) / 2).floor()
		for row in picture.size():
			for column in picture[row].length():
				if picture[row][column] == "X": draw_rect(Rect2(corner + Vector2(column, row) * one, Vector2(one, one)), (Color.WHITE if index == 2 else LIGHT) if on else PALE)
