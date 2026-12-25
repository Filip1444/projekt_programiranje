extends RefCounted
## Short status strip. Training and mission guidance replace ordinary run stats.

const HEIGHT := 76
const MUTED := Color("9bb2cb")
const DIM := Color("263651")
const GOLD := Color("ffbe51")
var game: Node2D

func _init(owner_game: Node2D) -> void:
	game = owner_game

func draw() -> void:
	var g := game
	var daily: bool = g.challenge_modes.daily_active
	var practice: bool = g.practice.active
	var tint: Color = g.director.tint()
	g.draw_rect(Rect2(0, 0, 1280, HEIGHT), Color("070b19ed"))
	var length: float = g.director.LENGTH
	var distance: float = maxf(0, g.x - 100)
	var progress := fposmod(distance, length) / length
	var title: String = g.director.district_name()
	if daily:
		progress = distance / (g.challenge_modes.DAILY_FINISH_X - 100)
		title = "DAILY RUN"
	elif practice:
		title = g.practice.title()
		var finish: float = g.practice.opening.FINISH_X if g.practice.is_opening() else g.practice.finish_x
		progress = distance / (finish - 100)
	elif g.campaign.active:
		title = g.campaign.stage_name()
		if g.campaign.operation_id == "freightline":
			progress = distance / (g.campaign.transport.BOARDING_X - 100)
		elif g.warden.active: progress = 1.0
	g.draw_rect(Rect2(0, HEIGHT - 2, 1280, 2), DIM)
	g.draw_rect(Rect2(0, HEIGHT - 2, 1280 * clampf(progress, 0, 1), 2), tint)
	g.hud_text(title, Vector2(34, 24), 14, tint)
	g.hud_text("%d m" % int((distance if daily else g.x) / 10), Vector2(34, 56), 25)
	if practice:
		training()
	else:
		g.hud_text("SCORE", Vector2(242, 24), 14, MUTED)
		g.hud_text(str(int(g.progress.score)), Vector2(242, 56), 24)
		var color: Color = g.progress.color()
		g.hud_text("x%d FLOW" % g.progress.multiplier(), Vector2(394, 37), 19, color)
		var duration := 8.0 if g.director.has_upgrade("flow") else 6.0
		g.draw_rect(Rect2(394, 49, 112, 4), DIM)
		if g.progress.combo > 0: g.draw_rect(Rect2(394, 49, 112 * g.progress.combo_time / duration, 4), color)
		if daily: g.hud_text("%.2f s" % g.clock, Vector2(590, 46), 23, g.MINT)
		elif g.campaign.active and not g.warden.active:
			g.hud_text(g.campaign.objective_text(), Vector2(546, 44), 16, g.MINT)
		if g.ghost.enabled and not g.ghost.playback.is_empty() and g.clock >= g.ghost.playback.front().time and g.clock <= g.ghost.playback.back().time:
			g.hud_text(g.ghost.pace_text(), Vector2(1030, 694), 15, MUTED)
		if g.campaign.active and not g.challenge_modes.contract_id.is_empty():
			g.hud_text(g.challenge_modes.contract_status(), Vector2(36, 694), 15, GOLD)
	if g.phase_timer > 0 or (g.phase_charges > 0 and not practice):
		g.art.sprite(g, "phase", Rect2(837, 22, 32, 32))
		var phase: String = "%.1f s" % g.phase_timer if g.phase_timer > 0 else g.controls.caption("phase")
		g.hud_text(phase, Vector2(876, 45), 16, g.MINT)
	if g.combat_mode:
		combat()
	elif not practice or (g.practice.is_opening() and g.practice.opening.pursuit_active):
		g.hud_text("LEAD", Vector2(1150, 24), 14, MUTED)
		g.hud_text("%d m" % int(maxf(0, g.lead) / 10), Vector2(1150, 56), 24, g.MINT if g.lead > 100 else Color("ff876b"))
	if g.notice_time > 0 and not g.warden.active and not g.grapple.active:
		var size := roundi(18 * g.controls.hud_size)
		var width: float = g.font.get_string_size(g.notice, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 32
		var alpha := minf(1, g.notice_time * 4)
		g.draw_rect(Rect2((1280 - width) / 2, 91, width, 35), Color(g.INK, alpha * 0.94))
		g.text_at(g.notice, Vector2((1280 - width) / 2 + 16, 115), size, Color(g.MINT, alpha))

func training() -> void:
	var practice = game.practice
	if not practice.is_opening() or not practice.opening.pursuit_active:
		game.hud_text("%d / %d" % [practice.completed, 5 if practice.is_opening() else 3], Vector2(1150, 46), 22, game.MINT)
	if practice.id == "grapple": return
	game.hud_text(practice.hint(), Vector2(245, 45), 17, game.CREAM)

func combat() -> void:
	var gun = game.gunplay
	var loading: bool = gun.reload_timer > 0
	game.hud_text("RELOAD" if loading else "AMMO", Vector2(990, 24), 14, GOLD if loading else MUTED)
	for i in gun.MAGAZINE_SIZE:
		game.draw_rect(Rect2(990 + i * 16, 36, 10, 18), game.MINT if i < gun.ammo else DIM)
	if loading:
		game.draw_rect(Rect2(990, 57, 90 * (1 - gun.reload_timer / gun.RELOAD_TIME), 3), GOLD)
	game.hud_text("ARMOR", Vector2(1150, 24), 14, MUTED)
	for i in 3:
		var tint: Color = game.MINT if gun.health > 1 else Color("ff876b")
		game.draw_rect(Rect2(1150 + i * 31, 36, 26, 18), tint if i < gun.health else DIM)
