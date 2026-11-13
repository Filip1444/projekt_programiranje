extends RefCounted
## Unranked, repeatable slices of the real movement simulation.
const NAMES := {"jump": "GAP TIMING", "slide": "LOW PROFILE", "upper": "TAKE THE HIGH ROAD"}
const HINTS := {"jump": "Jump just before the cyan gap marker. Clear all three gaps.", "slide": "Hold Down / S before each overhead barrier. Clear all three.", "upper": "Jump at the entry wall, hold to climb, then jump between upper roofs."}
var game: Node2D
var active := false
var id := "jump"
var completed := 0
var success := false
var finish_x := 4000.0
var seed_value := 424242
var previous_difficulty := 1

func _init(owner_game: Node2D) -> void: game = owner_game
func title() -> String: return NAMES.get(id, NAMES.jump)
func hint() -> String: return HINTS.get(id, HINTS.jump)

func setup() -> void:
	completed = 0
	success = false
	game.obstacles.clear()
	game.gaps.clear()
	game.routes.clear()
	game.pickups.clear()
	game.course_cursor = 1e9
	game.next_phase_spawn = 1e9
	if id == "upper":
		for at_x in [700.0, 2150.0, 3600.0]: game.generate_branch(at_x)
		finish_x = 4900
	else:
		for at_x in [900.0, 2100.0, 3300.0]:
			if id == "jump": game.gaps.append(Vector2(at_x, at_x + 160))
			else: game.obstacles.append({"x": at_x, "kind": "beam", "hit": false, "passed": false})
		finish_x = 3900

func fail(reason: String) -> void:
	if game.state == "practice_result": return
	success = false
	game.state = "practice_result"
	game.message = "TRY AGAIN.|" + reason + "  " + hint()
	game.play_sound("hit")
	game.menu.refresh()

func update() -> void:
	if not active or game.state != "running": return
	if id == "slide": completed = mini(3, game.cleared)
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
		fail("MISSED THE ROOF.")
	elif game.x > finish_x:
		if completed < 3:
			fail("COMPLETE ALL THREE ACTIONS.")
		else:
			success = true
			game.state = "practice_result"
			game.message = "DRILL COMPLETE.|Three clean repetitions. Take that timing into your next run."
			game.play_sound("pickup")
			game.menu.refresh()
