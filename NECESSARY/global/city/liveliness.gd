extends RefCounted
## Small movements on obstacles: cloth in the wind, a lamp that flickers, a drop that falls.
## A district lists them in `alive`: skin -> [part, ...]. Places are pixels of the whole picture.
##   ["sway", area, far, every]      hangs from the top of area; the bottom moves `far` px
##   ["flag", area, far, every]      held at the left side of area
##   ["lean", area, far, every]      stands on the bottom of area; the top moves
##   ["flicker", area, dark]         a bad light: now and then `dark` (0 to 1) of its brightness
##   ["blink", area, color, every]   a light that is on half of the time
##   ["glow", area, color, every]    a light that breathes
##   ["bob", area, far, every]       the area goes up and down (only something with air around it)
##   ["drip", place, color, fall, every]    a drop
##   ["puff", place, color, rise, every]    a wisp of smoke or steam
##   ["spark", place, color, every]         a short spray
## Nothing here changes what can be hit, and reduced motion shows the plain picture.

const FAN := preload("res://global/assets/districts/city/duct_fan.png")
const STEP := 4.0

static func draw(g: Node2D, art: Texture2D, at: Vector2, up: float, parts: Array, seed_at: float, tint: Color = Color.WHITE) -> void:
	var size := art.get_size()
	var whole := Rect2(0, up, size.x, size.y - up)
	if parts.is_empty() or not g.motion_enabled:
		g.draw_texture_rect_region(art, Rect2(at, whole.size), whole, tint)
		return
	var time: float = g.clock + fposmod(seed_at * 0.0137, 7.0)
	var origin := (at - Vector2(0, up)).round()
	# What moves is cut out of the picture first.
	var still: Array[Rect2] = [whole]
	for part in parts:
		if not part[0] in ["sway", "flag", "lean", "bob"]: continue
		var left: Array[Rect2] = []
		for piece in still: left.append_array(_without(piece, part[1]))
		still = left
	for piece in still: g.draw_texture_rect_region(art, Rect2(origin + piece.position, piece.size), piece, tint)
	for part in parts: _part(g, art, origin, whole, part, time, tint)

## The same signs of life where no district lists them, for the obstacles of Run.
static func light(g: Node2D, at: Vector2, color: Color, every: float, seed_at: float) -> void:
	_part(g, null, at, Rect2(0, 0, 4, 4), ["blink", Rect2(0, 0, 4, 4), color, every], g.clock + fposmod(seed_at * 0.0137, 7.0), Color.WHITE)
static func steam(g: Node2D, at: Vector2, seed_at: float) -> void:
	_part(g, null, at, Rect2(-20, -40, 40, 40), ["puff", Vector2.ZERO, Color(0.75, 0.8, 0.95, 0.4), 26.0, 1.8], g.clock + fposmod(seed_at * 0.0137, 7.0), Color.WHITE)

## The two fans of the duct, one a little behind the other.
static func fans(g: Node2D, at: Vector2) -> void:
	for k in 2:
		var frame := posmod(int(g.clock * 16) + k * 3, 6)
		g.draw_texture_rect_region(FAN, Rect2(at + Vector2(11 + k * 44, 21), Vector2(29, 29)), Rect2(frame * 29, 0, 29, 29))

static func _without(piece: Rect2, hole: Rect2) -> Array[Rect2]:
	var cut := piece.intersection(hole)
	if not cut.has_area(): return [piece]
	var found: Array[Rect2] = []
	for one in [Rect2(piece.position, Vector2(piece.size.x, cut.position.y - piece.position.y)), Rect2(piece.position.x, cut.end.y, piece.size.x, piece.end.y - cut.end.y),
		Rect2(piece.position.x, cut.position.y, cut.position.x - piece.position.x, cut.size.y), Rect2(cut.end.x, cut.position.y, piece.end.x - cut.end.x, cut.size.y)]:
		if one.has_area(): found.append(one)
	return found

