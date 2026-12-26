extends RefCounted
## Independent choice stream: player actions never consume the terrain RNG.

const LENGTH := 12000.0
const DISTRICTS := ["SIGNAL WARD", "THE FOUNDRY", "SKYBRIDGE", "BLACKOUT"]
const TINTS := [Color("3ef4f2"), Color("ffbe51"), Color("ad8aff"), Color("ff4fa3")]
## Each one changes how a run plays. All of them end with the run.
const UPGRADES := {
	"jump": ["DOUBLE JUMP", "Jump again while you are in the air."],
	"shield": ["SHIELD", "Blocks one hit. Recharges in every district."],
	"line": ["LIFELINE", "Pulls you out of one fall. Recharges in every district."],
	"breaker": ["BREAKER", "Slide into crates to smash them."],
	"magnet": ["MAGNET", "Signals fly to you and are worth double."],
	"flow": ["OVERFLOW", "Flow lasts 9 seconds instead of 6 and climbs to x8."],
	"recovery": ["SECOND WIND", "Clean moves push the drone back twice as far."],
	"stunt": ["SHOWOFF", "Vaults, wall moves, rolls and high routes pay triple."],
	"dodge": ["SLOW MOTION", "Near misses are easier, and each one slows time."],
}
const OFFERS := 3
const STUNTS := ["VAULT", "WALL RUN", "WALL KICK", "LANDING ROLL", "HIGH ROUTE COMPLETE"]
const FOCUS := 0.9
const RESCUE := 0.45
var game: Node2D
var district_index := 0
var offers: Array[String] = []
var upgrades: Array[String] = []
var air_ready := false
var shield_ready := false
var line_ready := false
## Hits and falls the upgrades have taken in this run.
var saves := 0
## Seconds of slow motion left, and of the rescue being drawn.
var focus := 0.0
var rescue := 0.0
var choice_rng := RandomNumberGenerator.new()

func _init(owner_game: Node2D) -> void: game = owner_game

func reset(seed_value: int) -> void:
	district_index = 0
	offers.clear()
	upgrades.clear()
	recharge()
	saves = 0
	focus = 0.0
	rescue = 0.0
	choice_rng.seed = seed_value ^ 0x5A17

func district_name() -> String: return DISTRICTS[district_index % DISTRICTS.size()]
func tint() -> Color: return TINTS[district_index % TINTS.size()]
func has_upgrade(id: String) -> bool: return id in upgrades
func upgrade_name(id: String) -> String: return UPGRADES[id][0]
func upgrade_description(id: String) -> String: return UPGRADES[id][1]
## False only for an upgrade that is used up until the next district.
func charged(id: String) -> bool: return shield_ready if id == "shield" else (line_ready if id == "line" else true)

func recharge() -> void:
	air_ready = has_upgrade("jump")
	shield_ready = has_upgrade("shield")
	line_ready = has_upgrade("line")

func advance(real_dt: float) -> void:
	focus = maxf(0, focus - real_dt)
	rescue = maxf(0, rescue - real_dt)

func flow_time() -> float: return 9.0 if has_upgrade("flow") else 6.0
## Slow motion ends gradually, so the speed never jumps back.
func time_scale() -> float: return lerpf(1.0, 0.55, minf(1, focus / 0.35))
func slow_time() -> void:
	if has_upgrade("dodge"): focus = FOCUS

func block_hit() -> bool:
	if not shield_ready: return false
	shield_ready = false
	saves += 1
	game.flash = 0.1
	game.burst(Vector2(game.x, game.y - 32), 16, game.MINT)
	game.play_sound("slam")
	game.controls.rumble(0.13)
	return true

## Back up through the hole. The drone uses the time to catch up.
func catch_fall() -> bool:
	if not line_ready: return false
	line_ready = false
	saves += 1
	rescue = RESCUE
	game.grapple.cancel()
	game.y = game.FLOOR - 20
	game.vy = -480
	game.jump_can_cut = false
	game.lead = maxf(60, game.lead - 40)
	game.progress.break_combo("FALL")
	game.burst(Vector2(game.x, game.y), 16, game.MINT)
	game.play_sound("riser")
	return true

func phase_name(at_x: float = -1) -> String:
	var offset := fposmod(maxf(0, (game.x if at_x < 0 else at_x) - 100), LENGTH)
	if offset < 1800 or offset >= 10200: return "RECOVERY"
	if offset < 6500: return "TECHNICAL"
	return "PRESSURE"

func update(_dt: float) -> void:
	if game.state != "running": return
	var next := int(maxf(0, game.x - 100) / LENGTH)
	if next <= district_index: return
	district_index = next
	game.hud.title("DISTRICT %d" % (district_index + 1), district_name())
	game.play_sound("pickup")
	recharge()
	var pool: Array[String] = []
	pool.assign(["jump", "shield", "line", "breaker", "magnet", "flow", "recovery", "stunt"])
	if game.difficulty == 2: pool.append("dodge")
	pool.assign(pool.filter(func(id: String) -> bool: return id not in upgrades))
	if pool.size() < 2: return
	offers.clear()
	for i in mini(OFFERS, pool.size()):
		var index := choice_rng.randi_range(0, pool.size() - 1)
		offers.append(pool.pop_at(index))
	game.state = "upgrade_select"
	game.menu.refresh()
	game.queue_redraw()

func choose_upgrade(id: String) -> bool:
	if game.state != "upgrade_select" or id not in offers or id in upgrades: return false
	upgrades.append(id)
	recharge()
	offers.clear()
	game.state = "running"
	game.menu.refresh()
	game.announce(upgrade_name(id), 3)
	game.play_sound("click")
	return true
