extends Node
## AssetRegistry Autoload - Upgraded Stylized 3D Model & Diorama Builder
## Procedurally constructs expressive, multi-part, toon-shaded 3D characters,
## items, and antique shop cellar environments with glowing materials.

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

	# 2. Build high-quality procedural stylized 3D model
	var scene: PackedScene = _build_procedural_scene(model_id)
	_model_cache[model_id] = scene
	return scene

func _build_procedural_scene(model_id: String) -> PackedScene:
	var root := Node3D.new()
	root.name = model_id

	if model_id.begins_with("customer_") or model_id.begins_with("npc_"):
		_build_character_model(root, model_id)
	elif model_id.begins_with("prop_"):
		_build_prop_model(root, model_id)
	else:
		_build_item_model(root, model_id)

	# Crucial: in Godot, all children must have owner = root to be packed into PackedScene!
	_set_owner_recursive(root, root)

	var packed := PackedScene.new()
	packed.pack(root)
	return packed

func _set_owner_recursive(node: Node, scene_root: Node) -> void:
	for ch in node.get_children():
		ch.owner = scene_root
		_set_owner_recursive(ch, scene_root)

# -----------------------------------------------------------------------------
# HELPER: Procedural Mesh & Material Factory
# -----------------------------------------------------------------------------

func _create_mat(albedo: Color, roughness: float = 0.5, metallic: float = 0.0, emission: Color = Color.BLACK, emission_energy: float = 0.0, alpha: float = 1.0, has_outline: bool = true) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.diffuse_mode = StandardMaterial3D.DIFFUSE_TOON
	mat.specular_mode = StandardMaterial3D.SPECULAR_TOON
	mat.albedo_color = Color(albedo.r, albedo.g, albedo.b, alpha)
	mat.roughness = roughness
	mat.metallic = metallic
	if emission_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emission
		mat.emission_energy_multiplier = emission_energy
	if alpha < 0.99:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	if has_outline and alpha >= 0.99 and emission_energy < 1.0:
		var outline := StandardMaterial3D.new()
		outline.cull_mode = BaseMaterial3D.CULL_FRONT
		outline.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		outline.albedo_color = Color(0.08, 0.06, 0.1, 1.0)
		outline.grow = true
		outline.grow_amount = 0.007
		mat.next_pass = outline

	return mat

func _add_part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3 = Vector3.ZERO, rot_deg: Vector3 = Vector3.ZERO, scale: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scale
	parent.add_child(mi)
	return mi

# -----------------------------------------------------------------------------
# 1. 3D CHARACTERS
# -----------------------------------------------------------------------------

func _build_character_model(root: Node3D, model_id: String) -> void:
	if model_id.contains("skeleton"):
		_build_skeleton_gladiator(root)
	elif model_id.contains("ghost"):
		_build_victorian_ghost(root)
	elif model_id.contains("vampire"):
		_build_vampire_noble(root)
	elif model_id.contains("lich"):
		_build_lich_scholar(root)
	elif model_id.contains("zombie"):
		_build_zombie_farmer(root)
	elif model_id.contains("reaper"):
		_build_reaper_landlord(root)
	elif model_id.contains("smuggler"):
		_build_midnight_smuggler(root)
	elif model_id.contains("ghoul"):
		_build_ghoul_scavenger(root)
	elif model_id.contains("necro"):
		_build_necro_apprentice(root)
	else:
		_build_generic_cultist(root)

func _build_skeleton_gladiator(root: Node3D) -> void:
	var bone_mat = _create_mat(Color(0.88, 0.86, 0.78), 0.6)
	var bronze_mat = _create_mat(Color(0.75, 0.55, 0.25), 0.35, 0.7)
	var plume_mat = _create_mat(Color(0.85, 0.15, 0.15), 0.8)
	var eye_mat = _create_mat(Color(0.1, 0.8, 1.0), 0.1, 0.0, Color(0.2, 0.8, 1.0), 2.5)

	# Skull (Cranium)
	var skull_mesh := SphereMesh.new()
	skull_mesh.radius = 0.22
	skull_mesh.height = 0.38
	_add_part(root, skull_mesh, bone_mat, Vector3(0, 0.82, 0))

	# Jaw
	var jaw_mesh := BoxMesh.new()
	jaw_mesh.size = Vector3(0.18, 0.12, 0.2)
	_add_part(root, jaw_mesh, bone_mat, Vector3(0, 0.66, 0.08))

	# Glowing Eye Sockets (Left & Right)
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.045
	eye_mesh.height = 0.09
	_add_part(root, eye_mesh, eye_mat, Vector3(-0.08, 0.82, 0.2))
	_add_part(root, eye_mesh, eye_mat, Vector3(0.08, 0.82, 0.2))

	# Roman Gladiator Helmet
	var helm_mesh := CylinderMesh.new()
	helm_mesh.top_radius = 0.24
	helm_mesh.bottom_radius = 0.25
	helm_mesh.height = 0.18
	_add_part(root, helm_mesh, bronze_mat, Vector3(0, 0.94, 0))

	# Red Horsehair Crest / Plume
	var plume_mesh := PrismMesh.new()
	plume_mesh.size = Vector3(0.08, 0.35, 0.45)
	_add_part(root, plume_mesh, plume_mat, Vector3(0, 1.15, 0), Vector3(0, 0, 0))

	# Spine & Neck
	var spine_mesh := CylinderMesh.new()
	spine_mesh.top_radius = 0.06
	spine_mesh.bottom_radius = 0.06
	spine_mesh.height = 0.35
	_add_part(root, spine_mesh, bone_mat, Vector3(0, 0.52, 0))

	# Ribcage (Layered Torso)
	for i in range(3):
		var rib := TorusMesh.new()
		rib.inner_radius = 0.14 + (i * 0.02)
		rib.outer_radius = 0.22 + (i * 0.02)
		_add_part(root, rib, bone_mat, Vector3(0, 0.42 - (i * 0.08), 0), Vector3(90, 0, 0))

	# Bronze Gladiator Shoulder Pauldron (Left)
	var pauldron := SphereMesh.new()
	pauldron.radius = 0.16
	pauldron.height = 0.2
	_add_part(root, pauldron, bronze_mat, Vector3(-0.32, 0.52, 0))

	# Skeletal Arms resting on counter
	var arm_mesh := CylinderMesh.new()
	arm_mesh.top_radius = 0.04
	arm_mesh.bottom_radius = 0.04
	arm_mesh.height = 0.45
	_add_part(root, arm_mesh, bone_mat, Vector3(-0.25, 0.28, 0.18), Vector3(45, 20, 0))
	_add_part(root, arm_mesh, bone_mat, Vector3(0.25, 0.28, 0.18), Vector3(45, -20, 0))

