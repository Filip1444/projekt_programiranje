extends RefCounted
## Plays any third objective.

static func steer(game, last, input: Dictionary) -> void:
	match game.story.chapter().id:
		"signal_ward":
			if game.entangle_ready() and not last.over: input.phase = true
			if game.entangled_time > 0:
				for one in last.people:
					# Clear of the roof when it gets here, near the top of the jump.
					if one.up and one.x - game.x > 90 and one.x - game.x < 125 and game.grounded: input.jump = true
		"span": input.swing = not last.next_section().is_empty() and (last.hooked.is_empty() or last.hooked.y > 4)
		"foundry": _aim(game, last.next_wheel(), "level", input)
		"skybridge": _aim(game, last.next_cell(), "at", input)
		"archive":
			if not last.pair.is_empty() and last.pair.right and last.pair.x - game.x > 90 and last.pair.x - game.x < 130 and game.grounded: input.jump = true

static func _aim(game, target: Dictionary, key: String, input: Dictionary) -> void:
	if target.is_empty(): return
	var ahead: float = target.x - game.x
	if ahead > 640: return
	match target[key]:
		"run":
			if not input.duck and not input.jump and game.grounded: input.shoot = true
		"slide":
			if ahead < 420:
				input.duck = true
				if game.slide: input.shoot = true
		"jump":
			if ahead < 400 and game.grounded: input.jump = true
			var height: float = game.FLOOR - game.gunplay.gun_y()
			if not game.grounded and absf(height - 144) < 28: input.shoot = true
