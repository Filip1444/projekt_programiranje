extends RefCounted
## Smoke drifting in the drop between the roofs. Drawn behind the runner, only
## inside the gaps. The deeper bank moves slower, so the drop looks deep.

const SMOKE := preload("res://global/assets/effects/smoke.png")
const BANK := Vector2(256, 100)
const SCALE := 2.0
## Row, parallax, drift in pixels per second, top below the roof line, strength.
const BANKS := [[0, 0.45, 14.0, 8.0, 0.55], [1, 0.7, -21.0, 36.0, 0.7], [2, 1.0, 33.0, 74.0, 0.85]]

var game: Node2D

func _init(owner_game: Node2D) -> void: game = owner_game

func draw(gaps: Array, camera: float, tint: Color) -> void:
	for gap in gaps:
		var left := maxf(-4, gap.x - camera)
		var right := minf(1284, gap.y - camera)
		if right > left: _fill(left, right, camera, tint)

func _fill(left: float, right: float, camera: float, tint: Color) -> void:
	var time: float = game.clock if game.motion_enabled else 0.0
	var wide := BANK.x * SCALE
	for bank in BANKS:
		var top: float = game.FLOOR + bank[3] + roundf(sin(time * 0.7 + bank[0] * 2.1) * 5)
		var tall := minf(BANK.y * SCALE, 720 - top)
		var shift := roundf(camera * bank[1] + time * bank[2])
		var tile := floorf((left + shift) / wide) * wide - shift
		var color := tint.darkened(0.42 - 0.17 * bank[0])
		color.a = bank[4]
		while tile < right:
			var a := maxf(left, tile)
			var b := minf(right, tile + wide)
			game.draw_texture_rect_region(SMOKE, Rect2(a, top, b - a, tall), Rect2((a - tile) / SCALE, bank[0] * BANK.y, (b - a) / SCALE, tall / SCALE), color)
			tile += wide
