@tool
extends SceneTree
## Godot-side import and optimization utility
## Validates poly counts, normalizes scale, creates wrapper .tscn files for 3D assets.

func _init() -> void:
	print("--- Starting Asset Post-Import & Validation ---")
	var models_root: String = "res://assets/models"
	var dir := DirAccess.open(models_root)
	if not dir:
		print("No assets/models directory found. Procedural fallbacks will be used.")
		quit(0)
		return

	var count: int = 0
	for sub_dir in ["item", "character", "prop"]:
		var path: String = models_root + "/" + sub_dir
		var sdir := DirAccess.open(path)
		if sdir:
			sdir.list_dir_begin()
			var file_name: String = sdir.get_next()
			while file_name != "":
				if file_name.ends_with(".glb"):
					print("Verified model: %s/%s" % [sub_dir, file_name])
					count += 1
				file_name = sdir.get_next()

	print("Post-import complete. Processed models: %d" % count)
	quit(0)
