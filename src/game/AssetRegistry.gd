extends Node
## AssetRegistry Autoload
## Loads Tripo AI GLBs if present, otherwise procedurally generates
## stylized low-poly 3D fallbacks using Godot primitive meshes and toon materials.

var _model_cache: Dictionary = {}

func get_model_scene(model_id: String) -> PackedScene:
	if _model_cache.has(model_id):
		return _model_cache[model_id]

	# 1. Check for real Tripo GLB on disk
	for sub in ["item", "character", "prop"]:
		var glb_path: String = "res://assets/models/%s/%s.glb" % [sub, model_id]
		if FileAccess.file_exists(glb_path):
			var res = load(glb_path)
			if res is PackedScene:
				_model_cache[model_id] = res
				return res

	# 2. Build procedural fallback PackedScene
	var scene := _build_procedural_scene(model_id)
	_model_cache[model_id] = scene
	return scene

func _build_procedural_scene(model_id: String) -> PackedScene:
	var root := Node3D.new()
	root.name = model_id

	var mesh_inst := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = StandardMaterial3D.SHADING_MODE_PER_PIXEL
	mat.diffuse_mode = StandardMaterial3D.DIFFUSE_TOON
	mat.specular_mode = StandardMaterial3D.SPECULAR_TOON

	if model_id.contains("dagger") or model_id.contains("sword") or model_id.contains("scythe"):
		var prism := PrismMesh.new()
		prism.size = Vector3(0.15, 0.9, 0.05)
		mesh_inst.mesh = prism
		mat.albedo_color = Color(0.2, 0.25, 0.3)
	elif model_id.contains("skull") or model_id.contains("goblet"):
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.25
		cyl.bottom_radius = 0.15
		cyl.height = 0.5
		mesh_inst.mesh = cyl
		mat.albedo_color = Color(0.75, 0.75, 0.8)
	elif model_id.contains("book") or model_id.contains("grimoire"):
		var box := BoxMesh.new()
		box.size = Vector3(0.5, 0.7, 0.15)
		mesh_inst.mesh = box
		mat.albedo_color = Color(0.35, 0.15, 0.15)
	elif model_id.contains("ring") or model_id.contains("brooch") or model_id.contains("coin"):
		var tor := TorusMesh.new()
		tor.inner_radius = 0.15
		tor.outer_radius = 0.25
		mesh_inst.mesh = tor
		mat.albedo_color = Color(0.9, 0.75, 0.2)
	elif model_id.contains("skeleton"):
		var box := BoxMesh.new()
		box.size = Vector3(0.4, 0.9, 0.3)
		mesh_inst.mesh = box
		mat.albedo_color = Color(0.85, 0.85, 0.8)
	elif model_id.contains("ghost"):
		var sphere := SphereMesh.new()
		sphere.radius = 0.35
		sphere.height = 0.7
		mesh_inst.mesh = sphere
		mat.albedo_color = Color(0.4, 0.7, 0.9, 0.7)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	elif model_id.contains("vampire"):
		var box := BoxMesh.new()
		box.size = Vector3(0.45, 1.0, 0.35)
		mesh_inst.mesh = box
		mat.albedo_color = Color(0.2, 0.1, 0.25)
	elif model_id.contains("reaper"):
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.3
		cyl.bottom_radius = 0.6
		cyl.height = 1.6
		mesh_inst.mesh = cyl
		mat.albedo_color = Color(0.08, 0.08, 0.1)
	elif model_id.contains("counter"):
		var box := BoxMesh.new()
		box.size = Vector3(2.2, 0.9, 0.9)
		mesh_inst.mesh = box
		mat.albedo_color = Color(0.3, 0.18, 0.1)
	elif model_id.contains("candle"):
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.08
		cyl.bottom_radius = 0.08
		cyl.height = 0.4
		mesh_inst.mesh = cyl
		mat.albedo_color = Color(0.85, 0.8, 0.6)
	else:
		# Generic stylish relic curio
		var box := BoxMesh.new()
		box.size = Vector3(0.35, 0.35, 0.35)
		mesh_inst.mesh = box
		mat.albedo_color = Color(0.6, 0.45, 0.3)

	mesh_inst.material_override = mat
	root.add_child(mesh_inst)

	var packed := PackedScene.new()
	packed.pack(root)
	return packed
