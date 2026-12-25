extends RefCounted
## Runs one story district in the ordinary movement simulation, without
## pursuit, score or records. The course itself is game.district_course.

const SEED := 424242
var game: Node2D
var active := false
## Pieces of boss armor broken so far.
var completed := 0
var finish_x := 4000.0
var previous_difficulty := 1

func _init(owner_game: Node2D) -> void: game = owner_game

func title() -> String: return game.district_course.title()
func hint() -> String: return game.district_course.hint()

func setup() -> void:
	completed = 0
	game.obstacles.clear()
	game.gaps.clear()
	game.routes.clear()
	game.first_branch = true
	game.parkour.clear()
	game.course_cursor = 1e9
	game.district_course.setup(game.story.checkpoint, game.story.parcels)
	finish_x = game.district_course.sections[-1]

func fail(reason: String) -> void: game.story.failed(reason, hint())

func update(dt: float) -> void:
	if active and game.state == "running": game.district_course.update(dt)
