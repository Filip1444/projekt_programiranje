extends RefCounted

# Session-only trajectories. Adaptive thinning keeps the whole route in bounded memory.
const STATE := preload("res://game_state.gd")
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
	if game.state != "running" or game.level.active or _key.is_empty(): return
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

func pace_text() -> String:
	if not enabled: return "GHOST / OFF"
	var pose := pose_at(float(game.clock))
	if pose.is_empty(): return "GHOST / FINISHED" if not playback.is_empty() and game.clock > float(playback.back().time) else "GHOST / READY ON RETRY"
	var metres := (float(game.x) - float(pose.x)) / 10.0
	if absf(metres) < 0.05: return "GHOST / LEVEL"
	return "GHOST / %.1f m %s" % [absf(metres), "AHEAD" if metres > 0 else "BEHIND"]

func draw(camera: float) -> void:
	if not enabled or game.level.active or game.state not in STATE.LIVE_RUN: return
	var pose := pose_at(float(game.clock))
	if pose.is_empty(): return
	var screen_x := float(pose.x) - camera
	if screen_x < -100 or screen_x > 1380: return
	game.runner_art.draw_ghost(game, Vector2(screen_x, float(pose.y)), pose.slide, pose.grounded)