func _build_victorian_ghost(root: Node3D) -> void:
	var ghost_mat = _create_mat(Color(0.45, 0.82, 0.92), 0.3, 0.0, Color(0.3, 0.7, 0.9), 0.15, 0.65)
	var eye_mat = _create_mat(Color(1.0, 1.0, 1.0), 0.1, 0.0, Color(0.8, 0.95, 1.0), 2.5)
	var bonnet_mat = _create_mat(Color(0.2, 0.25, 0.35), 0.7, 0.0, Color.BLACK, 0.0, 0.8)

	# Ethereal Head
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.22
	head_mesh.height = 0.4
	_add_part(root, head_mesh, ghost_mat, Vector3(0, 0.85, 0))

	# Victorian Bonnet Hat
	var bonnet_mesh := CylinderMesh.new()
	bonnet_mesh.top_radius = 0.26
	bonnet_mesh.bottom_radius = 0.28
	bonnet_mesh.height = 0.15
	_add_part(root, bonnet_mesh, bonnet_mat, Vector3(0, 0.98, -0.05), Vector3(15, 0, 0))

	# Glowing Ghost Eyes
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.04
	eye_mesh.height = 0.08
	_add_part(root, eye_mesh, eye_mat, Vector3(-0.07, 0.87, 0.19))
	_add_part(root, eye_mesh, eye_mat, Vector3(0.07, 0.87, 0.19))

	# Flowing Ethereal Torso & Dress tapering down
	var torso_mesh := CylinderMesh.new()
	torso_mesh.top_radius = 0.18
	torso_mesh.bottom_radius = 0.38
	torso_mesh.height = 0.7
	_add_part(root, torso_mesh, ghost_mat, Vector3(0, 0.4, 0))

	# Trailing Ghost Wisps
	var wisp_mesh := PrismMesh.new()
	wisp_mesh.size = Vector3(0.4, 0.4, 0.2)
	_add_part(root, wisp_mesh, ghost_mat, Vector3(0, 0.0, -0.1), Vector3(180, 0, 0))

func _build_vampire_noble(root: Node3D) -> void:
	var pale_skin = _create_mat(Color(0.92, 0.92, 0.95), 0.5)
	var black_velvet = _create_mat(Color(0.1, 0.08, 0.12), 0.7)
	var crimson_mat = _create_mat(Color(0.65, 0.08, 0.15), 0.4)
	var gold_mat = _create_mat(Color(0.85, 0.75, 0.3), 0.3, 0.8)
	var red_eye_mat = _create_mat(Color(1.0, 0.1, 0.2), 0.1, 0.0, Color(1.0, 0.1, 0.2), 2.2)

	# Head
	var head := BoxMesh.new()
	head.size = Vector3(0.24, 0.32, 0.24)
	_add_part(root, head, pale_skin, Vector3(0, 0.82, 0))

	# Slick Black Hair
	var hair := BoxMesh.new()
	hair.size = Vector3(0.26, 0.12, 0.26)
	_add_part(root, hair, black_velvet, Vector3(0, 0.96, -0.02))

	# Red Vampire Eyes
	var eye := SphereMesh.new()
	eye.radius = 0.03
	eye.height = 0.06
	_add_part(root, eye, red_eye_mat, Vector3(-0.06, 0.84, 0.12))
	_add_part(root, eye, red_eye_mat, Vector3(0.06, 0.84, 0.12))

	# Gold Monocle (Right Eye)
	var monocle := TorusMesh.new()
	monocle.inner_radius = 0.035
	monocle.outer_radius = 0.048
	_add_part(root, monocle, gold_mat, Vector3(0.06, 0.84, 0.13), Vector3(90, 0, 0))

	# Aristocratic High Popped Collar (Behind Neck)
	var collar := PrismMesh.new()
	collar.size = Vector3(0.6, 0.45, 0.1)
	_add_part(root, collar, crimson_mat, Vector3(0, 0.92, -0.12))

	# Torso & Suit Coat
	var coat := BoxMesh.new()
	coat.size = Vector3(0.48, 0.65, 0.3)
	_add_part(root, coat, black_velvet, Vector3(0, 0.42, 0))

	# Crimson Cravat / Tie
	var cravat := BoxMesh.new()
	cravat.size = Vector3(0.12, 0.24, 0.05)
	_add_part(root, cravat, crimson_mat, Vector3(0, 0.58, 0.16))

	# Vampire Fangs
	var fang_mat = _create_mat(Color(0.95, 0.95, 0.95), 0.3)
	for x in [-0.04, 0.04]:
		var fang := PrismMesh.new()
		fang.size = Vector3(0.02, 0.06, 0.02)
		_add_part(root, fang, fang_mat, Vector3(x, 0.72, 0.13), Vector3(180, 0, 0))

	# Black Velvet Arms & White Lace Cuffs on counter
	var lace_mat = _create_mat(Color(0.95, 0.95, 0.95), 0.8)
	var arm := CylinderMesh.new()
	arm.top_radius = 0.05
	arm.bottom_radius = 0.045
	arm.height = 0.45
	_add_part(root, arm, black_velvet, Vector3(-0.25, 0.3, 0.2), Vector3(45, 15, 0))
	_add_part(root, arm, black_velvet, Vector3(0.25, 0.3, 0.2), Vector3(45, -15, 0))

	for x in [-0.25, 0.25]:
		var cuff := CylinderMesh.new()
		cuff.top_radius = 0.055
		cuff.bottom_radius = 0.055
		cuff.height = 0.05
		_add_part(root, cuff, lace_mat, Vector3(x, 0.16, 0.32), Vector3(45, 0, 0))

func _build_lich_scholar(root: Node3D) -> void:
	var robe_mat = _create_mat(Color(0.25, 0.1, 0.35), 0.6)
	var bone_mat = _create_mat(Color(0.85, 0.82, 0.72), 0.5)
	var gold_mat = _create_mat(Color(0.85, 0.75, 0.3), 0.3, 0.8)
	var green_soul = _create_mat(Color(0.2, 1.0, 0.4), 0.1, 0.0, Color(0.2, 1.0, 0.4), 3.0)

	# Ancient Horned Crown
	var crown := CylinderMesh.new()
	crown.top_radius = 0.24
	crown.bottom_radius = 0.22
	crown.height = 0.15
	_add_part(root, crown, gold_mat, Vector3(0, 0.95, 0))

	# Horns on Crown
	var horn := PrismMesh.new()
	horn.size = Vector3(0.08, 0.3, 0.08)
	_add_part(root, horn, bone_mat, Vector3(-0.18, 1.1, 0), Vector3(0, 0, 25))
	_add_part(root, horn, bone_mat, Vector3(0.18, 1.1, 0), Vector3(0, 0, -25))

	# Skull Face
	var skull := SphereMesh.new()
	skull.radius = 0.2
	skull.height = 0.35
	_add_part(root, skull, bone_mat, Vector3(0, 0.8, 0))

	# Glowing Green Eyes
	var eye := SphereMesh.new()
	eye.radius = 0.04
	eye.height = 0.08
	_add_part(root, eye, green_soul, Vector3(-0.07, 0.81, 0.18))
	_add_part(root, eye, green_soul, Vector3(0.07, 0.81, 0.18))

	# Robe Torso
	var robe := CylinderMesh.new()
	robe.top_radius = 0.22
	robe.bottom_radius = 0.42
	robe.height = 0.75
	_add_part(root, robe, robe_mat, Vector3(0, 0.38, 0))

	# Gold Scholar Pectoral Collar
	var collar := CylinderMesh.new()
	collar.top_radius = 0.23
	collar.bottom_radius = 0.25
	collar.height = 0.08
	_add_part(root, collar, gold_mat, Vector3(0, 0.62, 0))

	# Skeletal Robed Arms on Counter
	var arm := CylinderMesh.new()
	arm.top_radius = 0.05
	arm.bottom_radius = 0.04
	arm.height = 0.45
	_add_part(root, arm, robe_mat, Vector3(-0.25, 0.3, 0.2), Vector3(45, 15, 0))
	_add_part(root, arm, robe_mat, Vector3(0.25, 0.3, 0.2), Vector3(45, -15, 0))

	# Bony hands on counter
	var hand := SphereMesh.new()
	hand.radius = 0.04
	hand.height = 0.06
	_add_part(root, hand, bone_mat, Vector3(-0.25, 0.15, 0.36))
	_add_part(root, hand, bone_mat, Vector3(0.25, 0.15, 0.36))

