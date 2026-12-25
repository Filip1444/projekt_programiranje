extends RefCounted

const DAILY_FINISH_X := 9100.0
const DAILY_DIFFICULTY := 0
const SILVER_SCORE := 2400
const GOLD_SCORE := 4300
const MEDALS := ["—", "BRONZE", "SILVER", "GOLD"]
const CONTRACTS := {
	"untouched": {"name": "UNTOUCHED", "rule": "Clear the full operation without taking damage or retrying."},
	"no_phase": {"name": "NO PHASE", "rule": "Clear the full operation without activating Phase or retrying."},
	"limited_ammo": {"name": "LIMITED AMMO", "rule": "Clear in %d shots or fewer, without retrying."}
}
const OPERATIONS := {"blackout": "BLACKOUT", "freightline": "FREIGHTLINE"}
const SHOT_LIMITS := {"blackout": 80, "freightline": 24}

var game
var daily_date := ""
var daily_active := false
var previous_difficulty := 1
var daily_medal := 0
var splits: Array = []
var reference_splits: Array = []
var previous_x := 100.0
var previous_time := 0.0
var contract_operation := "blackout"
var pending_contract := ""
var contract_id := ""
var contract_breach := ""
var contract_paid := false
var contract_earned := false
var shots_used := 0

func _init(owner_game) -> void: game = owner_game

func today() -> String: return Time.get_date_string_from_system(true)

func daily_seed(date: String) -> int:
	# Integer date encoding keeps the daily seed stable across platforms and restarts.
	return (date.replace("-", "").to_int() * 104729 + 71317) % 2147483646 + 1

func open_daily() -> void:
	game.show_menu()
	game.state = "daily_briefing"
	game.menu.refresh()

func start_daily(date: String = "") -> void:
	if not daily_active:
		game.show_menu()
		previous_difficulty = game.difficulty
		if date.is_empty(): date = today()
	elif date.is_empty(): date = daily_date
	daily_date = date
	daily_active = true
	daily_medal = 0
	splits = []
	reference_splits = record_for(date).get("splits", []).duplicate()
	previous_x = 100.0
	previous_time = 0.0
	game.combat_mode = false
	game.difficulty = DAILY_DIFFICULTY
	game.reset(daily_seed(daily_date))
	game.state = "running"
	game.menu.refresh()

func exit_run() -> void:
	if not daily_active: return
	game.difficulty = previous_difficulty
	daily_active = false

func record_for(date: String) -> Dictionary:
	return game.progress.daily_history.get(date, {"score": 0, "medal": 0, "distance": 0.0, "clears": 0})

func medal_for(score: int) -> int:
	return 3 if score >= GOLD_SCORE else (2 if score >= SILVER_SCORE else 1)

func medal_score(record: Dictionary) -> int:
	# The best score from a finished route. Older saves kept only the overall best,
	# which belongs to a failed run when it would have earned a different medal.
	var saved := int(record.get("medal_score", 0))
	if saved > 0 or int(record.medal) == 0: return saved
	return int(record.score) if medal_for(int(record.score)) == int(record.medal) else 0

func update_daily() -> void:
	if not daily_active or game.state != "running": return
	while splits.size() < 3 and game.x >= 100.0 + (splits.size() + 1) * 3000.0:
		var crossing := 100.0 + (splits.size() + 1) * 3000.0
		var weight := clampf((crossing - previous_x) / maxf(0.001, game.x - previous_x), 0.0, 1.0)
		splits.append(lerpf(previous_time, game.clock, weight))
		if splits.size() < 3: game.announce("%d m / %.2f s" % [splits.size() * 300, splits.back()])
	previous_x = game.x
	previous_time = game.clock
	if daily_active and game.state == "running" and game.x >= DAILY_FINISH_X:
		finish_daily(true, "ROUTE CLEARED", "")

