extends Button
## Text-first menu action. The hit area stays generous; only the active
## slash and underline are drawn, leaving the city visible around the type.

var primary := false

func _ready() -> void:
	for signal_name in ["mouse_entered", "mouse_exited", "focus_entered", "focus_exited", "button_down", "button_up"]:
		connect(signal_name, queue_redraw)

func _draw() -> void:
	var active := not disabled and (has_focus() or is_hovered())
	var ink := Color("3ef4f2") if active else Color("526579")
	if disabled: ink = Color("364052")
	if active:
		draw_line(Vector2(3, size.y * 0.68), Vector2(13, size.y * 0.3), ink, 3, true)
		draw_line(Vector2(25, size.y - 3), Vector2(size.x - 12, size.y - 3), Color(ink, 0.65), 1, true)
		draw_line(Vector2(size.x - 18, size.y - 3), Vector2(size.x - 10, size.y - 11), ink, 1, true)
	elif primary:
		draw_line(Vector2(25, size.y - 3), Vector2(82, size.y - 3), Color(ink, 0.65), 1, true)
