extends RefCounted

# These are Breakline's fictional profiles, not identities supplied by the artist.
const CHARACTERS := [
	{"id": "original", "name": "SIGNAL", "description": "The original rooftop courier. Gold jacket, familiar silhouette.", "identity": "Original runner"},
	{"id": "biker", "name": "RIFT", "description": "A street gunner in blue armor and rust-red trousers. Warped City 2.", "identity": "Male · he/him"},
	{"id": "punk", "name": "NOVA", "description": "A nimble explorer in magenta armor and a teal visor. Warped Caves.", "identity": "Female · she/her"},
	{"id": "cyborg", "name": "ION", "description": "A cyberpunk investigator in a long coat, with a concealed sidearm.", "identity": "Intersex · they/them"}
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
