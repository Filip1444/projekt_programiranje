extends RefCounted
## Draws the course, runner and pursuit. Rules and movement stay in runner.gd.

const STATE := preload("res://game_state.gd")
var game: Node2D

func _init(owner_game: Node2D) -> void: game = owner_game

func draw() -> void:
	var camera: float = game.x - 340.0
	game.draw_set_transform(Vector2(sin(game.clock * 110) * game.shake, cos(game.clock * 91) * game.shake) if game.controls.use_shake else Vector2.ZERO)
	var area: int = game.city_district()
	var skyline_tint: Color = game.director.TINTS[area % game.director.TINTS.size()]
	game.art.skyline(game, camera + game.ambience * 18 if game.state in STATE.CITY_MENUS else camera, game.course_seed, skyline_tint, area, game.clock, game.motion_enabled)
	if game.state in STATE.FULL_MENUS:
		game.draw_set_transform(Vector2.ZERO)
		return
	if game.campaign.active and game.campaign.operation_id == "freightline":
		game.campaign.transport.draw_deck(camera)
	else:
		var start: float = minf(-1000, game.x - 1600)
		for gap in game.parkour.visible_gaps(game.gaps):
			game.art.roof(game, start - camera, gap.x - start, camera)
			start = gap.y
		game.art.roof(game, start - camera, game.x + 2000 - start, camera)
	for platform in game.raised_platforms():
		var px: float = platform.position.x - camera
		if px + platform.size.x < 0 or px > 1280: continue
		game.art.sprite(game, "36", Rect2(px, platform.position.y, platform.size.x, 16))
		game.draw_line(Vector2(px, platform.position.y), Vector2(px + platform.size.x, platform.position.y), Color("ff4fa3"), 3)
		game.draw_line(Vector2(px, platform.position.y + 16), Vector2(px + platform.size.x, platform.position.y + 16), Color("6c3478"), 2)
	for route in game.routes:
		var rx: float = route.start - camera
		if rx > 1400 or rx < -1200: continue
		game.draw_line(Vector2(rx + 90, game.FLOOR), Vector2(rx + 90, game.FLOOR - route.h1), Color("ff4fa3"), 4)
		game.markers.climb(Vector2(rx + 90, game.FLOOR - 48))
	game.parkour.draw(camera)
	game.crossings.draw(camera)
	for pickup in game.pickups:
		if pickup.taken: continue
		var pos: Vector2 = pickup.pos - Vector2(camera, 0)
		if pos.x < -80 or pos.x > 1360: continue
		var bob: float = sin(game.clock * 4 + pickup.pos.x) * 4 if game.motion_enabled else 0.0
		game.draw_circle(pos, 25, Color(0.24, 0.95, 0.95, 0.10))
		game.art.sprite(game, "phase", Rect2(pos + Vector2(-17, -17 + bob), Vector2(34, 34)))
	for gap in game.gaps:
		var gx: float = gap.x - camera
		if gx > -220 and gx < 1400:
			game.draw_line(Vector2(gx - 60, game.FLOOR - 3), Vector2(gx - 12, game.FLOOR - 3), Color.WHITE if game.controls.contrast else game.MINT, 7 if game.controls.contrast else 4)
	for obstacle in game.obstacles:
		var ox: float = obstacle.x - camera
		if ox < -120 or ox > 1400: continue
		if obstacle.get("billboard", false):
			game.parkour.draw_billboard(ox)
			continue
		if game.controls.contrast: game.draw_rect(Rect2(ox - 3, game.FLOOR - (56 if obstacle.kind == "crate" else 125), 54 if obstacle.kind == "crate" else 100, 59 if obstacle.kind == "crate" else 94), Color.WHITE)
		if obstacle.kind == "crate":
			game.art.sprite(game, "58", Rect2(ox, game.FLOOR - 53, 48, 53))
			game.draw_rect(Rect2(ox, game.FLOOR - 53, 48, 53), Color("ff4fa3"), false, 1)
			game.markers.chevron(Vector2(ox + 24, game.FLOOR - 31), Vector2.UP, game.MINT)
		else:
			game.art.sprite(game, "60", Rect2(ox, game.FLOOR - 122, 94, 88))
			game.draw_rect(Rect2(ox, game.FLOOR - 122, 94, 88), Color("ff4fa3"), false, 1)
			game.art.sprite(game, "36", Rect2(ox, game.FLOOR - 43, 94, 9), Color("f3bf75"))
			game.markers.chevron(Vector2(ox + 47, game.FLOOR - 56), Vector2.DOWN, game.MINT)
	var cx: float = game.x - game.lead
	var cy: float = game.FLOOR
	for point in game.trails:
		if point.x >= cx:
			cy = minf(point.y, game.FLOOR + 25)
			break
	var enemy_slide := false
	for obstacle in game.obstacles:
		if obstacle.kind == "beam" and cx > obstacle.x - 20 and cx < obstacle.x + 114: enemy_slide = true
	var courier_chase: bool = game.practice.is_opening() and game.practice.opening.pursuit_active
	if not game.combat_mode and (not game.practice.active or courier_chase):
		game.art.character(game, Vector2(cx - camera, cy), game.clock - 0.12, enemy_slide, cy < game.FLOOR - 5, true)
	if game.shot_warning > 0:
		var warning_color: Color = Color.WHITE if game.controls.contrast else Color(1, 0.25, 0.5, 0.65)
		for i in range(0, 520, 24):
			game.draw_line(Vector2(cx - camera + 32 + i, game.shot_y), Vector2(cx - camera + 44 + i, game.shot_y), warning_color, 3 if game.controls.contrast else 2)
		game.text_at("JUMP" if game.shot_low else "SLIDE", Vector2(380, game.shot_y - 14), 18, Color.WHITE if game.controls.contrast else Color("ff8cc8"))
	for bullet in game.bullets:
		var pos: Vector2 = Vector2(bullet.x - camera, bullet.y)
		game.draw_line(pos - Vector2(25, 0), pos, Color("ff2c6d"), 8)
		game.draw_line(pos - Vector2(20, 0), pos, Color("fff0fa"), 2)
	if game.phase_timer > 0:
		game.draw_circle(Vector2(340, game.y - 32), 43, Color(0.24, 0.96, 0.95, 0.1))
	if game.motion_enabled and game.state == "running":
		for i in range(maxi(0, game.trails.size() - 12), game.trails.size() - 1):
			var alpha := float(i - maxi(0, game.trails.size() - 12) + 1) / 12.0 * 0.7
			game.draw_line(game.trails[i] - Vector2(camera, 14), game.trails[i + 1] - Vector2(camera, 14), Color(game.progress.color(), alpha), 3)
	game.signals.draw(camera)
	game.ghost.draw(camera)
	game.campaign.draw(camera)
	if game.warden.active: game.warden.draw(camera)
	if game.grapple.active: game.crossings.draw_cable(camera)
	var action: String = "wallrun" if game.wallrun_timer > 0 else ("kick" if game.wallkick_timer > 0 else ("vault" if game.vault_timer > 0 else ("roll" if game.roll_timer > 0 else ("land" if game.landing_squash > 0 else ""))))
	if game.combat_mode and action == "" and not game.slide and game.gunplay.cooldown > 0.1: action = "armed" if game.grounded else "armed_air"
	if action.is_empty() and not game.grounded: action = "rise" if game.vy < -110.0 else ("fall" if game.vy > 110.0 else "apex")
	var pose_progress := -1.0
	match action:
		"wallrun": pose_progress = 1.0 - game.wallrun_timer / 0.24
		"kick": pose_progress = 1.0 - game.wallkick_timer / 0.28
		"vault": pose_progress = 1.0 - game.vault_timer / 0.42
		"roll": pose_progress = 1.0 - game.roll_timer / 0.36
		"land": pose_progress = 1.0 - game.landing_squash / 0.12
		"armed", "armed_air": pose_progress = clampf((0.32 - game.gunplay.cooldown) / 0.22, 0, 1)
	var camera_offset: Vector2 = Vector2(sin(game.clock * 110) * game.shake, cos(game.clock * 91) * game.shake) if game.controls.use_shake else Vector2.ZERO
	game.art.draw_original_character(game, Vector2(340, game.y), game.clock, game.slide, not game.grounded, game.stumble > 0, false, action, game.phase_timer > 0, pose_progress, game.motion_enabled, camera_offset)
	if game.combat_mode: game.gunplay.draw(camera)
	if game.phase_pulse > 0 and game.motion_enabled:
		game.draw_arc(Vector2(340, game.y - 32), 35 + (0.6 - game.phase_pulse) * 60, 0, TAU, 40, Color(0.24, 0.96, 0.95, game.phase_pulse), 3)
	for p in game.particles: game.draw_circle(Vector2(p.pos.x - camera, p.pos.y), 2, Color(p.get("color", game.CREAM), minf(1, p.life * 2)))
	game.draw_set_transform(Vector2.ZERO)
	if game.state in STATE.OVERLAYS: return
	if game.practice.is_opening(): game.practice.opening.draw(camera)
	if game.challenge_modes.daily_active:
		var finish_x: float = game.challenge_modes.DAILY_FINISH_X - camera
		if finish_x > 0 and finish_x < 1280:
			game.markers.finish(finish_x, game.MINT, true)
	var marker_x: float = game.run_best_distance * 10.0 - camera
	if not game.practice.active and game.run_best_distance > 0 and marker_x > 0 and marker_x < 1280:
		game.markers.finish(marker_x, Color("ffbe51"), false)
	game.hud.draw()
	game.radio.draw()
	if game.flash > 0 and game.controls.flash_strength > 0:
		game.draw_rect(Rect2(0, game.hud.HEIGHT, 1280, 720 - game.hud.HEIGHT), Color(0.95, 0.3, 0.15, game.flash * 0.5 * game.controls.flash_strength))
