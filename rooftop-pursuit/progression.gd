extends RefCounted

# Three rewards per run: enough to cover the last few hundred routes.
const MAX_REWARDED := 600
const STYLES := [
	{"name": "CYAN SIGNAL", "color": Color("3ef4f2"), "need": 0},
	{"name": "HOT CIRCUIT", "color": Color("ff4fa3"), "need": 1},
	{"name": "SOLAR FLARE", "color": Color("ffbe51"), "need": 3},
	{"name": "GHOST VIOLET", "color": Color("ad8aff"), "need": 6},
	{"name": "SKYLINE GOLD", "color": Color("ffe3a1"), "mastery": "upper", "requirement": "Complete a clean upper route"},
	{"name": "FLOW WHITE", "color": Color("f0fbff"), "mastery": "flow20", "requirement": "Chain 20 clean moves"},
	{"name": "ION GREEN", "color": Color("9affb2"), "mastery": "dodge10", "requirement": "Dodge 10 shots in one run"},
	{"name": "EMBER RED", "color": Color("ff795d"), "mastery": "combat30", "requirement": "Defeat 30 drones in one Combat run"},
	{"name": "WARDEN BLUE", "color": Color("74aaff"), "mastery": "warden", "requirement": "Defeat the Warden"}
]
var score := 0.0
var combo := 0
var best_combo := 0
var combo_time := 0.0
var recent_moves: Array[String] = []
var varied_moves := 0
var feedback := ""
var feedback_time := 0.0
var completed_total := 0
var selected_style := 0
var challenges: Array[Dictionary] = []
var best_scores := {"easy": 0, "normal": 0, "hunted": 0}
var mastery: Dictionary = {}
var best_builds: Dictionary = {}
var rewarded_challenges: Dictionary = {}
var challenge_seed := 0
var daily_history: Dictionary = {}
var contract_rewards: Dictionary = {}
var last_break_reason := ""
var operation: Dictionary = {"unlocked": 0, "medals": {}, "wins": 0, "best_time": 0.0, "checkpoints": {}}
var freightline: Dictionary = {"wins": 0, "best_time": 0.0}

func reset_run(seed_value: int, difficulty: int) -> void:
	recent_moves.clear()
	varied_moves = 0
	challenge_seed = seed_value
	score = 0
	combo = 0
	best_combo = 0
	combo_time = 0
	feedback_time = 0
	last_break_reason = ""
	var pool := [
		{"id": "routes", "name": "Take 3 high routes", "target": 3},
		{"id": "vaults", "name": "Vault 3 crates", "target": 3},
		{"id": "combo", "name": "Chain 8 clean moves", "target": 8},
		{"id": "rolls", "name": "Roll 2 raised landings", "target": 2},
		{"id": "kicks", "name": "Perform 2 wall kicks", "target": 2}
	]
	if difficulty == 2: pool.append({"id": "dodges", "name": "Avoid 5 drone shots", "target": 5})
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	challenges.assign([
		{"id": "distance", "name": "Run 500 metres", "target": 500, "value": 0, "done": false},
		{"id": "clean", "name": "Clear 8 obstacles cleanly", "target": 8, "value": 0, "done": false}
	])
	var chosen: Dictionary = pool[rng.randi_range(0, pool.size() - 1)].duplicate()
	chosen["value"] = 0
	chosen["done"] = false
	challenges.append(chosen)

func multiplier() -> int:
	return mini(5, 1 + int(combo * 0.25))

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

func update_challenges(stats: Dictionary) -> Array[String]:
	var completed: Array[String] = []
	for challenge in challenges:
		challenge.value = mini(challenge.target, int(stats.get(challenge.id, 0)))
		if not challenge.done and challenge.value >= challenge.target:
			challenge.done = true
			var reward_key := "%d:%s" % [challenge_seed, challenge.id]
			if not rewarded_challenges.has(reward_key):
				rewarded_challenges[reward_key] = true
				completed_total += 1
			else:
				# Keep routes that are still being replayed at the recent end.
				rewarded_challenges.erase(reward_key)
				rewarded_challenges[reward_key] = true
			_trim_rewards()
			completed.append(challenge.name)
	return completed

func _trim_rewards() -> void:
	var excess := rewarded_challenges.size() - MAX_REWARDED
	if excess <= 0: return
	for key in rewarded_challenges.keys().slice(0, excess): rewarded_challenges.erase(key)

func select_style(index: int) -> bool:
	if not is_style_unlocked(index): return false
	selected_style = index
	return true

func is_style_unlocked(index: int) -> bool:
	if index < 0 or index >= STYLES.size(): return false
	var style: Dictionary = STYLES[index]
	if style.has("mastery"): return bool(mastery.get(style.mastery, false))
	return completed_total >= int(style.need)

func style_requirement(index: int) -> String:
	var style: Dictionary = STYLES[index]
	if style.has("mastery"): return style.requirement
	if style.need == 0: return "Available to every runner"
	return "Complete %d run challenge%s" % [style.need, "" if style.need == 1 else "s"]

func record_mastery(id: String) -> bool:
	if id not in ["upper", "flow20", "dodge10", "combat30", "warden"] or bool(mastery.get(id, false)): return false
	mastery[id] = true
	return true

func record_build(mode_id: String, value: int, seed_value: int, upgrades: Array) -> void:
	var previous: int = int(best_scores.get(mode_id, 0))
	if best_builds.has(mode_id): previous = maxi(previous, int(best_builds[mode_id].get("score", 0)))
	if value <= previous: return
	best_builds[mode_id] = {"score": value, "seed": seed_value, "upgrades": upgrades.duplicate()}

func color() -> Color:
	return STYLES[selected_style].color

