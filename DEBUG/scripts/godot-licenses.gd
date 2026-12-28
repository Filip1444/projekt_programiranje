extends SceneTree
## Writes the engine's own license texts, which every build has to include.

func _initialize() -> void:
	var out := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	out.store_string("GODOT ENGINE\n\n" + Engine.get_license_text() + "\n\nTHIRD-PARTY PARTS OF THE ENGINE\n")
	for part in Engine.get_copyright_info():
		out.store_string("\n" + part.name + "\n")
		for piece in part.parts:
			for owner in piece.copyright: out.store_string("  (c) " + owner + "\n")
			out.store_string("  License: " + piece.license + "\n")
	var texts := Engine.get_license_info()
	for id in texts: out.store_string("\n\n===== " + id + " =====\n\n" + texts[id])
	out.close()
	quit()
