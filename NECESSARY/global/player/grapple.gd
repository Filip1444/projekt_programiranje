extends RefCounted
## An assisted pendulum swing using the same character position and gravity as the runner.
## The hook is consumed on attachment. Only a timed release followed by a clean deck landing scores.

const REACH := 220.0
const MIN_APPROACH := 45.0
const CHEST_HEIGHT := 32.0
const ROPE_LENGTH := 215.0
const REEL_SPEED := 290.0
const RELEASE_ANGLE := 0.55
const AUTO_RELEASE_ANGLE := 1.28
const DECK_START := 165.0
const DECK_END := 475.0
const DECK_Y := 420.0
const MAX_STEP := 1.0 / 120.0
const RELEASE_DRAG := 180.0
const MAX_RELEASE_SPEED := 670.0

var game: Node2D
var anchors: Array[Dictionary] = []
var anchor: Dictionary = {}
var active := false
var can_release := false
var completed := 0
## How often the moment to let go has come. It is heard as well as seen.
var clicks := 0

var radius := 0.0
var angle := 0.0
var angular_speed := 0.0
var horizontal_speed := 0.0
var released := false
var landing_eligible := false

func _init(owner_game: Node2D) -> void:
	game = owner_game

func clear() -> void:
	cancel()
	anchors.clear()
	completed = 0

func cancel() -> void:
	active = false
	can_release = false
	released = false
	landing_eligible = false
	anchor = {}
	radius = 0.0
	angle = 0.0
	angular_speed = 0.0
	horizontal_speed = 0.0

func move(dt: float, held: bool, speed: float) -> bool:
	if dt <= 0.0: return active or released
	if not active and not released:
		if not held or game.stumble > 0.0: return false
		if not attach(speed): return false
	if active and not held:
		release(can_release, speed)
	var remaining := dt
	# Substep the constrained motion so the reel and release window behave
	# consistently at different physics tick rates.
	while remaining > 0.000001:
		var step := minf(MAX_STEP, remaining)
		if active:
			swing(step)
			if angle >= AUTO_RELEASE_ANGLE:
				release(false, speed, true)
		else:
			horizontal_speed = maxf(speed, horizontal_speed - RELEASE_DRAG * step)
			game.x += horizontal_speed * step
			game.vy += game.GRAVITY * step
			game.y += game.vy * step
		game.takeoff_y = minf(game.takeoff_y, game.y)
		remaining -= step
	return true

func attach(speed: float) -> bool:
	if game.y > game.FLOOR + 8.0: return false
	var reach: float = REACH + (game.story.CABLE_REACH if game.story.has_perk("cable") else 0.0)
	for candidate in anchors:
		if candidate.used: continue
		var ahead: float = candidate.x - game.x
		if ahead < MIN_APPROACH or ahead > reach: continue
		var relative := Vector2(-ahead, game.y - CHEST_HEIGHT - candidate.y)
		if relative.y < 16.0 or relative.length() > 400.0: continue
		anchor = candidate
		anchor.used = true
		radius = relative.length()
		angle = atan2(relative.x, relative.y)
		# Project the incoming motion onto the tangent. The powered reel
		# supplies minimum forward momentum even on a late airborne entry.
		angular_speed = clampf((speed * cos(angle) - game.vy * sin(angle)) / radius, 0.9, 3.1)
		horizontal_speed = speed
		active = true
		game.grounded = false
		game.slide = false
		game.grace = 0.0
		game.jump_buffer = 0.0
		game.jump_can_cut = false
		game.wallrun_timer = 0.0
		game.vault_timer = 0.0
		game.roll_timer = 0.0
		game.takeoff_y = game.y
		game.play_sound("jump")
		return true
	return false

func swing(dt: float) -> void:
	var next_radius := maxf(minf(radius, ROPE_LENGTH), radius - REEL_SPEED * dt)
	var radial_speed := (next_radius - radius) / dt
	var angular_acceleration: float = -game.GRAVITY * sin(angle) / radius - 2.0 * radial_speed * angular_speed / radius
	angular_speed = clampf(angular_speed + angular_acceleration * dt, 0.9, 3.1)
	angle += angular_speed * dt
	# Tighten the reel as needed when attaching just as a jump lands.
	# Otherwise the floor collision can disconnect the newly attached rope.
	var floor_radius: float = (game.FLOOR - 1.0 - anchor.y - CHEST_HEIGHT) / cos(angle)
	next_radius = minf(next_radius, floor_radius)
	radial_speed = (next_radius - radius) / dt
	radius = next_radius
	game.x = anchor.x + radius * sin(angle)
	game.y = anchor.y + CHEST_HEIGHT + radius * cos(angle)
	horizontal_speed = radial_speed * sin(angle) + radius * cos(angle) * angular_speed
	game.vy = radial_speed * cos(angle) - radius * sin(angle) * angular_speed
	if not can_release and angle >= RELEASE_ANGLE:
		can_release = true
		clicks += 1
		game.play_sound("click")

func release(accurate: bool, speed: float, automatic: bool = false) -> void:
	active = false
	can_release = false
	released = true
	landing_eligible = accurate
	# Only for what is drawn and explained: the rules use landing_eligible and "scored".
	anchor["let_go"] = "timed" if accurate else ("late" if automatic else "early")
	anchor["let_go_at"] = game.clock
	if game.story.active:
		if accurate: game.cues.learn("letgo")
		else: game.cues.miss("letgo")
	horizontal_speed = clampf(horizontal_speed, speed, maxf(speed, MAX_RELEASE_SPEED))

func after_move() -> void:
	if anchor.is_empty() or not game.grounded: return
	if released and landing_eligible and not anchor.scored and is_equal_approx(game.y, DECK_Y) and game.x >= anchor.x + DECK_START and game.x <= anchor.x + DECK_END:
		anchor.scored = true
		completed += 1
		if not game.level.active:
			game.reward_flow()
			game.award_style("GRAPPLE LANDING", 250)
	cancel()
