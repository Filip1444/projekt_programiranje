extends RefCounted
## Profile persistence. A save is written beside the live file and swapped in,
## and the last complete profile is kept as a backup.

const MARKER_SECTION := "save"
const MARKER_KEY := "complete"
var game
var path := "user://progress.cfg"

func _init(owner_game) -> void: game = owner_game

func backup_path() -> String: return path + ".bak"
func temporary_path() -> String: return path + ".tmp"

func is_complete(file: String) -> bool:
	# The marker is always written last, so a cut-off file cannot contain it.
	if not FileAccess.file_exists(file): return false
	return FileAccess.get_file_as_string(file).strip_edges().ends_with("[%s]\n\n%s=true" % [MARKER_SECTION, MARKER_KEY])

func read() -> ConfigFile:
	var config := ConfigFile.new()
	# Older versions wrote no marker. Trust an unmarked file only when there is
	# no backup, which means this version has not saved the profile yet.
	var source := path
	if not is_complete(path) and FileAccess.file_exists(backup_path()): source = backup_path()
	if FileAccess.file_exists(source) and config.load(source) == OK: return config
	return ConfigFile.new()

func write(config: ConfigFile) -> bool:
	if config.has_section(MARKER_SECTION): config.erase_section(MARKER_SECTION)
	config.set_value(MARKER_SECTION, MARKER_KEY, true)
	if config.save(temporary_path()) != OK or not is_complete(temporary_path()):
		push_warning("The profile could not be written; the previous save is unchanged.")
		return false
	# Never replace a good backup with a damaged profile.
	if FileAccess.file_exists(path) and (is_complete(path) or not FileAccess.file_exists(backup_path())):
		if DirAccess.rename_absolute(path, backup_path()) != OK:
			push_warning("The profile backup could not be updated; the previous save is unchanged.")
			return false
	if DirAccess.rename_absolute(temporary_path(), path) != OK:
		push_warning("The new profile could not be put in place; the backup will be used.")
		return false
	return true

func restore() -> void:
	var config := read()
	game.best_by_difficulty.merge(config.get_value("records", "difficulty_bests", {}), true)
	game.difficulty = clampi(config.get_value("settings", "difficulty", 1), 0, 2)
	game.sound_enabled = config.get_value("settings", "sound", true)
	game.motion_enabled = config.get_value("settings", "motion", true)
	game.music_enabled = config.get_value("settings", "music", true)
	game.ghost.enabled = config.get_value("settings", "ghost", true)
	# Older versions always wrote "fullscreen", chosen or not, so the choice has a new name.
	game.fullscreen = config.get_value("settings", "windowed", false) != true
	game.progress.restore(config)
	game.story.restore(config)
	game.roster.restore(config)
	game.controls.restore(config)

func save() -> bool:
	var config := read()
	config.set_value("records", "difficulty_bests", game.best_by_difficulty)
	config.set_value("settings", "difficulty", preferred_difficulty())
	config.set_value("settings", "sound", game.sound_enabled)
	config.set_value("settings", "motion", game.motion_enabled)
	config.set_value("settings", "music", game.music_enabled)
	config.set_value("settings", "ghost", game.ghost.enabled)
	config.set_value("settings", "windowed", not game.fullscreen)
	game.controls.save(config)
	game.progress.save_to(config)
	game.story.save(config)
	game.roster.save(config)
	return write(config)

func preferred_difficulty() -> int:
	# Story levels have a fixed difficulty. It must not replace the player's choice.
	return game.level.previous_difficulty if game.level.active else game.difficulty
