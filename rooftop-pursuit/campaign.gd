extends RefCounted
## Finite operation metadata and checkpoints; terrain/movement remain owned by runner.

const BODY := preload("res://runner_body.gd")
const EXTRACTION_X := 12100.0
const STAGE_NAMES := ["SIGNAL WARD", "THE FOUNDRY", "SKYBRIDGE", "WARDEN"]
const MOVEMENT_UPGRADES := ["flow", "phase", "recovery", "vault", "route"]
var game: Node2D
var course: RefCounted
var transport: RefCounted
var operation_id := "blackout"
var active := false
var stage := 0
var relay_taken := false
var relay_pos := Vector2.ZERO
var relay_ready := false
var offers: Array[String] = []
var total_time := 0.0
var damage_events := 0
var retries := 0
var full_run := false
var result_title := ""
var result_detail := ""
var saved_build: Array[String] = []
var saved_score := 0.0
var base_seed := 1
var stage_seed := 1
var victory_recorded := false

func _init(owner_game: Node2D) -> void:
	game = owner_game
	course = preload("res://operation_course.gd").new(game)
	transport = preload("res://freightline.gd").new(game)

func _refresh() -> void:
	if is_instance_valid(game.get("menu")): game.menu.refresh()
	game.queue_redraw()

func _snapshot() -> Dictionary:
	return {"seed": stage_seed, "base_seed": base_seed, "build": saved_build.duplicate(), "full_run": full_run,
		"total_time": total_time, "damage_events": damage_events, "retries": retries, "score": saved_score}

func _restore(checkpoint: Dictionary) -> void:
	stage_seed = int(checkpoint.get("seed", 1))
	base_seed = int(checkpoint.get("base_seed", stage_seed))
	saved_build.assign(checkpoint.get("build", []))
	total_time = float(checkpoint.get("total_time", 0.0))
	damage_events = int(checkpoint.get("damage_events", 0))
	retries = int(checkpoint.get("retries", 0))
	saved_score = float(checkpoint.get("score", 0.0))
	full_run = bool(checkpoint.get("full_run", false))

func _derived_seed(index: int) -> int:
	return int((base_seed + index * 104729) % 2147483646) + 1

func start(stage_index: int = 0, selected_operation: String = "blackout") -> void:
	if selected_operation == "freightline":
		if stage_index != 0: return
	elif selected_operation == "blackout":
		if stage_index < 0 or stage_index > 3 or stage_index > int(game.progress.operation.get("unlocked", 0)): return
		if stage_index > 0 and not game.progress.operation.checkpoints.has(str(stage_index)): return
	else: return
	operation_id = selected_operation
	stage = stage_index
	active = true
	victory_recorded = false
	result_title = ""
	result_detail = ""
	offers.clear()
	if stage == 0:
		var fresh := RandomNumberGenerator.new()
		fresh.randomize()
		var previous_seed := base_seed
		base_seed = fresh.randi_range(1, 2147483645)
		if base_seed == previous_seed: base_seed = base_seed % 2147483645 + 1
		stage_seed = _derived_seed(0)
		saved_build.clear()
		total_time = 0
		damage_events = 0
		retries = 0
		saved_score = 0
		full_run = true
		if operation_id == "blackout": game.progress.operation.checkpoints["0"] = _snapshot()
	else:
		_restore(game.progress.operation.checkpoints[str(stage)])
		# Selecting a map checkpoint always forfeits full-operation medals/time.
		full_run = false
		var pending: Array = game.progress.operation.checkpoints[str(stage)].get("pending_offers", [])
		if not pending.is_empty():
			stage -= 1
			stage_seed = _derived_seed(stage)
			offers.assign(pending)
			game.director.district_index = stage
			game.director.upgrades.assign(saved_build)
			game.progress.score = saved_score
			game.combat_mode = false
			game.state = "operation_break"
			result_title = "DISTRICT SECURED"
			result_detail = "Relay linked. Install one upgrade for the next stage."
			game.save_progress()
			_refresh()
			return
	game.save_progress()
	game.begin_operation_stage()

