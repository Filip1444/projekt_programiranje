extends RefCounted

const FINISH_X := 5050.0
const GAP_END := 810.0
const SLIDE_BEAM := 1240.0
const WALL_ROUTE := 1850.0
const PHASE_CELL := 3150.0
const PHASE_GATE := 3670.0
const CHASE_GAP := Vector2(4460, 4590)
const STEPS := ["CROSS THE GAP", "SLIDE UNDER THE BEAM", "RUN THE WALL", "PHASE THROUGH THE SCANNER", "OUTRUN THE TRACE DRONE"]
var game
var slid_under_beam := false
var pursuit_active := false

func _init(owner_game) -> void: game = owner_game

func setup() -> void:
	slid_under_beam = false
	pursuit_active = false
	game.generate_branch(WALL_ROUTE)
	game.gaps.assign([Vector2(650, GAP_END), CHASE_GAP])
	game.obstacles.assign([
		{"x": SLIDE_BEAM, "kind": "beam", "hit": false, "passed": false},
		{"x": PHASE_GATE, "kind": "beam", "hit": false, "passed": false}
	])
	game.pickups.assign([{"pos": Vector2(PHASE_CELL, game.FLOOR - 32), "taken": false}])

func hint(step: int) -> String:
	var jump: String = game.controls.caption("jump")
	match step:
		0: return "Hold %s near the roof edge to jump across." % jump
		1:
			var button: String = game.controls.caption("slide")
			return "Tap %s before the beam. Tap again to stand." % button if game.controls.toggle_slide else "Hold %s until you pass the beam." % button
		2: return "Jump at the wall. Keep holding %s to run up it." % jump
		3:
			if game.phase_collected == 0: return "Pick up the cyan Phase cell on the lower roof."
			return "Press %s as the scanner approaches. Run straight through it." % game.controls.caption("phase")
		_: return "The scanner alerted a drone. Hold %s across the last gap, then run to the relay." % jump

func update(dt: float) -> void:
	if game.y > 850:
		game.practice.fail("MISSED THE ROOF")
		return
	match game.practice.completed:
		0:
			if game.last_gap_reward >= GAP_END: game.practice.completed = 1
		1:
			if game.x >= SLIDE_BEAM and game.x <= SLIDE_BEAM + 94 and game.slide:
				slid_under_beam = true
			if slid_under_beam and game.cleared > 0: game.practice.completed = 2
			elif game.x > SLIDE_BEAM + 130: game.practice.fail("SLIDE UNDER THE BEAM")
		2:
			if game.wallruns > 0: game.practice.completed = 3
			elif game.x > WALL_ROUTE + 145: game.practice.fail("WALL RUN MISSED")
		3:
			if game.phased_obstacles > 0:
				game.practice.completed = 4
				pursuit_active = true
				game.lead = 170.0
				game.announce("TRACE DRONE APPROACHING  /  MAKE THE DROP", 4)
				game.play_sound("phase")
			elif game.x > PHASE_GATE + 110: game.practice.fail("PHASE REQUIRED AT THE SCANNER")
		4:
			game.lead -= dt * (80.0 if game.stumble > 0.0 else 25.0)
			if game.lead <= 38.0:
				game.practice.fail("THE TRACE DRONE CAUGHT YOU.")
				return
			if game.x < FINISH_X: return
			game.practice.success = true
			game.state = "practice_result"
			game.message = "PACKET DELIVERED|Signal received. The other rooftops are open."
			game.play_sound("pickup")
			game.menu.refresh()

func draw(camera: float) -> void:
	var step: int = game.practice.completed
	var phase_marker := PHASE_CELL if game.phase_collected == 0 else PHASE_GATE
	var chase_marker: float = CHASE_GAP.x if game.last_gap_reward < CHASE_GAP.y else FINISH_X
	var spots := [650.0, SLIDE_BEAM, WALL_ROUTE + 90, phase_marker, chase_marker]
	var marker: float = spots[step] - camera
	if marker < 40 or marker > 1240: return
	var ink := Color("0b192c")
	var cyan := Color("72effe")
	var title: String = "PICK UP THE PHASE CELL" if step == 3 and game.phase_collected == 0 else STEPS[step]
	if step == 4 and chase_marker == FINISH_X: title = "PACKET DROP POINT"
	var left := clampf(marker - 110, 30, 1030)
	game.draw_rect(Rect2(left, 290, 220, 29), ink)
	game.draw_line(Vector2(left, 319), Vector2(left + 220, 319), cyan, 2)
	game.text_at(title, Vector2(left + 8, 309), 14, cyan)
	game.draw_line(Vector2(marker, 320), Vector2(marker, game.FLOOR - 8), Color(cyan, 0.6), 2)
