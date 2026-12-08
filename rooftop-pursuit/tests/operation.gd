extends SceneTree

var failures := 0

class Profile:
	extends RefCounted
	var operation := {"unlocked": 0, "medals": {}, "wins": 0, "best_time": 0.0, "checkpoints": {}}
	var score := 0.0
	var mastery := {}
	func record_mastery(id: String) -> bool:
		var fresh := not mastery.has(id)
		mastery[id] = true
		return fresh

class Director:
	extends RefCounted
	var district_index := 0
	var upgrades: Array[String] = []

class Gun:
	extends RefCounted
	var health := 1
	var spawn_timer := 0.0
	var targets := []
	var shots := []
	var hostile_shots := []
	func reset() -> void:
		health = 3
		targets.clear()
		shots.clear()
		hostile_shots.clear()

class Boss:
	extends RefCounted
	var active := false
	func start() -> void: active = true
	func reset() -> void: active = false

class Host:
	extends Node2D
	const FLOOR := 600.0
	var progress = Profile.new()
	var director = Director.new()
	var gunplay = Gun.new()
	var warden = Boss.new()
	var parkour = preload("res://parkour.gd").new(self)
	var campaign
	var menu = null
	var state := "menu"
	var x := 100.0
	var y := 600.0
	var phase_charges := 0
	var combat_mode := false
	var difficulty := 1
	var course_cursor := 0.0
	var routes := []
	var obstacles := []
	var gaps := []
	var pickups := []
	var bullets := []
	var saves := 0
	var launches := 0
	func save_progress() -> void: saves += 1
	func announce(_words: String, _priority: int = 0) -> void: pass
	func play_sound(_sound: String) -> void: pass
	func take_hit(_reason: String, _lead: float, _stun: float) -> void: gunplay.health -= 1
	func extend_course(_until: float) -> void:
		routes = [{"start": 700.0, "end": 1800.0, "h1": 124.0, "h2": 124.0}]
	func begin_operation_stage() -> void:
		launches += 1
		x = 100
		y = FLOOR
		director.upgrades.clear()
		parkour.clear()
		state = "running"
		campaign.setup_stage()

func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func secure(campaign) -> void:
	for item in campaign.course.objectives: campaign.course.complete(item)