func finish_daily(cleared: bool, title: String, detail: String) -> void:
	if not daily_active or game.state == "daily_result": return
	var score := int(game.progress.score)
	daily_medal = medal_for(score) if cleared else 0
	var record := record_for(daily_date)
	var best_time: float = record.get("best_time", 0.0)
	var best_splits: Array = record.get("splits", []).duplicate()
	if cleared and splits.size() == 3 and float(splits[2]) > 0 and (best_time == 0 or float(splits[2]) < best_time):
		best_time = splits[2]
		best_splits = splits.duplicate()
	game.progress.daily_history[daily_date] = {
		"best_time": best_time,
		"splits": best_splits,
		"score": maxi(int(record.score), score),
		"medal": maxi(int(record.medal), daily_medal),
		"medal_score": maxi(medal_score(record), score) if cleared else medal_score(record),
		"distance": maxf(float(record.distance), minf(900.0, (game.x - 100.0) / 10.0)),
		"clears": int(record.clears) + int(cleared)
	}
	game.ghost.finish(float(splits[2]) if cleared and splits.size() == 3 else -1.0)
	game.message = title + "|" + detail
	game.state = "daily_result"
	game.play_sound("pickup" if cleared else "lose")
	game.save_progress()
	game.menu.refresh()

func open_contracts(stage_index: int, operation_id: String) -> void:
	if stage_index != 0 or not OPERATIONS.has(operation_id): return
	game.show_operation_menu()
	contract_operation = operation_id
	game.state = "contract_select"
	game.menu.refresh()

func accept_contract(id: String) -> void:
	if game.state != "contract_select" or not CONTRACTS.has(id): return
	pending_contract = id
	game.start_operation(0, contract_operation)

func start_contract(operation_id: String) -> void:
	contract_id = pending_contract if operation_id == contract_operation else ""
	pending_contract = ""
	contract_operation = operation_id
	contract_breach = ""
	contract_paid = false
	contract_earned = false
	shots_used = 0

func contract_leave() -> void:
	contract_id = ""
	pending_contract = ""

func contract_hit() -> void:
	if contract_id == "untouched" and contract_breach.is_empty(): contract_breach = "DAMAGE TAKEN"

func contract_phase() -> void:
	if contract_id == "no_phase" and contract_breach.is_empty(): contract_breach = "PHASE USED"

func contract_fire() -> void:
	if contract_id != "limited_ammo" or not contract_breach.is_empty(): return
	shots_used += 1
	if shots_used > int(SHOT_LIMITS[contract_operation]): contract_breach = "SHOT LIMIT EXCEEDED"

func contract_rule(id: String) -> String:
	var rule: String = CONTRACTS[id].rule
	return rule % SHOT_LIMITS[contract_operation] if id == "limited_ammo" else rule

func contract_retry() -> void:
	if not contract_id.is_empty() and contract_breach.is_empty(): contract_breach = "CHECKPOINT RETRIED"

func contract_claimed(id: String) -> bool:
	return game.progress.contract_rewards.has(contract_operation + ":" + id)

func contract_finish() -> void:
	if contract_id.is_empty() or not contract_breach.is_empty() or contract_paid: return
	contract_paid = true
	if contract_claimed(contract_id): return
	contract_earned = true
	game.progress.contract_rewards[contract_operation + ":" + contract_id] = true
	game.progress.completed_total += 1

func contract_status() -> String:
	if contract_id.is_empty(): return ""
	var title: String = CONTRACTS[contract_id].name
	if contract_paid: return title + (" / COMPLETE · +1 STYLE CREDIT" if contract_earned else " / COMPLETE · REWARD CLAIMED")
	if not contract_breach.is_empty(): return title + " / FAILED · " + contract_breach
	if contract_id == "limited_ammo": return "%s / %d SHOTS LEFT" % [title, int(SHOT_LIMITS[contract_operation]) - shots_used]
	return title + " / CONTRACT ACTIVE"
