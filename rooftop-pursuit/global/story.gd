extends RefCounted
## Story progress and flow. The levels themselves are in chapter_1/districts/;
## this decides which one runs, who runs it, and what happens afterwards.

const CHAPTERS := preload("res://global/story_chapters.gd")
const CABLE_REACH := 60.0

var game: Node2D
var stage: RefCounted
var ending: RefCounted
var rank = preload("res://global/rank.gd").new()
var active := false
## Chapters finished, always in order, so this is also the next chapter's index.
var completed := 0
## Most chapters ever finished. Starting over keeps it, so no runner is lost.
var furthest := 0
## The last finished chapter's closing scene has not been watched yet.
var pending_scene := false
## All seven files of the Archive were saved once. Starting over keeps it.
var black_file := false
var index := 0
var scene := ""
var beat := 0
var replaying := false
## The runner this chapter has just unlocked for Run, shown in its closing scene.
var joined := ""
var title := ""
var plating := false
## Seconds since the shell broke, or -1.
var shell_age := -1.0
const SHELL := 0.7
var called: Array[int] = []
## Section reached inside the current chapter, and the parcels delivered so far.
var checkpoint := 0
var parcels := 0
var saved_checkpoint := [0, 0]
## The run fades in after a scene, but not on a retry.
const OPENING := 0.6
var opening := 0.0
## Districts finished in the story before each one had a third objective.
var finished_before := 0
## Raised when finished districts no longer mean the same thing.
const VERSION := 2

func _init(owner_game: Node2D) -> void:
	game = owner_game
	stage = preload("res://global/cutscene.gd").new(owner_game)
	ending = preload("res://chapter_1/chapter_end.gd").new(owner_game)

func chapter() -> Dictionary: return CHAPTERS.LIST[index]
func runner() -> String: return game.district_course.runner() if game.district() != null else chapter().runner
func finished() -> bool: return completed >= CHAPTERS.LIST.size()
func started() -> bool: return completed > 0
func unlocked(at: int) -> bool: return at >= 0 and at < CHAPTERS.LIST.size() and at <= completed
func has_perk(id: String) -> bool: return active and id in chapter().perks
func lines() -> Array: return with_kept(chapter()[scene], "lines") if not scene.is_empty() else []
## Lines, or their cues, with what is only there for a complete file.
func with_kept(usual: Array, part: String) -> Array:
	if scene != "after" or not black_file or not chapter().has("kept"): return usual
	var kept: Dictionary = chapter().kept
	return usual.slice(0, kept.at) + kept[part] + usual.slice(kept.at)
func line() -> Array: return lines()[beat]
## A third entry in a scene line is the speaker's mood.
func mood() -> String: return line()[2] if line().size() > 2 else "calm"
func last_line() -> bool: return beat >= lines().size() - 1

func open_menu() -> void:
	game.show_menu()
	game.state = "story_menu"
	_refresh()

func leave() -> void:
	active = false
	scene = ""
	joined = ""
	plating = false
	shell_age = -1.0
	rank.result = {}

func begin_new() -> void:
	completed = 0
	pending_scene = false
	saved_checkpoint = [0, 0]
	rank.forget()
	game.save_progress()
	play_chapter(0)

func resume() -> void:
	if pending_scene:
		_enter(completed - 1)
		if completed == furthest: joined = game.roster.joins_after(index)
		parcels = -1  # Not kept once the chapter is finished.
		play_scene("after")
	elif not finished(): play_chapter(completed)

func play_chapter(at: int) -> bool:
	if not unlocked(at): return false
	_enter(at)
	play_scene("before")
	return true

func _enter(at: int) -> void:
	game.show_menu()
	index = at
	replaying = at < completed and not (pending_scene and at == completed - 1)
	active = true
	game.district_course = load(chapter().script).new(game)
	var continuing := at == completed
	checkpoint = saved_checkpoint[0] if continuing else 0
	parcels = saved_checkpoint[1] if continuing else 0
	rank.enter(continuing)

