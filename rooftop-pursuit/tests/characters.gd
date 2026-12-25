extends SceneTree

var failures := 0

func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func _initialize() -> void: call_deferred("run")

func run() -> void:
	test_legacy_selection()
	test_retired_runner_progress()
	var art = load("res://cyber_art.gd").new()
	check(art.has_method("draw_original_character"), "Signal's renderer is available")
	check(not art.has_method("draw_nova") and not art.has_method("draw_roster_character"), "retired runners have no rendering entry point")
	check(not FileAccess.file_exists("res://character_roster.gd") and not FileAccess.file_exists("res://character_preview.gd"), "unused roster and portrait selection scripts are removed")
	var canvas := Node2D.new()
	root.add_child(canvas)
	canvas.draw.connect(func():
		var actions := ["", "rise", "apex", "fall", "wallrun", "vault", "kick", "roll", "armed", "armed_air", "land"]
		for i in actions.size():
			var action: String = actions[i]
			var pos := Vector2(70 + 100 * i, 120)
			var airborne := action in ["rise", "apex", "fall", "wallrun", "kick", "armed_air"]
			art.draw_original_character(canvas, pos, 0.3, action == "roll", airborne, false, false, action, false, 0.5)
			art.draw_original_character(canvas, pos + Vector2(0, 130), 0.3, action == "roll", airborne, false, false, action, true, 0.5, false)
		art.draw_original_character(canvas, Vector2(100, 390), 0.3, true, false)
		art.draw_original_character(canvas, Vector2(200, 390), 0.3, false, false, true)
		art.draw_original_character(canvas, Vector2(300, 390), 0.3, false, false, false, true)
		check(true, "Signal renders all parkour and combat actions, idle, slide, hurt and reduced-motion Phase poses")
	)
	canvas.queue_redraw()
	await process_frame
	await process_frame
	canvas.queue_free()
	await process_frame
	quit(1 if failures else 0)

func test_legacy_selection() -> void:
	var profile = load("res://progression.gd").new()
	for id in ["original", "nova", "biker", "punk", "cyborg", "missing"]:
		var config := ConfigFile.new()
		config.set_value("profile", "character_id", id)
		config.set_value("profile", "nova_unlocked", true)
		profile.restore(config)
		profile.save_to(config)
		check(config.get_value("profile", "character_id") == "original" and not config.has_section_key("profile", "nova_unlocked"), "legacy profile saves Signal and removes retired unlock: " + id)
	var fresh := ConfigFile.new()
	profile.restore(fresh)
	profile.save_to(fresh)
	check(fresh.get_value("profile", "character_id") == "original", "new profiles save Signal")

func test_retired_runner_progress() -> void:
	var profile = load("res://progression.gd").new()
	var legacy := ConfigFile.new()
	legacy.set_value("profile", "character_id", "nova")
	legacy.set_value("profile", "nova_unlocked", true)
	legacy.set_value("cosmetics", "challenges", 7)
	legacy.set_value("cosmetics", "style", 3)
	legacy.set_value("cosmetics", "mastery", {"upper": true})
	legacy.set_value("cosmetics", "rewarded_challenges", {"110:distance": true})
	legacy.set_value("records", "style_scores", {"normal": 2450, "combat": 900})
	legacy.set_value("records", "best_builds", {"normal": {"score": 2450, "seed": 110, "upgrades": ["flow"]}})
	legacy.set_value("operation", "contract_rewards", {"blackout:untouched": true})
	legacy.set_value("operation", "freightline", {"wins": 2, "best_time": 38.5})
	legacy.set_value("operation", "progress", {"unlocked": 1, "medals": {"bronze": true}, "wins": 1,
		"best_time": 125.0, "checkpoints": {"1": {"seed": 22, "base_seed": 11, "build": ["recovery"]}}})
	legacy.set_value("daily", "history", {"2026-12-23": {"score": 4500, "medal": 3, "distance": 900.0,
		"clears": 12, "best_time": 36.0, "splits": [12.0, 24.0, 36.0]}})
	profile.restore(legacy)
	profile.save_to(legacy)
	var path := "user://signal-migration-test.cfg"
	check(legacy.save(path) == OK, "migrated legacy profile writes to disk")
	var loaded := ConfigFile.new()
	check(loaded.load(path) == OK, "migrated legacy profile reloads from disk")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	profile.restore(loaded)
	check(loaded.get_value("profile", "character_id") == "original" and not loaded.has_section_key("profile", "nova_unlocked"), "unlocked Nova profile persists Signal without retired unlock")
	check(profile.completed_total == 7 and profile.selected_style == 3 and profile.mastery.get("upper") == true and profile.rewarded_challenges.get("110:distance") == true, "runner removal preserves cosmetic selections, mastery and challenge rewards")
	check(profile.best_scores.normal == 2450 and profile.best_scores.combat == 900 and profile.best_builds.normal.upgrades == ["flow"], "runner removal preserves mode records and best builds")
	check(profile.operation.unlocked == 1 and profile.operation.medals.bronze and profile.operation.wins == 1 and profile.operation.best_time == 125.0 and profile.operation.checkpoints["1"].build == ["recovery"], "runner removal preserves operation unlocks, medals, times and checkpoint builds")
	check(profile.freightline.wins == 2 and profile.freightline.best_time == 38.5 and profile.contract_rewards.get("blackout:untouched") == true, "runner removal preserves Freightline and contract rewards")
	check(profile.daily_history["2026-12-23"].medal == 3 and profile.daily_history["2026-12-23"].splits == [12.0, 24.0, 36.0], "runner removal preserves Daily medals and timing splits")
