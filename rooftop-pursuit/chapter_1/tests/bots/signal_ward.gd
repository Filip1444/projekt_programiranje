extends RefCounted

static func steer(game, level, input: Dictionary) -> void:
	# Beams stop just above the roof.
	for beam in level.sweepers:
		var ahead: float = level.beam_x(beam) - game.x
		if ahead > -45 and ahead < 125 and game.entangled_time <= 0:
			input.duck = true
			input.jump = false
	if not level.in_boss(): return
	# Be seen running, sliding and jumping in turn, so every copy is met.
	if level.mode == "scan" and level.next_copy().is_empty():
		var turn: int = (level.scans_left + level.seen.size() + level.armor) % 3
		if turn == 1 and level.mode_time > level.SCAN - 0.4: input.duck = true
		if turn == 2 and level.mode_time > level.SCAN - 0.3 and game.grounded: input.jump = true
	for copy in level.copies:
		var ahead: float = copy.x - game.x
		if copy.move == "jump":
			if ahead > -50 and ahead < 150: input.duck = true
		elif ahead > 140 and ahead < 215 and game.grounded: input.jump = true
	if level.mode == "deep" and level.mode_time > level.DEEP - 1.2: input.phase = true