func _build_zombie_farmer(root: Node3D) -> void:
	var skin_mat = _create_mat(Color(0.36, 0.52, 0.3), 0.6)
	var straw_mat = _create_mat(Color(0.85, 0.78, 0.42), 0.8)
	var denim_mat = _create_mat(Color(0.2, 0.32, 0.52), 0.8)
	var bone_white = _create_mat(Color(0.9, 0.9, 0.85), 0.5)
	var yellow_pupil = _create_mat(Color(1.0, 0.85, 0.2), 0.1, 0.0, Color(1.0, 0.85, 0.2), 2.5)

	# Head Cranium
	var head := SphereMesh.new()
	head.radius = 0.2
	head.height = 0.34
	_add_part(root, head, skin_mat, Vector3(0, 0.82, 0))

	# Crooked Undead Jaw
	var jaw := BoxMesh.new()
	jaw.size = Vector3(0.18, 0.12, 0.18)
	_add_part(root, jaw, skin_mat, Vector3(0.02, 0.68, 0.08), Vector3(0, 0, -8))

	# Exposed Teeth
	for x in [-0.04, 0.0, 0.04]:
		var tooth := BoxMesh.new()
		tooth.size = Vector3(0.025, 0.04, 0.02)
		_add_part(root, tooth, bone_white, Vector3(0.02 + x, 0.73, 0.18))

	# Bulging Left Eyeball
	var eye_l := SphereMesh.new()
	eye_l.radius = 0.045
	eye_l.height = 0.09
	_add_part(root, eye_l, bone_white, Vector3(-0.07, 0.84, 0.17))

	var pupil_l := SphereMesh.new()
	pupil_l.radius = 0.02
	pupil_l.height = 0.04
	_add_part(root, pupil_l, yellow_pupil, Vector3(-0.07, 0.84, 0.21))

	# Sunken Right Eye
	var eye_r := SphereMesh.new()
	eye_r.radius = 0.03
	eye_r.height = 0.06
	_add_part(root, eye_r, yellow_pupil, Vector3(0.07, 0.84, 0.16))

	# Tattered Straw Hat
	var brim := CylinderMesh.new()
	brim.top_radius = 0.42
	brim.bottom_radius = 0.42
	brim.height = 0.035
	_add_part(root, brim, straw_mat, Vector3(0, 0.94, -0.02), Vector3(10, 5, 8))

	var crown := CylinderMesh.new()
	crown.top_radius = 0.2
	crown.bottom_radius = 0.23
	crown.height = 0.2
	_add_part(root, crown, straw_mat, Vector3(0, 1.04, -0.02), Vector3(10, 5, 8))

	# Denim Overalls Torso
	var torso := BoxMesh.new()
	torso.size = Vector3(0.5, 0.68, 0.32)
	_add_part(root, torso, denim_mat, Vector3(0, 0.4, 0))

	# Arms resting on counter
	var arm := CylinderMesh.new()
	arm.top_radius = 0.05
	arm.bottom_radius = 0.045
	arm.height = 0.45
	_add_part(root, arm, skin_mat, Vector3(-0.25, 0.28, 0.2), Vector3(45, 15, 0))
	_add_part(root, arm, skin_mat, Vector3(0.25, 0.28, 0.2), Vector3(45, -15, 0))

func _build_reaper_landlord(root: Node3D) -> void:
	var black_cloth = _create_mat(Color(0.05, 0.04, 0.06), 0.9)
	var skull_bone = _create_mat(Color(0.75, 0.72, 0.65), 0.6)
	var red_eye = _create_mat(Color(1.0, 0.2, 0.1), 0.1, 0.0, Color(1.0, 0.1, 0.0), 3.5)
	var scythe_blade = _create_mat(Color(0.3, 0.5, 0.7), 0.2, 0.9, Color(0.2, 0.6, 0.9), 1.5)

	# Deep Cowl Hood
	var hood := CylinderMesh.new()
	hood.top_radius = 0.18
	hood.bottom_radius = 0.34
	hood.height = 0.48
	_add_part(root, hood, black_cloth, Vector3(0, 0.9, 0), Vector3(-12, 0, 0))

	# Skull deep in shadow
	var skull := SphereMesh.new()
	skull.radius = 0.16
	skull.height = 0.28
	_add_part(root, skull, skull_bone, Vector3(0, 0.85, -0.05))

	# Glowing Red Eye Dots
	var eye := SphereMesh.new()
	eye.radius = 0.03
	eye.height = 0.06
	_add_part(root, eye, red_eye, Vector3(-0.05, 0.86, 0.08))
	_add_part(root, eye, red_eye, Vector3(0.05, 0.86, 0.08))

	# Billowing Robe Body
	var body := CylinderMesh.new()
	body.top_radius = 0.28
	body.bottom_radius = 0.55
	body.height = 0.85
	_add_part(root, body, black_cloth, Vector3(0, 0.42, 0))

	# Scythe Pole & Curved Blade
	var pole := CylinderMesh.new()
	pole.top_radius = 0.03
	pole.bottom_radius = 0.03
	pole.height = 1.6
	_add_part(root, pole, black_cloth, Vector3(0.45, 0.7, 0.1), Vector3(0, 0, -10))

	var blade := PrismMesh.new()
	blade.size = Vector3(0.06, 0.6, 0.2)
	_add_part(root, blade, scythe_blade, Vector3(0.62, 1.4, 0.1), Vector3(0, 0, 75))

