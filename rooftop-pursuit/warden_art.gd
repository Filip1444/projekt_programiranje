extends RefCounted

# All body pixels come from Ansimuz's CC0 mech animation. Effects accompany
# that sprite; they never replace its silhouette with procedural armor.
var frames: Array[Texture2D] = []
var blasts: Array[Texture2D] = []

func _init() -> void:
	for i in range(1, 11):
		frames.append(_png("mech-%d.png" % i, true))
	for i in range(1, 10):
		blasts.append(_png("blast-%d.png" % i))

func _png(file: String, mirror: bool = false) -> Texture2D:
	var path := "res://assets/vendor/warden-mech/" + file
	var image: Image
	if ResourceLoader.exists(path):
		var texture: Texture2D = load(path)
		if not mirror: return texture
		image = texture.get_image()
	else:
		# A first headless checkout can run before the editor imports its PNGs.
		image = Image.load_from_file(path)
	if mirror: image.flip_x()
	return ImageTexture.create_from_image(image)

func draw(game: Node2D, pos: Vector2, mode: String, phase: int, time: float, hurt: float, warning: float, reduced: bool) -> void:
	var frame := 0
	var offset := Vector2.ZERO
	var scale_y := 1.0
	var tint := Color.WHITE if phase == 1 else Color("ff8fbd")
	if not reduced:
		frame = posmod(int(time * (13 if phase == 2 else 8)), 10)
		if mode == "warning":
			frame = 7 + posmod(int(time * 6), 3)
			offset.x = -minf(6, (1.3 - warning) * 4)
		elif mode == "burst":
			frame = 8
			offset.x = 6 * absf(sin(time * 22))
		elif mode == "exposed":
			frame = posmod(int(time * 3), 2)
			offset.y = sin(time * 4) * 2
		elif mode == "transform":
			frame = posmod(int(time * 18), 10)
			offset.x = sin(time * 40) * 4
			tint = Color("ffb7e0").lerp(Color("83e7ff"), (sin(time * 12) + 1) * 0.5)
		elif mode == "death":
			frame = 2
			scale_y = maxf(0.25, 1 - time * 0.6)
			offset.x = sin(time * 30) * 4
			tint = Color("746781")
		if mode == "warning" and time < 0.65:
			offset.y = -70 * pow(1 - time / 0.65, 2)
	if hurt > 0: tint = Color("fff1c9")
	# Frames are mirrored in memory, keeping a positive, center-anchored rect.
	# Disk source pixels remain unchanged; base rendering uses exact 3x sampling.
	game.draw_texture_rect(frames[frame], Rect2(pos + offset - Vector2(144, 240 * scale_y), Vector2(288, 240 * scale_y)), false, tint)
	if mode == "death":
		var blast_index := mini(8, int(time * 8))
		game.draw_texture_rect(blasts[blast_index], Rect2(pos + Vector2(-150, -230), Vector2(270, 240)), false)
	elif mode == "burst":
		game.draw_texture_rect(blasts[mini(3, posmod(int(time * 22), 4))], Rect2(pos + Vector2(-125, -100), Vector2(70, 70)), false, Color("a5e8ff"))
	elif mode == "transform" and not reduced:
		for i in 3:
			var p := pos + Vector2(-90 + i * 65, -160 + sin(time * 5 + i) * 45)
			game.draw_texture_rect(blasts[posmod(int(time * 12) + i * 3, 9)], Rect2(p, Vector2(75, 75)), false, Color("7deaff"))
