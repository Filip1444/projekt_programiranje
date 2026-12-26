extends RefCounted
## The endless city: backdrops, roof and obstacles from SPRITES-suggestions/global/source/city.py.

## Only the shot and explosion frames still come from here.
const ROOT := "res://global/assets/vendor/warped-city/warped city files/"
const CITY := "res://global/assets/districts/city/"
const NEAR_SIZE := Vector2(1920, 660)
var textures := {}
var animations := {}
var life: RefCounted

func _init() -> void:
	for effect in ["shot", "enemy-explosion"]:
		var frames: Array[Texture2D] = []
		for i in (3 if effect == "shot" else 6):
			frames.append(load_frame("SPRITES/misc/%s/%s-%d.png" % [effect, effect, i + 1], effect + str(i)))
		animations["shot" if effect == "shot" else "explosion"] = frames
	for name in ["far", "mid", "near", "roof", "ledge", "crate", "duct", "billboard"]:
		textures[name] = load(CITY + name + ".png")
	textures["entanglement"] = load("res://global/assets/ui/entanglement.svg")

func load_frame(path: String, key: String) -> Texture2D:
	var source: Texture2D = load(ROOT + path)
	var frame := AtlasTexture.new()
	frame.atlas = source
	frame.region = source.get_image().get_used_rect()
	textures[key] = frame
	return frame

func sprite(g: Node2D, key: String, rect: Rect2, tint: Color = Color.WHITE) -> void:
	g.draw_texture_rect(textures[key], rect, false, tint)

## A raised deck: repeats sideways at its own size.
func ledge(g: Node2D, rect: Rect2, tint: Color = Color.WHITE) -> void:
	g.draw_texture_rect(textures.ledge, rect, true, tint)

func repeated(g: Node2D, key: String, camera: float, speed: float, size: Vector2, y: float, tint: Color = Color.WHITE) -> void:
	var offset := roundf(fposmod(camera * speed, size.x))
	for i in range(-1, int(ceil(1280 / size.x)) + 2):
		sprite(g, key, Rect2(i * size.x - offset, y, size.x, size.y), tint)

func skyline(g: Node2D, camera: float, seed_value: int, district_tint: Color = Color.WHITE, district: int = -1, time: float = 0.0, motion: bool = true) -> void:
	var tint := Color.WHITE.lerp(district_tint, 0.3)
	g.draw_rect(Rect2(0, 0, 1280, 720), Color("0a0e24") * tint)
	repeated(g, "far", camera + seed_value % 500, 0.025, Vector2(1280, 540), 0, tint)
	if life == null: life = preload("res://global/city_life.gd").new(g, "run")
	life.draw_far(camera, tint)
	repeated(g, "mid", camera, 0.15, Vector2(1280, 540), 0, tint)
	var clock := time if motion else 0.0
	if district >= 0 and district % 4 == 2: train(g, camera, clock)
	repeated(g, "near", camera, 0.32, NEAR_SIZE, 0, tint)
	life.draw_near(camera, tint)
	if district >= 0: district_activity(g, camera, district % 4, clock)
	# Rain and faint scanlines add atmosphere without hiding incoming hazards.
	for i in 35:
		var px := fposmod(i * 173.0 - camera * 0.45, 1320)
		var py := fposmod(i * 91.0 + camera * 0.7, 540)
		g.draw_line(Vector2(px, py), Vector2(px - 9, py + 24), Color(0.3, 0.65, 0.9, 0.14), 1)

