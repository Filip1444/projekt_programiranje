extends RefCounted

# Session-only trajectories. Adaptive thinning keeps the whole route in bounded memory.
const MAX_ROUTES := 8
const MAX_SAMPLES := 3600
const SAMPLE_STEP := 0.1
var game
var enabled := true
var playback: Array = []
var samples: Array = []
var _routes := {}
var _recent: Array[String] = []
var _key := ""
var _interval := SAMPLE_STEP
var _last_pose := {}
var _distance := -INF

func _init(owner_game) -> void:
	game = owner_game

func _practice_active() -> bool:
	var practice = game.get("practice")
	return practice != null and practice.active

func reset(seed_value: int, mode_id: String) -> void:
	# The owner may have already reset x/clock. finish uses captured metadata only.
	finish()
	_key = str(seed_value) + ":" + mode_id
	samples = []
	_last_pose = {}
	_distance = -INF
	_interval = SAMPLE_STEP
	playback = _routes[_key].samples.duplicate(true) if _routes.has(_key) else []
	if _routes.has(_key): _touch(_key)

func capture() -> void:
	if game.state != "running" or _practice_active() or _key.is_empty(): return
	var time: float = game.clock
	if not _last_pose.is_empty() and time < float(_last_pose.time): return
	_last_pose = {"time": time, "x": float(game.x), "y": float(game.y), "slide": bool(game.slide), "grounded": bool(game.grounded)}
	_distance = maxf(_distance, float(game.x))
	if not samples.is_empty() and time - float(samples.back().time) < _interval - 0.000001: return
	_append(_last_pose)

func _append(pose: Dictionary) -> void:
	if samples.size() >= MAX_SAMPLES:
		var thinned: Array = []
		for i in range(0, samples.size(), 2): thinned.append(samples[i])
		samples = thinned
		_interval *= 2.0
	samples.append(pose.duplicate())

func finish() -> void:
	if _key.is_empty() or _last_pose.is_empty(): return
	if _routes.has(_key) and _distance <= float(_routes[_key].distance): return
	if samples.is_empty() or float(samples.back().time) < float(_last_pose.time): _append(_last_pose)
	_routes[_key] = {"distance": _distance, "samples": samples.duplicate(true)}
	_touch(_key)
	while _recent.size() > MAX_ROUTES:
		_routes.erase(_recent.pop_front())

func _touch(key: String) -> void:
	_recent.erase(key)
	_recent.append(key)

func pose_at(time: float) -> Dictionary:
	if playback.is_empty() or time < float(playback[0].time) or time > float(playback.back().time) + 0.000001: return {}
	var low := 0
	var high := playback.size() - 1
	while low < high:
		var middle := (low + high + 1) / 2
		if float(playback[middle].time) <= time: low = middle
		else: high = middle - 1
	var pose: Dictionary = playback[low].duplicate()
	if low + 1 < playback.size():
		var next: Dictionary = playback[low + 1]
		var weight := clampf((time - float(pose.time)) / (float(next.time) - float(pose.time)), 0.0, 1.0)
		pose.x = lerpf(float(pose.x), float(next.x), weight)
		pose.y = lerpf(float(pose.y), float(next.y), weight)
	return pose

func draw(camera: float) -> void:
	if not enabled or _practice_active() or game.state not in ["running", "paused", "upgrade_select"]: return
	var pose := pose_at(float(game.clock))
	if pose.is_empty(): return
	var screen_x := float(pose.x) - camera
	if screen_x < -100 or screen_x > 1380: return
	var animation := "crouch" if pose.slide else ("run" if pose.grounded else "jump")
	var frames: Array = game.art.animations[animation]
	var frame_index := posmod(int(float(game.clock) * 12), frames.size()) if game.motion_enabled else 0
	var texture: Texture2D = frames[frame_index]
	var height := 28.0 if pose.slide else 65.0
	var width := 48.0 if pose.slide else height * texture.get_width() / texture.get_height()
	game.draw_texture_rect(texture, Rect2(screen_x - width / 2.0, float(pose.y) - height, width, height), false, Color(0.45, 0.9, 1.0, 0.35))

