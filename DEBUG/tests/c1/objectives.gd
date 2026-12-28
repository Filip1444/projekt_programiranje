extends SceneTree
## Third objectives: what a player who does nothing, or the wrong thing, runs into, and
## the order of the story. Run with "-- --shots" (and a window) for pictures.

const STEP := 1.0 / 60
var failures := 0
var game
var level
var last

func _initialize() -> void: call_deferred("run")

func check(ok: bool, words: String) -> void:
	if ok: print("PASS: " + words)
	else:
		push_error("FAIL: " + words)
		failures += 1

func enter(id: String, saved: int = 7) -> void:
	var slot: int = game.story.CHAPTERS.index_of(id)
	game.story.completed = slot
	game.story.pending_scene = false
	game.story.saved_checkpoint = [7, saved]
	game.story.play_chapter(slot)
	game.story.launch()
	level = game.district_course
	last = level.last

func clear_road() -> void:
	last.rows = []
	game.obstacles.clear()
	game.gaps.clear()
	level.pads.clear()
	level.towers.clear()
	level.snares.clear()

## One section of the Span's deck, 600 px ahead, and somebody who holds the cable while `holds` says so.
func section(holds: Callable, done: Callable, ahead: float = 600.0) -> Dictionary:
	enter("span")
	clear_road()
	last.sections.clear()
	last.place([game.x + ahead, "deck", 420])
	var one: Dictionary = last.sections[0]
	for frame in 600:
		if done.call(one) or game.state != "running": break
		game.simulate(STEP, false, false, false, holds.call(one))
	return one

func winch() -> void:
	var past := func(one: Dictionary) -> bool: return one.gap.y + 40 < game.x
	var one := section(func(_one: Dictionary) -> bool: return false, past)
	check(one.state == "lost" and last.count == 0 and level.strikes == 2 and game.state == "running", "nobody pulls: no road, and one stumble")
	one = section(func(_one: Dictionary) -> bool:
		last.count = 3  # A faster winch, so there is some road left afterwards.
		return true, func(o: Dictionary) -> bool: return o.state == "slips", 745)
	check(one.state == "slips" and last.hooked.is_empty(), "held for too long, the cable slips")
	for frame in 8: game.simulate(STEP, false, false, false, true)
	check(one.state == "slips" and one.y > last.TOP + 3, "and does not take hold again while the key stays down")
	game.simulate(STEP, false, false, false, false)
	game.simulate(STEP, false, false, false, true)
	check(is_same(last.hooked, one), "after letting go it does")
	one = section(func(o: Dictionary) -> bool: return o.y > 60, func(o: Dictionary) -> bool: return last.hooked.is_empty() and o.y < 70)
	check(one.state == "hangs" and last.count == 0, "let go too early, it sinks again")
	one = section(func(o: Dictionary) -> bool: return not last.level_now(o), past)
	check(one.state == "locked" and last.count == 1 and level.strikes == 3 and one.gap not in game.gaps, "let go while it is level, it locks and carries him")
	# The sixth one done while another hangs right behind it.
	enter("span")
	clear_road()
	last.sections.clear()
	last.place([game.x + 500, "deck", 400])
	last.count = last.goal
	var seen: int = level.strikes
	until(func() -> bool: return game.state != "running" or last.over_time > 2.2)
	check(last.over and game.y == game.FLOOR and level.strikes == seen, "no hole is left once the bridge holds")
	# Every section can be raised in time from the moment the winch reaches it, also at its fastest.
	for reel in last.REELS:
		check((last.DEEP + last.ABOVE) / reel < (last.REACH - last.LAST) / game.SPEED - 0.4, "%d px a second is enough" % reel)
		check((last.ABOVE + last.BELOW) / reel > 0.2, "and leaves %.2f s to let go" % ((last.ABOVE + last.BELOW) / reel))
	# What stands on a section is in the way only once it is part of the road.
	enter("span")
	clear_road()
	last.sections.clear()
	last.place([game.x + 600, "deck", 560, "winch"])
	check(game.obstacles.is_empty(), "the load rides up with its section")
	until_held(func() -> bool: return last.count == 1)
	check(game.obstacles.size() == 1 and game.obstacles[0].x > game.x + 250, "and is an ordinary obstacle afterwards, with time to see it")