func _build_midnight_smuggler(root: Node3D) -> void:
	var dark_coat = _create_mat(Color(0.14, 0.12, 0.16), 0.7)
	var brown_leather = _create_mat(Color(0.26, 0.18, 0.12), 0.65)
	var bandana_red = _create_mat(Color(0.55, 0.12, 0.15), 0.75)
	var gold_brass = _create_mat(Color(0.85, 0.72, 0.3), 0.3, 0.8)
	var pipe_ember = _create_mat(Color(1.0, 0.5, 0.1), 0.1, 0.0, Color(1.0, 0.5, 0.1), 3.5)
	var shadow_mat = _create_mat(Color(0.04, 0.03, 0.05), 0.95)
	var eye_amber = _create_mat(Color(1.0, 0.8, 0.2), 0.1, 0.0, Color(1.0, 0.8, 0.2), 3.0)

	# Shadowy Head Base
	var head := SphereMesh.new()
	head.radius = 0.2
	head.height = 0.32
	_add_part(root, head, shadow_mat, Vector3(0, 0.82, 0))

	# Red Bandana / Mask over lower face
	var bandana := BoxMesh.new()
	bandana.size = Vector3(0.24, 0.16, 0.2)
	_add_part(root, bandana, bandana_red, Vector3(0, 0.74, 0.1))

	# Piercing Smuggler Eye (Left) & Golden Monocle (Right)
	var eye_l := SphereMesh.new()
	eye_l.radius = 0.03
	eye_l.height = 0.06
	_add_part(root, eye_l, eye_amber, Vector3(-0.06, 0.85, 0.16))

	var monocle := TorusMesh.new()
	monocle.inner_radius = 0.035
	monocle.outer_radius = 0.05
	_add_part(root, monocle, gold_brass, Vector3(0.06, 0.85, 0.18), Vector3(90, 0, 0))

	var eye_r := SphereMesh.new()
	eye_r.radius = 0.03
	eye_r.height = 0.06
	_add_part(root, eye_r, eye_amber, Vector3(0.06, 0.85, 0.16))

	# Wide Slouch Hat Brim (angled askew)
	var brim := CylinderMesh.new()
	brim.top_radius = 0.42
	brim.bottom_radius = 0.42
	brim.height = 0.04
	_add_part(root, brim, dark_coat, Vector3(0, 0.96, -0.02), Vector3(8, -12, 6))

	# Hat Crown
	var crown := CylinderMesh.new()
	crown.top_radius = 0.22
	crown.bottom_radius = 0.25
	crown.height = 0.24
	_add_part(root, crown, dark_coat, Vector3(0, 1.08, -0.02), Vector3(8, -12, 6))

	# Hat Leather Band
	var hat_band := CylinderMesh.new()
	hat_band.top_radius = 0.255
	hat_band.bottom_radius = 0.255
	hat_band.height = 0.06
	_add_part(root, hat_band, brown_leather, Vector3(0, 0.99, -0.02), Vector3(8, -12, 6))

	# Briar Pipe clenched in teeth
	var pipe_stem := CylinderMesh.new()
	pipe_stem.top_radius = 0.012
	pipe_stem.bottom_radius = 0.012
	pipe_stem.height = 0.16
	_add_part(root, pipe_stem, brown_leather, Vector3(0.08, 0.71, 0.24), Vector3(30, 25, 0))

	var pipe_bowl := CylinderMesh.new()
	pipe_bowl.top_radius = 0.03
	pipe_bowl.bottom_radius = 0.025
	pipe_bowl.height = 0.07
	_add_part(root, pipe_bowl, brown_leather, Vector3(0.14, 0.75, 0.3))

	var ember := SphereMesh.new()
	ember.radius = 0.025
	ember.height = 0.04
	_add_part(root, ember, pipe_ember, Vector3(0.14, 0.79, 0.3))

	# Popped Duster Coat Collar
	var collar := PrismMesh.new()
	collar.size = Vector3(0.55, 0.38, 0.12)
	_add_part(root, collar, dark_coat, Vector3(0, 0.88, -0.1), Vector3(15, 0, 0))

	# Torso & Duster Coat
	var coat := BoxMesh.new()
	coat.size = Vector3(0.52, 0.7, 0.34)
	_add_part(root, coat, dark_coat, Vector3(0, 0.42, 0))

	# Leather Bandolier across chest
	var strap := BoxMesh.new()
	strap.size = Vector3(0.08, 0.72, 0.36)
	_add_part(root, strap, brown_leather, Vector3(0, 0.42, 0.02), Vector3(0, 0, -35))

	# Leather gloved arms resting on the counter
	var arm := CylinderMesh.new()
	arm.top_radius = 0.05
	arm.bottom_radius = 0.045
	arm.height = 0.45
	_add_part(root, arm, brown_leather, Vector3(-0.25, 0.3, 0.2), Vector3(45, 15, 0))
	_add_part(root, arm, brown_leather, Vector3(0.25, 0.3, 0.2), Vector3(45, -15, 0))

func _build_ghoul_scavenger(root: Node3D) -> void:
	var skin_mat = _create_mat(Color(0.42, 0.54, 0.44), 0.6)
	var wrap_mat = _create_mat(Color(0.65, 0.62, 0.52), 0.8)
	var amber_eye = _create_mat(Color(1.0, 0.7, 0.1), 0.1, 0.0, Color(1.0, 0.7, 0.1), 3.5)
	var bone_claw = _create_mat(Color(0.85, 0.82, 0.72), 0.4, 0.2)
	var leather = _create_mat(Color(0.25, 0.18, 0.14), 0.7)

	# Hunched Head
	var head := SphereMesh.new()
	head.radius = 0.2
	head.height = 0.32
	_add_part(root, head, skin_mat, Vector3(0, 0.78, 0.12), Vector3(15, 0, 0))

	# Feral Snout & Jaws
	var snout := BoxMesh.new()
	snout.size = Vector3(0.18, 0.12, 0.18)
	_add_part(root, snout, skin_mat, Vector3(0, 0.72, 0.26))

	# Needle Bone Fangs
	for x in [-0.06, 0.0, 0.06]:
		var fang := PrismMesh.new()
		fang.size = Vector3(0.03, 0.07, 0.03)
		_add_part(root, fang, bone_claw, Vector3(x, 0.66, 0.3), Vector3(180, 0, 0))

	# Pointed Jagged Ears
	var ear := PrismMesh.new()
	ear.size = Vector3(0.06, 0.16, 0.04)
	_add_part(root, ear, skin_mat, Vector3(-0.19, 0.85, 0.1), Vector3(0, 0, 45))
	_add_part(root, ear, skin_mat, Vector3(0.19, 0.85, 0.1), Vector3(0, 0, -45))

	# Glowing Amber Eyes
	var eye := SphereMesh.new()
	eye.radius = 0.04
	eye.height = 0.08
	_add_part(root, eye, amber_eye, Vector3(-0.07, 0.8, 0.28))
	_add_part(root, eye, amber_eye, Vector3(0.07, 0.8, 0.28))

	# Hunched Wrapped Torso
	var torso := CylinderMesh.new()
	torso.top_radius = 0.22
	torso.bottom_radius = 0.38
	torso.height = 0.7
	_add_part(root, torso, wrap_mat, Vector3(0, 0.38, 0), Vector3(12, 0, 0))

	# Spine Ridge Bumps
	for i in range(4):
		var spine_bump := SphereMesh.new()
		spine_bump.radius = 0.05
		spine_bump.height = 0.08
		_add_part(root, spine_bump, bone_claw, Vector3(0, 0.6 - (i * 0.1), -0.15 - (i * 0.02)))

	# Scavenger Bone Scrap Pauldron
	var pauldron := BoxMesh.new()
	pauldron.size = Vector3(0.24, 0.14, 0.22)
	_add_part(root, pauldron, leather, Vector3(-0.28, 0.6, 0.05), Vector3(10, 0, 20))

	# Spindly Clawed Arms reaching toward counter
	var arm := CylinderMesh.new()
	arm.top_radius = 0.04
	arm.bottom_radius = 0.035
	arm.height = 0.45
	_add_part(root, arm, skin_mat, Vector3(-0.24, 0.32, 0.22), Vector3(50, 15, 0))
	_add_part(root, arm, skin_mat, Vector3(0.24, 0.32, 0.22), Vector3(50, -15, 0))

	# Curved Claws on Counter
	for x in [-0.04, 0.0, 0.04]:
		var claw := PrismMesh.new()
		claw.size = Vector3(0.025, 0.08, 0.04)
		_add_part(root, claw, bone_claw, Vector3(-0.24 + x, 0.15, 0.38), Vector3(90, 0, 0))
		_add_part(root, claw, bone_claw, Vector3(0.24 + x, 0.15, 0.38), Vector3(90, 0, 0))