func seed_for_stage() -> int: return stage_seed

func leave() -> void:
	active = false
	relay_ready = false
	offers.clear()
	if game.get("challenge_modes") != null: game.challenge_modes.contract_leave()
	if game.get("warden") != null: game.warden.reset()

func setup_stage() -> void:
	if not active: return
	relay_taken = false
	relay_ready = false
	relay_pos = Vector2.ZERO
	offers.clear()
	game.director.district_index = stage
	game.director.upgrades.assign(saved_build)
	game.progress.score = saved_score
	game.combat_mode = true
	if operation_id == "freightline":
		transport.setup()
		return
	if stage == 3:
		game.obstacles.clear()
		game.gaps.clear()
		game.routes.clear()
		game.pickups.clear()
		game.bullets.clear()
		game.course_cursor = 1e9
		game.gunplay.reset()
		game.gunplay.spawn_timer = 1e9
		game.phase_charges = 2 if 'warden_phase' in game.director.upgrades else 1
		game.warden.start()
		return
	course.build_stage(stage)
	if game.get("signals") != null: game.signals.reset()
	relay_pos = course.next_pos()
	relay_ready = true

func update(dt: float, previous_centre: Vector2, phase_protected: bool = false) -> void:
	if not active or game.state != "running": return
	total_time += dt
	if stage == 3: return
	var body: Rect2 = BODY.rect(game.x, game.y, game.get("slide") == true)
	var phasing: bool = phase_protected or float(game.get("phase_timer") if game.get("phase_timer") != null else 0.0) > 0
	if operation_id == "freightline":
		transport.update(dt, body, phasing)
		if transport.health <= 0 and game.state == "running": transport_victory()
		return
	course.update(dt, body, phasing, previous_centre)
	relay_taken = course.ready()
	relay_pos = course.next_pos()
	if game.gunplay.health <= 0:
		fail("SIGNAL LOST", "Three armor hits. Retry this district.")
		return
	if game.x < EXTRACTION_X: return
	if not relay_taken:
		fail("OBJECTIVES INCOMPLETE", course.objective_text() + ". Retry this district.")
		return
	saved_score = float(game.progress.score)
	saved_build.assign(game.director.upgrades)
	var next_checkpoint := _snapshot()
	next_checkpoint.seed = _derived_seed(stage + 1)
	_prepare_offers()
	next_checkpoint.pending_offers = offers.duplicate()
	game.progress.operation.checkpoints[str(stage + 1)] = next_checkpoint
	game.progress.operation.unlocked = maxi(int(game.progress.operation.unlocked), stage + 1)
	game.state = "operation_break"
	result_title = "DISTRICT SECURED"
	result_detail = "Objectives secured. Install one upgrade for the next stage."
	game.save_progress()
	_refresh()

func _prepare_offers() -> void:
	var pool: Array[String] = []
	for id in (["phase", "warden_core", "warden_phase"] if stage == 2 else MOVEMENT_UPGRADES):
		if id not in saved_build: pool.append(id)
	var choices := RandomNumberGenerator.new()
	choices.seed = stage_seed ^ 0x0B1AC0
	offers.clear()
	for index in mini(2, pool.size()): offers.append(pool.pop_at(choices.randi_range(0, pool.size() - 1)))

func choose_upgrade(id: String) -> bool:
	if not active or game.state != "operation_break" or id not in offers or id in saved_build: return false
	saved_build.append(id)
	stage += 1
	stage_seed = _derived_seed(stage)
	game.progress.operation.checkpoints[str(stage)] = _snapshot()
	offers.clear()
	game.save_progress()
	game.begin_operation_stage()
	return true

func notify_damage() -> void:
	if active and game.state == "running":
		damage_events += 1
		if game.get("challenge_modes") != null: game.challenge_modes.contract_hit()