## What each district does to the street. Places are pixels of the near layer.
func district_activity(g: Node2D, camera: float, district: int, time: float) -> void:
	var offset := roundf(fposmod(camera * 0.32, NEAR_SIZE.x))
	for copy in 2:
		var left := copy * NEAR_SIZE.x - offset
		if left > 1280: continue
		match district:
			0:  # The bureau's eye looks up and down the street.
				var eye := Vector2(left + 1802, 236)
				var aim := eye + Vector2(-620, 60 + sin(time * 0.5) * 150)
				g.draw_colored_polygon(PackedVector2Array([eye, aim + Vector2(0, -46), aim + Vector2(0, 46)]), Color(0.93, 0.3, 0.55, 0.07))
			1:  # Every chimney is working.
				for chimney in [Vector2(634, 232), Vector2(650, 248), Vector2(792, 112)]:
					for puff in 4:
						var drift := fposmod(time * 0.3 + puff * 0.25, 1.0)
						var wide := roundf(10 + drift * 26)
						g.draw_rect(Rect2((chimney + Vector2(left - wide / 2 + drift * 34, -8 - 74 * drift)).round(), Vector2(wide, 8)), Color(0.89, 0.52, 0.35, (1.0 - drift) * 0.26))
			3:  # The power goes, one block at a time.
				var turn := fposmod(time, 5.0)
				if time > 0 and turn > 1.6 and not (turn > 1.75 and turn < 1.9):
					var block: Rect2 = BLOCKS[posmod(int(time / 5.0), BLOCKS.size())]
					g.draw_rect(Rect2(block.position + Vector2(left, 0), block.size), Color(0.02, 0.025, 0.07, 0.72))

const BLOCKS: Array[Rect2] = [Rect2(4, 236, 224, 424), Rect2(900, 264, 284, 396), Rect2(448, 292, 236, 368), Rect2(1412, 280, 256, 380), Rect2(1208, 220, 184, 440)]

## Skybridge's line, passing behind the street.
func train(g: Node2D, camera: float, time: float) -> void:
	var x := fposmod(time * 138.0 - camera * 0.22, 1960.0) - 430.0
	g.draw_rect(Rect2(0, 228, 1280, 3), Color("5b4a86"))
	for unit in 5:
		var at := roundf(x + 76.0 * unit)
		g.draw_rect(Rect2(at, 210, 72, 18), Color("1b2041"))
		g.draw_rect(Rect2(at, 210, 72, 2), Color("6d62a6"))
		for window in 4: g.draw_rect(Rect2(at + 8 + 15 * window, 216, 10, 5), Color(0.85, 0.72, 1, 0.75))

func roof(g: Node2D, left: float, width: float, camera: float) -> void:
	var from := maxf(left, 0)
	var to := minf(left + width, 1280)
	if to <= from: return
	var step := float(textures.roof.get_width())
	var tile := floorf((from + camera) / step) * step - camera
	while tile < to:
		var a := maxf(from, tile)
		var b := minf(to, tile + step)
		if b > a: g.draw_texture_rect_region(textures.roof, Rect2(a, 520, b - a, 200), Rect2(a - tile, 0, b - a, 200))
		tile += step
	for edge in [left, left + width]:
		if edge > 0 and edge < 1280: g.draw_line(Vector2(edge, 520), Vector2(edge, 720), Color("2a4460"), 3)
	g.draw_line(Vector2(from, 521), Vector2(to, 521), Color("3ef4f2"), 2)

## HEXA's drones, from SPRITES-suggestions/global/source/drones.py: one kind per row,
## four hovering frames, then two aiming frames. `pos` is the middle of the body.
const DRONES := preload("res://global/assets/drones/drones.png")
const DRONE_CELL := Vector2(112, 88)
const DRONE_ROWS := ["hunter", "scout", "shield", "heavy", "sniper", "lane_drone", "shield_support"]
## Where the hunter's gun ends, measured from its middle.
const HUNTER_GUN := Vector2(34, 6)

func drone(g: Node2D, pos: Vector2, time: float, kind: String = "scout", aiming: bool = false) -> void:
	var frame := 0
	if g.motion_enabled: frame = posmod(int(time * 10), 2 if aiming else 4)
	if aiming: frame += 4
	g.draw_texture_rect_region(DRONES, Rect2((pos - DRONE_CELL / 2).round(), DRONE_CELL), Rect2(Vector2(frame, DRONE_ROWS.find(kind)) * DRONE_CELL, DRONE_CELL))
