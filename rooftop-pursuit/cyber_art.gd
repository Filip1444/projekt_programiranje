extends RefCounted

const ROOT := "res://assets/vendor/warped-city/warped city files/"
const ROSTER_ROOT := "res://assets/vendor/ansimuz-runners/"
var textures := {}
var animations := {}
var roster_animations := {}

func _init() -> void:
	for name in ["run", "run-shoot", "idle", "jump", "climb", "back-jump"]:
		var frames: Array[Texture2D] = []
		var count := 8 if name in ["run", "run-shoot"] else (6 if name == "climb" else (7 if name == "back-jump" else 4))
		for i in count:
			var key: String = name + "-" + str(i + 1)
			frames.append(load_frame("SPRITES/player/" + name + "/" + key + ".png", key))
		animations[name] = frames
	for name in ["crouch", "hurt", "shoot"]:
		animations[name] = [load_frame("SPRITES/player/" + name + "/" + name + ".png", name)]
	var drones: Array[Texture2D] = []
	for i in 4: drones.append(load_frame("SPRITES/misc/drone/drone-%d.png" % (i + 1), "drone%d" % i))
	animations["drone"] = drones
	for effect in ["shot", "enemy-explosion"]:
		var frames: Array[Texture2D] = []
		for i in (3 if effect == "shot" else 6):
			frames.append(load_frame("SPRITES/misc/%s/%s-%d.png" % [effect, effect, i + 1], effect + str(i)))
		animations["shot" if effect == "shot" else "explosion"] = frames
	textures["player_jump"] = animations.jump[1]
	for name in ["skyline-a", "buildings-bg", "near-buildings-bg"]:
		textures[name] = load(ROOT + "ENVIRONMENT/background/" + name + ".png")
	for name in ["control-box-1", "control-box-3", "banner-arrow", "banner-open", "hotel-sign", "antenna"]:
		textures[name] = load(ROOT + "ENVIRONMENT/props/" + name + ".png")
	textures["tileset"] = load(ROOT + "ENVIRONMENT/tileset.png")
	textures["phase"] = load("res://assets/ui/phase-cell.svg")
	textures["58"] = textures["control-box-3"]
	textures["60"] = textures["control-box-1"]
	textures["70"] = textures["banner-arrow"]
	var edge := AtlasTexture.new()
	edge.atlas = textures.tileset
	edge.region = Rect2(16, 16, 32, 16)
	textures["36"] = edge
	load_roster()

func load_roster() -> void:
	# Legacy profile IDs stay stable while all three models use Ansimuz art.
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ROSTER_ROOT + "manifest.json"))
	for id in manifest.clips:
		var poses := {}
		for pose in manifest.clips[id]:
			var frames: Array[Texture2D] = []
			for file in manifest.clips[id][pose]:
				var source: Texture2D = load(ROSTER_ROOT + str(file))
				var frame := AtlasTexture.new()
				frame.atlas = source
				frame.region = source.get_image().get_used_rect()
				frames.append(frame)
			poses[pose] = frames
		roster_animations[id] = poses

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

func skyline(g: Node2D, camera: float, seed_value: int, district_tint: Color = Color.WHITE) -> void:
	g.draw_rect(Rect2(0, 0, 1280, 720), Color("050717"))
	var tint := Color.WHITE.lerp(district_tint, 0.3)
	repeated(g, "skyline-a", camera + seed_value % 500, 0.025, Vector2(384, 720), 0, Color("9f8ac8") * tint)
	repeated(g, "buildings-bg", camera, 0.15, Vector2(576, 496), 80, Color("8588bf") * tint)
	repeated(g, "near-buildings-bg", camera, 0.32, Vector2(1479, 627), 5, tint)
	# Rain and faint scanlines add atmosphere without hiding incoming hazards.
	for i in 35:
		var px := fposmod(i * 173.0 - camera * 0.45, 1320)
		var py := fposmod(i * 91.0 + camera * 0.7, 540)
		g.draw_line(Vector2(px, py), Vector2(px - 9, py + 24), Color(0.3, 0.65, 0.9, 0.14), 1)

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

func character(g: Node2D, pos: Vector2, time: float, sliding: bool, airborne: bool, enemy: bool, hurt: bool = false, idle: bool = false, action: String = "", phasing: bool = false) -> void:
	if enemy:
		var drone: Texture2D = animations.drone[posmod(int(time * 12), 4)]
		g.draw_texture_rect(drone, Rect2(pos.x - 32, pos.y - 66, 64, 48), false, Color("ff72ae"))
		return
	var selected_id := "original"
	var progress = g.get("progress")
	if progress != null and progress.get("character_id") is String:
		selected_id = progress.get("character_id")
	if not draw_roster_character(g, pos, time, sliding, airborne, hurt, idle, action, phasing, selected_id):
		draw_original_character(g, pos, time, sliding, airborne, hurt, idle, action, phasing)

# Shared by gameplay and the animated roster cards. Unknown IDs safely return
# false, allowing callers to use the original courier without a missing sprite.
func draw_roster_character(g: Node2D, pos: Vector2, time: float, sliding: bool, airborne: bool, hurt: bool, idle: bool, action: String, phasing: bool, id: String) -> bool:
	if id == "original":
		draw_original_character(g, pos, time, sliding, airborne, hurt, idle, action, phasing)
		return true
	if not roster_animations.has(id): return false
	var pose := "idle" if idle else "run"
	if airborne: pose = "jump"
	if sliding or action == "roll": pose = "slide"
	if action == "wallrun": pose = "climb"
	elif action == "vault": pose = "jump"
	elif action == "kick": pose = "kick"
	elif action == "armed": pose = "armed"
	elif action == "armed_air": pose = "shoot"
	if hurt: pose = "hurt"
	if sliding: pose = "slide"
	var frames: Array = roster_animations[id][pose]
	var frame: Texture2D = frames[posmod(int(time * (8 if idle else 12)), frames.size())]
	# Match the original courier's visible height and preserve native proportions.
	var height := 28.0 if pose == "slide" else (60.0 if action == "land" else 65.0)
	var size := Vector2(height * frame.get_width() / frame.get_height(), height)
	g.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tint := Color(0.3, 1, 1, 0.45) if phasing else Color.WHITE
	g.draw_texture_rect(frame, Rect2(pos.x - size.x * 0.5, pos.y - size.y, size.x, size.y), false, tint)
	return true

func draw_original_character(g: Node2D, pos: Vector2, time: float, sliding: bool, airborne: bool, hurt: bool = false, idle: bool = false, action: String = "", phasing: bool = false) -> void:
	var pose := "run"
	if airborne: pose = "jump"
	if sliding: pose = "crouch"
	if hurt: pose = "hurt"
	if idle: pose = "idle"
	if action == "wallrun": pose = "climb"
	elif action == "vault": pose = "jump"
	elif action == "kick": pose = "back-jump"
	elif action == "roll": pose = "crouch"
	elif action == "armed" and not hurt and not idle: pose = "run-shoot"
	elif action == "armed_air" and not hurt and not idle: pose = "shoot"
	var frames: Array = animations[pose]
	var frame: Texture2D = frames[posmod(int(time * 12), frames.size())]
	var height := 28.0 if sliding or action == "roll" else (60.0 if action == "land" else 65.0)
	var width := height * frame.get_width() / frame.get_height()
	if sliding or action == "roll": width = 48
	g.draw_texture_rect(frame, Rect2(pos.x - width / 2, pos.y - height, width, height), false, Color(0.3, 1, 1, 0.45) if phasing else Color.WHITE)