func fail(reason: String, detail: String) -> void:
	if not active or game.state == "operation_result": return
	result_title = reason
	result_detail = detail
	game.state = "operation_result"
	game.save_progress()
	_refresh()

func retry() -> void:
	if not active: return
	if operation_id == "freightline":
		retries += 1
		total_time = 0
		damage_events = 0
		victory_recorded = false
		result_title = ""
		result_detail = ""
		if game.get("challenge_modes") != null: game.challenge_modes.contract_retry()
		game.begin_operation_stage()
		return
	if not game.progress.operation.checkpoints.has(str(stage)): return
	var next_retry := retries + 1
	var eligible := full_run
	_restore(game.progress.operation.checkpoints[str(stage)])
	retries = maxi(retries + 1, next_retry)
	full_run = eligible and full_run
	victory_recorded = false
	result_title = ""
	result_detail = ""
	if game.get("challenge_modes") != null: game.challenge_modes.contract_retry()
	game.progress.operation.checkpoints[str(stage)] = _snapshot()
	game.save_progress()
	game.begin_operation_stage()

func boss_victory() -> void:
	if not active or stage != 3 or victory_recorded or game.state != "running": return
	if game.gunplay.health <= 0:
		fail("SIGNAL LOST", "Three armor hits. Retry the Warden checkpoint.")
		return
	victory_recorded = true
	if full_run and game.get("challenge_modes") != null: game.challenge_modes.contract_finish()
	var operation: Dictionary = game.progress.operation
	operation.wins = int(operation.get("wins", 0)) + 1
	operation.medals["bronze"] = true
	var award := "BRONZE"
	if full_run and retries == 0 and damage_events <= 3:
		operation.medals["silver"] = true
		award = "SILVER"
		if damage_events == 0:
			operation.medals["gold"] = true
			award = "GOLD"
	if full_run and retries == 0:
		var best := float(operation.get("best_time", 0.0))
		if best <= 0 or total_time < best: operation.best_time = total_time
	game.progress.record_mastery("warden")
	result_title = "WARDEN DEFEATED  /  " + award
	result_detail = "%.1fs / %d damage / %d retries. WARDEN BLUE unlocked." % [total_time, damage_events, retries]
	game.state = "operation_result"
	if game.has_method("save_best"): game.save_best()
	game.save_progress()
	_refresh()

func transport_victory() -> void:
	if victory_recorded or game.gunplay.health <= 0: return
	victory_recorded = true
	var record: Dictionary = game.progress.freightline
	record.wins += 1
	if retries == 0 and (record.best_time <= 0 or total_time < record.best_time):
		record.best_time = total_time
	if game.get("challenge_modes") != null: game.challenge_modes.contract_finish()
	result_title = "FREIGHTLINE SECURED"
	result_detail = "%.1f s / %d hits / %d retries" % [total_time, damage_events, retries]
	game.radio.receive("switch", "Engine's down. The freight is ours. Clear the track, courier.", true)
	game.state = "operation_result"
	if game.has_method("save_best"): game.save_best()
	game.save_progress()
	_refresh()

func stage_name() -> String:
	return "FREIGHTLINE RUSH" if operation_id == "freightline" else STAGE_NAMES[stage]

func objective_text() -> String:
	if operation_id == "freightline": return transport.objective_text()
	if stage == 3: return "DEFEAT THE WARDEN  /  FIRE DURING EXPOSED COOLDOWNS"
	return course.objective_text()

func draw(camera: float) -> void:
	if not active or stage == 3: return
	if operation_id == "freightline":
		transport.draw(camera)
		return
	course.draw(camera)
	var exit_x := EXTRACTION_X - camera
	game.draw_line(Vector2(exit_x, 135), Vector2(exit_x, game.FLOOR), Color("72caff") if relay_taken else Color("ffbe51"), 4)




