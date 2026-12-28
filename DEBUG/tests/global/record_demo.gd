extends SceneTree
## Records shots for the demo video. Not a test; DEBUG/scripts/export-demo.py runs it.
##   -- scout <chapter>              a picture every 1.5 s of play, and where things happen
##   -- shots <chapter> <x>:<seconds> ...   the bot plays there unseen, then the shot is filmed
## In place of <chapter>, "run <runner> <seed>" plays the endless mode.

const STEP := 1.0 / 60.0
var game
var bot
var level_bot
var steps := 0

func _initialize() -> void: call_deferred("run")

func begin(index: int, section: int = 0) -> void:
	game.story.completed = index
	game.story.saved_checkpoint = [section, 0]
	game.story.play_chapter(index)
	game.story.launch()
	level_bot = load("res://../DEBUG/tests/c1/bots/%s.gd" % game.story.chapter().id)

## The endless mode, on a known route.
func begin_run(runner: String, seed_number: int) -> void:
	game.choose_runner(runner)
	game.start_run(1)
	game.reset(seed_number)
	game.state = "running"
	game.menu.refresh()
	level_bot = null

func step() -> void:
	bot.press(bot.read(level_bot))
	game.radio.clear()
	steps += 1

func run() -> void:
	var args := OS.get_cmdline_user_args()
	game = load("res://global/app/main.tscn").instantiate()
	game.persist_records = false
	root.add_child(game)
	game.motion_enabled = true
	game.music_enabled = false
	game.sound_enabled = false
	game.controls.master_volume = 1.0
	game.controls.effects_volume = 1.0
	game.set_physics_process(false)
	game.story.furthest = 7  # An experienced player: no key prompts.
	bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
	if args[1] == "run": begin_run(args[2], int(args[3]))
	else: begin(int(args[1]))
	if args[1] == "run": args = PackedStringArray([args[0], "9"]) + args.slice(4)
	if args[0] == "scout": await scout(int(args[1]))
	else: await shots(args.slice(2))
	game.queue_free()
	await process_frame
	quit()

func scout(index: int) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../DEBUG/artifacts/trailer/scout"))
	var seen := ""
	var taken := 0
	while steps < (24000 if index < 9 else 2200):
		if game.state == "story_result":
			print("FAILED x%.0f %s" % [game.x, game.story.title])
			game.story.retry()
		if game.state != "running": break
		step()
		var d = game.district()
		var now := "%d %s %s armor%d" % [d.section, d.mode, "LAST%d" % d.last.count if d.last != null else "", d.armor] if d != null else ""
		if now != seen:
			seen = now
			print("x%.0f step%d %s" % [game.x, steps, now])
		if steps % 90 == 0:
			game.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var picture := root.get_texture().get_image()
			picture.resize(384, 216, Image.INTERPOLATE_BILINEAR)
			picture.save_jpg(ProjectSettings.globalize_path("res://../DEBUG/artifacts/trailer/scout/%d-%03d.jpg" % [index if index < 9 else game.course_seed, taken]))
			print("PIC %d x%.0f" % [taken, game.x])
			taken += 1
	print("SCOUTED %d: %s at x%.0f, %d steps" % [index, game.state, game.x, steps])

func shots(list: Array) -> void:
	for shot in list:
		var part: PackedStringArray = shot.split(":")
		game.sound_enabled = false
		while game.x < float(part[0]):
			if game.state == "story_result": game.story.retry()
			if game.state != "running": break
			step()
		game.sound_enabled = true
		var from := Engine.get_process_frames()
		for frame in int(float(part[1]) * 60):
			if game.state != "running": break
			step()
			game.queue_redraw()
			await process_frame
		print("SHOT %s %d %d %s" % [shot, from, Engine.get_process_frames(), game.state])