func run() -> void:
	if not ResourceLoader.exists("res://campaign.gd"):
		check(false, "campaign module exists")
		quit(1)
		return
	var host := Host.new()
	root.add_child(host)
	var campaign = load("res://campaign.gd").new(host)
	host.campaign = campaign
	campaign.start()
	check(campaign.active and campaign.stage == 0 and campaign.full_run, "district one starts a full operation")
	var seed: int = campaign.seed_for_stage()
	check(seed > 0 and campaign.relay_ready and campaign.relay_pos.y < host.FLOOR - 100, "positive seed and upper-route relay")
	var before_saves: int = host.saves
	campaign.update(2.0, Vector2(100, 568))
	check(host.saves == before_saves and campaign.total_time == 2, "running clock does not save per frame")
	host.state = "paused"
	campaign.update(10.0, campaign.relay_pos)
	check(campaign.total_time == 2 and not campaign.relay_taken, "pause freezes clock and relay")
	host.state = "running"
	host.x = campaign.relay_pos.x + 60
	host.y = campaign.relay_pos.y + 32
	campaign.update(0.1, campaign.relay_pos - Vector2(60, 0))
	check(campaign.course.completed == 1 and not campaign.relay_taken, "swept upper-route crossing links first of three uplinks")
	secure(campaign)
	host.x = 12100
	campaign.update(0.1, Vector2(12000, 568))
	check(host.state == "operation_break" and campaign.offers.size() == 2 and host.progress.operation.unlocked == 1, "extraction unlocks next district and freezes for two upgrades")
	check(not campaign.choose_upgrade("invalid"), "invalid upgrade cannot advance")
	var selected: String = campaign.offers[0]
	check(campaign.choose_upgrade(selected) and campaign.stage == 1 and selected in host.director.upgrades and campaign.full_run, "automatic advancement preserves full run and selected build")
	var second_seed: int = campaign.seed_for_stage()
	check(second_seed != seed, "district seeds are distinct")
	host.progress.score = 900
	campaign.notify_damage()
	campaign.total_time += 5
	campaign.fail("CAUGHT", "Retry this district.")
	campaign.retry()
	check(campaign.seed_for_stage() == second_seed and campaign.damage_events == 0 and campaign.retries == 1 and campaign.total_time < 5, "retry restores checkpoint stats and seed with retry penalty")
	check(selected in host.director.upgrades and not campaign.relay_taken and host.progress.score == 0, "retry restores build, score and objective")
	host.x = 12100
	campaign.update(0.1, Vector2(12000, 568))
	check(host.state == "operation_result" and campaign.result_detail.to_lower().contains("power"), "missing power units fail extraction clearly")
	campaign.start(3)
	check(campaign.stage != 3, "locked boss selection cannot start")
	# Complete a new clean full operation.
	campaign.start()
	for district in 3:
		secure(campaign)
		host.x = 12100
		campaign.update(10.0, Vector2(12000, 568))
		if district == 2:
			check(campaign.offers.size() == 2 and campaign.offers.all(func(id): return id in ['phase', 'warden_core', 'warden_phase']), 'final offers each affect boss combat')
		check(campaign.choose_upgrade(campaign.offers[0]), "district %d upgrade advances" % district)
	check(campaign.stage == 3 and host.combat_mode and host.warden.active and host.gunplay.health == 3 and host.routes.is_empty(), "boss checkpoint creates clear arena with three armor")
	check(host.director.upgrades.size() == 3, "boss inherits three selected upgrades")
	check(host.phase_charges == (2 if "warden_phase" in host.director.upgrades else 1), "boss setup grants usable Phase charges")
	var original_build: Array = campaign.saved_build.duplicate()
	campaign.saved_build.assign(["flow", "phase", "warden_phase"])
	campaign.setup_stage()
	check(host.phase_charges == 2, "Phase Reserve starts boss with two charges")
	host.phase_charges = 0
	campaign.setup_stage()
	check(host.phase_charges == 2, "boss reset restores Phase Reserve charges")
	campaign.saved_build.assign(original_build)
	campaign.setup_stage()
	campaign.boss_victory()
	check(host.state == "operation_result" and host.progress.operation.medals.get("gold", false) and host.progress.operation.medals.get("silver", false) and host.progress.operation.medals.get("bronze", false), "clean full clear awards all medals")
	check(host.progress.operation.best_time > 0 and host.progress.operation.wins == 1 and host.progress.mastery.get("warden", false), "full clear records time, win and Warden mastery")
	campaign.boss_victory()
	check(host.progress.operation.wins == 1, "victory result is idempotent")
	var best: float = host.progress.operation.best_time
	campaign.start()
	for district in 3:
		secure(campaign)
		host.x = 12100
		campaign.update(10.0, Vector2(12000, 568))
		campaign.choose_upgrade(campaign.offers[0])
	host.progress.operation.medals = {}
	campaign.damage_events = 3
	campaign.boss_victory()
	check(host.progress.operation.medals.get("silver", false) and not host.progress.operation.medals.get("gold", false), "three accepted damage events permit silver only")
	campaign.start(3)
	campaign.full_run = true
	campaign.retries = 1
	campaign.total_time = 0.01
	var best_before_retry: float = host.progress.operation.best_time
	host.progress.operation.medals = {}
	campaign.boss_victory()
	check(not host.progress.operation.medals.get("silver", false), "retry disqualifies silver even with a clean resumed stage")
	check(host.progress.operation.best_time == best_before_retry, "retried operation cannot replace clean full-run best time")
	campaign.start(3)
	var prior_wins: int = host.progress.operation.wins
	host.gunplay.health = 0
	campaign.boss_victory()
	check(host.progress.operation.wins == prior_wins and host.state == "operation_result" and campaign.result_title == "SIGNAL LOST", "fatal trade cannot award boss victory")
	campaign.start(3)
	check(not campaign.full_run, "explicit unlocked checkpoint is never a full run")
	host.progress.operation.medals = {}
	campaign.boss_victory()
	check(host.progress.operation.medals.get("bronze", false) and not host.progress.operation.medals.get("silver", false) and not host.progress.operation.medals.get("gold", false) and host.progress.operation.best_time == best, "checkpoint boss victory awards bronze only and leaves full time")
	campaign.start()
	check(campaign.seed_for_stage() != seed, "fresh district-one run generates fresh nonce")
	secure(campaign)
	host.progress.score = 321
	host.x = 12100
	campaign.update(2.0, Vector2(12000, 568))
	var pending_choices: Array = campaign.offers.duplicate()
	var launches_before_resume: int = host.launches
	campaign.leave()
	campaign.start(1)
	check(host.launches == launches_before_resume and host.state == "operation_break" and campaign.stage == 0, "checkpoint selection resumes pending intermission without launching")
	check(campaign.offers == pending_choices and campaign.offers.size() == 2 and host.progress.score == 321, "resumed choice restores offers and captured score")
	check(campaign.choose_upgrade(campaign.offers[0]) and campaign.stage == 1 and host.launches == launches_before_resume + 1, "resumed intermission requires upgrade before next stage")
	check(not host.progress.operation.checkpoints["1"].has("pending_offers"), "choosing upgrade clears checkpoint pending offers")
	campaign.leave()
	check(not campaign.active and not host.warden.active, "leaving shuts down operation and boss")
	host.free()
	print("OPERATION RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)