func play_scene(which: String) -> void:
	scene = which
	beat = 0
	stage.key = ""
	game.state = "story_scene"
	_refresh()

func advance() -> void:
	if game.state != "story_scene": return
	if stage.card.press():
		if not stage.card.busy(): _refresh()
		return
	if last_line():
		finish_scene()
		return
	if stage.keeps_quiet(): return
	beat += 1
	_refresh()

func finish_scene() -> void:
	if game.state != "story_scene": return
	if scene == "before":
		launch()
		opening = OPENING
		return
	if scene == "after" and last_chapter():
		show_end()
		return
	if replaying or finished():
		_scene_watched()
		if rank.result.is_empty() or not last_chapter(): open_menu()
		else: show_rank()
		return
	_scene_watched()
	play_chapter(completed)

## The title after the very last scene, also when that is replayed or skipped.
## Then the runners on their roof, and the rank.
func show_end() -> void:
	scene = ""
	ending.open()
	game.state = "story_end"
	_refresh()

func leave_end() -> void:
	if game.state == "story_end": play_scene("roof")

func _scene_watched() -> void:
	if replaying or not pending_scene: return
	pending_scene = false
	game.save_progress()

func launch() -> void:
	if not active: return
	opening = 0.0
	var level := chapter()
	scene = ""
	called.clear()
	rank.begin(checkpoint > 0)
	if checkpoint > 0 and index == completed:
		# Saved at once, so that quitting does not take a retry back.
		rank.keep()
		game.save_progress()
	game.clear_mode()
	game.begin_level()
	plating = has_perk("plating")
	shell_age = -1.0
	game.district_course.name_section()
	game.radio.clear()
	# From a checkpoint, the calls already behind the runner stay quiet.
	for at in level.calls.size():
		if level.calls[at].get("x", INF) < game.x: called.append(at)
	game.queue_redraw()

func retry() -> void:
	if active: launch()

func restart_chapter() -> void:
	reach_checkpoint(0, 0)
	retry()

func reach_checkpoint(at: int, parcel_count: int) -> void:
	checkpoint = at
	parcels = parcel_count
	if index != completed: return
	saved_checkpoint = [at, parcel_count]
	rank.keep()
	game.save_progress()

func complete() -> void:
	if not active or game.state != "running": return
	if game.district() != null: parcels = game.district_course.delivered
	if chapter().has("kept") and game.district() != null and parcels >= game.district_course.door_total(): black_file = true
	if game.district() != null: rank.finish(chapter().id, parcels, game.district_course.door_total())
	if index == completed:
		completed += 1
		joined = game.roster.joins_after(index) if completed > furthest else ""
		furthest = maxi(furthest, completed)
		saved_checkpoint = [0, 0]
		rank.forget()
		pending_scene = true
	game.clear_mode()
	game.play_sound("pickup")
	# The scene is chosen before saving, so quitting here resumes the scene.
	game.save_progress()
	# The finale runs straight into its last scene. Its rank comes after the roof.
	if last_chapter(): play_scene("after")
	else: show_rank()

func last_chapter() -> bool: return index == CHAPTERS.LIST.size() - 1

func show_rank() -> void:
	game.state = "story_rank"
	_refresh()

func leave_rank() -> void:
	if last_chapter(): open_menu()
	else: play_scene("after")

## Runs the district just finished once more, from its start and without the scene.
func run_again() -> void:
	game.district_course = load(chapter().script).new(game)
	rank.result = {}
	checkpoint = 0
	parcels = 0
	launch()

func failed(reason: String) -> void:
	if not active or game.state == "story_result": return
	title = reason.trim_suffix(".")
	game.grapple.cancel()
	game.state = "story_result"
	game.play_sound("lose")
	_refresh()

func absorb_hit() -> bool:
	if not active or not plating: return false
	plating = false
	shell_age = 0.0
	game.play_sound("shell")
	return true

