extends RefCounted

static func steer(game, level, input: Dictionary) -> void:
	# Beams stop just above the roof.
	for beam in level.sweepers:
		var ahead: float = level.beam_x(beam) - game.x
		if ahead > -45 and ahead < 125 and game.entangled_time <= 0:
			input.duck = true
			input.jump = false
	if not level.in_boss(): return
	for copy in level.copies:
		var ahead: float = copy.x - game.x
		var due: float = ahead / (game.SPEED + copy.speed)
		if copy.move == "jump":
			if ahead > -50 and ahead < 150: input.duck = true
		elif due > 0.28 and due < 0.43 and game.grounded: input.jump = true
	var left: float = level.to_flash()
	if level.mode == "record":
		var record: Dictionary = level.record
		if record.at < record.pages.size(): _pose(game, input, record.pages[record.order[record.at]], left)
		if record.released and record.x - game.x < 190 and game.entangle_ready(): input.phase = true
	# Be seen running, sliding and jumping in turn, so every copy is met.
	elif level.mode == "scan" and level.next_copy().is_empty():
		_pose(game, input, ["run", "slide", "jump"][(level.pictures + level.seen.size() + level.armor) % 3], left)
	if level.mode == "deep" and level.deep_long - level.mode_time < 1.2: input.phase = true

static func _pose(game, input: Dictionary, pose: String, left: float) -> void:
	if pose == "slide" and left < 0.4: input.duck = true
	if pose == "jump" and left < 0.3 and game.grounded: input.jump = true