## Between -1 and 1, with a gust now and then, never quite the same twice.
static func wind(time: float, every: float) -> float:
	return sin(time * TAU / every) * 0.7 + sin(time * TAU / every * 0.37 + 1.3) * 0.3

static func _part(g: Node2D, art: Texture2D, origin: Vector2, whole: Rect2, part: Array, time: float, tint: Color) -> void:
	match part[0]:
		"sway", "lean":
			var area: Rect2 = part[1].intersection(whole)
			var y := 0.0
			while y < area.size.y:
				var tall := minf(STEP, area.size.y - y)
				var along := (y + tall / 2) / area.size.y
				if part[0] == "lean": along = 1 - along
				var off := roundf(wind(time - along * 0.35, part[3]) * part[2] * along)
				var piece := Rect2(area.position + Vector2(0, y), Vector2(area.size.x, tall))
				g.draw_texture_rect_region(art, Rect2(origin + piece.position + Vector2(off, 0), piece.size), piece, tint)
				y += tall
		"flag":
			var area: Rect2 = part[1].intersection(whole)
			var x := 0.0
			while x < area.size.x:
				var wide := minf(STEP, area.size.x - x)
				var along := (x + wide / 2) / area.size.x
				var off := roundf(sin(time * TAU / part[3] - along * 4) * part[2] * along)
				var piece := Rect2(area.position + Vector2(x, 0), Vector2(wide, area.size.y))
				g.draw_texture_rect_region(art, Rect2(origin + piece.position + Vector2(0, off), piece.size), piece, tint)
				x += wide
		"bob":
			var area: Rect2 = part[1].intersection(whole)
			g.draw_texture_rect_region(art, Rect2(origin + area.position + Vector2(0, roundf(sin(time * TAU / part[3]) * part[2])), area.size), area, tint)
		"flicker":
			var area: Rect2 = part[1].intersection(whole)
			var tick := int(time * 14)
			var bad := posmod(hash(tick / 16), 3) == 0
			if bad and posmod(hash(tick), 3) != 0 and area.has_area(): g.draw_texture_rect_region(art, Rect2(origin + area.position, area.size), area, Color(tint.r * part[2], tint.g * part[2], tint.b * part[2], tint.a))
		"blink":
			if part[1].intersects(whole) and fposmod(time, part[3]) < part[3] / 2: g.draw_rect(Rect2(origin + part[1].position, part[1].size), part[2])
		"glow":
			if part[1].intersects(whole): g.draw_rect(Rect2(origin + part[1].position, part[1].size), Color(part[2], part[2].a * roundf((0.5 + 0.5 * sin(time * TAU / part[3])) * 4) / 4))
		"drip":
			var age := fposmod(time, part[4])
			var y: float = 600 * age * age
			if y < part[3]: g.draw_rect(Rect2((origin + part[1] + Vector2(-1, y)).round(), Vector2(2, 4)), part[2])
		"puff":
			for k in 3:
				var age := fposmod(time / part[4] + k / 3.0, 1.0)
				var wide := 3 + roundf(age * 3) * 2
				g.draw_rect(Rect2((origin + part[1] + Vector2(sin(age * 5 + k) * 4 - wide / 2, -age * part[3] - wide / 2)).round(), Vector2(wide, wide)), Color(part[2], part[2].a * (1 - age)))
		"spark":
			var age := fposmod(time, part[3])
			if age > 0.35: return
			var turn := int(time / part[3])
			for k in 5:
				var way := Vector2.from_angle(-PI * (0.15 + 0.7 * posmod(hash(turn * 31 + k), 100) / 100.0)) * (50 + posmod(hash(turn * 17 + k), 60))
				g.draw_rect(Rect2((origin + part[1] + way * age + Vector2(0, 260 * age * age)).round(), Vector2(2, 2)), Color(part[2], 1 - age / 0.35))
