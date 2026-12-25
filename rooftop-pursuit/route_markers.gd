extends RefCounted
## World-space cues drawn on the surfaces they describe.

const INK := Color("0a1021")
const PINK := Color("ff77b6")
const AMBER := Color("ffbe51")
var game: Node2D

func _init(owner_game: Node2D) -> void:
	game = owner_game

func chevron(at: Vector2, direction: Vector2, color: Color) -> void:
	var side := direction.orthogonal() * 8
	var back := at - direction * 7
	var stroke := PackedVector2Array([back + side, at, back - side])
	game.draw_polyline(stroke, INK, 6)
	game.draw_polyline(stroke, Color.WHITE if game.controls.contrast else color, 3)

func climb(at: Vector2) -> void:
	for i in 2:
		chevron(at - Vector2(0, i * 12), Vector2.UP, PINK)

func target(at: Vector2) -> void:
	var tint := Color.WHITE if game.controls.contrast else AMBER
	game.draw_circle(at, 11, INK)
	game.draw_arc(at, 9, 0, TAU, 12, tint, 2)
	game.draw_circle(at, 3, tint)
	for direction in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		game.draw_line(at + direction * 7, at + direction * 14, tint, 2)

func pips(at: Vector2, value: int, maximum: int, tint: Color) -> void:
	game.draw_rect(Rect2(at - Vector2(maximum * 6 + 2, 2), Vector2(maximum * 12 + 2, 8)), INK)
	for i in maximum:
		game.draw_rect(Rect2(at.x - maximum * 6 + i * 12, at.y, 10, 4), tint if i < value else Color("374563"))

## Something still past the right edge: a small box that fills as it comes near.
## Returns the box, for a picture of the thing itself.
func beyond(y: float, near: float, tint: Color) -> Rect2:
	var box := Rect2(1182, y - 28, 84, 86)
	game.draw_rect(box, Color(INK, 0.9))
	game.draw_rect(box, tint, false, 2)
	game.draw_rect(Rect2(box.position + Vector2(0, 81), Vector2(84 * clampf(near, 0, 1), 4)), tint)
	return box

func finish(px: float, tint: Color, checkered: bool) -> void:
	var y: float = game.FLOOR - 122
	game.draw_line(Vector2(px, y), Vector2(px, game.FLOOR), tint, 3)
	if checkered:
		for row in 3:
			for col in 5:
				game.draw_rect(Rect2(px + 2 + col * 7, y + row * 7, 7, 7), tint if (row + col) % 2 == 0 else INK)
	else:
		game.draw_colored_polygon(PackedVector2Array([Vector2(px, y), Vector2(px + 26, y + 9), Vector2(px, y + 18)]), tint)