func until_held(done: Callable) -> void:
	for frame in 600:
		if done.call() or game.state != "running": return
		game.simulate(STEP, false, false, false, not last.next_section().is_empty() and not last.level_now(last.next_section()))

func until(done: Callable, duck: bool = false, limit: int = 2400) -> bool:
	for frame in limit:
		if done.call(): return true
		if game.state != "running": return false
		game.simulate(STEP, duck)
	return false

func bot_until(done: Callable, limit: int = 4000) -> bool:
	var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
	for frame in limit:
		if done.call(): return true
		if game.state != "running": return false
		bot.play()
	return false

func run() -> void:
	game = load("res://global/app/main.tscn").instantiate()
	game.persist_records = false
	root.add_child(game)
	game.sound_enabled = false
	game.set_physics_process(false)
	if "--shots" in OS.get_cmdline_user_args(): await shots()
	else: rules()
	game.queue_free()
	await process_frame
	await process_frame
	print("OBJECTIVES RESULT: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func rules() -> void:
	for id in game.story.CHAPTERS.DISTRICTS:
		enter(id)
		check(last != null and not level.in_boss() and level.strikes == 3 and not last.name.is_empty(), "%s: %s" % [id, last.name])
		var wide: float = game.font.get_string_size(level.with_keys(last.brief), HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		check(wide < 1200 and last.PIXELS.width(last.name, 40) < 1240, "its card fits")
		# Falling costs one stumble, and the run goes on.
		clear_road()
		game.gaps.append(Vector2(game.x + 60, game.x + 260))
		until(func() -> bool: return game.y > 700)
		until(func() -> bool: return game.y == game.FLOOR)
		check(game.state == "running" and level.last == last and (level.strikes == 2 or game.story.has_perk("plating") and level.strikes == 3) and game.x > game.gaps[0].y, "a fall costs a stumble and puts you back on the roof")
		if id != "blackout": check(last.count == 0, "nothing is won by waiting")
	# Lowline
	enter("lowline")
	clear_road()
	until(func() -> bool: return false)
	check(game.state == "story_result" and game.story.title == "THE SWEEP CAUGHT YOU", "ignoring every awning, the light catches up")
	game.story.retry()
	last = game.district_course.last
	check(last != null and last.lead == last.START and game.state == "running", "a retry starts at the objective again, not at the boss")
	# The light moves at once, both ways.
	clear_road()
	until(func() -> bool: return absf(last.shown - last.lead) < 2)
	for way in ["hurt", "bounced"]:
		var stood: float = last.shown
		if way == "hurt": last.hurt()
		else: last.bounced()
		for frame in 18: game.simulate(STEP, false)
		check((stood - last.shown > 40) if way == "hurt" else (last.shown - stood > 20), "0.3 s after %s, the light has moved %.0f" % ["a stumble" if way == "hurt" else "an awning", last.shown - stood])
		until(func() -> bool: return absf(last.shown - last.lead) < 2)
	# Whatever hangs, hangs from something that stands on the roof.
	for id in game.story.CHAPTERS.DISTRICTS:
		game.story.completed = game.story.CHAPTERS.index_of(id)
		for saved in [[0, 0], [7, 7]]:
			game.story.saved_checkpoint = saved
			game.story.play_chapter(game.story.completed)
			game.story.launch()
			if saved[0] == 7:
				for ahead in 12:
					game.x += 900
					game.district_course.last.update(0.0, Rect2())
			for one in game.obstacles:
				if one.kind != "beam" or (id == "skybridge" and one.skin == "gate"): continue
				var level_floor: bool = [-16.0, 110.0].all(func(foot: float) -> bool: return game.has_roof(one.x + foot))
				if not level_floor: check(false, "%s: the support of the %s at %d stands on the roof" % [id, one.skin, one.x])
	# The way out: nothing cuts from a run to a scene without going dark first.
	enter("lowline")
	clear_road()
	last.count = last.goal
	var veils: Array = []
	while game.state == "running" and veils.size() < 400:
		game.simulate(STEP, false)
		if game.state == "running": veils.append(last.veil())
	check(game.state == "story_rank", "the rank comes up in the dark")
	game.story.leave_rank()
	check(game.state == "story_scene" and veils[-1] == 1.0 and veils[0] == 0.0 and veils.size() > 150, "the run fades out before the closing scene, which fades in")
	# Span
	enter("span")
	bot_until(func() -> bool: return last.count == 2)
	check(last.count == 2 and level.strikes == 3 and last.sections.filter(func(one: Dictionary) -> bool: return one.state == "locked" and game.has_roof(one.gap.x + 100)).size() >= 1, "a section let go of while it is level becomes the road")
	winch()
	# Ward
	enter("signal_ward")
	clear_road()
	check(last.people.is_empty() and game.entangle_ready(), "nobody is there to be seen at first")
	game.entangle()
	until(func() -> bool: return game.entangled_time <= 0)
	var found: int = last.count
	check(found in [3, 4], "entangled and only running: %d of 5" % found)
	until(func() -> bool: return last.clock > 3.4)
	check(last.people.all(func(one: Dictionary) -> bool: return one.found >= 0), "the others are gone with the superposition")
	check(until(func() -> bool: return game.entangle_ready(), false, 500), "and Entanglement comes back sooner here")
	# Somebody passed by leaves no mark on Hush, and the last one found ends it, also in the air.
	enter("signal_ward")
	clear_road()
	last.count = 17
	last.people.append({"x": game.x + 200, "up": true, "kind": 0, "found": -1.0})
	last.people.append({"x": game.x + 60, "up": true, "kind": 1, "found": -1.0})
	game.entangle()
	last.was = true
	var missed_one: float = game.x + 60
	until(func() -> bool:
		if game.grounded and last.people.any(func(one: Dictionary) -> bool: return one.x - game.x < 105 and one.x > missed_one): game.jump_buffer = 0.14
		return last.over, false, 100)
	check(last.over and last.count == 18 and level.strikes == 3 and game.stumble == 0, "the eighteenth is caught in the air, and one missed costs nothing")
	check(last.people.all(func(one: Dictionary) -> bool: return one.found >= 0), "whoever is still there walks out as well")
	until(func() -> bool: return last.over_time > 1)
	check(last.count == 18, "and the count stays at eighteen")
	# Foundry
	enter("foundry")
	clear_road()
	until(func() -> bool: return false)
	check(game.state == "story_result" and game.story.title == "THE FURNACE BLEW" , "left alone, the furnace blows")
	for pose in ["run", "slide", "jump"]:
		for aim in ["run", "slide", "jump"]:
			enter("foundry")
			clear_road()
			last.wheels.clear()
			last.place([game.x + 420, "wheel", aim])
			if pose == "jump": game.jump_buffer = 0.14
			until(func() -> bool:
				if pose != "jump" and game.x > last.from + 30 or pose == "jump" and absf(game.vy) < 260 and not game.grounded: game.gunplay.fire()
				return last.wheels.is_empty() or last.wheels[0].open >= 0 or last.wheels[0].missed, pose == "slide", 200)
			var hit: bool = not last.wheels.is_empty() and last.wheels[0].open >= 0
			if hit != (pose == aim): check(false, "shooting a %s wheel from a %s: %s" % [aim, pose, hit])
	check(true, "every wheel wants its own stance")
	wheel_hints()
	latched_in_the_air()
	relay_hands_over()
	enter("foundry")
	var missed := {}
	until(func() -> bool:
		game.obstacles.clear()
		game.gaps.clear()
		for wheel in last.wheels:
			if wheel.missed: missed[wheel.x] = true
		return missed.size() == 3, false, 1500)
	check(game.state == "running" and last.heat < 95, "missing the first three wheels can still be made good (%d)" % last.heat)
	enter("foundry")
	clear_road()
	last.wheels.clear()
	var heat: float = last.heat
	last.hurt()
	check(is_equal_approx(last.gauge_was, heat / last.FULL) and last.gauge_age == 0 and last.heat == heat + last.BUMP, "the gauge shows what a bump added")
	last.place([game.x + 60, "wheel", "run"])
	last.shot_at(last.wheel_rect(last.wheels[0]))
	check(last.gauge_was > last.heat / last.FULL and last.count == 1, "and what a wheel took off")
	# Archive
	enter("archive", 0)
	check(last.goal == 3, "without a single file, there are still the packet's own names")
	enter("archive", 5)
	check(last.goal == 5 and game.obstacles.is_empty(), "as many names as files saved")
	until(func() -> bool: return not last.pair.is_empty())
	var seen: float = (last.pair.at - game.x) / game.SPEED
	check(seen > 2.3, "%.1f seconds to choose a letter" % seen)
	var before: int = last.hole
	var wrong_up: bool = not last.pair.right
	until(func() -> bool:
		if wrong_up and last.pair.at - game.x < 110 and game.grounded: game.jump_buffer = 0.14
		return level.strikes < 3)
	check(level.strikes == 2 and last.hole == before and not last.pair.is_empty(), "a wrong letter costs a stumble and is asked again")
	black_file()
	game.story.black_file = true
	enter("archive", 6)
	last.finish()
	game.story.leave_rank()
	check(game.story.black_file and game.story.lines().size() == game.story.chapter().after.size(), "six files are not the whole file, not even for somebody who once had it")
	game.story.black_file = false
	enter("archive", 7)
	check("Vesper keeps" in last.done_words and last.NAMES.all(func(entry: Array) -> bool: return entry[0] in last.WHO), "everybody in the file is somebody")
	last.finish()
	game.story.leave_rank()
	check(game.story.black_file and game.story.lines().size() == game.story.chapter().after.size() + 2 and "Naomi" in game.story.lines()[3][1], "all seven files add to the closing scene")
	var kept := ConfigFile.new()
	game.story.save(kept)
	game.story.black_file = false
	game.story.restore(kept)
	check(game.story.black_file, "and the file is kept for good")
	game.state = "black_file"
	game.menu.refresh()
	var read: Array = game.menu.screen.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	check(last.NAMES.all(func(entry: Array) -> bool: return entry[0] in read and last.WHO[entry[0]] in read), "all seven can be read again from the story menu")
	game.handle_action("", true)
	check(game.state == "story_menu", "and back leads to the story menu")
	enter("archive", 5)
	last.count = 2
	last.phase = "fill"
	check(last.counter() == "2 / 5", "a name with holes does not count yet")
	last.phase = "whole"
	check(last.counter() == "3 / 5", "it counts as soon as it is whole")
	last.count = 4
	check(last.counter() == "5 / 5", "and so does the last one")
	# The theft during the fight.
	game.story.completed = 4
	game.story.saved_checkpoint = [3, 6]
	game.story.play_chapter(4)
	game.story.launch()
	level = game.district_course
	var taken := []
	for armor in [4, 3, 2, 1]:
		level.armor = armor
		level._file_row()
		taken.append(level.stolen)
	check(taken[0] > 0 and taken[0] < taken[1] and taken[-1] == 6 and level.delivered == 6, "REDACTOR blacks out the saved files row by row: %s" % [taken])
	# Skybridge
	enter("skybridge")
	bot_until(func() -> bool: return last.count == 3)
	check(last.line.size() == 3 and last.count == 3, "freed couriers follow in line")
	game.story.plating = false
	level.hurt_time = 0
	level.hurt("TEST")
	check(last.count == 2 and last.lost.size() == 1, "a stumble loses the last one")
	# Blackout
	enter("blackout")
	var ran: Array = []
	bot_until(func() -> bool:
		if ran.is_empty() or ran[-1] != level.runner(): ran.append(level.runner())
		return level.last == null, 5000)
	check(ran == ["switch", "vesper", "tether", "hush", "cinder", "parity", "switch"] and level.mode == "door", "everybody runs a leg, then Switch is alone at the door: %s" % [ran])
	check(level.scene_x - last.marks[-1] < 12, "Switch takes over from Parity right at the mark")
	var from_door: Array = level.CREW.map(func(one: Array) -> float: return level.crew_x(one) - level.scene_x)
	check(range(6).all(func(k: int) -> bool: return absf(from_door[k] - level.CREW[k][1]) < 25), "the crew starts from where it was waiting: %s" % [from_door])
	# One district after another.
	game.story.completed = 0
	game.story.pending_scene = false
	for at in range(1, 7): check(not game.story.play_chapter(at), "district %d is locked in a new story" % (at + 1))
	game.story.saved_checkpoint = [0, 0]
	game.story.play_chapter(0)
	game.story.launch()
	game.district_course.section = 3
	game.district_course.begin_boss()
	game.district_course.win()
	check(game.story.completed == 0 and game.state == "running" and not game.story.unlocked(1), "beating only the boss does not open the next district")
	game.district_course.last.count = 1
	game.district_course.last.over = true
	game.district_course.last.over_time = 9.0
	game.simulate(STEP, false)
	check(game.story.completed == 1 and game.story.unlocked(1) and not game.story.unlocked(2), "clearing the third objective opens exactly the next one")

## Six runners, one after another, and nobody starts with what the last one left on.
func relay_hands_over() -> void:
	enter("blackout")
	game.controls.toggle_slide = true
	var bot = load("res://../DEBUG/tests/global/story_bot.gd").new(game)
	var order: Array[String] = []
	var clean := true
	var before: String = level.shape
	for frame in 6000:
		if game.state != "running" or level.last == null: break
		level.strikes = 3
		# The worst habits: a latched slide and an empty gun right at the change.
		var near: bool = last.marks.any(func(mark: float) -> bool: return absf(mark - game.x) < 40)
		if near and game.grounded: game.controls.slide_latched = true
		if near and game.combat_mode: game.gunplay.fire()
		bot.play()
		if level.last == null or level.shape == before: continue
		before = level.shape
		order.append(before)
		var gun = game.gunplay
		clean = clean and not game.grapple.active and not game.controls.slide_latched and gun.shots.is_empty() and gun.reload_timer == 0 and gun.ammo == gun.magazine and game.entangled_time == 0
		clean = clean and game.combat_mode == (before in level.GUNS) and game.can_entangle() == (before == "hush")
	check(order == (["vesper", "tether", "hush", "cinder", "parity"] as Array[String]) and clean, "the relay hands over to each in turn, clean: %s" % [order])
	check(level.mode == "door" and level.shape == "switch" and not game.combat_mode, "and Parity hands it to Switch, unarmed")
	# Hanging on a rope when the leg ends.
	enter("blackout")
	level.become("tether")
	game.grapple.active = true
	level.become("hush")
	check(not game.grapple.active, "nobody inherits a rope")
	game.controls.toggle_slide = false
	game.controls.slide_latched = false

## The pause menu has to be right for both ways of sliding, and for whatever key it is.
## A latched slide goes on after the landing. Tapping again in the air would end it.
func latched_in_the_air() -> void:
	enter("foundry")
	clear_road()
	game.controls.toggle_slide = true
	game.controls.slide_latched = true
	game.slide = false
	game.grounded = false
	last.wheels.clear()
	last.place([game.x + 420, "wheel", "slide"])
	var slide: String = game.controls.caption("slide")
	check(slide not in level.hint() and "Land" in level.hint(), "latched and in the air, a low wheel asks for no tap: " + level.hint())
	check("to stand" in level.slide_words() and "Stay low" in level.slide_words(), "and a low obstacle says what a tap would do: " + level.slide_words())
	game.controls.toggle_slide = false
	game.controls.slide_latched = false

func wheel_hints() -> void:
	var controls = game.controls
	var key: Array = controls.bindings.slide.key.duplicate()
	for device in ["key", "pad"]:
		for toggle in [false, true]:
			enter("foundry")
			clear_road()
			controls.device = device
			controls.toggle_slide = toggle
			controls.bindings.slide.key = [KEY_CTRL]
			var slide: String = controls.caption("slide")
			var fire: String = controls.caption("fire")
			var told := {}
			for aim in ["slide", "run", "jump"]:
				last.wheels.clear()
				last.place([game.x + 420, "wheel", aim])
				told[aim] = level.hint()
			last.wheels[0].x = game.x + game.gunplay.RANGE + 60
			told["far"] = level.hint()
			check(told.slide == "Low wheel. %s %s, then %s." % ["Tap" if toggle else "Hold", slide, fire], "a low wheel, %s, %s: %s" % [device, "toggle" if toggle else "hold", told.slide])
			check(told.run == "Shoot the wheel with %s." % fire and told.jump == "High wheel. Press %s, then %s." % [controls.caption("jump"), fire] and told.far == "Every wheel you miss makes it hotter.", "the other wheels say what they did")
			last.wheels.clear()
			last.place([game.x + 420, "wheel", "slide"])
			controls.slide_latched = toggle
			game.simulate(STEP, true)
			check(level.hint() == "Low wheel. Shoot with %s." % fire, "already sliding: %s" % level.hint())
			check("then" not in level.slide_words() or not toggle, "and nothing tells a sliding runner to tap first: %s" % level.slide_words())
			controls.slide_latched = false
			if toggle: check(slide in level.hint() and "then" in level.slide_words(), "a latch lost in the pause has to be tapped again: %s" % level.hint())
	controls.device = "key"
	controls.toggle_slide = false
	controls.bindings.slide.key = key
	# The cue for letting go is a ring that lights up. No hint may ask for a word that is not there.
	for id in game.story.CHAPTERS.DISTRICTS:
		enter(id)
		var said: Array = [last.brief, last.hint()]
		game.story.saved_checkpoint = [0, 0]
		game.story.launch()
		for zone in game.district_course.hints: said.append(zone[2])
		check(said.all(func(words: String) -> bool: return "RELEASE" not in words), "%s names no word that never appears" % id)

## Every name is harder than the one before, and each of its letters can be reached.
func black_file() -> void:
	enter("archive", 7)
	var steps: Array = last.STEPS
	var harder: bool = steps.size() == last.NAMES.size()
	for i in range(1, steps.size()):
		var was: Dictionary = steps[i - 1]
		var now: Dictionary = steps[i]
		harder = harder and now.lost >= was.lost and now.pick >= was.pick and now.read < was.read and now.pace > was.pace and now.alike >= was.alike
		if now.pick == was.pick: harder = harder and now.ahead < was.ahead and now.next < was.next
	check(harder and steps[0].lost == 1 and steps[0].pick == 2 and steps[-1].lost == 4 and steps[-1].pick == 3, "name after name loses more letters, sooner, with more to pick from")
	var least := INF
	var lost: Array[int] = []
	for turn in 12:
		for at in last.NAMES.size():
			last.count = at
			last._lose()
			var places := {}
			for one in last.gone:
				places[one[0]] = true
				var all: Array = one[1] + [last.word()[one[0]]]
				for letter in one[1]:
					if letter in last.word(): check(false, "%s calls its own %s wrong" % [last.word(), letter])
				for letter in all:
					if all.count(letter) > 1: check(false, "%s offers %s twice" % [last.word(), letter])
				if all.size() != steps[at].pick: check(false, "%s offers %s" % [last.word(), all])
			if places.size() != steps[at].lost: check(false, "%s loses %d letters" % [last.word(), places.size()])
			if turn == 0: lost.append(places.size())
	check(true, "letters lost: %s" % [lost])
	# Each height, at the slowest and the fastest name: stay down, jump, and the clip.
	for at in [2, 6]:
		for want in 3:
			for early in [0.0, 35.0]:
				enter("archive", 7)
				last.count = at
				last._lose()
				last._phase("fill")
				last._offer(last.now().ahead)
				while last.pair.good != want: last._offer(last.now().ahead)
				var goal_x: float = last.pair.x
				var jumps: bool = last.pair.right
				var good := false
				for frame in 400:
					if jumps and goal_x - game.x < 118 - early and game.grounded and last.hole == 0:
						game.jump_buffer = 0.14
						jumps = false
					game.simulate(STEP, false)
					if last.hole == 1:
						good = true
						break
					if level.strikes < 3: break
				check(good, "%s: letter %d of three is reached%s" % [last.word(), want + 1, " with a late jump" if early > 0 else ""])
				if good and last.hole < last.holes().size():
					until(func() -> bool: return game.grounded)
					while last.pair.good != 2: last._offer((last.pair.at - game.x) / (game.SPEED * last.pace()))
					least = minf(least, (last.pair.x - 60 - game.x) / (game.SPEED * last.pace()))
	check(least > 0.3, "%.2f s on the ground before the next jump is due" % least)

func snap(name: String) -> void:
	game.queue_redraw()
	for wait in 2: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../DEBUG/artifacts/third/%s.png" % name))

func shots() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../DEBUG/artifacts/third"))
	for id in game.story.CHAPTERS.DISTRICTS:
		enter(id)
		bot_until(func() -> bool: return last.clock > 1.2)
		await snap(id + "-0")
		var index := 1
		for moment in {"archive": [3.9, 6.2, 9.5, 17.0, 27.0, 40.0], "signal_ward": [2.6, 11.0, 12.2], "blackout": [4.6, 11.0, 24.0]}.get(id, [6.0, 13.0, 24.0]):
			bot_until(func() -> bool: return last.clock > moment)
			game.radio.clear()
			await snap("%s-%d" % [id, index])
			index += 1
		bot_until(func() -> bool: return last.over and last.over_time > (0.2 if id == "lowline" else 0.9) or level.last == null)
		await snap(id + "-9")
		bot_until(func() -> bool: return last.over_time > 1.0 or level.last == null)
		await snap(id + "-10")
		if id == "span":
			bot_until(func() -> bool: return last.veil() > 0.45)
			await snap("veil")
	for want in [["lowline", 1200], ["span", 3300], ["signal_ward", 900], ["foundry", 900], ["archive", 700], ["skybridge", 600], ["blackout", 600]]:
		game.story.completed = game.story.CHAPTERS.index_of(want[0])
		game.story.saved_checkpoint = [0, 0]
		game.story.play_chapter(game.story.completed)
		game.story.launch()
		level = game.district_course
		var high: Array = game.obstacles.filter(func(o: Dictionary) -> bool: return o.kind == "beam" and o.x > want[1])
		game.x = high[0].x - 260
		game.radio.clear()
		await snap("hang-" + want[0])
	enter("archive")
	game.handle_action("pause", true)
	for wait in 20: await process_frame
	await snap("pause")
	game.story.saved_checkpoint = [3, 6]
	game.story.play_chapter(4)
	game.story.launch()
	level = game.district_course
	level.queue.clear()
	level.armor = 3
	level.stolen = 2
	for step in 70: game.simulate(STEP, false)
	level._file_row()
	for step in 24: game.simulate(STEP, false)
	game.radio.clear()
	await snap("theft")
	enter("archive")
	bot_until(func() -> bool: return last.phase == "whole" and last.count == 1 and last.phase_time > 0.3)
	game.radio.clear()
	await snap("who")
	game.story.saved_checkpoint = [3, 6]
	game.story.completed = 0
	game.story.play_chapter(0)
	game.story.launch()
	level = game.district_course
	bot_until(func() -> bool: return level.trap.x - game.x < 640)
	await snap("incoming")
	game.story.black_file = true
	game.story.completed = 6
	game.story.open_menu()
	for wait in 20: await process_frame
	await snap("menu")
