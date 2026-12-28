extends RefCounted

const TOKEN_RADIUS := 7.0
const RETAIN_BEHIND := 1500.0
## How far a magnet reaches, and how fast it pulls.
const PULL := 260.0
const PULL_SPEED := 1000.0
const LOOK_AHEAD := 6000.0
var game
var collected := 0
var completed := 0
var streak := 0
var tokens: Array = []
# IDs expire with their geometry; geometry behind the runner cannot respawn.
var seen_ids: Dictionary = {}
var groups: Dictionary = {}
var previous_half := 32.5

func _init(owner_game) -> void:
	game = owner_game
	reset()

func reset() -> void:
	collected = 0
	completed = 0
	streak = 0
	tokens.clear()
	seen_ids.clear()
	groups.clear()
	previous_half = 12.5 if game.slide else 32.5

func _add_group(id: String, positions: Array) -> void:
	var last_x: float = positions.back().x
	if seen_ids.has(id) or last_x < game.x - 64 or positions[0].x > game.x + LOOK_AHEAD:
		return
	seen_ids[id] = last_x
	groups[id] = {"remaining": positions.size(), "end": last_x, "resolved": false}
	for pos in positions:
		tokens.append({"pos": pos, "group": id, "taken": false})

func _generate() -> void:
	for route in game.routes:
		var start: float = route.start
		for section in 2:
			var height: float = route.h1 if section == 0 else route.h2
			var offsets: Array = [150.0, 260.0, 370.0] if section == 0 else [625.0, 745.0, 865.0]
			var positions: Array = []
			for offset in offsets:
				positions.append(Vector2(start + offset, game.FLOOR - height - 30))
			_add_group("upper:%s:%d" % [str(start), section], positions)
	for gap in game.gaps:
		# Branch gaps belong to the upper route; their ground arc would be
		# obstructed by platforms. Ordinary gaps fit the real jump envelope.
		var under_route := false
		for route in game.routes:
			if gap.x >= route.start and gap.y <= route.end:
				under_route = true
				break
		if under_route or gap.y - gap.x > 210 or gap.y - gap.x < 80: continue
		var positions: Array = []
		for fraction in [0.0, 0.5, 1.0]:
			var px: float = lerpf(gap.x, gap.y, fraction)
			var time: float = (px - gap.x + 40.0) / game.SPEED
			positions.append(Vector2(px, game.FLOOR + game.JUMP * time + 0.5 * game.GRAVITY * time * time - 32.5))
		_add_group("gap:%s:%s" % [str(gap.x), str(gap.y)], positions)

func _swept_hit(pos: Vector2, from: Vector2, to: Vector2, old_half: float, new_half: float) -> bool:
	# Clip against the four linearly moving body bounds, expanded by the
	# diamond radius. This also handles body height changing during a slide.
	var start_distances := [pos.x - from.x + 13 + TOKEN_RADIUS, from.x - pos.x + 13 + TOKEN_RADIUS,
		pos.y - from.y + old_half + TOKEN_RADIUS, from.y - pos.y + old_half + TOKEN_RADIUS]
	var end_distances := [pos.x - to.x + 13 + TOKEN_RADIUS, to.x - pos.x + 13 + TOKEN_RADIUS,
		pos.y - to.y + new_half + TOKEN_RADIUS, to.y - pos.y + new_half + TOKEN_RADIUS]
	var enter := 0.0
	var leave := 1.0
	for side in 4:
		var a: float = start_distances[side]
		var b: float = end_distances[side]
		if a < 0 and b < 0: return false
		if a < 0: enter = maxf(enter, -a / (b - a))
		elif b < 0: leave = minf(leave, a / (a - b))
	return enter <= leave

func update(previous_pos: Vector2, dt: float = 0.0) -> void:
	var half := 12.5 if game.slide else 32.5
	if game.state != "running" or game.level.active:
		previous_half = half
		return
	_generate()
	var current := Vector2(game.x, game.y - half)
	var magnet: bool = game.director.has_upgrade("magnet")
	for token in tokens:
		if magnet and not token.taken and token.pos.distance_to(current) < PULL:
			token.pos = token.pos.move_toward(current, PULL_SPEED * dt)
		if token.taken or not _swept_hit(token.pos, previous_pos, current, previous_half, half): continue
		token.taken = true
		collected += 1
		var worth := 50 if magnet else 25
		game.progress.score += worth
		game.progress.feedback = "SIGNAL +%d" % worth
		game.progress.feedback_time = 1.0
		if game.motion_enabled: game.burst(token.pos, 4, Color("ffce72"))
		var group: Dictionary = groups[token.group]
		group.remaining -= 1
		game.play_sound("pickup")
		if group.remaining == 0 and not group.resolved:
			group.resolved = true
			completed += 1
			streak += 1
			game.award_style("SIGNAL TRAIL", 150)
	for group in groups.values():
		if not group.resolved and group.end < game.x - 30:
			group.resolved = true
			streak = 0
	var cutoff: float = game.x - RETAIN_BEHIND
	tokens = tokens.filter(func(token): return token.pos.x >= cutoff)
	for id in seen_ids.keys():
		if seen_ids[id] < cutoff:
			seen_ids.erase(id)
			groups.erase(id)
	previous_half = half

func draw(camera: float) -> void:
	if game.level.active: return
	for token in tokens:
		if token.taken: continue
		var pos: Vector2 = token.pos - Vector2(camera, 0)
		if pos.x < -20 or pos.x > 1400: continue
		if game.motion_enabled: pos.y += sin(game.clock * 3.0 + token.pos.x * 0.015) * 2.0
		game.draw_circle(pos, 13, Color(1.0, 0.76, 0.3, 0.09))
		var diamond := PackedVector2Array([pos + Vector2(0, -7), pos + Vector2(6, 0), pos + Vector2(0, 7), pos + Vector2(-6, 0)])
		game.draw_colored_polygon(diamond, Color("ffce72"))
		game.draw_line(pos + Vector2(-2, 0), pos + Vector2(2, 0), Color("fff5cf"), 2)
