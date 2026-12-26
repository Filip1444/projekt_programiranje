extends RefCounted
## Big pixel letters that tear a little. The sheet comes from
## SPRITES-suggestions/global/source/font.py: ASCII, 24x28 cells, pen at (3, 20).

const SHEET := preload("res://global/assets/effects/letters.png")
const CELL := Vector2(24, 28)
const PEN := Vector2(3, 20)
## The font's own size. Text is drawn in whole multiples of it.
const BASE := 20
const WIDE := [4, 5, 7, 14, 11, 15, 13, 4, 6, 6, 8, 11, 4, 6, 4, 9, 11, 7, 10, 10, 12, 10, 11, 9, 11, 11, 4, 4, 11, 11, 11, 10, 15, 12, 11, 11, 11, 10, 10, 11, 12, 5, 10, 12, 10, 15, 12, 11, 11, 11, 11, 11, 10, 11, 11, 17, 11, 11, 10, 6, 9, 6, 10, 8, 6, 10, 11, 9, 11, 10, 8, 10, 10, 5, 5, 10, 5, 16, 10, 10, 11, 10, 8, 9, 8, 10, 10, 15, 10, 10, 9, 6, 5, 6, 11]
## Rows of a letter that slide together when the picture tears.
const BANDS := [[0, 9], [9, 4], [13, 4], [17, 11]]

static func dot(size: int) -> int: return maxi(1, roundi(size / float(BASE)))

static func _code(letter: String) -> int:
	var code := letter.unicode_at(0)
	return code - 32 if code >= 32 and code < 127 else 31

static func width(words: String, size: int) -> float:
	var total := 0
	for letter in words: total += WIDE[_code(letter)]
	return float(total * dot(size))

## How far one band has slid, in letter pixels. Mostly not at all.
static func tear(clock: float, band: int, own: int, amount: float) -> int:
	var tick := int(clock * 15)
	var roll := posmod(hash(tick * 977 + band * 131 + own * 53), 1000)
	if roll >= 1000 * amount: return 0
	return (1 if roll % 2 else -1) * (1 + int(roll % 7 == 0))

## Baseline at `pen`. `amount` is how often a band tears, 0 for a still picture.
static func draw(canvas: CanvasItem, pen: Vector2, words: String, size: int, face: Color, side: Color, depth: int, clock: float, amount: float, own: int = 0) -> void:
	var unit := dot(size)
	var slides := [0, 0, 0, 0]
	var torn := false
	for band in 4:
		slides[band] = tear(clock, band, own, amount)
		torn = torn or slides[band] != 0
	# The colours sit slightly apart, more so while it tears.
	var apart := (1.0 if torn else 0.5) * unit
	var layers := []
	for step in range(depth, 0, -1): layers.append([Vector2(step, step) * unit, side])
	if amount > 0:
		layers.append([Vector2(-apart, 0), Color(1, 0.1, 0.45, 0.75 * face.a)])
		layers.append([Vector2(apart, 0), Color(0.15, 0.9, 1, 0.75 * face.a)])
	layers.append([Vector2.ZERO, face])
	for layer in layers:
		var x := pen.x
		for letter in words:
			var code := _code(letter)
			var from := Vector2(code % 16, code / 16) * CELL
			var corner: Vector2 = Vector2(x, pen.y) - PEN * unit + layer[0]
			if not torn: canvas.draw_texture_rect_region(SHEET, Rect2(corner, CELL * unit), Rect2(from, CELL), layer[1])
			else:
				for band in 4:
					var rows: Array = BANDS[band]
					canvas.draw_texture_rect_region(SHEET, Rect2(corner + Vector2(slides[band], rows[0]) * unit, Vector2(CELL.x, rows[1]) * unit), Rect2(from + Vector2(0, rows[0]), Vector2(CELL.x, rows[1])), layer[1])
			x += WIDE[code] * unit