func _build_necro_apprentice(root: Node3D) -> void:
	var robe_mat = _create_mat(Color(0.12, 0.08, 0.22), 0.75)
	var trim_mat = _create_mat(Color(0.2, 0.75, 0.7), 0.3, 0.8)
	var soul_cyan = _create_mat(Color(0.1, 0.95, 0.9), 0.1, 0.0, Color(0.1, 0.95, 0.9), 3.8)
	var skull_bone = _create_mat(Color(0.85, 0.82, 0.72), 0.5)

	# Deep Pointed Cowl Hood
	var hood_outer := CylinderMesh.new()
	hood_outer.top_radius = 0.12
	hood_outer.bottom_radius = 0.28
	hood_outer.height = 0.48
	_add_part(root, hood_outer, robe_mat, Vector3(0, 0.86, 0), Vector3(-12, 0, 0))

	# Hood Peak Tip
	var peak := PrismMesh.new()
	peak.size = Vector3(0.16, 0.25, 0.18)
	_add_part(root, peak, robe_mat, Vector3(0, 1.1, -0.1), Vector3(-35, 0, 0))

	# Deep Shadow interior
	var shadow_mat = _create_mat(Color(0.02, 0.01, 0.03), 0.95)
	var shadow_face := SphereMesh.new()
	shadow_face.radius = 0.16
	shadow_face.height = 0.24
	_add_part(root, shadow_face, shadow_mat, Vector3(0, 0.84, 0.02))

	# Twin Glowing Soul-Cyan Eyes peering from hood
	var eye := SphereMesh.new()
	eye.radius = 0.035
	eye.height = 0.07
	_add_part(root, eye, soul_cyan, Vector3(-0.065, 0.85, 0.14))
	_add_part(root, eye, soul_cyan, Vector3(0.065, 0.85, 0.14))

	# Arcane Robe Torso
	var robe := CylinderMesh.new()
	robe.top_radius = 0.24
	robe.bottom_radius = 0.42
	robe.height = 0.75
	_add_part(root, robe, robe_mat, Vector3(0, 0.38, 0))

	# Teal Arcane Trim down chest
	var trim := BoxMesh.new()
	trim.size = Vector3(0.08, 0.65, 0.05)
	_add_part(root, trim, trim_mat, Vector3(0, 0.42, 0.21))

	# Bone Skull Talisman Brooch
	var amulet := SphereMesh.new()
	amulet.radius = 0.05
	amulet.height = 0.08
	_add_part(root, amulet, skull_bone, Vector3(0, 0.65, 0.23))

	# Floating Arcane Soul Orb hovering beside left hand
	var orb := SphereMesh.new()
	orb.radius = 0.06
	orb.height = 0.12
	_add_part(root, orb, soul_cyan, Vector3(-0.35, 0.6, 0.2))

	# Robe Sleeves resting on counter
	var sleeve := CylinderMesh.new()
	sleeve.top_radius = 0.07
	sleeve.bottom_radius = 0.1
	sleeve.height = 0.4
	_add_part(root, sleeve, robe_mat, Vector3(-0.25, 0.32, 0.18), Vector3(45, 15, 0))
	_add_part(root, sleeve, robe_mat, Vector3(0.25, 0.32, 0.18), Vector3(45, -15, 0))

func _build_generic_cultist(root: Node3D) -> void:
	var dark_mat = _create_mat(Color(0.18, 0.1, 0.25), 0.7)
	var gold_mat = _create_mat(Color(0.85, 0.72, 0.3), 0.3, 0.8)
	var eye_mat = _create_mat(Color(1.0, 0.3, 0.2), 0.1, 0.0, Color(1.0, 0.2, 0.1), 3.0)

	# Hood
	var hood := SphereMesh.new()
	hood.radius = 0.24
	hood.height = 0.45
	_add_part(root, hood, dark_mat, Vector3(0, 0.84, 0))

	# Glowing Twin Eyes
	var eye := SphereMesh.new()
	eye.radius = 0.035
	eye.height = 0.07
	_add_part(root, eye, eye_mat, Vector3(-0.06, 0.84, 0.2))
	_add_part(root, eye, eye_mat, Vector3(0.06, 0.84, 0.2))

	# Golden Runic Medallion
	var medal := TorusMesh.new()
	medal.inner_radius = 0.04
	medal.outer_radius = 0.06
	_add_part(root, medal, gold_mat, Vector3(0, 0.65, 0.22), Vector3(90, 0, 0))

	# Body Robe
	var body := CylinderMesh.new()
	body.top_radius = 0.22
	body.bottom_radius = 0.4
	body.height = 0.75
	_add_part(root, body, dark_mat, Vector3(0, 0.38, 0))

# -----------------------------------------------------------------------------
# 2. 3D ITEMS (Curiosities)
# -----------------------------------------------------------------------------

func _build_item_model(root: Node3D, model_id: String) -> void:
	if model_id.contains("scroll"):
		_build_scroll_model(root)
	elif model_id.contains("tarot"):
		_build_tarot_model(root)
	elif model_id.contains("dagger") or model_id.contains("sword") or model_id.contains("scythe"):
		_build_dagger_model(root)
	elif model_id.contains("goblet") or model_id.contains("skull"):
		_build_skull_goblet_model(root)
	elif model_id.contains("book") or model_id.contains("grimoire"):
		_build_grimoire_model(root)
	elif model_id.contains("hourglass"):
		_build_hourglass_model(root)
	elif model_id.contains("ring") or model_id.contains("brooch") or model_id.contains("locket"):
		_build_jewelry_model(root)
	elif model_id.contains("coin"):
		_build_coin_model(root)
	elif model_id.contains("claw") or model_id.contains("bone"):
		_build_claw_curio_model(root)
	elif model_id.contains("lantern"):
		_build_lantern_model(root)
	elif model_id.contains("censer"):
		_build_censer_model(root)
	elif model_id.contains("vial") or model_id.contains("bottle") or model_id.contains("jar"):
		_build_potion_vial_model(root)
	elif model_id.contains("helm") or model_id.contains("mask"):
		_build_helmet_model(root)
	else:
		_build_relic_curio_model(root)

func _build_scroll_model(root: Node3D) -> void:
	var parchment = _create_mat(Color(0.92, 0.86, 0.72), 0.75)
	var bone_rod = _create_mat(Color(0.85, 0.82, 0.72), 0.4, 0.2)
	var seal_red = _create_mat(Color(0.85, 0.12, 0.18), 0.3, 0.1, Color(0.85, 0.12, 0.18), 1.2)
	var gold_ribbon = _create_mat(Color(0.88, 0.75, 0.3), 0.3, 0.8)

	# Main Rolled Parchment Cylinder
	var roll := CylinderMesh.new()
	roll.top_radius = 0.09
	roll.bottom_radius = 0.09
	roll.height = 0.55
	_add_part(root, roll, parchment, Vector3(0, 0, 0), Vector3(0, 0, 90))

	# Bone End Rods (Left & Right)
	var rod := CylinderMesh.new()
	rod.top_radius = 0.03
	rod.bottom_radius = 0.03
	rod.height = 0.72
	_add_part(root, rod, bone_rod, Vector3(0, 0, 0), Vector3(0, 0, 90))

	# Carved Bone Knobs at rod ends
	for x in [-0.38, 0.38]:
		var knob := SphereMesh.new()
		knob.radius = 0.06
		knob.height = 0.1
		_add_part(root, knob, bone_rod, Vector3(x, 0, 0))

	# Crimson Wax Ribbon & Seal in center
	var ribbon := CylinderMesh.new()
	ribbon.top_radius = 0.095
	ribbon.bottom_radius = 0.095
	ribbon.height = 0.08
	_add_part(root, ribbon, gold_ribbon, Vector3(0, 0, 0), Vector3(0, 0, 90))

	var seal := CylinderMesh.new()
	seal.top_radius = 0.05
	seal.bottom_radius = 0.05
	seal.height = 0.03
	_add_part(root, seal, seal_red, Vector3(0, 0, 0.1), Vector3(90, 0, 0))

func _build_tarot_model(root: Node3D) -> void:
	var card_black = _create_mat(Color(0.1, 0.08, 0.14), 0.6)
	var gold_edge = _create_mat(Color(0.9, 0.78, 0.35), 0.25, 0.85)
	var demon_eye = _create_mat(Color(0.9, 0.15, 0.25), 0.1, 0.0, Color(0.9, 0.15, 0.25), 3.0)

	# Deck Block
	var deck := BoxMesh.new()
	deck.size = Vector3(0.32, 0.12, 0.48)
	_add_part(root, deck, card_black, Vector3(0, 0, 0))

	# Gilded Edges
	var rim := BoxMesh.new()
	rim.size = Vector3(0.33, 0.11, 0.49)
	_add_part(root, rim, gold_edge, Vector3(0, 0, 0))

	# Glowing Demonic Sigil on Top Card
	var sigil := SphereMesh.new()
	sigil.radius = 0.06
	sigil.height = 0.02
	_add_part(root, sigil, demon_eye, Vector3(0, 0.065, 0))

