extends RefCounted
## The only instruction in the game: the key itself, over the runner, the first time it is
## needed. Pressing it once makes it go away for good. Everything else is learned by looking.

const DARK := Color("0d192e")
const AHEAD := 430.0

var game: Node2D
const SWING := ["grapple", "letgo", "deck"]
var learned := {}
## Learned once and then got wrong. Worth showing again, also after a retry.
var missed := {}

func _init(owner_game: Node2D) -> void: game = owner_game

## A player who got this far has used the key before.
func known(action: String) -> bool:
	if game.story.active and missed.has(action): return false
	# The two halves of a swing after the hook has caught. Only explained once they went wrong.
	if action in ["letgo", "deck"]: return true
	if learned.has(action): return true
	if action == "haul": return false
	if not game.story.active: return game.story.furthest > 0 or game.progress.best_scores.values().max() > 0
	return game.story.furthest > game.story.index or action in ["jump", "slide", "pad"] and game.story.index > 0

func learn(action: String) -> void:
	learned[action] = true
	missed.erase(action)

## One swing goes wrong in one place, so only the latest of the three is explained.
func miss(action: String) -> void:
	if action in SWING: for part in SWING: missed.erase(part)
	missed[action] = true

func watch() -> void:
	if game.slide: learned["slide"] = true
	if game.jump_can_cut and not game.grounded: learned["jump"] = true
	if game.entangled_time > 0: learned["phase"] = true
	if game.grapple.active: learn("grapple")
	if game.combat_mode and game.gunplay.ammo < game.gunplay.magazine: learned["fire"] = true

## What became of each anchor that is behind the runner, or was fallen past.
func judge(point: Dictionary) -> void:
	if point.has("judged"): return
	point["judged"] = true
	if point.scored: learn("deck")
	elif not point.used: miss("grapple")
	elif point.get("let_go", "") == "timed": miss("deck")

## The key stays down for as long as it has to be held.
func held() -> bool: return game.grapple.active and not game.grapple.can_release

## The key for the next thing in the way, or "".
func needed() -> String:
	var best := AHEAD
	var action := ""
	for obstacle in game.obstacles:
		var ahead: float = obstacle.x - game.x
		if obstacle.hit or ahead < 0 or ahead >= best: continue
		best = ahead
		action = "phase" if obstacle.get("sealed", false) else ("slide" if obstacle.kind == "beam" else "jump")
	for gap in game.gaps:
		if gap.x > game.x and gap.x - game.x < best:
			best = gap.x - game.x
			action = "jump"
	for point in game.grapple.anchors:
		if not point.used and point.x > game.x and point.x - game.x <= best + 145:
			best = point.x - game.x - 145
			action = "grapple"
	if game.combat_mode and not known("fire"):
		for target in game.gunplay.targets:
			if target.x > game.x and target.x - game.x < minf(best, AHEAD): action = "fire"
	if action == "phase" and not game.entangle_ready(): return ""
	return "" if action.is_empty() or known(action) else action

func draw() -> void:
	if game.state != "running": return
	if game.grapple.active:
		if not known("letgo"): _draw_key("grapple", -172, 3.0 if held() else -4.0)
		return
	var last = game.district_course.last if game.district() != null else null
	if last != null and last.cue() != "":
		_draw_key("grapple", -128, 3.0 if last.cue_held() else -4.0)
		return
	var action := needed()
	if not action.is_empty(): _draw_key(action, -128, 3.0 if game.motion_enabled and fmod(game.clock, 0.7) < 0.2 else 0.0)

func _draw_key(action: String, above: float, press: float) -> void:
	var words: String = game.controls.caption(action).get_slice(" / ", 0)
	var size := roundi(20 * game.controls.hud_size)
	var width: float = maxf(36, game.font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 24)
	var at := Vector2(roundf(game.view_x - width / 2), roundf(maxf(12, minf(game.y, game.FLOOR) + above)))
	game.draw_rect(Rect2(at + Vector2(0, 5), Vector2(width, 34)), DARK)
	game.draw_rect(Rect2(at + Vector2(2, 7), Vector2(width - 4, 30)), Color("7f92ad"))
	game.draw_rect(Rect2(at + Vector2(0, press), Vector2(width, 34)), DARK)
	game.draw_rect(Rect2(at + Vector2(2, 2 + press), Vector2(width - 4, 30)), Color("f2f6ff"))
	var long: float = game.font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	game.text_at(words, at + Vector2((width - long) / 2, 24 + press), size, DARK)
