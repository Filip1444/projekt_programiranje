extends RefCounted
## Independent choice stream: player actions never consume the terrain RNG.

const LENGTH := 12000.0
const DISTRICTS := ["SIGNAL WARD", "THE FOUNDRY", "SKYBRIDGE", "BLACKOUT"]
const TINTS := [Color("3ef4f2"), Color("ffbe51"), Color("ad8aff"), Color("ff4fa3")]
const UPGRADES := {
	"flow": ["FLOW CAPACITOR", "Clean moves keep Flow alive for 8 seconds instead of 6."],
	"recovery": ["SECOND WIND", "Each clean obstacle or gap restores 5 extra lead in Pursuit."],
	"phase": ["PHASE EXTENDER", "Stored Phase lasts 6 seconds instead of 5."],
	"dodge": ["EDGE RUNNER", "A wider near-miss scoring window and +100 style per near miss."],
	"vault": ["ACROBAT", "Vaults and wall kicks earn 100 extra base style."],
	"route": ["SKYLINE SPECIALIST", "Clean upper-route completions earn 150 extra base style."],
	"piercing": ["PIERCING ROUNDS", "Shots pass through exposed drones. Shields still block shots."],
	"interrupt": ["DISRUPTOR", "Destroy a charging drone for 150 extra style."],
	"warden_core": ["CORE BREAKER", "Deal two damage per shot while the Warden core is exposed."],
	"warden_phase": ["PHASE RESERVE", "Start the Warden fight with two stored Phase charges instead of one."]
}
var game: Node2D
var district_index := 0
var offers: Array[String] = []
var upgrades: Array[String] = []
var choice_rng := RandomNumberGenerator.new()

func _init(owner_game: Node2D) -> void: game = owner_game

func reset(seed_value: int) -> void:
	district_index = 0
	offers.clear()
	upgrades.clear()
	choice_rng.seed = seed_value ^ 0x5A17

func district_name() -> String: return DISTRICTS[district_index % DISTRICTS.size()]
func tint() -> Color: return TINTS[district_index % TINTS.size()]
func has_upgrade(id: String) -> bool: return id in upgrades
func upgrade_name(id: String) -> String: return UPGRADES[id][0] if UPGRADES.has(id) else id
func upgrade_description(id: String) -> String: return UPGRADES[id][1] if UPGRADES.has(id) else ""
func build_text() -> String:
	var names: PackedStringArray = []
	for id in upgrades: names.append(upgrade_name(id))
	return " / ".join(names) if not names.is_empty() else "STANDARD KIT"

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
	game.announce("DISTRICT %02d  /  %s" % [district_index + 1, district_name()], 3)
	game.play_sound("pickup")
	if upgrades.size() >= 4: return
	var pool: Array[String] = []
	pool.assign(["flow", "phase", "vault", "route"] if game.combat_mode else ["flow", "phase", "recovery", "vault", "route"])
	if game.combat_mode or game.difficulty == 2: pool.append("dodge")
	if game.combat_mode: pool.append_array(["piercing", "interrupt"])
	pool.assign(pool.filter(func(id: String) -> bool: return id not in upgrades))
	if pool.size() < 2: return
	offers.clear()
	for i in 2:
		var index := choice_rng.randi_range(0, pool.size() - 1)
		offers.append(pool.pop_at(index))
	game.state = "upgrade_select"
	game.menu.refresh()
	game.queue_redraw()

func choose_upgrade(id: String) -> bool:
	if game.state != "upgrade_select" or id not in offers or id in upgrades: return false
	upgrades.append(id)
	offers.clear()
	game.state = "running"
	game.menu.refresh()
	game.announce("INSTALLED  /  " + upgrade_name(id), 3)
	game.play_sound("click")
	return true
