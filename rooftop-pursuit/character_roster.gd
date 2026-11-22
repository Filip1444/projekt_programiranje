extends RefCounted

# These are Breakline's fictional profiles, not identities supplied by the artist.
const CHARACTERS := [
	{"id": "original", "name": "SIGNAL", "description": "The original rooftop courier. Gold jacket, familiar silhouette.", "identity": "Original runner"}
]

var selected_id := "original"

func select_character(id: String) -> bool:
	for character in CHARACTERS:
		if character.id == id:
			selected_id = id
			return true
	return false

func restore(config: ConfigFile) -> void:
	selected_id = "original"
	select_character(str(config.get_value("profile", "character_id", "original")))

func save_to(config: ConfigFile) -> void:
	config.set_value("profile", "character_id", selected_id)