## Parity's outer shell bursting: white pieces, no red and no shaking, so it never
## looks like being hurt.
func draw_shell() -> void:
	if shell_age < 0 or shell_age > SHELL: return
	var part := shell_age / SHELL
	var middle := Vector2(game.view_x, game.y - (18 if game.slide else 40))
	for k in 8:
		var way := Vector2.from_angle(k * TAU / 8 + 0.2)
		var out: float = 26 + (70 * part if game.motion_enabled else 14.0) + k % 3 * 6
		var at := (middle + way * out + Vector2(0, 60 * part * part if game.motion_enabled else 0.0)).round()
		var side := way.orthogonal()
		var piece := PackedVector2Array([at - side * 10 - way * 3, at - way * 7, at + side * 9 - way * 2, at + side * 5 + way * 5, at - side * 7 + way * 4])
		var edge := piece.duplicate()
		edge.append(piece[0])
		game.draw_colored_polygon(piece, Color(Color("f2fbfa"), 1 - part * part))
		game.draw_polyline(edge, Color(Color("22363e"), 1 - part * part), 2)

func objectives_done() -> int: return game.level.completed

func update() -> void:
	if not active or game.state != "running": return
	if shell_age >= 0: shell_age += 1.0 / 60
	if opening > 0: opening = maxf(0, opening - 1.0 / 60)
	var calls: Array = chapter().calls
	for at in calls.size():
		if at in called: continue
		var call: Dictionary = calls[at]
		var due := false
		if call.has("last"):
			var last: RefCounted = game.district_course.last
			due = last != null and last.count >= call.last and last.clock >= call.get("clock", 0.0)
		else: due = game.x >= call.x if call.has("x") else objectives_done() >= call.done
		if not due: continue
		called.append(at)
		game.radio.receive(call.who, call.line, call.get("mood", "calm"))
		return

func hint() -> String:
	return game.level.hint()

func restore(config: ConfigFile) -> void:
	var saved: Variant = config.get_value("story", "completed", 0)
	completed = clampi(saved, 0, CHAPTERS.LIST.size()) if saved is int else 0
	var most: Variant = config.get_value("story", "furthest", 0)
	furthest = maxi(completed, clampi(most, 0, CHAPTERS.LIST.size()) if most is int else 0)
	var before: Variant = config.get_value("story", "finished_before", 0)
	finished_before = before if before is int else 0
	var file: Variant = config.get_value("story", "black_file", false)
	black_file = file is bool and file
	rank.restore(config, CHAPTERS.DISTRICTS)
	var version: Variant = config.get_value("story", "version", 0)
	if not version is int or version < VERSION:
		# These were cleared in an older story. The new one is played in order from the
		# first district; the runners already won stay.
		finished_before = completed
		completed = 0
		pending_scene = false
		saved_checkpoint = [0, 0]
		rank.forget()
		return
	var pending: Variant = config.get_value("story", "pending_scene", false)
	pending_scene = pending is bool and pending and completed > 0
	var reached: Variant = config.get_value("story", "checkpoint", 0)
	var carried: Variant = config.get_value("story", "parcels", 0)
	saved_checkpoint = [clampi(reached, 0, 8), clampi(carried, 0, 99)] if reached is int and carried is int else [0, 0]

func save(config: ConfigFile) -> void:
	config.set_value("story", "version", VERSION)
	config.set_value("story", "finished_before", finished_before)
	config.set_value("story", "completed", completed)
	config.set_value("story", "black_file", black_file)
	config.set_value("story", "furthest", furthest)
	config.set_value("story", "pending_scene", pending_scene)
	rank.save(config)
	config.set_value("story", "checkpoint", saved_checkpoint[0])
	config.set_value("story", "parcels", saved_checkpoint[1])

func _refresh() -> void:
	if is_instance_valid(game.menu): game.menu.refresh()
	game.queue_redraw()
