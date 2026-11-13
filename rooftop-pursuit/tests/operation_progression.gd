extends SceneTree

var failures := 0
const Progression = preload("res://progression.gd")

func check(ok: bool, label: String) -> void:
	if ok: print("PASS: " + label)
	else:
		push_error("FAIL: " + label)
		failures += 1

func _initialize() -> void:
	var fresh = Progression.new()
	check(fresh.get("operation") is Dictionary, "fresh profiles expose persistent operation progress")
	if not fresh.get("operation") is Dictionary:
		quit(1)
		return
	check(fresh.operation == {"unlocked": 0, "medals": {}, "wins": 0, "best_time": 0.0, "checkpoints": {}}, "operation starts at district one with no earned results")
	var legacy := ConfigFile.new()
	legacy.set_value("cosmetics", "challenges", 6)
	legacy.set_value("cosmetics", "style", 3)
	legacy.set_value("records", "style_scores", {"normal": 420})
	fresh.restore(legacy)
	check(fresh.selected_style == 3 and fresh.best_scores.normal == 420 and fresh.operation.unlocked == 0, "legacy profile retains styles and records with fresh operation defaults")
	check(not fresh.select_style(8), "Warden trail stays locked before Warden mastery")
	check(fresh.record_mastery("warden") and not fresh.record_mastery("warden"), "Warden mastery is awarded exactly once")
	check(fresh.select_style(8) and fresh.STYLES[8].name == "WARDEN BLUE" and fresh.style_requirement(8) == "Defeat the Warden", "Warden mastery unlocks the appended trail")
	check(fresh.STYLES[3].name == "GHOST VIOLET" and fresh.style_requirement(3) == "Complete 6 run challenges", "legacy trail indices and requirements stay compatible")
	fresh.operation = {"unlocked": 3, "medals": {"bronze": true, "silver": true}, "wins": 2, "best_time": 221.5, "checkpoints": {"3": {"seed": 31337, "base_seed": 12345, "score": 4820.5, "pending_offers": ["dash", "double_jump"], "build": ["double_jump", "dash"], "full_run": true, "total_time": 190.5, "damage_events": 2, "retries": 0}}}
	var saved := ConfigFile.new()
	fresh.save_to(saved)
	var path := ProjectSettings.globalize_path("res://../artifacts/operation-progression-roundtrip.cfg")
	check(saved.save(path) == OK, "operation profile writes to workspace artifact")
	var loaded := ConfigFile.new()
	check(loaded.load(path) == OK, "operation profile reads from workspace artifact")
	var recovered = Progression.new()
	recovered.restore(loaded)
	check(recovered.operation == fresh.operation and recovered.selected_style == 8 and recovered.is_style_unlocked(8), "operation results checkpoint base seed cumulative score pending offers build and Warden trail survive disk roundtrip")
	var independent = Progression.new()
	independent.restore(loaded)
	recovered.operation.checkpoints["3"].build.append("extra")
	recovered.operation.medals.gold = true
	if recovered.operation.checkpoints["3"].has("pending_offers"):
		recovered.operation.checkpoints["3"].pending_offers.append("extra")
	check(independent.operation.checkpoints["3"].build == ["double_jump", "dash"] and not independent.operation.medals.has("gold") and independent.operation.checkpoints["3"].get("pending_offers", []) == ["dash", "double_jump"], "restored nested checkpoint and medal dictionaries are independent")
	var partial := ConfigFile.new()
	partial.set_value("operation", "progress", {"wins": 1, "checkpoints": {"2": {"seed": 42, "build": ["dash"]}}})
	recovered.restore(partial)
	check(recovered.operation.unlocked == 0 and recovered.operation.wins == 1 and recovered.operation.medals.is_empty() and recovered.operation.best_time == 0.0, "partial operation data merges fresh defaults without stale prior state")
	check(recovered.operation.checkpoints["2"] == {"seed": 42, "base_seed": 42, "score": 0.0, "pending_offers": [], "build": ["dash"], "full_run": false, "total_time": 0.0, "damage_events": 0, "retries": 0}, "partial checkpoints merge safe nested defaults")
	var corrupt := ConfigFile.new()
	corrupt.set_value("operation", "progress", {"unlocked": 80, "wins": -9, "best_time": "broken", "medals": {"bronze": true, "gold": "false"}, "checkpoints": {"3": {"seed": 12, "base_seed": "broken", "score": NAN, "pending_offers": "broken", "build": ["dash", 17], "full_run": "false", "total_time": -3.0, "damage_events": -2, "retries": "oops"}, "bad": 4}})
	recovered.restore(corrupt)
	check(recovered.operation.unlocked == 3 and recovered.operation.wins == 0 and recovered.operation.best_time == 0.0 and recovered.operation.medals == {"bronze": true}, "corrupt operation counts times and medal values restore safely")
	check(recovered.operation.checkpoints.size() == 1 and recovered.operation.checkpoints["3"] == {"seed": 12, "base_seed": 12, "score": 0.0, "pending_offers": [], "build": ["dash"], "full_run": false, "total_time": 0.0, "damage_events": 0, "retries": 0}, "corrupt checkpoint fields cannot leak invalid runtime state")
	var offers_config := ConfigFile.new()
	offers_config.set_value("operation", "progress", {"checkpoints": {"1": {"pending_offers": ["dash", 4, "double_jump"]}}})
	recovered.restore(offers_config)
	check(recovered.operation.checkpoints["1"].get("pending_offers", []) == ["dash", "double_jump"], "pending upgrade offers discard malformed non-string entries")
	corrupt.set_value("operation", "progress", ["invalid"])
	recovered.restore(corrupt)
	check(recovered.operation == {"unlocked": 0, "medals": {}, "wins": 0, "best_time": 0.0, "checkpoints": {}}, "non-dictionary operation save resets to safe defaults")
	print("OPERATION PROGRESSION RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)
