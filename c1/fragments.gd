extends RefCounted
## H.E.X.A in small pieces: plates that tumble, alone or as one wave.
## Drawn by c1/art/source/blackout.py, fragments(): twelve frames to a row.

const SHEET := preload("res://c1/assets/districts/blackout/fragments.png")
const CELL := Vector2(44, 44)
const FRAMES := 12
const TUMBLERS := 4
## The wave: how many plates are in it, how far back it reaches, how fast they roll to the front.
const POUR := 150
const POUR_LONG := 620.0
const POUR_SPEED := 120.0

static func _draw(canvas: CanvasItem, row: int, phase: float, area: Rect2, tint: Color) -> void:
	canvas.draw_texture_rect_region(SHEET, area, Rect2(Vector2(posmod(floori(phase * FRAMES), FRAMES), row) * CELL, CELL), tint)

## at: the middle of it. phase: 1 is once over.
static func tumble(canvas: CanvasItem, at: Vector2, kind: int, phase: float, tint: Color = Color.WHITE, size: float = 1.0) -> void:
	_draw(canvas, posmod(kind, TUMBLERS), phase, Rect2((at - CELL * size / 2).round(), CELL * size), tint)

## A plate in something bigger: face to the front, only just not still.
static func hold(canvas: CanvasItem, at: Vector2, kind: int, sway: float, tint: Color = Color.WHITE, size: float = 1.0) -> void:
	_draw(canvas, posmod(kind, TUMBLERS), sway / 12, Rect2((at - CELL * size / 2).round(), CELL * size), tint)

## All of them as one wave that rolls to the right behind front_x: low at the front, higher the further
## back, with crests running forward through it. falls: how long ago the ground opened under its front.
static func pour(canvas: CanvasItem, front_x: float, floor_y: float, clock: float, slope: float, cap: float, falls: float = -1.0) -> void:
	for i in range(POUR - 1, -1, -1):
		var level := i / float(POUR)
		var back := fposmod(i * 0.618034 * POUR_LONG - clock * POUR_SPEED, POUR_LONG)
		if front_x - back < -40: continue
		var crest := 0.85 + 0.22 * sin(clock * 5 + back * 0.026)
		var pos := Vector2(front_x - back, floor_y - 13 - level * minf(cap, 14 + back * slope) * crest)
		var late := falls - back / POUR_LONG * 2.2
		if falls >= 0 and late > 0: pos.y += 340 * late * late
		if pos.y > floor_y + 4: continue
		# Neighbours are nearly in step, so it reads as one thing. What is deep inside is darker.
		var shade := Color.WHITE.lerp(Color("6f6796"), 0.0 if i % 3 else 0.7)
		tumble(canvas, pos, i, clock * 1.5 + back * 0.006 + level * 0.4, shade, clampf(back / 26, 0.25, 1.0))
