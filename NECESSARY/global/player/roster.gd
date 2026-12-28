extends RefCounted
## Who runs in Run. A runner joins when the player beats their story district.

const CHAPTERS := preload("res://global/story/story_chapters.gd")
const ART := preload("res://global/player/runner_art.gd")
## Switch is left out on purpose: they are not playable outside the story yet.
const RUNNERS := ["vesper", "tether", "hush", "cinder", "parity"]
var game: Node2D
var chosen := ART.LEAD

func _init(owner_game: Node2D) -> void: game = owner_game

## The runner's own chapter, counted from zero.
static func chapter_of(id: String) -> int:
	for at in CHAPTERS.LIST.size():
		if CHAPTERS.LIST[at].runner == id: return at
	return -1

func unlocked(id: String) -> bool:
	return id == ART.LEAD or (id in RUNNERS and game.story.furthest > chapter_of(id))

func choose(id: String) -> bool:
	if not unlocked(id): return false
	chosen = id
	return true

## The runner who joins when this chapter is beaten, or "".
func joins_after(at: int) -> String:
	var id: String = CHAPTERS.LIST[at].runner
	return id if id in RUNNERS and id != ART.LEAD and chapter_of(id) == at else ""

## Call after the story is restored: it decides who is unlocked.
func restore(config: ConfigFile) -> void:
	var saved: Variant = config.get_value("profile", "runner", ART.LEAD)
	if not saved is String or not choose(saved): chosen = ART.LEAD

func save(config: ConfigFile) -> void: config.set_value("profile", "runner", chosen)
