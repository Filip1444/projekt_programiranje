extends RefCounted
## H.E.X.A in small pieces: plates that tumble, alone or as one wave.
## Drawn by DEBUG/art/c1/source/blackout.py, fragments(): twelve frames to a row.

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

## Where one plate of the wave is. steep: how high it stands right behind its front, when something holds it there.
static func poured(i: int, front_x: float, floor_y: float, clock: float, slope: float, cap: float, steep: float = 0.0) -> Vector2:
	var back := fposmod(i * 0.618034 * POUR_LONG - clock * POUR_SPEED, POUR_LONG)
	var crest := 0.85 + 0.22 * sin(clock * 5 + back * 0.026)
	return Vector2(front_x - back, floor_y - 13 - i % POUR / float(POUR) * minf(cap, 14 + back * slope + steep * minf(1, back / 46)) * crest)

## All of them as one wave that rolls to the right behind front_x: low at the front, higher the further
## back, with crests running forward through it.
static func pour(canvas: CanvasItem, front_x: float, floor_y: float, clock: float, slope: float, cap: float, steep: float = 0.0) -> void:
	for i in range(POUR - 1, -1, -1):
		var pos := poured(i, front_x, floor_y, clock, slope, cap, steep)
		var back := front_x - pos.x
		if pos.x < -40: continue
		# Neighbours are nearly in step, so it reads as one thing. What is deep inside is darker.
		var shade := Color.WHITE.lerp(Color("6f6796"), 0.0 if i % 3 else 0.7)
		tumble(canvas, pos, i, clock * 1.5 + back * 0.006 + i / float(POUR) * 0.4, shade, clampf(back / 26, 0.25, 1.0))
