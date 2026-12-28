extends "res://global/story/district.gd"
## A bare, armed roof for testing the gun and the drones without a course.

func configure() -> void:
	folder = "res://c1/assets/districts/foundry/"
	sections = [100.0, 1e6, 2e6, 3e6]
	section_names = ["ROOF", "ROOF", "ROOF", "ROOF"]
	section_hints = ["", "", "", ""]
	pad_sprite = "bellows"
	tower_sprite = "chimney"
	snare_skin = "slag"
	armed = true

## Cinder and the shotgun, or whoever belongs to another chapter.
static func open(game, chapter: int = 3) -> void:
	game.show_menu()
	game.story.index = chapter
	game.story.active = true
	game.district_course = load("res://../DEBUG/tests/global/empty_district.gd").new(game)
	game.begin_level()
	# Without the chapter's own radio calls.
	game.story.called.assign(range(game.story.chapter().calls.size()))

## The same roof with three grapple gaps.
static func open_swings(game) -> void:
	open(game)
	for at_x in [900.0, 2100.0, 3300.0]: game.crossings.add_anchor(at_x, true)
