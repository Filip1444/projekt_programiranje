extends RefCounted
## Unranked, repeatable slices of the real movement simulation.
const NAMES := {
	"jump": "GAP TIMING", "slide": "LOW PROFILE", "upper": "UPPER ROOFS",
	"billboard": "HOLO ALLEY", "panel": "WEAK FLOOR", "crane": "CRANE CROSSING",
	"grapple": "GRAPPLE", "courier": "FIRST DELIVERY"
}
const HINTS := {
	"jump": "Jump just before each cyan roof marker.",
	"slide": "Hold slide before each overhead barrier.",
	"upper": "Hold jump at the wall. Jump between the upper roofs.",
	"billboard": "Hold slide until you clear each illuminated billboard.",
	"panel": "Keep running across the amber panels or jump before they fall.",
	"crane": "Jump onto the lift. Ride it, then jump to the landing roof.",
	"grapple": "Hold Grapple to swing. Release on cue to land on the upper deck."
}
var game: Node2D
var active := false
var id := "jump"
var completed := 0
var success := false
var finish_x := 4000.0
var seed_value := 424242
var previous_difficulty := 1
var opening: RefCounted

func _init(owner_game: Node2D) -> void:
	game = owner_game
	opening = preload("res://courier_opening.gd").new(game)

func is_opening() -> bool: return active and id == "courier"
func title() -> String: return NAMES.get(id, NAMES.jump)
func hint() -> String:
	if is_opening(): return opening.hint(completed)
	if id == "grapple":
		return "Hold %s before the gap. Let go on RELEASE to reach the upper deck." % game.controls.caption("grapple")
	if id in ["slide", "billboard"] and game.controls.toggle_slide:
		return "Tap %s before the barrier. Tap again to stand after clearing it." % game.controls.caption("slide")
	return HINTS.get(id, HINTS.jump)

func setup() -> void:
	completed = 0
	success = false
	game.obstacles.clear()
	game.gaps.clear()
	game.routes.clear()
	game.first_branch = true
	game.pickups.clear()
	game.parkour.clear()
	game.course_cursor = 1e9
	game.next_phase_spawn = 1e9
	if is_opening():
		opening.setup()
	elif id == "grapple":
		for at_x in [900.0, 2100.0, 3300.0]:
			game.crossings.add_anchor(at_x, true)
		finish_x = 3910
	elif id == "upper":
		for at_x in [700.0, 2150.0, 3600.0]: game.generate_branch(at_x)
		finish_x = 4900
	elif id in ["billboard", "panel", "crane"]:
		for at_x in [900.0, 2100.0, 3300.0]:
			match id:
				"billboard": game.parkour.add_billboard(at_x)
				"panel": game.parkour.add_panel(at_x)
				"crane": game.parkour.add_crane(at_x, true)
		finish_x = 4240
	else:
		for at_x in [900.0, 2100.0, 3300.0]:
			if id == "jump": game.gaps.append(Vector2(at_x, at_x + 160))
			else: game.obstacles.append({"x": at_x, "kind": "beam", "hit": false, "passed": false})
		finish_x = 3900

func fail(reason: String) -> void:
	if game.state == "practice_result": return
	game.grapple.cancel()
	success = false
	game.state = "practice_result"
	game.message = ("DELIVERY INTERRUPTED|" if is_opening() else "TRY AGAIN.|") + reason + "  " + hint()
	game.play_sound("hit")
	game.menu.refresh()

func update(dt: float = 0.0, _previous_x: float = 0.0) -> void:
	if not active or game.state != "running": return
	if is_opening():
		opening.update(dt)
		return
	if id == "grapple":
		completed = game.grapple.completed
		if completed < 3:
			var target: Dictionary = game.grapple.anchors[completed]
			if game.x > target.x + game.crossings.DECK_END:
				fail("MISSED THE RELEASE WINDOW." if target.used else "NO GRAPPLE ATTACHED.")
				return
	elif id in ["slide", "billboard"]: completed = mini(3, game.cleared)
	elif id in ["panel", "crane"]: completed = game.parkour.completed_drill(id)
	elif id == "jump":
		for index in 3:
			if game.last_gap_reward >= [1060, 2260, 3460][index]: completed = maxi(completed, index + 1)
	else:
		# At most three short routes; keep them until the drill ends.
		completed = 0
		for route in game.routes:
			if route.get("resolved", false) and not route.get("upper_exit", false):
				fail("STAY HIGH ACROSS BOTH ROOFS.")
				return
			if route.get("resolved", false) and route.get("upper_exit", false) and route.get("clean", true): completed += 1
	if game.y > 850:
		fail("THE PANEL OPENED BELOW YOU." if id == "panel" else "MISSED THE ROOF.")
	elif game.x > finish_x:
		if completed < 3:
			fail("LAND ON THE EXIT ROOF AFTER EACH CRANE RIDE." if id == "crane" else "COMPLETE ALL THREE ACTIONS.")
		else:
			success = true
			game.state = "practice_result"
			game.message = "DRILL COMPLETE.|Three clean repetitions. Take that timing into your next run."
			game.play_sound("pickup")
			game.menu.refresh()
