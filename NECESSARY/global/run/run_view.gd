extends RefCounted
## Draws the course, runner and pursuit. Rules and movement stay in runner.gd.

const LIVELY := preload("res://global/city/liveliness.gd")
const CITY_SMOKE := Color("8f9fd6")
const STATE := preload("res://global/app/game_state.gd")
## The flag at your record shows at the edge about seven seconds ahead.
const NEAR_RECORD := 2500.0
var game: Node2D

var smoke: RefCounted

func _init(owner_game: Node2D) -> void:
	game = owner_game
	smoke = preload("res://global/run/gap_smoke.gd").new(owner_game)

func draw() -> void:
	if game.state == "story_scene":
		game.story.stage.draw()
		return
	if game.state == "story_end":
		game.story.ending.draw()
		return
	var camera: float = game.x - game.view_x
	game.draw_set_transform(Vector2(sin(game.clock * 110) * game.shake, cos(game.clock * 91) * game.shake) if game.controls.use_shake else Vector2.ZERO)
	var area: int = game.city_district()
	var skyline_tint: Color = game.director.TINTS[area % game.director.TINTS.size()]
	var district: RefCounted = game.district_course if game.story.active else null
	if district != null: district.draw_back(camera + game.ambience * 18 if game.state in STATE.CITY_MENUS else camera)
	else: game.art.skyline(game, camera + game.ambience * 18 if game.state in STATE.CITY_MENUS else camera, game.course_seed, skyline_tint, area, game.clock, game.motion_enabled)
	if game.state in STATE.FULL_MENUS:
		game.draw_set_transform(Vector2.ZERO)
		return
	var last: RefCounted = district.last if district != null else null
	if last != null: last.draw_back(camera)
	var start: float = minf(-1000, game.x - 1600)
	for gap in game.parkour.visible_gaps(game.gaps):
		if district != null: district.draw_roof(start - camera, gap.x - start, camera)
		else: game.art.roof(game, start - camera, gap.x - start, camera)
		start = gap.y
	if district != null: district.draw_roof(start - camera, game.x + 2000 - start, camera)
	else: game.art.roof(game, start - camera, game.x + 2000 - start, camera)
	if district != null: district.draw_props(camera)
	for platform in game.raised_platforms():
		var px: float = platform.position.x - camera
		if px + platform.size.x < 0 or px > 1280 or (district != null and platform.size.y < 16): continue
		if district != null:
			district.draw_ledge(px, platform)
			continue
		game.art.ledge(game, Rect2(px, platform.position.y, platform.size.x, 16))
		game.draw_line(Vector2(px, platform.position.y), Vector2(px + platform.size.x, platform.position.y), Color("ff4fa3"), 3)
		game.draw_line(Vector2(px, platform.position.y + 16), Vector2(px + platform.size.x, platform.position.y + 16), Color("6c3478"), 2)
	smoke.draw(game.parkour.visible_gaps(game.gaps), camera, district.smoke if district != null else CITY_SMOKE)
	for route in game.routes:
		var rx: float = route.start - camera
		if rx > 1400 or rx < -1200: continue
		game.draw_line(Vector2(rx + 90, game.FLOOR), Vector2(rx + 90, game.FLOOR - route.h1), Color("ff4fa3"), 4)
		game.markers.climb(Vector2(rx + 90, game.FLOOR - 48))
	game.parkour.draw(camera)
	game.crossings.draw(camera)
	for gap in game.gaps:
		var gx: float = gap.x - camera
		if gx > -220 and gx < 1400 and (last == null or last.jumpable(gap)):
			game.draw_line(Vector2(gx - 60, game.FLOOR - 3), Vector2(gx - 12, game.FLOOR - 3), Color.WHITE if game.controls.contrast else game.MINT, 7 if game.controls.contrast else 4)
	for obstacle in game.obstacles:
		var ox: float = obstacle.x - camera
		if ox < -120 or ox > 1400: continue
		if obstacle.get("smashed", false): continue
		if obstacle.has("skin"):
			district.draw_obstacle(obstacle, ox)
			continue
		if obstacle.get("billboard", false):
			game.parkour.draw_billboard(ox)
			continue
		if game.controls.contrast: game.draw_rect(Rect2(ox - 3, game.FLOOR - (56 if obstacle.kind == "crate" else 139), 54 if obstacle.kind == "crate" else 100, 59 if obstacle.kind == "crate" else 94), Color.WHITE)
		if obstacle.kind == "crate":
			game.art.sprite(game, "crate", Rect2(ox, game.FLOOR - 53, 48, 53))
			game.draw_rect(Rect2(ox, game.FLOOR - 53, 48, 53), Color("ff4fa3"), false, 1)
			if game.motion_enabled: LIVELY.light(game, Vector2(ox + 6, game.FLOOR - 47), game.MINT, 1.6, obstacle.x)
			game.markers.chevron(Vector2(ox + 24, game.FLOOR - 31), Vector2.UP, game.MINT)
		else:
			game.art.sprite(game, "duct", Rect2(ox, game.FLOOR - 136, 94, 88))
			if game.motion_enabled: LIVELY.fans(game, Vector2(ox, game.FLOOR - 136))
			if game.motion_enabled: LIVELY.steam(game, Vector2(ox + 80, game.FLOOR - 132), obstacle.x)
			game.draw_rect(Rect2(ox, game.FLOOR - 136, 94, 88), Color("ff4fa3"), false, 1)
			game.markers.chevron(Vector2(ox + 47, game.FLOOR - 70), Vector2.DOWN, game.MINT)
	var cx: float = game.x - game.lead
	if not game.level.active:
		game.art.drone(game, Vector2(cx - camera, game.drone_y), game.clock, "hunter", game.shot_warning > 0)
	if game.shot_warning > 0:
		var warning_color: Color = Color.WHITE if game.controls.contrast else Color(1, 0.25, 0.5, 0.65)
		# The line lights up as the gun reaches it.
		warning_color.a *= clampf(1.0 - absf(game.drone_y + game.art.HUNTER_GUN.y - game.shot_y) / 12.0, 0, 1)
		for i in range(6, 520, 24):
			game.draw_line(Vector2(cx - camera + 32 + i, game.shot_y), Vector2(cx - camera + 44 + i, game.shot_y), warning_color, 3 if game.controls.contrast else 2)
	for bullet in game.bullets:
		var pos: Vector2 = Vector2(bullet.x - camera, bullet.y)
		game.draw_line(pos - Vector2(25, 0), pos, Color("ff2c6d"), 8)
		game.draw_line(pos - Vector2(20, 0), pos, Color("fff0fa"), 2)
	if game.entangled_time > 0:
		# Two states of one runner, drawing together as the time runs out.
		var apart: float = game.runner_art.apart(game)
		for side in [-1.0, 1.0]:
			game.draw_arc(Vector2(game.view_x + side * apart, game.y - 32), 40, 0, TAU, 32, Color(0.24, 0.96, 0.95, 0.28) if side < 0 else Color(0.72, 0.5, 1, 0.28), 2)
	if game.motion_enabled and game.state == "running":
		for i in range(maxi(0, game.trails.size() - 12), game.trails.size() - 1):
			var alpha := float(i - maxi(0, game.trails.size() - 12) + 1) / 12.0 * 0.7
			game.draw_line(game.trails[i] - Vector2(camera, 14), game.trails[i + 1] - Vector2(camera, 14), Color(game.runner_color(), alpha), 3)
	if district != null:
		district.pieces.draw_over(camera)
		district.draw_boss(camera)
		if last != null: last.draw_over(camera)
	game.cues.draw()
	game.signals.draw(camera)
	game.ghost.draw(camera)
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
		"armed", "armed_air": pose_progress = clampf((game.gunplay.interval - game.gunplay.cooldown) / 0.22, 0, 1)
	if not game.level.active: draw_upgrades()
	draw_sparks(camera)
	game.runner_art.draw(game, game.runner_id(), game.defeat.place() if game.defeat.shown() else Vector2(game.view_x, game.y), action, pose_progress)
	game.story.draw_shell()
	if game.combat_mode: game.gunplay.draw(camera)
	if game.entangle_pulse > 0 and game.motion_enabled:
		game.draw_arc(Vector2(game.view_x, game.y - 32), 35 + (0.6 - game.entangle_pulse) * 60, 0, TAU, 40, Color(0.24, 0.96, 0.95, game.entangle_pulse), 3)
	for p in game.particles:
		if not p.has("roof"): game.draw_circle(Vector2(p.pos.x - camera, p.pos.y), 2, Color(p.get("color", game.CREAM), minf(1, p.life * 2)))
	game.draw_set_transform(Vector2.ZERO)
	if game.state in STATE.OVERLAYS: return
	var marker_x: float = game.run_best_distance * 10.0 - camera
	if not game.level.active and game.run_best_distance > 0 and marker_x > 0 and marker_x < 1280:
		game.markers.finish(marker_x, Color("ffbe51"), false)
	elif not game.level.active and game.run_best_distance > 0 and marker_x >= 1280 and marker_x < 1280 + NEAR_RECORD:
		var box: Rect2 = game.markers.beyond(game.FLOOR - 122, 1 - (marker_x - 1280) / NEAR_RECORD, Color("ffbe51"))
		var foot := box.position + Vector2(32, 66)
		game.draw_line(foot - Vector2(0, 50), foot, Color("ffbe51"), 3)
		game.draw_colored_polygon(PackedVector2Array([foot - Vector2(0, 50), foot + Vector2(30, -38), foot - Vector2(0, 26)]), Color("ffbe51"))
	if district == null or not district.hides_hud():
		game.hud.draw()
		game.radio.draw()
	if last != null: last.draw_card()
	if game.story.active and game.story.opening > 0: game.draw_rect(Rect2(0, 0, 1280, 720), Color(0.01, 0.012, 0.03, game.story.opening / game.story.OPENING))
	if district != null: district.draw_front()
	if game.flash > 0 and game.controls.flash_strength > 0:
		game.draw_rect(Rect2(0, 0, 1280, 720), Color(0.95, 0.3, 0.15, game.flash * 0.5 * game.controls.flash_strength))

