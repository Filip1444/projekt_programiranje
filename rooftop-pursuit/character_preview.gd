extends Node2D

var game: Node2D
var character_id := "original"
var animation_time := 0.0

func _process(dt: float) -> void:
	if game == null: return
	if game.motion_enabled: animation_time += dt
	queue_redraw()

func _draw() -> void:
	if game == null: return
	game.art.draw_roster_character(self, Vector2.ZERO, animation_time if game.motion_enabled else 0.0, false, false, false, false, "", false, character_id)
