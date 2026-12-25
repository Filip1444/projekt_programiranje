extends RefCounted
## Short status strip. Story levels show their own status instead of run stats.

const HEIGHT := 76
const MUTED := Color("9bb2cb")
const DIM := Color("263651")
var game: Node2D

func _init(owner_game: Node2D) -> void:
	game = owner_game

func draw() -> void:
	var g := game
	var in_level: bool = g.level.active
	var tint: Color = g.director.tint()
	g.draw_rect(Rect2(0, 0, 1280, HEIGHT), Color("070b19ed"))
	var length: float = g.director.LENGTH
	var distance: float = maxf(0, g.x - 100)
	var progress := fposmod(distance, length) / length
	var title: String = g.director.district_name()
	if in_level:
		title = g.level.title()
		progress = distance / (g.level.finish_x - 100)
		if g.district_course.last != null: progress = g.district_course.last.progress()
	g.draw_rect(Rect2(0, HEIGHT - 2, 1280, 2), DIM)
	g.draw_rect(Rect2(0, HEIGHT - 2, 1280 * clampf(progress, 0, 1), 2), tint)
	g.hud_text(title, Vector2(34, 24), 14, tint)
	g.hud_text("%d m" % int(g.x / 10), Vector2(34, 56), 25)
	if in_level:
		g.district_course.draw_status()
		g.hud_text(g.level.hint(), Vector2(245, 45), 17, g.CREAM)
	else:
		g.hud_text("SCORE", Vector2(242, 24), 14, MUTED)
		g.hud_text(str(int(g.progress.score)), Vector2(242, 56), 24)
		var color: Color = g.runner_color()
		g.hud_text("x%d FLOW" % g.progress.multiplier(), Vector2(394, 37), 19, color)
		var duration := 8.0 if g.director.has_upgrade("flow") else 6.0
		g.draw_rect(Rect2(394, 49, 112, 4), DIM)
		if g.progress.combo > 0: g.draw_rect(Rect2(394, 49, 112 * g.progress.combo_time / duration, 4), color)
		if g.ghost.enabled and not g.ghost.playback.is_empty() and g.clock >= g.ghost.playback.front().time and g.clock <= g.ghost.playback.back().time:
			g.hud_text(g.ghost.pace_text(), Vector2(1030, 694), 15, MUTED)
	if g.can_entangle() or g.entangled_time > 0:
		# The key when it is ready, the time left while it lasts, then the wait.
		var active: bool = g.entangled_time > 0
		var ready: bool = g.entangle_ready()
		var glow: Color = g.MINT if active or ready else MUTED
		g.art.sprite(g, "entanglement", Rect2(782, 18, 32, 32), Color.WHITE if active or ready else Color(0.5, 0.55, 0.7, 0.7))
		var words: String = "%.1f s" % g.entangled_time if active else (g.controls.caption("phase") if ready else "%d s" % ceili(g.entangle_wait))
		g.hud_text(words, Vector2(821, 41), 16, glow)
		var part: float = g.entangled_time / g.ENTANGLED if active else 1.0 - g.entangle_wait / g.ENTANGLE_COOLDOWN
		g.draw_rect(Rect2(782, 57, 96, 4), DIM)
		g.draw_rect(Rect2(782, 57, 96 * clampf(part, 0, 1), 4), glow)
	if not in_level:
		g.hud_text("LEAD", Vector2(1150, 24), 14, MUTED)
		g.hud_text("%d m" % int(maxf(0, g.lead) / 10), Vector2(1150, 56), 24, g.MINT if g.lead > 100 else Color("ff876b"))
	if g.notice_time > 0 and not g.grapple.active:
		var size := roundi(18 * g.controls.hud_size)
		var width: float = g.font.get_string_size(g.notice, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 32
		var alpha := minf(1, g.notice_time * 4)
		g.draw_rect(Rect2((1280 - width) / 2, 91, width, 35), Color(g.INK, alpha * 0.94))
		g.text_at(g.notice, Vector2((1280 - width) / 2 + 16, 115), size, Color(g.MINT, alpha))
