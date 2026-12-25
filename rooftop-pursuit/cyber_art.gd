extends RefCounted

const ROOT := "res://assets/vendor/warped-city/warped city files/"
var textures := {}
var animations := {}
var life: RefCounted

func _init() -> void:
	for effect in ["shot", "enemy-explosion"]:
		var frames: Array[Texture2D] = []
		for i in (3 if effect == "shot" else 6):
			frames.append(load_frame("SPRITES/misc/%s/%s-%d.png" % [effect, effect, i + 1], effect + str(i)))
		animations["shot" if effect == "shot" else "explosion"] = frames
	for name in ["skyline-a", "buildings-bg", "near-buildings-bg"]:
		textures[name] = load(ROOT + "ENVIRONMENT/background/" + name + ".png")
	for name in ["control-box-1", "control-box-3", "banner-arrow", "banner-open", "hotel-sign", "antenna"]:
		textures[name] = load(ROOT + "ENVIRONMENT/props/" + name + ".png")
	textures["tileset"] = load(ROOT + "ENVIRONMENT/tileset.png")
	textures["entanglement"] = load("res://assets/ui/entanglement.svg")
	textures["58"] = textures["control-box-3"]
	textures["60"] = textures["control-box-1"]
	textures["70"] = textures["banner-arrow"]
	var edge := AtlasTexture.new()
	edge.atlas = textures.tileset
	edge.region = Rect2(16, 16, 32, 16)
	textures["36"] = edge

func load_frame(path: String, key: String) -> Texture2D:
	var source: Texture2D = load(ROOT + path)
	var frame := AtlasTexture.new()
	frame.atlas = source
	frame.region = source.get_image().get_used_rect()
	textures[key] = frame
	return frame

func sprite(g: Node2D, key: String, rect: Rect2, tint: Color = Color.WHITE) -> void:
	g.draw_texture_rect(textures[key], rect, false, tint)

func repeated(g: Node2D, key: String, camera: float, speed: float, size: Vector2, y: float, tint: Color = Color.WHITE) -> void:
	var offset := fposmod(camera * speed, size.x)
	for i in range(-1, int(ceil(1280 / size.x)) + 2):
		sprite(g, key, Rect2(i * size.x - offset, y, size.x, size.y), tint)

func skyline(g: Node2D, camera: float, seed_value: int, district_tint: Color = Color.WHITE, district: int = -1, time: float = 0.0, motion: bool = true) -> void:
	g.draw_rect(Rect2(0, 0, 1280, 720), Color("050717"))
	var tint := Color.WHITE.lerp(district_tint, 0.3)
	repeated(g, "skyline-a", camera + seed_value % 500, 0.025, Vector2(384, 720), 0, Color("9f8ac8") * tint)
	if life == null: life = preload("res://city_life.gd").new(g, "run")
	life.draw_far(camera, tint)
	repeated(g, "buildings-bg", camera, 0.15, Vector2(576, 496), 80, Color("8588bf") * tint)
	repeated(g, "near-buildings-bg", camera, 0.32, Vector2(1479, 627), 5, tint)
	life.draw_near(camera, tint)
	if district >= 0: district_activity(g, camera, district % 4, time if motion else 0.0)
	# Rain and faint scanlines add atmosphere without hiding incoming hazards.
	for i in 35:
		var px := fposmod(i * 173.0 - camera * 0.45, 1320)
		var py := fposmod(i * 91.0 + camera * 0.7, 540)
		g.draw_line(Vector2(px, py), Vector2(px - 9, py + 24), Color(0.3, 0.65, 0.9, 0.14), 1)