func _build_dagger_model(root: Node3D) -> void:
	var blade_mat = _create_mat(Color(0.12, 0.15, 0.18), 0.25, 0.9, Color(0.2, 0.8, 1.0), 1.2)
	var gold_mat = _create_mat(Color(0.85, 0.72, 0.28), 0.3, 0.8)
	var leather_mat = _create_mat(Color(0.35, 0.18, 0.12), 0.7)
	var ruby_mat = _create_mat(Color(0.9, 0.1, 0.2), 0.1, 0.2, Color(0.9, 0.1, 0.2), 2.0)

	# Obsidian Blade
	var blade := PrismMesh.new()
	blade.size = Vector3(0.08, 0.65, 0.02)
	_add_part(root, blade, blade_mat, Vector3(0, 0.38, 0))

	# Gold Crossguard
	var guard := BoxMesh.new()
	guard.size = Vector3(0.24, 0.04, 0.06)
	_add_part(root, guard, gold_mat, Vector3(0, 0.04, 0))

	# Leather Grip
	var grip := CylinderMesh.new()
	grip.top_radius = 0.03
	grip.bottom_radius = 0.035
	grip.height = 0.2
	_add_part(root, grip, leather_mat, Vector3(0, -0.08, 0))

	# Ruby Pommel
	var pommel := SphereMesh.new()
	pommel.radius = 0.04
	pommel.height = 0.08
	_add_part(root, pommel, ruby_mat, Vector3(0, -0.2, 0))

func _build_skull_goblet_model(root: Node3D) -> void:
	var silver_mat = _create_mat(Color(0.82, 0.84, 0.88), 0.2, 0.85)
	var skull_mat = _create_mat(Color(0.9, 0.88, 0.8), 0.5)
	var wine_mat = _create_mat(Color(0.6, 0.1, 0.7), 0.1, 0.0, Color(0.7, 0.1, 0.8), 2.5)

	# Goblet Base
	var base := CylinderMesh.new()
	base.top_radius = 0.16
	base.bottom_radius = 0.18
	base.height = 0.04
	_add_part(root, base, silver_mat, Vector3(0, -0.22, 0))

	# Stem
	var stem := CylinderMesh.new()
	stem.top_radius = 0.04
	stem.bottom_radius = 0.04
	stem.height = 0.22
	_add_part(root, stem, silver_mat, Vector3(0, -0.09, 0))

	# Skull Cup
	var skull := SphereMesh.new()
	skull.radius = 0.18
	skull.height = 0.3
	_add_part(root, skull, skull_mat, Vector3(0, 0.12, 0))

	# Wine surface
	var wine := CylinderMesh.new()
	wine.top_radius = 0.15
	wine.bottom_radius = 0.15
	wine.height = 0.02
	_add_part(root, wine, wine_mat, Vector3(0, 0.22, 0))

func _build_grimoire_model(root: Node3D) -> void:
	var leather = _create_mat(Color(0.28, 0.12, 0.12), 0.6)
	var pages = _create_mat(Color(0.9, 0.85, 0.7), 0.8)
	var gold = _create_mat(Color(0.88, 0.75, 0.3), 0.3, 0.8)
	var eye_mat = _create_mat(Color(1.0, 0.85, 0.2), 0.1, 0.0, Color(1.0, 0.85, 0.2), 2.5)

	# Cover
	var cover := BoxMesh.new()
	cover.size = Vector3(0.42, 0.55, 0.14)
	_add_part(root, cover, leather, Vector3(0, 0, 0))

	# Pages inner block
	var page_block := BoxMesh.new()
	page_block.size = Vector3(0.38, 0.51, 0.11)
	_add_part(root, page_block, pages, Vector3(0.02, 0, 0))

	# Gold Corner Clasps
	for corner in [Vector3(-0.18, 0.24, 0), Vector3(-0.18, -0.24, 0), Vector3(0.18, 0.24, 0), Vector3(0.18, -0.24, 0)]:
		var clasp := BoxMesh.new()
		clasp.size = Vector3(0.08, 0.08, 0.15)
		_add_part(root, clasp, gold, corner)

	# Eye of Shadows in Center
	var eye := SphereMesh.new()
	eye.radius = 0.06
	eye.height = 0.08
	_add_part(root, eye, eye_mat, Vector3(0, 0, 0.075))

func _build_hourglass_model(root: Node3D) -> void:
	var brass = _create_mat(Color(0.8, 0.65, 0.28), 0.3, 0.8)
	var glass = _create_mat(Color(0.8, 0.95, 1.0), 0.1, 0.1, Color.BLACK, 0.0, 0.4)
	var sand = _create_mat(Color(0.2, 0.8, 1.0), 0.2, 0.0, Color(0.2, 0.8, 1.0), 2.5)

	# Top and Bottom Plates
	var plate := CylinderMesh.new()
	plate.top_radius = 0.18
	plate.bottom_radius = 0.18
	plate.height = 0.04
	_add_part(root, plate, brass, Vector3(0, 0.28, 0))
	_add_part(root, plate, brass, Vector3(0, -0.28, 0))

	# 3 Pillars
	var pillar := CylinderMesh.new()
	pillar.top_radius = 0.02
	pillar.bottom_radius = 0.02
	pillar.height = 0.54
	_add_part(root, pillar, brass, Vector3(-0.13, 0, 0.08))
	_add_part(root, pillar, brass, Vector3(0.13, 0, 0.08))
	_add_part(root, pillar, brass, Vector3(0, 0, -0.15))

	# Glass Bulbs
	var bulb := SphereMesh.new()
	bulb.radius = 0.13
	bulb.height = 0.26
	_add_part(root, bulb, glass, Vector3(0, 0.13, 0))
	_add_part(root, bulb, glass, Vector3(0, -0.13, 0))

	# Ectoplasm Sand
	var sand_mesh := SphereMesh.new()
	sand_mesh.radius = 0.08
	sand_mesh.height = 0.14
	_add_part(root, sand_mesh, sand, Vector3(0, -0.16, 0))

func _build_jewelry_model(root: Node3D) -> void:
	var silver = _create_mat(Color(0.9, 0.92, 0.95), 0.15, 0.9)
	var ruby = _create_mat(Color(0.95, 0.1, 0.25), 0.1, 0.2, Color(0.95, 0.1, 0.2), 2.8)

	# Ring Band
	var band := TorusMesh.new()
	band.inner_radius = 0.16
	band.outer_radius = 0.24
	_add_part(root, band, silver, Vector3(0, 0, 0), Vector3(90, 0, 0))

	# Gem Setting & Ruby
	var setting := CylinderMesh.new()
	setting.top_radius = 0.09
	setting.bottom_radius = 0.06
	setting.height = 0.08
	_add_part(root, setting, silver, Vector3(0, 0.22, 0))

	var gem := PrismMesh.new()
	gem.size = Vector3(0.14, 0.12, 0.14)
	_add_part(root, gem, ruby, Vector3(0, 0.3, 0))