## A shield that is ready, and the line that pulls the runner out of a fall.
func draw_upgrades() -> void:
	var director = game.director
	var body := Vector2(game.view_x, game.y - 32)
	if director.shield_ready:
		var turn: float = game.clock * 1.5 if game.motion_enabled else 0.0
		for i in 3: game.draw_arc(body, 46, turn + i * TAU / 3, turn + i * TAU / 3 + 1.5, 12, Color(game.MINT, 0.6), 3)
	if director.rescue > 0:
		var fade: float = director.rescue / director.RESCUE
		game.draw_line(Vector2(body.x, 0), body, Color(game.MINT, fade * 0.3), 12)
		game.draw_line(Vector2(body.x, 0), body, Color(1, 1, 1, fade), 3)

## Behind the runner, so the body stays readable.
## Where a long slide glows. In TRACE's fight the runner is not at the usual place.
func slide_heel() -> Vector2: return Vector2(game.view_x + 31, game.y - 2)

func draw_sparks(camera: float) -> void:
	if game.motion_enabled and game.slide_time > game.HOT_SLIDE:
		var heat: float = clampf((game.slide_time - game.HOT_SLIDE) / 0.8, 0, 1)
		var heel := slide_heel()
		game.draw_circle(heel, 5 + heat * 5, Color(1, 0.55, 0.15, 0.12 + heat * 0.14))
		game.draw_rect(Rect2(heel - Vector2(3, 1), Vector2(6, 3)), Color("fff0b0"))
	for p in game.particles:
		if not p.has("roof"): continue
		# Streaks that point the way they fly past the runner.
		var at := Vector2(p.pos.x - camera, p.pos.y)
		game.draw_line(at, at - (p.vel - Vector2(game.SPEED, 0)) * 0.018, Color(p.color, minf(1, p.life * 5)), 2)
