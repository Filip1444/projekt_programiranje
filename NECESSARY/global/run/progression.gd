extends RefCounted
## Style points and Flow of the current run, and the best scores.
## Saves from older versions also hold challenges, trail colors, operation and
## daily records. The game no longer reads them, and leaves them in the file.

var score := 0.0
var combo := 0
var best_combo := 0
## Highest Flow multiplier. An upgrade raises it.
var cap := 5
var combo_time := 0.0
var recent_moves: Array[String] = []
var varied_moves := 0
var feedback := ""
var feedback_time := 0.0
var best_scores := {"easy": 0, "normal": 0, "hunted": 0}
var last_break_reason := ""

func reset_run() -> void:
	recent_moves.clear()
	varied_moves = 0
	score = 0
	cap = 5
	combo = 0
	best_combo = 0
	combo_time = 0
	feedback_time = 0
	last_break_reason = ""

func multiplier() -> int:
	return mini(cap, 1 + int(combo * 0.25))

func tick(dt: float) -> void:
	combo_time = maxf(0, combo_time - dt)
	feedback_time = maxf(0, feedback_time - dt)
	if combo_time == 0 and combo > 0:
		combo = 0
		recent_moves.clear()
		varied_moves = 0

func add_style(label: String, points: int) -> void:
	combo += 1
	best_combo = maxi(best_combo, combo)
	combo_time = 6.0
	var kind := label
	match label:
		"SHOT DODGE", "NEAR MISS": kind = "DODGE"
		"HIGH ROUTE", "HIGH ROUTE COMPLETE": kind = "HIGH ROUTE"
	var repeat_count := recent_moves.count(kind)
	recent_moves.append(kind)
	if recent_moves.size() > 5: recent_moves.pop_front()
	var distinct := {}
	for move in recent_moves: distinct[move] = true
	varied_moves = distinct.size()
	var factor := 1.0
	var detail := ""
	if repeat_count >= 2:
		factor = maxf(0.55, 1.0 - 0.15 * (repeat_count - 1))
		detail = " / REPEAT"
	elif varied_moves >= 3 and repeat_count == 0:
		factor = 1.15 if varied_moves == 3 else 1.25
		detail = " / VARIETY"
	var earned := roundi(points * multiplier() * factor)
	score += earned
	feedback = "%s +%d%s" % [label, earned, detail]
	feedback_time = 1.4

func break_combo(reason: String = "") -> void:
	recent_moves.clear()
	varied_moves = 0
	if not reason.is_empty(): last_break_reason = reason
	if combo > 0:
		feedback = "FLOW BROKEN"
		feedback_time = 1.4
	combo = 0
	combo_time = 0

func restore(config: ConfigFile) -> void:
	best_scores.merge(config.get_value("records", "style_scores", {}), true)

func save_to(config: ConfigFile) -> void:
	config.set_value("records", "style_scores", best_scores)
