extends RefCounted

const FINISH_X := 5050.0
const GAP_END := 810.0
const SLIDE_BEAM := 1240.0
const WALL_ROUTE := 1850.0
const PHASE_CELL := 3150.0
const PHASE_GATE := 3670.0
const CHASE_GAP := Vector2(4460, 4590)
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
	game.radio.receive("dispatch", "Courier, take my packet to the relay.\nI'll guide you across the rooftops.")

func hint(step: int) -> String:
	var jump: String = game.controls.caption("jump")
	match step:
		0: return "Hold %s at the roof edge." % jump
		1:
			var button: String = game.controls.caption("slide")
			return "Tap %s before the beam. Tap again to stand." % button if game.controls.toggle_slide else "Hold %s until you pass the beam." % button
		2: return "Hold %s to run up the wall." % jump
		3:
			if game.phase_collected == 0: return "Collect the cyan Phase cell below."
			if game.phase_timer > 0: return "Run through the scanner."
			return "Press %s at the scanner." % game.controls.caption("phase")
		_: return "Hold %s across the final gap." % jump if game.last_gap_reward < CHASE_GAP.y else "Reach the relay."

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
			game.message = "PACKET DELIVERED|Rooftop relay online."
			game.radio.receive("dispatch", "Packet received. Welcome to Breakline, courier.", true)
			game.play_sound("pickup")
			game.menu.refresh()

func draw(camera: float) -> void:
	if pursuit_active: game.markers.finish(FINISH_X - camera, Color("72effe"), true)