func _build_coin_model(root: Node3D) -> void:
	var cursed_silver = _create_mat(Color(0.72, 0.74, 0.78), 0.3, 0.85)
	var hollow_black = _create_mat(Color(0.08, 0.06, 0.1), 0.8)
	var blue_curse = _create_mat(Color(0.3, 0.85, 1.0), 0.1, 0.0, Color(0.3, 0.85, 1.0), 2.5)

	# Coin Disc
	var disc := CylinderMesh.new()
	disc.top_radius = 0.22
	disc.bottom_radius = 0.22
	disc.height = 0.035
	_add_part(root, disc, cursed_silver, Vector3(0, 0, 0), Vector3(90, 0, 0))

	# Raised Rim
	var rim := TorusMesh.new()
	rim.inner_radius = 0.19
	rim.outer_radius = 0.23
	_add_part(root, rim, cursed_silver, Vector3(0, 0, 0.015))

	# Skull Face in Center
	var skull := SphereMesh.new()
	skull.radius = 0.09
	skull.height = 0.14
	_add_part(root, skull, cursed_silver, Vector3(0, 0.02, 0.02))

	# Cursed Eyes
	var eye := SphereMesh.new()
	eye.radius = 0.02
	eye.height = 0.04
	_add_part(root, eye, blue_curse, Vector3(-0.035, 0.04, 0.035))
	_add_part(root, eye, blue_curse, Vector3(0.035, 0.04, 0.035))

	# Wailing Mouth
	var mouth := BoxMesh.new()
	mouth.size = Vector3(0.04, 0.04, 0.02)
	_add_part(root, mouth, hollow_black, Vector3(0, -0.03, 0.035))

func _build_claw_curio_model(root: Node3D) -> void:
	var stone_gray = _create_mat(Color(0.38, 0.36, 0.4), 0.7)
	var moss_green = _create_mat(Color(0.24, 0.36, 0.22), 0.8)
	var cyan_glow = _create_mat(Color(0.2, 0.85, 0.95), 0.1, 0.0, Color(0.2, 0.85, 0.95), 2.2)

	# Mossy Cathedral Masonry Base
	var base := BoxMesh.new()
	base.size = Vector3(0.28, 0.16, 0.28)
	_add_part(root, base, stone_gray, Vector3(0, -0.08, 0))

	var moss := BoxMesh.new()
	moss.size = Vector3(0.29, 0.04, 0.29)
	_add_part(root, moss, moss_green, Vector3(0, -0.02, 0))

	# 3 Jagged Curved Talons
	for x in [-0.08, 0.0, 0.08]:
		var talon_joint := CylinderMesh.new()
		talon_joint.top_radius = 0.03
		talon_joint.bottom_radius = 0.04
		talon_joint.height = 0.18
		_add_part(root, talon_joint, stone_gray, Vector3(x, 0.06, 0.02), Vector3(35, 0, 0))

		var claw_tip := PrismMesh.new()
		claw_tip.size = Vector3(0.04, 0.16, 0.06)
		_add_part(root, claw_tip, stone_gray, Vector3(x, 0.14, 0.08), Vector3(120, 0, 0))

	# Glowing Cathedral Sigil Carving on Base
	var sigil := SphereMesh.new()
	sigil.radius = 0.04
	sigil.height = 0.02
	_add_part(root, sigil, cyan_glow, Vector3(0, -0.08, 0.145))

func _build_lantern_model(root: Node3D) -> void:
	var iron = _create_mat(Color(0.18, 0.18, 0.2), 0.6, 0.7)
	var candle = _create_mat(Color(0.9, 0.85, 0.7), 0.6)
	var flame = _create_mat(Color(1.0, 0.7, 0.2), 0.1, 0.0, Color(1.0, 0.7, 0.2), 3.0)

	# Frame
	var base := CylinderMesh.new()
	base.top_radius = 0.15
	base.bottom_radius = 0.16
	base.height = 0.04
	_add_part(root, base, iron, Vector3(0, -0.22, 0))
	_add_part(root, base, iron, Vector3(0, 0.22, 0))

	# Bars
	var bar := CylinderMesh.new()
	bar.top_radius = 0.015
	bar.bottom_radius = 0.015
	bar.height = 0.4
	_add_part(root, bar, iron, Vector3(-0.11, 0, 0.11))
	_add_part(root, bar, iron, Vector3(0.11, 0, 0.11))
	_add_part(root, bar, iron, Vector3(-0.11, 0, -0.11))
	_add_part(root, bar, iron, Vector3(0.11, 0, -0.11))

	# Inner candle
	var c := CylinderMesh.new()
	c.top_radius = 0.04
	c.bottom_radius = 0.04
	c.height = 0.18
	_add_part(root, c, candle, Vector3(0, -0.11, 0))

	# Flame
	var fl := SphereMesh.new()
	fl.radius = 0.025
	fl.height = 0.06
	_add_part(root, fl, flame, Vector3(0, 0.02, 0))

func _build_censer_model(root: Node3D) -> void:
	var bronze = _create_mat(Color(0.7, 0.52, 0.25), 0.4, 0.7)
	var skull_bone = _create_mat(Color(0.85, 0.8, 0.7), 0.5)
	var purple_smoke = _create_mat(Color(0.7, 0.2, 0.9), 0.1, 0.0, Color(0.7, 0.2, 0.9), 3.0)

	# Chains
	var chain := CylinderMesh.new()
	chain.top_radius = 0.01
	chain.bottom_radius = 0.01
	chain.height = 0.35
	_add_part(root, chain, bronze, Vector3(0, 0.3, 0))

	# Hanging Skull Censer
	var skull := SphereMesh.new()
	skull.radius = 0.18
	skull.height = 0.3
	_add_part(root, skull, skull_bone, Vector3(0, 0.05, 0))

	# Smoke Core
	var smoke := SphereMesh.new()
	smoke.radius = 0.06
	smoke.height = 0.12
	_add_part(root, smoke, purple_smoke, Vector3(0, 0.22, 0))

func _build_potion_vial_model(root: Node3D) -> void:
	var glass = _create_mat(Color(0.85, 0.95, 1.0), 0.1, 0.1, Color.BLACK, 0.0, 0.45)
	var liquid = _create_mat(Color(0.65, 0.1, 0.85), 0.1, 0.0, Color(0.7, 0.1, 0.9), 0.4)
	var cork = _create_mat(Color(0.55, 0.38, 0.22), 0.8)

	# Spherical Flask
	var flask := SphereMesh.new()
	flask.radius = 0.18
	flask.height = 0.32
	_add_part(root, flask, glass, Vector3(0, -0.05, 0))

	# Liquid inside
	var liq := SphereMesh.new()
	liq.radius = 0.15
	liq.height = 0.24
	_add_part(root, liq, liquid, Vector3(0, -0.07, 0))

	# Neck & Cork
	var neck := CylinderMesh.new()
	neck.top_radius = 0.06
	neck.bottom_radius = 0.06
	neck.height = 0.18
	_add_part(root, neck, glass, Vector3(0, 0.18, 0))

	var cork_mesh := CylinderMesh.new()
	cork_mesh.top_radius = 0.05
	cork_mesh.bottom_radius = 0.05
	cork_mesh.height = 0.08
	_add_part(root, cork_mesh, cork, Vector3(0, 0.28, 0))

func _build_helmet_model(root: Node3D) -> void:
	var bronze = _create_mat(Color(0.75, 0.58, 0.28), 0.3, 0.8)
	var plume = _create_mat(Color(0.85, 0.15, 0.15), 0.8)

	var helm := CylinderMesh.new()
	helm.top_radius = 0.22
	helm.bottom_radius = 0.25
	helm.height = 0.3
	_add_part(root, helm, bronze, Vector3(0, 0.05, 0))

	var crest := PrismMesh.new()
	crest.size = Vector3(0.06, 0.25, 0.38)
	_add_part(root, crest, plume, Vector3(0, 0.28, 0))