func district_activity(g: Node2D, camera: float, district: int, time: float) -> void:
	match district:
		0:
			for index in 5:
				var x := fposmod(index * 317.0 - camera * 0.25, 1510.0) - 65.0
				g.draw_rect(Rect2(x - 9, 216 + (index % 2) * 70, 18, 30), Color("10192b"))
				g.draw_line(Vector2(x - 5, 223 + (index % 2) * 70), Vector2(x + 5, 223 + (index % 2) * 70), Color(0.21, 0.72, 0.75, 0.32 + sin(time * 1.5 + index) * 0.10), 2)
		1:
			for index in 6:
				var x := fposmod(index * 261.0 - camera * 0.18, 1480.0) - 64.0
				g.draw_rect(Rect2(x, 236, 22, 38), Color("20213a"))
				for vent in 3:
					var drift := fposmod(time * 0.45 + vent * 0.33, 1.0)
					g.draw_rect(Rect2(x + 4 + drift * 35, 229 - 48 * drift, 10 + drift * 22, 5), Color(0.89, 0.52, 0.35, (1.0 - drift) * 0.18))
		2:
			var train_x := fposmod(time * 138.0 - camera * 0.22, 1960.0) - 430.0
			g.draw_line(Vector2(0, 266), Vector2(1280, 266), Color(0.43, 0.31, 0.61, 0.55), 2)
			for unit in 5:
				var x := train_x + 75.0 * unit
				g.draw_rect(Rect2(x, 253, 71, 12), Color("1b2041"))
				for window in 4:
					g.draw_rect(Rect2(x + 9 + 14 * window, 256, 8, 3), Color(0.75, 0.57, 0.99, 0.42))
		3:
			var power := 0.14 if fposmod(time, 13.0) > 10.0 else 0.52
			for index in 9:
				var x := fposmod(index * 143.0 - camera * 0.25, 1390.0)
				var y := 204.0 + (index % 4) * 39.0
				g.draw_rect(Rect2(x, y, 16, 5), Color(0.99, 0.24, 0.5, power))

func roof(g: Node2D, left: float, width: float, camera: float) -> void:
	if left > 1280 or left + width < 0: return
	g.draw_rect(Rect2(maxf(left, 0), 522, minf(left + width, 1280) - maxf(left, 0), 198), Color("070e24"))
	var texture: Texture2D = textures.tileset
	var first := floorf((maxf(left, -96) + camera) / 96.0) * 96 - camera
	for col in range(int(ceil((minf(left + width, 1376) - first) / 96.0))):
		var px := first + col * 96
		var a := maxf(left, px)
		var b := minf(left + width, px + 96)
		if b <= a: continue
		var src_x := 16 + (a - px) / 3.0
		g.draw_texture_rect_region(texture, Rect2(a, 520, b - a, 24), Rect2(src_x, 16, (b - a) / 3.0, 8))
		for row in 3:
			g.draw_texture_rect_region(texture, Rect2(a, 544 + row * 96, b - a, 96), Rect2(src_x, 32, (b - a) / 3.0, 32), Color("8b91b8"))
	g.draw_line(Vector2(maxf(left, 0), 521), Vector2(minf(left + width, 1280), 521), Color("3ef4f2"), 2)

## HEXA's drones, from SPRITES-suggestions/source/drones.py: one kind per row,
## four hovering frames, then two aiming frames. `pos` is the middle of the body.
const DRONES := preload("res://assets/drones/drones.png")
const DRONE_CELL := Vector2(112, 88)
const DRONE_ROWS := ["hunter", "scout", "shield", "heavy", "sniper", "lane_drone", "shield_support"]
## Where the hunter's gun ends, measured from its middle.
const HUNTER_GUN := Vector2(34, 6)

func drone(g: Node2D, pos: Vector2, time: float, kind: String = "scout", aiming: bool = false) -> void:
	var frame := 0
	if g.motion_enabled: frame = posmod(int(time * 10), 2 if aiming else 4)
	if aiming: frame += 4
	g.draw_texture_rect_region(DRONES, Rect2((pos - DRONE_CELL / 2).round(), DRONE_CELL), Rect2(Vector2(frame, DRONE_ROWS.find(kind)) * DRONE_CELL, DRONE_CELL))