func restore(config: ConfigFile) -> void:
	completed_total = int(config.get_value("cosmetics", "challenges", 0))
	rewarded_challenges = config.get_value("cosmetics", "rewarded_challenges", {}).duplicate()
	_trim_rewards()
	mastery = config.get_value("cosmetics", "mastery", {}).duplicate()
	best_builds = config.get_value("records", "best_builds", {}).duplicate(true)
	selected_style = 0
	select_style(int(config.get_value("cosmetics", "style", 0)))
	best_scores.merge(config.get_value("records", "style_scores", {}), true)
	_restore_challenge_modes(config)
	_restore_operation(config.get_value("operation", "progress", {}))

func _restore_challenge_modes(config: ConfigFile) -> void:
	daily_history.clear()
	contract_rewards.clear()
	var saved_daily: Variant = config.get_value("daily", "history", {})
	if saved_daily is Dictionary:
		for date in saved_daily:
			var entry: Variant = saved_daily[date]
			if not date is String or not entry is Dictionary: continue
			daily_history[date] = {
				"best_time": _operation_time(entry.get("best_time", 0.0)),
				"splits": _daily_splits(entry),
				"score": _operation_count(entry.get("score", 0)),
				"medal": mini(3, _operation_count(entry.get("medal", 0))),
				"medal_score": _operation_count(entry.get("medal_score", 0)),
				"distance": minf(900.0, _operation_time(entry.get("distance", 0))),
				"clears": _operation_count(entry.get("clears", 0))
			}
	var saved_contracts: Variant = config.get_value("operation", "contract_rewards", {})
	if saved_contracts is Dictionary:
		for id in saved_contracts:
			if id is String and saved_contracts[id] == true: contract_rewards[id] = true
	var transport: Variant = config.get_value("operation", "freightline", {})
	freightline = {"wins": 0, "best_time": 0.0}
	if transport is Dictionary:
		freightline.wins = _operation_count(transport.get("wins", 0))
		freightline.best_time = _operation_time(transport.get("best_time", 0.0))

func _restore_operation(saved: Variant) -> void:
	# Replace the complete state on every restore, including legacy profiles.
	operation = {"unlocked": 0, "medals": {}, "wins": 0, "best_time": 0.0, "checkpoints": {}}
	if not saved is Dictionary: return
	operation.unlocked = mini(3, _operation_count(saved.get("unlocked", 0)))
	operation.wins = _operation_count(saved.get("wins", 0))
	operation.best_time = _operation_time(saved.get("best_time", 0.0))
	var medals: Variant = saved.get("medals", {})
	if medals is Dictionary:
		for medal in ["bronze", "silver", "gold"]:
			if medals.get(medal, false) is bool and medals.get(medal, false):
				operation.medals[medal] = true
	var checkpoints: Variant = saved.get("checkpoints", {})
	if not checkpoints is Dictionary: return
	for stage in ["0", "1", "2", "3"]:
		var checkpoint: Variant = checkpoints.get(stage)
		if not checkpoint is Dictionary: continue
		var build: Array = []
		var saved_build: Variant = checkpoint.get("build", [])
		if saved_build is Array:
			for upgrade in saved_build:
				if upgrade is String: build.append(upgrade)
		var pending_offers: Array[String] = []
		var saved_offers: Variant = checkpoint.get("pending_offers", [])
		if saved_offers is Array:
			for offer in saved_offers:
				if offer is String: pending_offers.append(offer)
		var seed_value: Variant = checkpoint.get("seed", 0)
		if not seed_value is int: seed_value = 0
		var base_seed: Variant = checkpoint.get("base_seed", seed_value)
		var full_run: Variant = checkpoint.get("full_run", false)
		operation.checkpoints[stage] = {
			"seed": seed_value,
			"base_seed": base_seed if base_seed is int else seed_value,
			"score": _operation_time(checkpoint.get("score", 0.0)),
			"pending_offers": pending_offers,
			"build": build,
			"full_run": full_run if full_run is bool else false,
			"total_time": _operation_time(checkpoint.get("total_time", 0.0)),
			"damage_events": _operation_count(checkpoint.get("damage_events", 0)),
			"retries": _operation_count(checkpoint.get("retries", 0))
		}

func _daily_splits(entry: Dictionary) -> Array:
	var values: Variant = entry.get("splits", [])
	if not values is Array or values.size() != 3: return []
	var previous := 0.0
	for value in values:
		var time := _operation_time(value)
		if time <= previous: return []
		previous = time
	if not is_equal_approx(previous, _operation_time(entry.get("best_time", 0.0))): return []
	return values.duplicate()

func _operation_count(value: Variant) -> int:
	return maxi(0, value) if value is int else 0

func _operation_time(value: Variant) -> float:
	if (value is float or value is int) and is_finite(float(value)):
		return maxf(0.0, float(value))
	return 0.0

func save_to(config: ConfigFile) -> void:
	config.set_value("daily", "history", daily_history.duplicate(true))
	config.set_value("operation", "contract_rewards", contract_rewards.duplicate())
	# Keep the original runner ID for compatibility with older save files.
	config.set_value("profile", "character_id", "original")
	if config.has_section_key("profile", "nova_unlocked"):
		config.erase_section_key("profile", "nova_unlocked")
	config.set_value("cosmetics", "challenges", completed_total)
	config.set_value("cosmetics", "rewarded_challenges", rewarded_challenges)
	config.set_value("cosmetics", "style", selected_style)
	config.set_value("records", "style_scores", best_scores)
	config.set_value("cosmetics", "mastery", mastery)
	config.set_value("records", "best_builds", best_builds)
	config.set_value("operation", "progress", operation.duplicate(true))
	config.set_value("operation", "freightline", freightline.duplicate())