func _build_relic_curio_model(root: Node3D) -> void:
	var stone = _create_mat(Color(0.35, 0.32, 0.38), 0.6)
	var rune = _create_mat(Color(0.2, 0.85, 0.95), 0.1, 0.0, Color(0.2, 0.85, 0.95), 2.5)

	var monolith := BoxMesh.new()
	monolith.size = Vector3(0.28, 0.45, 0.22)
	_add_part(root, monolith, stone, Vector3(0, 0, 0))

	var sigil := SphereMesh.new()
	sigil.radius = 0.05
	sigil.height = 0.08
	_add_part(root, sigil, rune, Vector3(0, 0.05, 0.11))

# -----------------------------------------------------------------------------
# 3. 3D CELLAR PROPS
# -----------------------------------------------------------------------------

func _build_prop_model(root: Node3D, model_id: String) -> void:
	if model_id.contains("counter"):
		_build_counter_prop(root)
	elif model_id.contains("candle"):
		_build_candelabra_prop(root)
	elif model_id.contains("bell"):
		_build_bell_prop(root)
	elif model_id.contains("ledger"):
		_build_ledger_prop(root)
	elif model_id.contains("shelf"):
		_build_shelf_decor_prop(root)

func _build_counter_prop(root: Node3D) -> void:
	var wood = _create_mat(Color(0.26, 0.15, 0.09), 0.65)
	var brass = _create_mat(Color(0.82, 0.7, 0.3), 0.3, 0.8)
	var velvet = _create_mat(Color(0.55, 0.06, 0.12), 0.85)

	# Main Oak Counter Desk
	var table := BoxMesh.new()
	table.size = Vector3(2.6, 0.85, 1.2)
	_add_part(root, table, wood, Vector3(0, 0.42, 0))

	# Carved Front Trim
	var front_trim := BoxMesh.new()
	front_trim.size = Vector3(2.4, 0.65, 0.08)
	_add_part(root, front_trim, wood, Vector3(0, 0.42, 0.58))

	# Brass Corner Brackets
	for x in [-1.28, 1.28]:
		for z in [-0.58, 0.58]:
			var bracket := BoxMesh.new()
			bracket.size = Vector3(0.08, 0.1, 0.08)
			_add_part(root, bracket, brass, Vector3(x, 0.82, z))

	# Crimson Velvet Display Pad (where items sit)
	var pad := BoxMesh.new()
	pad.size = Vector3(0.9, 0.04, 0.7)
	_add_part(root, pad, velvet, Vector3(0, 0.87, 0.1))

	# Gold Fringe on Velvet Pad
	var fringe := BoxMesh.new()
	fringe.size = Vector3(0.94, 0.03, 0.74)
	_add_part(root, fringe, brass, Vector3(0, 0.86, 0.1))

func _build_candelabra_prop(root: Node3D) -> void:
	var iron = _create_mat(Color(0.18, 0.17, 0.2), 0.5, 0.7)
	var wax = _create_mat(Color(0.9, 0.85, 0.7), 0.6)
	var flame = _create_mat(Color(1.0, 0.75, 0.25), 0.1, 0.0, Color(1.0, 0.75, 0.25), 3.5)

	# Stand
	var base := CylinderMesh.new()
	base.top_radius = 0.14
	base.bottom_radius = 0.16
	base.height = 0.04
	_add_part(root, base, iron, Vector3(0, 0.02, 0))

	var stem := CylinderMesh.new()
	stem.top_radius = 0.025
	stem.bottom_radius = 0.035
	stem.height = 0.4
	_add_part(root, stem, iron, Vector3(0, 0.22, 0))

	# 3 Arms & Candles
	for i in [-0.14, 0.0, 0.14]:
		var candle_stem := CylinderMesh.new()
		candle_stem.top_radius = 0.03
		candle_stem.bottom_radius = 0.03
		candle_stem.height = 0.18
		_add_part(root, candle_stem, wax, Vector3(i, 0.48, 0))

		var fl := SphereMesh.new()
		fl.radius = 0.025
		fl.height = 0.06
		_add_part(root, fl, flame, Vector3(i, 0.6, 0))

func _build_bell_prop(root: Node3D) -> void:
	var brass = _create_mat(Color(0.88, 0.75, 0.32), 0.2, 0.85)
	var dark_wood = _create_mat(Color(0.25, 0.14, 0.1), 0.7)

	# Wood base ring
	var base := CylinderMesh.new()
	base.top_radius = 0.08
	base.bottom_radius = 0.09
	base.height = 0.02
	_add_part(root, base, dark_wood, Vector3(0, 0.01, 0))

	# Bell dome
	var dome := SphereMesh.new()
	dome.radius = 0.07
	dome.height = 0.1
	_add_part(root, dome, brass, Vector3(0, 0.06, 0))

	# Push striker pin
	var pin := CylinderMesh.new()
	pin.top_radius = 0.012
	pin.bottom_radius = 0.012
	pin.height = 0.04
	_add_part(root, pin, brass, Vector3(0, 0.12, 0))

func _build_ledger_prop(root: Node3D) -> void:
	var leather = _create_mat(Color(0.24, 0.12, 0.1), 0.7)
	var pages = _create_mat(Color(0.9, 0.85, 0.72), 0.8)
	var inkpot_mat = _create_mat(Color(0.12, 0.12, 0.15), 0.3, 0.7)
	var quill_feather = _create_mat(Color(0.88, 0.88, 0.92), 0.5)

	# Open ledger book (left & right open page wings)
	var page_l := BoxMesh.new()
	page_l.size = Vector3(0.18, 0.025, 0.26)
	_add_part(root, page_l, pages, Vector3(-0.09, 0.015, 0), Vector3(0, 0, -6))

	var page_r := BoxMesh.new()
	page_r.size = Vector3(0.18, 0.025, 0.26)
	_add_part(root, page_r, pages, Vector3(0.09, 0.015, 0), Vector3(0, 0, 6))

	# Inkpot
	var pot := CylinderMesh.new()
	pot.top_radius = 0.035
	pot.bottom_radius = 0.04
	pot.height = 0.07
	_add_part(root, pot, inkpot_mat, Vector3(0.2, 0.035, -0.06))

	# White feather quill dipped in ink
	var quill := PrismMesh.new()
	quill.size = Vector3(0.03, 0.22, 0.01)
	_add_part(root, quill, quill_feather, Vector3(0.2, 0.14, -0.06), Vector3(20, 0, -15))

func _build_shelf_decor_prop(root: Node3D) -> void:
	var potion_blue = _create_mat(Color(0.2, 0.8, 1.0), 0.1, 0.0, Color(0.2, 0.8, 1.0), 2.8)
	var potion_green = _create_mat(Color(0.2, 1.0, 0.4), 0.1, 0.0, Color(0.2, 1.0, 0.4), 2.8)
	var potion_crimson = _create_mat(Color(1.0, 0.2, 0.3), 0.1, 0.0, Color(1.0, 0.2, 0.3), 2.8)

	# Row of antique books
	for i in range(5):
		var book := BoxMesh.new()
		book.size = Vector3(0.06, 0.38 + (i % 2) * 0.06, 0.26)
		var col = Color(0.22 + (i * 0.06), 0.08 + (i * 0.03), 0.12 + (i * 0.04))
		var mat = _create_mat(col, 0.7)
		_add_part(root, book, mat, Vector3(-0.25 + (i * 0.07), 0.19, 0))

	# Glowing potion vials
	var vial1 := CylinderMesh.new()
	vial1.top_radius = 0.045
	vial1.bottom_radius = 0.055
	vial1.height = 0.22
	_add_part(root, vial1, potion_blue, Vector3(0.18, 0.11, 0))

	var vial2 := SphereMesh.new()
	vial2.radius = 0.07
	vial2.height = 0.18
	_add_part(root, vial2, potion_crimson, Vector3(0.32, 0.1, 0))
