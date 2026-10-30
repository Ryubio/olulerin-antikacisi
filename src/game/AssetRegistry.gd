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

func _create_mat(albedo: Color, roughness: float = 0.5, metallic: float = 0.0, emission: Color = Color.BLACK, emission_energy: float = 0.0, alpha: float = 1.0, has_outline: bool = false, rim: float = 0.35) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.diffuse_mode = StandardMaterial3D.DIFFUSE_TOON
	mat.specular_mode = StandardMaterial3D.SPECULAR_TOON
	mat.albedo_color = Color(albedo.r, albedo.g, albedo.b, alpha)
	mat.roughness = roughness
	mat.metallic = metallic

	if rim > 0.0:
		mat.rim_enabled = true
		mat.rim = rim
		mat.rim_tint = 0.4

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
		outline.albedo_color = Color(0.04, 0.03, 0.07, 1.0)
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
	var bone_mat = _create_mat(Color(0.82, 0.78, 0.7), 0.6, 0.0, Color.BLACK, 0.0, 1.0, true)
	var dark_bone = _create_mat(Color(0.08, 0.06, 0.1), 0.9)
	var bronze_mat = _create_mat(Color(0.78, 0.58, 0.25), 0.35, 0.8, Color.BLACK, 0.0, 1.0, true)
	var plume_mat = _create_mat(Color(0.85, 0.12, 0.15), 0.75, 0.0, Color.BLACK, 0.0, 1.0, true)
	var soul_eye_mat = _create_mat(Color(0.1, 0.95, 1.0), 0.1, 0.0, Color(0.1, 0.95, 1.0), 3.5)

	# 1. Anatomical Skull & Cranium (offset back so face features pop out)
	var skull := SphereMesh.new()
	skull.radius = 0.17
	skull.height = 0.28
	_add_part(root, skull, bone_mat, Vector3(0, 0.84, -0.04))

	# Brow Ridge
	var brow := BoxMesh.new()
	brow.size = Vector3(0.23, 0.04, 0.08)
	_add_part(root, brow, bone_mat, Vector3(0, 0.88, 0.11))

	# Zygomatic Cheek Arches
	for x in [-0.11, 0.11]:
		var cheek := BoxMesh.new()
		cheek.size = Vector3(0.05, 0.07, 0.1)
		_add_part(root, cheek, bone_mat, Vector3(x, 0.77, 0.1))

	# Dark Eye Sockets
	for x in [-0.065, 0.065]:
		var socket := SphereMesh.new()
		socket.radius = 0.042
		socket.height = 0.055
		_add_part(root, socket, dark_bone, Vector3(x, 0.84, 0.12))
		# Burning Cyan Soul Embers
		var eye := SphereMesh.new()
		eye.radius = 0.024
		eye.height = 0.045
		_add_part(root, eye, soul_eye_mat, Vector3(x, 0.84, 0.15))

	# Nasal Cavity (dark cavity indent)
	var nose := PrismMesh.new()
	nose.size = Vector3(0.03, 0.05, 0.03)
	_add_part(root, nose, dark_bone, Vector3(0, 0.77, 0.145), Vector3(180, 0, 0))

	# Articulated Jaw
	var jaw := BoxMesh.new()
	jaw.size = Vector3(0.15, 0.09, 0.14)
	_add_part(root, jaw, bone_mat, Vector3(0, 0.7, 0.07))

	# Upper and Lower Teeth
	for i in range(4):
		var tooth_x: float = -0.045 + (i * 0.03)
		var tooth := BoxMesh.new()
		tooth.size = Vector3(0.018, 0.028, 0.016)
		_add_part(root, tooth, bone_mat, Vector3(tooth_x, 0.74, 0.14))
		var tooth_low := BoxMesh.new()
		tooth_low.size = Vector3(0.018, 0.028, 0.016)
		_add_part(root, tooth_low, bone_mat, Vector3(tooth_x, 0.69, 0.14))

	# 2. Roman Gladiator Helmet
	var helm_bowl := CylinderMesh.new()
	helm_bowl.top_radius = 0.2
	helm_bowl.bottom_radius = 0.21
	helm_bowl.height = 0.14
	_add_part(root, helm_bowl, bronze_mat, Vector3(0, 0.94, -0.03))

	# Brow Plate with Lion Emboss
	var brow_plate := BoxMesh.new()
	brow_plate.size = Vector3(0.26, 0.065, 0.05)
	_add_part(root, brow_plate, bronze_mat, Vector3(0, 0.94, 0.14))

	# Bronze Cheek Guards
	for x in [-0.14, 0.14]:
		var cheek_guard := BoxMesh.new()
		cheek_guard.size = Vector3(0.03, 0.18, 0.1)
		_add_part(root, cheek_guard, bronze_mat, Vector3(x, 0.81, 0.08), Vector3(0, 0, -sign(x) * 12))

	# Layered Horsehair Plume (Cascading Crest)
	for i in range(3):
		var plume := PrismMesh.new()
		plume.size = Vector3(0.05, 0.32 - (i * 0.05), 0.26)
		_add_part(root, plume, plume_mat, Vector3(0, 1.14 - (i * 0.04), -0.06 + (i * 0.1)), Vector3(i * 12, 0, 0))

	# 3. Spine, Clavicle & Ribcage
	var clavicle := BoxMesh.new()
	clavicle.size = Vector3(0.44, 0.03, 0.04)
	_add_part(root, clavicle, bone_mat, Vector3(0, 0.62, 0.02))

	var spine := CylinderMesh.new()
	spine.top_radius = 0.04
	spine.bottom_radius = 0.04
	spine.height = 0.44
	_add_part(root, spine, bone_mat, Vector3(0, 0.44, 0))

	for i in range(3):
		var rib := TorusMesh.new()
		rib.inner_radius = 0.11 + (i * 0.015)
		rib.outer_radius = 0.18 + (i * 0.015)
		_add_part(root, rib, bone_mat, Vector3(0, 0.48 - (i * 0.08), 0.02), Vector3(90, 0, 0))

	# 4. Roman Gladiator Shoulder Guard (Galerus) on Left Shoulder
	var galerus := BoxMesh.new()
	galerus.size = Vector3(0.035, 0.22, 0.16)
	_add_part(root, galerus, bronze_mat, Vector3(-0.25, 0.66, 0.02), Vector3(0, 0, 15))

	var galerus_boss := SphereMesh.new()
	galerus_boss.radius = 0.035
	galerus_boss.height = 0.04
	_add_part(root, galerus_boss, bronze_mat, Vector3(-0.27, 0.66, 0.02))

	# 5. Skeletal Arms & Bronze Vambraces Gripping Counter
	for x in [-0.23, 0.23]:
		# Shoulder socket
		var shoulder := SphereMesh.new()
		shoulder.radius = 0.04
		shoulder.height = 0.06
		_add_part(root, shoulder, bone_mat, Vector3(x, 0.6, 0.02))

		# Upper arm
		var upper_arm := CylinderMesh.new()
		upper_arm.top_radius = 0.028
		upper_arm.bottom_radius = 0.024
		upper_arm.height = 0.26
		_add_part(root, upper_arm, bone_mat, Vector3(x, 0.46, 0.06), Vector3(25, 0, 0))

		# Forearm
		var arm := CylinderMesh.new()
		arm.top_radius = 0.028
		arm.bottom_radius = 0.024
		arm.height = 0.32
		_add_part(root, arm, bone_mat, Vector3(x, 0.25, 0.14), Vector3(45, -sign(x) * 14, 0))

		var vambrace := CylinderMesh.new()
		vambrace.top_radius = 0.042
		vambrace.bottom_radius = 0.038
		vambrace.height = 0.14
		_add_part(root, vambrace, bronze_mat, Vector3(x, 0.18, 0.22), Vector3(45, -sign(x) * 14, 0))

		# Articulated bone fingers gripping counter
		var hand_base := BoxMesh.new()
		hand_base.size = Vector3(0.06, 0.02, 0.05)
		_add_part(root, hand_base, bone_mat, Vector3(x, 0.06, 0.28))

		for f in range(4):
			var finger := BoxMesh.new()
			finger.size = Vector3(0.012, 0.012, 0.045)
			_add_part(root, finger, bone_mat, Vector3(x - 0.022 + (f * 0.015), 0.05, 0.33))

func _build_victorian_ghost(root: Node3D) -> void:
	var spectral_mat = _create_mat(Color(0.32, 0.65, 0.82), 0.35, 0.0, Color.BLACK, 0.0, 0.72)
	var eye_mat = _create_mat(Color(0.1, 0.95, 1.0), 0.1, 0.0, Color(0.1, 0.95, 1.0), 3.5)
	var bonnet_mat = _create_mat(Color(0.14, 0.18, 0.28), 0.65, 0.0, Color.BLACK, 0.0, 0.88, true)
	var ribbon_mat = _create_mat(Color(0.08, 0.1, 0.18), 0.7, 0.0, Color.BLACK, 0.0, 0.88)
	var cameo_gold = _create_mat(Color(0.88, 0.78, 0.35), 0.3, 0.8)

	# 1. Ethereal Slender Head & Ringlets
	var head := SphereMesh.new()
	head.radius = 0.16
	head.height = 0.28
	_add_part(root, head, spectral_mat, Vector3(0, 0.85, 0))

	# Spectral Curls Framing Face
	for x in [-0.13, 0.13]:
		for y_off in [0.82, 0.74]:
			var curl := SphereMesh.new()
			curl.radius = 0.04
			curl.height = 0.08
			_add_part(root, curl, spectral_mat, Vector3(x, y_off, 0.06))

	# Haunting Piercing Cyan Soul Eyes
	for x in [-0.055, 0.055]:
		var eye := SphereMesh.new()
		eye.radius = 0.028
		eye.height = 0.055
		_add_part(root, eye, eye_mat, Vector3(x, 0.86, 0.15))

	# 2. Victorian Lace Bonnet & Dark Satin Ribbons
	var crown := SphereMesh.new()
	crown.radius = 0.19
	crown.height = 0.26
	_add_part(root, crown, bonnet_mat, Vector3(0, 0.9, -0.06), Vector3(12, 0, 0))

	var brim := TorusMesh.new()
	brim.inner_radius = 0.14
	brim.outer_radius = 0.19
	_add_part(root, brim, bonnet_mat, Vector3(0, 0.88, 0.06), Vector3(90, 0, 0))

	for x in [-0.16, 0.16]:
		var ribbon := BoxMesh.new()
		ribbon.size = Vector3(0.025, 0.28, 0.015)
		_add_part(root, ribbon, ribbon_mat, Vector3(x, 0.72, 0.03), Vector3(0, 0, -sign(x) * 10))

	# 3. High Lace Collar & Cameo Brooch
	var collar := TorusMesh.new()
	collar.inner_radius = 0.08
	collar.outer_radius = 0.14
	_add_part(root, collar, spectral_mat, Vector3(0, 0.68, 0))

	var cameo := CylinderMesh.new()
	cameo.top_radius = 0.032
	cameo.bottom_radius = 0.032
	cameo.height = 0.018
	_add_part(root, cameo, cameo_gold, Vector3(0, 0.65, 0.13), Vector3(90, 0, 0))

	# 4. Victorian Hourglass Bodice & Trailing Ethereal Wisps
	var torso := CylinderMesh.new()
	torso.top_radius = 0.14
	torso.bottom_radius = 0.22
	torso.height = 0.58
	_add_part(root, torso, spectral_mat, Vector3(0, 0.42, 0))

	for i in range(3):
		var wisp := PrismMesh.new()
		wisp.size = Vector3(0.16, 0.42, 0.1)
		_add_part(root, wisp, spectral_mat, Vector3(-0.12 + (i * 0.12), 0.04, -0.06), Vector3(180, i * 20, 0))

	# Translucent Graceful Spectral Hands on Counter
	for x in [-0.19, 0.19]:
		var sleeve := CylinderMesh.new()
		sleeve.top_radius = 0.04
		sleeve.bottom_radius = 0.06
		sleeve.height = 0.36
		_add_part(root, sleeve, spectral_mat, Vector3(x, 0.28, 0.12), Vector3(42, -sign(x) * 14, 0))

		var hand := SphereMesh.new()
		hand.radius = 0.028
		hand.height = 0.06
		_add_part(root, hand, spectral_mat, Vector3(x, 0.05, 0.26), Vector3(0, 0, 90))

func _build_vampire_noble(root: Node3D) -> void:
	var skin_mat = _create_mat(Color(0.92, 0.9, 0.95), 0.55, 0.0, Color.BLACK, 0.0, 1.0, true)
	var hair_mat = _create_mat(Color(0.06, 0.05, 0.08), 0.65, 0.0, Color.BLACK, 0.0, 1.0, true)
	var coat_mat = _create_mat(Color(0.1, 0.08, 0.14), 0.75, 0.0, Color.BLACK, 0.0, 1.0, true)
	var velvet_crimson = _create_mat(Color(0.68, 0.06, 0.15), 0.45, 0.0, Color.BLACK, 0.0, 1.0, true)
	var gold_mat = _create_mat(Color(0.9, 0.76, 0.28), 0.25, 0.85, Color.BLACK, 0.0, 1.0, true)
	var eye_mat = _create_mat(Color(1.0, 0.1, 0.22), 0.1, 0.0, Color(1.0, 0.1, 0.22), 3.6)
	var lace_white = _create_mat(Color(0.94, 0.93, 0.95), 0.75, 0.0, Color.BLACK, 0.0, 1.0, true)
	var fang_mat = _create_mat(Color(0.98, 0.98, 0.95), 0.2, 0.1)

	# 1. Aristocratic Chiseled Cranium & Jawline
	var cranium := SphereMesh.new()
	cranium.radius = 0.14
	cranium.height = 0.24
	_add_part(root, cranium, skin_mat, Vector3(0, 0.86, -0.02))

	var jaw := CylinderMesh.new()
	jaw.top_radius = 0.11
	jaw.bottom_radius = 0.065
	jaw.height = 0.14
	_add_part(root, jaw, skin_mat, Vector3(0, 0.76, 0.03))

	# High Cheekbone Ridges
	for x in [-0.09, 0.09]:
		var cheek := SphereMesh.new()
		cheek.radius = 0.045
		cheek.height = 0.07
		_add_part(root, cheek, skin_mat, Vector3(x, 0.83, 0.08), Vector3(0, 0, sign(x) * 15))

	# Pointed Elven / Vampiric Ears
	for x in [-0.14, 0.14]:
		var ear := PrismMesh.new()
		ear.size = Vector3(0.04, 0.11, 0.04)
		_add_part(root, ear, skin_mat, Vector3(x, 0.87, -0.01), Vector3(15, 0, -sign(x) * 40))

	# 2. Sleek Raven Hair with Sculpted Widow's Peak
	var hair_back := SphereMesh.new()
	hair_back.radius = 0.155
	hair_back.height = 0.24
	_add_part(root, hair_back, hair_mat, Vector3(0, 0.9, -0.05))

	var hair_top := CylinderMesh.new()
	hair_top.top_radius = 0.12
	hair_top.bottom_radius = 0.145
	hair_top.height = 0.08
	_add_part(root, hair_top, hair_mat, Vector3(0, 0.97, -0.01), Vector3(-12, 0, 0))

	var widow_peak := PrismMesh.new()
	widow_peak.size = Vector3(0.07, 0.08, 0.04)
	_add_part(root, widow_peak, hair_mat, Vector3(0, 0.93, 0.115), Vector3(180, 0, 0))

	# 3. Piercing Crimson Eyes & Golden Monocle
	for x in [-0.055, 0.055]:
		# Sunken eye socket shadow
		var socket := SphereMesh.new()
		socket.radius = 0.032
		socket.height = 0.04
		_add_part(root, socket, coat_mat, Vector3(x, 0.855, 0.105))

		# Glowing Crimson Iris
		var eye := SphereMesh.new()
		eye.radius = 0.02
		eye.height = 0.028
		_add_part(root, eye, eye_mat, Vector3(x, 0.855, 0.122))

		# Thin Aristocratic Eyebrow
		var brow := BoxMesh.new()
		brow.size = Vector3(0.05, 0.012, 0.02)
		_add_part(root, brow, hair_mat, Vector3(x, 0.88, 0.118), Vector3(0, 0, -sign(x) * 12))

	# Monocle over Left Eye
	var monocle := TorusMesh.new()
	monocle.inner_radius = 0.026
	monocle.outer_radius = 0.036
	_add_part(root, monocle, gold_mat, Vector3(-0.055, 0.855, 0.13), Vector3(90, 0, 0))

	var chain := CylinderMesh.new()
	chain.top_radius = 0.003
	chain.bottom_radius = 0.003
	chain.height = 0.22
	_add_part(root, chain, gold_mat, Vector3(-0.09, 0.76, 0.11), Vector3(12, 0, 22))

	# Refined Aquiline Nose & Fangs
	var nose := PrismMesh.new()
	nose.size = Vector3(0.025, 0.07, 0.04)
	_add_part(root, nose, skin_mat, Vector3(0, 0.81, 0.135))

	for x in [-0.032, 0.032]:
		var fang := PrismMesh.new()
		fang.size = Vector3(0.012, 0.045, 0.012)
		_add_part(root, fang, fang_mat, Vector3(x, 0.74, 0.11), Vector3(180, 0, 0))

	# 4. Flared Dracula Velvet Cloak Collar
	var collar_back := CylinderMesh.new()
	collar_back.top_radius = 0.28
	collar_back.bottom_radius = 0.14
	collar_back.height = 0.36
	_add_part(root, collar_back, velvet_crimson, Vector3(0, 0.94, -0.09), Vector3(18, 0, 0))

	# Left/Right Winged Collar Tips
	for x in [-0.22, 0.22]:
		var tip := PrismMesh.new()
		tip.size = Vector3(0.12, 0.3, 0.03)
		_add_part(root, tip, velvet_crimson, Vector3(x, 1.04, -0.07), Vector3(15, -sign(x) * 25, sign(x) * 20))

	# 5. Tailcoat Torso, Crimson Vest & Ruffled Lace Ascot
	var torso := BoxMesh.new()
	torso.size = Vector3(0.42, 0.58, 0.24)
	_add_part(root, torso, coat_mat, Vector3(0, 0.44, 0))

	# Crimson Silk Waistcoat Front
	var vest := BoxMesh.new()
	vest.size = Vector3(0.24, 0.44, 0.04)
	_add_part(root, vest, velvet_crimson, Vector3(0, 0.45, 0.115))

	# Double-Breasted Gold Crest Buttons
	for y in [0.55, 0.46, 0.37]:
		for x in [-0.065, 0.065]:
			var btn := SphereMesh.new()
			btn.radius = 0.014
			btn.height = 0.018
			_add_part(root, btn, gold_mat, Vector3(x, y, 0.14))

	# Layered Ruffled Lace Cravat
	for i in range(3):
		var lace := BoxMesh.new()
		lace.size = Vector3(0.14 - (i * 0.02), 0.08, 0.04)
		_add_part(root, lace, lace_white, Vector3(0, 0.64 - (i * 0.05), 0.13 + (i * 0.01)))

	# Cushion-Cut Glowing Blood Ruby Brooch
	var brooch := SphereMesh.new()
	brooch.radius = 0.024
	brooch.height = 0.035
	_add_part(root, brooch, eye_mat, Vector3(0, 0.66, 0.16))

	var brooch_rim := TorusMesh.new()
	brooch_rim.inner_radius = 0.022
	brooch_rim.outer_radius = 0.032
	_add_part(root, brooch_rim, gold_mat, Vector3(0, 0.66, 0.155), Vector3(90, 0, 0))

	# 6. Slender Tailcoat Sleeves & Manicured Hands with Claws
	for x in [-0.25, 0.25]:
		var shoulder := SphereMesh.new()
		shoulder.radius = 0.085
		shoulder.height = 0.12
		_add_part(root, shoulder, coat_mat, Vector3(x, 0.64, 0.02))

		var upper_arm := CylinderMesh.new()
		upper_arm.top_radius = 0.06
		upper_arm.bottom_radius = 0.05
		upper_arm.height = 0.28
		_add_part(root, upper_arm, coat_mat, Vector3(x * 1.05, 0.48, 0.08), Vector3(25, -sign(x) * 10, 0))

		var forearm := CylinderMesh.new()
		forearm.top_radius = 0.05
		forearm.bottom_radius = 0.042
		forearm.height = 0.28
		_add_part(root, forearm, coat_mat, Vector3(x * 0.95, 0.26, 0.22), Vector3(55, -sign(x) * 15, 0))

		# Ruffled Lace Wrist Cuff
		var cuff := TorusMesh.new()
		cuff.inner_radius = 0.042
		cuff.outer_radius = 0.062
		_add_part(root, cuff, lace_white, Vector3(x * 0.9, 0.15, 0.33), Vector3(55, 0, 0))

		# Pale Hand on Counter
		var palm := BoxMesh.new()
		palm.size = Vector3(0.08, 0.032, 0.09)
		_add_part(root, palm, skin_mat, Vector3(x * 0.85, 0.07, 0.38), Vector3(0, -sign(x) * 12, 0))

		# Pointed Black Vampire Nails
		for f in [-0.025, 0.0, 0.025]:
			var nail := PrismMesh.new()
			nail.size = Vector3(0.012, 0.035, 0.015)
			_add_part(root, nail, hair_mat, Vector3(x * 0.85 + f, 0.06, 0.43), Vector3(90, 0, 0))

	# Heavy Gold Signet Ring with Obsidian Inlay on Right Hand
	var signet := CylinderMesh.new()
	signet.top_radius = 0.018
	signet.bottom_radius = 0.018
	signet.height = 0.012
	_add_part(root, signet, gold_mat, Vector3(0.23, 0.085, 0.39))

func _build_lich_scholar(root: Node3D) -> void:
	var bone_mat = _create_mat(Color(0.82, 0.78, 0.68), 0.6, 0.0, Color.BLACK, 0.0, 1.0, true)
	var dark_socket = _create_mat(Color(0.08, 0.06, 0.1), 0.9)
	var robe_mat = _create_mat(Color(0.2, 0.08, 0.3), 0.7, 0.0, Color.BLACK, 0.0, 1.0, true)
	var gold_mat = _create_mat(Color(0.88, 0.75, 0.32), 0.3, 0.85, Color.BLACK, 0.0, 1.0, true)
	var green_soul = _create_mat(Color(0.2, 1.0, 0.45), 0.1, 0.0, Color(0.2, 1.0, 0.45), 3.8)
	var obsidian = _create_mat(Color(0.1, 0.08, 0.12), 0.3, 0.7)

	# 1. Weathered Ancient Skull with Hollow Sockets & Soul Flames
	var skull := SphereMesh.new()
	skull.radius = 0.16
	skull.height = 0.28
	_add_part(root, skull, bone_mat, Vector3(0, 0.85, 0))

	# Brow Ridge & Cheekbones
	var brow := BoxMesh.new()
	brow.size = Vector3(0.22, 0.04, 0.08)
	_add_part(root, brow, bone_mat, Vector3(0, 0.88, 0.12))

	# Dark Hollow Sockets
	for x in [-0.065, 0.065]:
		var socket := SphereMesh.new()
		socket.radius = 0.038
		socket.height = 0.05
		_add_part(root, socket, dark_socket, Vector3(x, 0.85, 0.13))

		# Burning Emerald Soul Flames
		var flame := SphereMesh.new()
		flame.radius = 0.024
		flame.height = 0.05
		_add_part(root, flame, green_soul, Vector3(x, 0.85, 0.16))

	# Nasal Cavity
	var nose := PrismMesh.new()
	nose.size = Vector3(0.03, 0.045, 0.03)
	_add_part(root, nose, dark_socket, Vector3(0, 0.79, 0.16), Vector3(180, 0, 0))

	# Articulated Skull Jaw & Teeth
	var jaw := BoxMesh.new()
	jaw.size = Vector3(0.14, 0.08, 0.12)
	_add_part(root, jaw, bone_mat, Vector3(0, 0.72, 0.08))

	for i in range(4):
		var tooth := BoxMesh.new()
		tooth.size = Vector3(0.016, 0.025, 0.015)
		_add_part(root, tooth, bone_mat, Vector3(-0.045 + (i * 0.03), 0.75, 0.145))

	# 2. Spiked Golden Coronal Crown & Obsidian Ram Horns
	var circlet := TorusMesh.new()
	circlet.inner_radius = 0.15
	circlet.outer_radius = 0.175
	_add_part(root, circlet, gold_mat, Vector3(0, 0.94, 0))

	# 5 Spikes on Crown
	for angle in [-0.8, -0.4, 0.0, 0.4, 0.8]:
		var spike := PrismMesh.new()
		spike.size = Vector3(0.035, 0.12, 0.02)
		_add_part(root, spike, gold_mat, Vector3(sin(angle) * 0.16, 1.0, cos(angle) * 0.14), Vector3(0, -angle * 40, 0))

	# Sweeping Obsidian Horns
	for i in range(2):
		var side = -1.0 if i == 0 else 1.0
		var horn := PrismMesh.new()
		horn.size = Vector3(0.06, 0.32, 0.06)
		_add_part(root, horn, obsidian, Vector3(side * 0.2, 1.05, -0.04), Vector3(-15, 0, -side * 35))

	# 3. High Gothic Arched Mantle Collar Behind Head
	var mantle_back := PrismMesh.new()
	mantle_back.size = Vector3(0.55, 0.38, 0.06)
	_add_part(root, mantle_back, robe_mat, Vector3(0, 0.96, -0.12))

	# 4. Slender Royal Velvet Torso & Golden Pectoral Collar
	var torso := BoxMesh.new()
	torso.size = Vector3(0.42, 0.62, 0.26)
	_add_part(root, torso, robe_mat, Vector3(0, 0.44, 0))

	var stole := BoxMesh.new()
	stole.size = Vector3(0.09, 0.58, 0.04)
	_add_part(root, stole, gold_mat, Vector3(0, 0.44, 0.14))

	var pectoral := CylinderMesh.new()
	pectoral.top_radius = 0.18
	pectoral.bottom_radius = 0.2
	pectoral.height = 0.04
	_add_part(root, pectoral, gold_mat, Vector3(0, 0.66, 0))

	# 5. Velvet Sleeves & Skeletal Hands with Rings on Counter
	for x in [-0.23, 0.23]:
		var sleeve := CylinderMesh.new()
		sleeve.top_radius = 0.055
		sleeve.bottom_radius = 0.075
		sleeve.height = 0.4
		_add_part(root, sleeve, robe_mat, Vector3(x, 0.3, 0.12), Vector3(45, -sign(x) * 14, 0))

		var cuff := TorusMesh.new()
		cuff.inner_radius = 0.055
		cuff.outer_radius = 0.07
		_add_part(root, cuff, gold_mat, Vector3(x, 0.16, 0.24), Vector3(45, -sign(x) * 14, 0))

		# Skeletal Hand
		var hand := BoxMesh.new()
		hand.size = Vector3(0.06, 0.025, 0.08)
		_add_part(root, hand, bone_mat, Vector3(x, 0.06, 0.3))

		for f in range(4):
			var finger := BoxMesh.new()
			finger.size = Vector3(0.012, 0.012, 0.05)
			_add_part(root, finger, bone_mat, Vector3(x - 0.02 + (f * 0.014), 0.05, 0.35))

		# Glowing Ring on finger
		var ring := SphereMesh.new()
		ring.radius = 0.014
		ring.height = 0.02
		_add_part(root, ring, green_soul, Vector3(x + 0.01, 0.06, 0.34))

	# 6. Orbiting Emerald Soul Flame Orb
	var soul_orb := SphereMesh.new()
	soul_orb.radius = 0.055
	soul_orb.height = 0.11
	_add_part(root, soul_orb, green_soul, Vector3(-0.35, 0.74, 0.14))

func _build_zombie_farmer(root: Node3D) -> void:
	var skin_mat = _create_mat(Color(0.38, 0.52, 0.32), 0.65, 0.0, Color.BLACK, 0.0, 1.0, true)
	var straw_mat = _create_mat(Color(0.85, 0.78, 0.42), 0.8, 0.0, Color.BLACK, 0.0, 1.0, true)
	var denim_mat = _create_mat(Color(0.22, 0.35, 0.52), 0.75, 0.0, Color.BLACK, 0.0, 1.0, true)
	var flannel_mat = _create_mat(Color(0.68, 0.18, 0.16), 0.8)
	var bone_white = _create_mat(Color(0.9, 0.88, 0.82), 0.5)
	var gold_tooth = _create_mat(Color(0.95, 0.82, 0.2), 0.25, 0.85)
	var yellow_eye = _create_mat(Color(1.0, 0.85, 0.2), 0.1, 0.0, Color(1.0, 0.85, 0.2), 2.8)

	# 1. Rotting Undead Head
	var head := SphereMesh.new()
	head.radius = 0.16
	head.height = 0.28
	_add_part(root, head, skin_mat, Vector3(0, 0.85, 0))

	# Crooked Undead Jaw
	var jaw := BoxMesh.new()
	jaw.size = Vector3(0.16, 0.1, 0.14)
	_add_part(root, jaw, skin_mat, Vector3(0.02, 0.72, 0.1), Vector3(0, 0, -8))

	# Rotten Teeth with 1 Gold Tooth
	for i in range(4):
		var tooth_x: float = -0.045 + (i * 0.03)
		var tooth := BoxMesh.new()
		tooth.size = Vector3(0.02, 0.032, 0.016)
		var mat = gold_tooth if i == 2 else bone_white
		_add_part(root, tooth, mat, Vector3(0.02 + tooth_x, 0.76, 0.165))

	# Asymmetrical Eyes (Milky Bulge left, Sunken Yellow right)
	var eye_l := SphereMesh.new()
	eye_l.radius = 0.038
	eye_l.height = 0.07
	_add_part(root, eye_l, bone_white, Vector3(-0.065, 0.86, 0.15))

	var pupil_l := SphereMesh.new()
	pupil_l.radius = 0.015
	pupil_l.height = 0.025
	_add_part(root, pupil_l, yellow_eye, Vector3(-0.065, 0.86, 0.185))

	var eye_r := SphereMesh.new()
	eye_r.radius = 0.026
	eye_r.height = 0.05
	_add_part(root, eye_r, yellow_eye, Vector3(0.065, 0.86, 0.15))

	# 2. Weathered Floppy Straw Hat
	var brim := CylinderMesh.new()
	brim.top_radius = 0.36
	brim.bottom_radius = 0.36
	brim.height = 0.03
	_add_part(root, brim, straw_mat, Vector3(0, 0.96, -0.02), Vector3(10, 5, 8))

	var crown := CylinderMesh.new()
	crown.top_radius = 0.16
	crown.bottom_radius = 0.2
	crown.height = 0.18
	_add_part(root, crown, straw_mat, Vector3(0, 1.05, -0.02), Vector3(10, 5, 8))

	# Wheat stalk in mouth
	var stalk := CylinderMesh.new()
	stalk.top_radius = 0.007
	stalk.bottom_radius = 0.007
	stalk.height = 0.24
	_add_part(root, stalk, straw_mat, Vector3(0.07, 0.71, 0.2), Vector3(15, 35, 20))

	# 3. Flannel Shirt & Denim Overalls
	var torso := BoxMesh.new()
	torso.size = Vector3(0.44, 0.62, 0.28)
	_add_part(root, torso, denim_mat, Vector3(0, 0.44, 0))

	var collar_flannel := BoxMesh.new()
	collar_flannel.size = Vector3(0.2, 0.1, 0.08)
	_add_part(root, collar_flannel, flannel_mat, Vector3(0, 0.68, 0.12))

	# Heavy Rotting Hands on Counter
	for x in [-0.23, 0.23]:
		var arm := CylinderMesh.new()
		arm.top_radius = 0.045
		arm.bottom_radius = 0.04
		arm.height = 0.4
		_add_part(root, arm, denim_mat, Vector3(x, 0.3, 0.14), Vector3(45, -sign(x) * 14, 0))

		var hand := BoxMesh.new()
		hand.size = Vector3(0.075, 0.035, 0.09)
		_add_part(root, hand, skin_mat, Vector3(x, 0.05, 0.28))

func _build_reaper_landlord(root: Node3D) -> void:
	var black_cloth = _create_mat(Color(0.04, 0.03, 0.06), 0.85, 0.0, Color.BLACK, 0.0, 1.0, true)
	var skull_bone = _create_mat(Color(0.8, 0.76, 0.68), 0.6, 0.0, Color.BLACK, 0.0, 1.0, true)
	var red_eye = _create_mat(Color(1.0, 0.15, 0.05), 0.1, 0.0, Color(1.0, 0.15, 0.05), 4.2)
	var wood_haft = _create_mat(Color(0.22, 0.14, 0.1), 0.7)
	var scythe_blade = _create_mat(Color(0.75, 0.82, 0.9), 0.2, 0.9, Color(0.2, 0.7, 1.0), 1.8)

	# 1. Deep Cowl Hood Framing
	var hood_back := SphereMesh.new()
	hood_back.radius = 0.24
	hood_back.height = 0.38
	_add_part(root, hood_back, black_cloth, Vector3(0, 0.9, -0.06))

	var cowl_rim := TorusMesh.new()
	cowl_rim.inner_radius = 0.14
	cowl_rim.outer_radius = 0.2
	_add_part(root, cowl_rim, black_cloth, Vector3(0, 0.88, 0.1), Vector3(90, 0, 0))

	# Skull emerging from cowl shadow
	var skull := SphereMesh.new()
	skull.radius = 0.16
	skull.height = 0.24
	_add_part(root, skull, skull_bone, Vector3(0, 0.86, 0.04))

	var jaw := BoxMesh.new()
	jaw.size = Vector3(0.14, 0.08, 0.12)
	_add_part(root, jaw, skull_bone, Vector3(0, 0.74, 0.08))

	# Twin Piercing Scarlet Eye Embers
	for x in [-0.055, 0.055]:
		var eye := SphereMesh.new()
		eye.radius = 0.03
		eye.height = 0.06
		_add_part(root, eye, red_eye, Vector3(x, 0.87, 0.15))

	# 2. Billowing Robe Body & Layered Mantle
	var body := CylinderMesh.new()
	body.top_radius = 0.22
	body.bottom_radius = 0.36
	body.height = 0.62
	_add_part(root, body, black_cloth, Vector3(0, 0.42, 0))

	# 3. Massive Soul Scythe
	var pole := CylinderMesh.new()
	pole.top_radius = 0.025
	pole.bottom_radius = 0.025
	pole.height = 1.65
	_add_part(root, pole, wood_haft, Vector3(0.48, 0.72, 0.1), Vector3(0, 0, -12))

	var blade := PrismMesh.new()
	blade.size = Vector3(0.04, 0.65, 0.24)
	_add_part(root, blade, scythe_blade, Vector3(0.35, 1.45, 0.15), Vector3(0, 0, 75))

	# Skeletal Gauntlets on Counter
	for x in [-0.26, 0.26]:
		var sleeve := CylinderMesh.new()
		sleeve.top_radius = 0.07
		sleeve.bottom_radius = 0.1
		sleeve.height = 0.4
		_add_part(root, sleeve, black_cloth, Vector3(x, 0.3, 0.14), Vector3(45, -sign(x) * 15, 0))

		var claw_hand := BoxMesh.new()
		claw_hand.size = Vector3(0.08, 0.035, 0.1)
		_add_part(root, claw_hand, skull_bone, Vector3(x, 0.05, 0.28))

func _build_midnight_smuggler(root: Node3D) -> void:
	var hat_mat = _create_mat(Color(0.12, 0.1, 0.14), 0.7, 0.0, Color.BLACK, 0.0, 1.0, true)
	var mask_mat = _create_mat(Color(0.18, 0.16, 0.2), 0.8)
	var coat_mat = _create_mat(Color(0.28, 0.18, 0.12), 0.7, 0.0, Color.BLACK, 0.0, 1.0, true)
	var brass_mat = _create_mat(Color(0.85, 0.72, 0.3), 0.3, 0.8)
	var amber_eye = _create_mat(Color(1.0, 0.75, 0.2), 0.1, 0.0, Color(1.0, 0.75, 0.2), 3.0)
	var pipe_ember = _create_mat(Color(1.0, 0.3, 0.1), 0.1, 0.0, Color(1.0, 0.3, 0.1), 4.0)

	# 1. Wide-Brimmed Slouch Hat
	var brim := CylinderMesh.new()
	brim.top_radius = 0.38
	brim.bottom_radius = 0.38
	brim.height = 0.03
	_add_part(root, brim, hat_mat, Vector3(0, 0.97, -0.02), Vector3(8, -10, 5))

	var crown := CylinderMesh.new()
	crown.top_radius = 0.18
	crown.bottom_radius = 0.21
	crown.height = 0.18
	_add_part(root, crown, hat_mat, Vector3(0, 1.06, -0.02), Vector3(8, -10, 5))

	# 2. Masked Face & Amber Eyes
	var head := SphereMesh.new()
	head.radius = 0.16
	head.height = 0.28
	_add_part(root, head, mask_mat, Vector3(0, 0.85, 0))

	for x in [-0.055, 0.055]:
		var eye := SphereMesh.new()
		eye.radius = 0.028
		eye.height = 0.06
		_add_part(root, eye, amber_eye, Vector3(x, 0.86, 0.15))

	# Bandit Mask / Scarf
	var mask := BoxMesh.new()
	mask.size = Vector3(0.2, 0.14, 0.1)
	_add_part(root, mask, mask_mat, Vector3(0, 0.74, 0.12))

	# Smoking Briar Pipe
	var pipe_stem := CylinderMesh.new()
	pipe_stem.top_radius = 0.01
	pipe_stem.bottom_radius = 0.01
	pipe_stem.height = 0.16
	_add_part(root, pipe_stem, coat_mat, Vector3(0.07, 0.72, 0.2), Vector3(30, 25, 0))

	var ember := SphereMesh.new()
	ember.radius = 0.02
	ember.height = 0.035
	_add_part(root, ember, pipe_ember, Vector3(0.12, 0.78, 0.25))

	# 3. Duster Coat & Bandolier
	var coat := BoxMesh.new()
	coat.size = Vector3(0.44, 0.62, 0.28)
	_add_part(root, coat, coat_mat, Vector3(0, 0.44, 0))

	var strap := BoxMesh.new()
	strap.size = Vector3(0.06, 0.42, 0.04)
	_add_part(root, strap, hat_mat, Vector3(0, 0.44, 0.14), Vector3(0, 0, -35))

	# Brass Curio Vials on Bandolier
	for i in range(3):
		var vial := CylinderMesh.new()
		vial.top_radius = 0.016
		vial.bottom_radius = 0.016
		vial.height = 0.07
		_add_part(root, vial, brass_mat, Vector3(-0.06 + (i * 0.06), 0.48 - (i * 0.07), 0.16))

	# Gloves on Counter
	for x in [-0.23, 0.23]:
		var arm := CylinderMesh.new()
		arm.top_radius = 0.045
		arm.bottom_radius = 0.04
		arm.height = 0.4
		_add_part(root, arm, coat_mat, Vector3(x, 0.3, 0.14), Vector3(45, -sign(x) * 14, 0))

		var glove := BoxMesh.new()
		glove.size = Vector3(0.075, 0.035, 0.09)
		_add_part(root, glove, hat_mat, Vector3(x, 0.05, 0.28))

func _build_ghoul_scavenger(root: Node3D) -> void:
	var skin_mat = _create_mat(Color(0.36, 0.46, 0.38), 0.65, 0.0, Color.BLACK, 0.0, 1.0, true)
	var wrap_mat = _create_mat(Color(0.55, 0.52, 0.44), 0.85, 0.0, Color.BLACK, 0.0, 1.0, true)
	var amber_eye = _create_mat(Color(1.0, 0.72, 0.1), 0.1, 0.0, Color(1.0, 0.72, 0.1), 3.8)
	var bone_claw = _create_mat(Color(0.85, 0.8, 0.68), 0.45, 0.1, Color.BLACK, 0.0, 1.0, true)
	var dark_socket = _create_mat(Color(0.08, 0.07, 0.09), 0.9)
	var iron_mat = _create_mat(Color(0.26, 0.25, 0.28), 0.45, 0.85, Color.BLACK, 0.0, 1.0, true)

	# 1. Hunched Feral Lupine Head & Snout
	var cranium := SphereMesh.new()
	cranium.radius = 0.15
	cranium.height = 0.24
	_add_part(root, cranium, skin_mat, Vector3(0, 0.82, -0.02), Vector3(20, 0, 0))

	# Elongated Feral Snout
	var snout := CylinderMesh.new()
	snout.top_radius = 0.065
	snout.bottom_radius = 0.09
	snout.height = 0.16
	_add_part(root, snout, skin_mat, Vector3(0, 0.75, 0.15), Vector3(70, 0, 0))

	# Sunken Eye Sockets & Glowing Amber Eyes
	for x in [-0.065, 0.065]:
		var socket := SphereMesh.new()
		socket.radius = 0.038
		socket.height = 0.04
		_add_part(root, socket, dark_socket, Vector3(x, 0.81, 0.1))

		var eye := SphereMesh.new()
		eye.radius = 0.02
		eye.height = 0.03
		_add_part(root, eye, amber_eye, Vector3(x, 0.81, 0.125))

		# Heavy Feral Brow Ridge
		var brow := BoxMesh.new()
		brow.size = Vector3(0.065, 0.02, 0.04)
		_add_part(root, brow, skin_mat, Vector3(x, 0.835, 0.12), Vector3(15, 0, -sign(x) * 15))

	# Jagged Needle Fangs (Upper & Lower)
	for x in [-0.045, -0.015, 0.015, 0.045]:
		var upper_fang := PrismMesh.new()
		upper_fang.size = Vector3(0.015, 0.04, 0.015)
		_add_part(root, upper_fang, bone_claw, Vector3(x, 0.71, 0.22), Vector3(180, 0, 0))

	for x in [-0.035, 0.0, 0.035]:
		var lower_fang := PrismMesh.new()
		lower_fang.size = Vector3(0.014, 0.035, 0.014)
		_add_part(root, lower_fang, bone_claw, Vector3(x, 0.69, 0.2), Vector3(0, 0, 0))

	# Tattered Feral Bat Ears
	for x in [-0.15, 0.15]:
		var ear := PrismMesh.new()
		ear.size = Vector3(0.05, 0.15, 0.025)
		_add_part(root, ear, skin_mat, Vector3(x, 0.88, -0.04), Vector3(20, -sign(x) * 20, -sign(x) * 45))

	# 2. Iron Slave Collar & Broken Severed Chain
	var collar := TorusMesh.new()
	collar.inner_radius = 0.09
	collar.outer_radius = 0.12
	_add_part(root, collar, iron_mat, Vector3(0, 0.64, 0.04), Vector3(30, 0, 0))

	for i in range(3):
		var link := TorusMesh.new()
		link.inner_radius = 0.016
		link.outer_radius = 0.026
		_add_part(root, link, iron_mat, Vector3(0, 0.58 - (i * 0.04), 0.14 + (i * 0.02)), Vector3(0, (i % 2) * 90, 0))

	# 3. Hunched Ribcage, Spinal Vertebrae Spikes & Burial Shrouds
	var torso := BoxMesh.new()
	torso.size = Vector3(0.38, 0.52, 0.28)
	_add_part(root, torso, skin_mat, Vector3(0, 0.42, 0.02), Vector3(18, 0, 0))

	# Exposed Emaciated Rib Ridges
	for y in [0.48, 0.42, 0.36, 0.30]:
		for x in [-0.1, 0.1]:
			var rib := CylinderMesh.new()
			rib.top_radius = 0.012
			rib.bottom_radius = 0.012
			rib.height = 0.14
			_add_part(root, rib, bone_claw, Vector3(x, y, 0.16), Vector3(0, 0, sign(x) * 75))

	# Protruding Spinal Vertebrae Spikes
	for i in range(5):
		var spike := PrismMesh.new()
		spike.size = Vector3(0.035, 0.09, 0.05)
		_add_part(root, spike, bone_claw, Vector3(0, 0.62 - (i * 0.08), -0.14 - (i * 0.03)), Vector3(-25, 0, 0))

	# Tattered Burial Wraps Crisscrossing Torso
	var wrap_diag1 := BoxMesh.new()
	wrap_diag1.size = Vector3(0.42, 0.08, 0.3)
	_add_part(root, wrap_diag1, wrap_mat, Vector3(0, 0.44, 0.02), Vector3(18, 0, 25))

	var wrap_diag2 := BoxMesh.new()
	wrap_diag2.size = Vector3(0.42, 0.08, 0.3)
	_add_part(root, wrap_diag2, wrap_mat, Vector3(0, 0.38, 0.02), Vector3(18, 0, -25))

	# Rusted Spiked Pauldron on Left Shoulder
	var pauldron := CylinderMesh.new()
	pauldron.top_radius = 0.09
	pauldron.bottom_radius = 0.11
	pauldron.height = 0.12
	_add_part(root, pauldron, iron_mat, Vector3(-0.25, 0.58, 0.05), Vector3(15, 0, 30))

	var p_spike := PrismMesh.new()
	p_spike.size = Vector3(0.035, 0.1, 0.035)
	_add_part(root, p_spike, iron_mat, Vector3(-0.31, 0.65, 0.05), Vector3(0, 0, 45))

	# 4. Sinewy Forearms & Curved Obsidian Talons Gripping Counter
	for x in [-0.24, 0.24]:
		var upper_arm := CylinderMesh.new()
		upper_arm.top_radius = 0.055
		upper_arm.bottom_radius = 0.045
		upper_arm.height = 0.3
		_add_part(root, upper_arm, skin_mat, Vector3(x * 1.05, 0.44, 0.1), Vector3(30, -sign(x) * 12, 0))

		var forearm := CylinderMesh.new()
		forearm.top_radius = 0.045
		forearm.bottom_radius = 0.038
		forearm.height = 0.32
		_add_part(root, forearm, skin_mat, Vector3(x * 0.95, 0.22, 0.26), Vector3(60, -sign(x) * 15, 0))

		# Claw Hand on Counter
		var palm := BoxMesh.new()
		palm.size = Vector3(0.09, 0.03, 0.08)
		_add_part(root, palm, skin_mat, Vector3(x * 0.85, 0.06, 0.4), Vector3(0, -sign(x) * 15, 0))

		# 4 Curved Obsidian Digging Talons Dug into Counter
		for c in [-0.03, -0.01, 0.01, 0.03]:
			var talon := PrismMesh.new()
			talon.size = Vector3(0.015, 0.07, 0.02)
			_add_part(root, talon, dark_socket, Vector3(x * 0.85 + c, 0.05, 0.45), Vector3(90, 0, 0))

	# Gnawed Mammoth Bone Prop on Counter
	var gnawed_bone := CylinderMesh.new()
	gnawed_bone.top_radius = 0.025
	gnawed_bone.bottom_radius = 0.025
	gnawed_bone.height = 0.28
	_add_part(root, gnawed_bone, bone_claw, Vector3(0.28, 0.06, 0.38), Vector3(0, 35, 90))

	for b_end in [-0.14, 0.14]:
		var condyle := SphereMesh.new()
		condyle.radius = 0.04
		condyle.height = 0.05
		_add_part(root, condyle, bone_claw, Vector3(0.28 + (cos(deg_to_rad(35)) * b_end), 0.06, 0.38 + (sin(deg_to_rad(35)) * b_end)))

func _build_necro_apprentice(root: Node3D) -> void:
	var robe_mat = _create_mat(Color(0.14, 0.08, 0.22), 0.75, 0.0, Color.BLACK, 0.0, 1.0, true)
	var silver_mat = _create_mat(Color(0.85, 0.88, 0.95), 0.25, 0.85)
	var soul_cyan = _create_mat(Color(0.1, 0.95, 0.92), 0.1, 0.0, Color(0.1, 0.95, 0.92), 3.8)
	var shadow_face_mat = _create_mat(Color(0.02, 0.02, 0.04), 0.95)
	var bone_mask_mat = _create_mat(Color(0.82, 0.78, 0.7), 0.55, 0.0, Color.BLACK, 0.0, 1.0, true)
	var glove_mat = _create_mat(Color(0.1, 0.08, 0.12), 0.8)

	# 1. Back and Tall Conical Peak of Cowl Hood
	var hood_back := SphereMesh.new()
	hood_back.radius = 0.21
	hood_back.height = 0.36
	_add_part(root, hood_back, robe_mat, Vector3(0, 0.86, -0.06))

	var hood_peak := PrismMesh.new()
	hood_peak.size = Vector3(0.15, 0.38, 0.16)
	_add_part(root, hood_peak, robe_mat, Vector3(0, 1.16, -0.14), Vector3(-35, 0, 0))

	# 2. Draped Cowl Folds Framing Face (Angular Gothic Hood)
	for x in [-0.13, 0.13]:
		var cowl_fold := BoxMesh.new()
		cowl_fold.size = Vector3(0.035, 0.3, 0.12)
		_add_part(root, cowl_fold, robe_mat, Vector3(x, 0.84, 0.06), Vector3(0, 0, -sign(x) * 10))

	var brow_overhang := BoxMesh.new()
	brow_overhang.size = Vector3(0.24, 0.045, 0.12)
	_add_part(root, brow_overhang, robe_mat, Vector3(0, 0.97, 0.08), Vector3(12, 0, 0))

	# Silver Crescent Moon Brow Rune
	var crescent := TorusMesh.new()
	crescent.inner_radius = 0.016
	crescent.outer_radius = 0.032
	_add_part(root, crescent, silver_mat, Vector3(0, 1.02, 0.12), Vector3(90, 0, 0))

	# 3. Shadow Void Face Cavity
	var shadow_face := SphereMesh.new()
	shadow_face.radius = 0.14
	shadow_face.height = 0.22
	_add_part(root, shadow_face, shadow_face_mat, Vector3(0, 0.84, 0.02))

	# Carved Bone Half-Mask over Lower Face / Jaw
	var mask := BoxMesh.new()
	mask.size = Vector3(0.17, 0.1, 0.12)
	_add_part(root, mask, bone_mask_mat, Vector3(0, 0.74, 0.11))

	# Nasal Cavity on Bone Mask
	var nose := PrismMesh.new()
	nose.size = Vector3(0.03, 0.04, 0.03)
	_add_part(root, nose, shadow_face_mat, Vector3(0, 0.76, 0.175), Vector3(180, 0, 0))

	# Piercing Cyan Soul Eyes (Burning between cowl overhang and bone mask)
	for x in [-0.055, 0.055]:
		var eye := SphereMesh.new()
		eye.radius = 0.028
		eye.height = 0.055
		_add_part(root, eye, soul_cyan, Vector3(x, 0.86, 0.13))

	# 4. Slender Wizard Torso & Rune Stole
	var torso := BoxMesh.new()
	torso.size = Vector3(0.38, 0.62, 0.26)
	_add_part(root, torso, robe_mat, Vector3(0, 0.44, 0))

	var stole := BoxMesh.new()
	stole.size = Vector3(0.08, 0.58, 0.04)
	_add_part(root, stole, silver_mat, Vector3(0, 0.44, 0.14))

	var skull_brooch := SphereMesh.new()
	skull_brooch.radius = 0.032
	skull_brooch.height = 0.045
	_add_part(root, skull_brooch, bone_mask_mat, Vector3(0, 0.68, 0.16))

	# 5. Draped Sleeves & Gloved Skeletal Hands Resting on Counter
	for x in [-0.23, 0.23]:
		var sleeve := CylinderMesh.new()
		sleeve.top_radius = 0.055
		sleeve.bottom_radius = 0.065
		sleeve.height = 0.4
		_add_part(root, sleeve, robe_mat, Vector3(x, 0.32, 0.12), Vector3(45, -sign(x) * 14, 0))

		var cuff_band := TorusMesh.new()
		cuff_band.inner_radius = 0.055
		cuff_band.outer_radius = 0.068
		_add_part(root, cuff_band, silver_mat, Vector3(x, 0.18, 0.24), Vector3(45, -sign(x) * 14, 0))

		# Gloved Palm
		var palm := BoxMesh.new()
		palm.size = Vector3(0.065, 0.025, 0.075)
		_add_part(root, palm, glove_mat, Vector3(x, 0.06, 0.3))

		# Articulated Pale Bone Fingers gripping counter
		for f in range(4):
			var finger := BoxMesh.new()
			finger.size = Vector3(0.012, 0.012, 0.045)
			_add_part(root, finger, bone_mask_mat, Vector3(x - 0.022 + (f * 0.015), 0.05, 0.35))

	# 6. Orbiting Luminous Spirit Wisp
	var wisp := SphereMesh.new()
	wisp.radius = 0.045
	wisp.height = 0.09
	_add_part(root, wisp, soul_cyan, Vector3(-0.32, 0.76, 0.12))

func _build_generic_cultist(root: Node3D) -> void:
	var dark_mat = _create_mat(Color(0.22, 0.06, 0.12), 0.75, 0.0, Color.BLACK, 0.0, 1.0, true)
	var gold_mat = _create_mat(Color(0.88, 0.75, 0.3), 0.3, 0.85, Color.BLACK, 0.0, 1.0, true)
	var eye_mat = _create_mat(Color(1.0, 0.45, 0.1), 0.1, 0.0, Color(1.0, 0.45, 0.1), 3.8)
	var void_mat = _create_mat(Color(0.04, 0.03, 0.05), 0.95)
	var bone_mat = _create_mat(Color(0.82, 0.78, 0.7), 0.55, 0.0, Color.BLACK, 0.0, 1.0, true)
	var horn_mat = _create_mat(Color(0.12, 0.1, 0.14), 0.4, 0.2, Color.BLACK, 0.0, 1.0, true)
	var wrap_mat = _create_mat(Color(0.15, 0.12, 0.16), 0.8)

	# 1. Ceremonial Cowl Hood
	var hood_back := SphereMesh.new()
	hood_back.radius = 0.18
	hood_back.height = 0.28
	_add_part(root, hood_back, dark_mat, Vector3(0, 0.88, -0.06))

	var hood_overhang := BoxMesh.new()
	hood_overhang.size = Vector3(0.26, 0.05, 0.14)
	_add_part(root, hood_overhang, dark_mat, Vector3(0, 0.98, 0.07), Vector3(15, 0, 0))

	# 2. Carved Horned Ram / Goat Skull Mask
	var goat_skull := CylinderMesh.new()
	goat_skull.top_radius = 0.11
	goat_skull.bottom_radius = 0.045
	goat_skull.height = 0.22
	_add_part(root, goat_skull, bone_mat, Vector3(0, 0.82, 0.08), Vector3(-12, 0, 0))

	# Curling Obsidian Horns
	for x in [-0.11, 0.11]:
		var horn_base := CylinderMesh.new()
		horn_base.top_radius = 0.035
		horn_base.bottom_radius = 0.045
		horn_base.height = 0.18
		_add_part(root, horn_base, horn_mat, Vector3(x, 0.96, 0.02), Vector3(-25, 0, -sign(x) * 45))

		var horn_tip := PrismMesh.new()
		horn_tip.size = Vector3(0.035, 0.14, 0.035)
		_add_part(root, horn_tip, horn_mat, Vector3(x * 1.45, 1.05, -0.06), Vector3(-55, 0, -sign(x) * 35))

	# Eye Sockets & Burning Amber Occult Embers
	for x in [-0.045, 0.045]:
		var socket := SphereMesh.new()
		socket.radius = 0.028
		socket.height = 0.035
		_add_part(root, socket, void_mat, Vector3(x, 0.84, 0.125))

		var ember := SphereMesh.new()
		ember.radius = 0.018
		ember.height = 0.025
		_add_part(root, ember, eye_mat, Vector3(x, 0.84, 0.14))

	# Nasal Cavity on Skull Mask
	var nasal := PrismMesh.new()
	nasal.size = Vector3(0.025, 0.05, 0.02)
	_add_part(root, nasal, void_mat, Vector3(0, 0.77, 0.155), Vector3(180, 0, 0))

	# 3. Cultist Torso, Gold Sigils & Occult Medallion
	var torso := BoxMesh.new()
	torso.size = Vector3(0.4, 0.58, 0.26)
	_add_part(root, torso, dark_mat, Vector3(0, 0.44, 0))

	# Gold Brocade Collar & Trim
	var brocade := BoxMesh.new()
	brocade.size = Vector3(0.08, 0.54, 0.03)
	_add_part(root, brocade, gold_mat, Vector3(0, 0.44, 0.135))

	# Heavy Bronze Pentagram Medallion
	var medal := TorusMesh.new()
	medal.inner_radius = 0.042
	medal.outer_radius = 0.062
	_add_part(root, medal, gold_mat, Vector3(0, 0.62, 0.15), Vector3(90, 0, 0))

	var medal_eye := SphereMesh.new()
	medal_eye.radius = 0.022
	medal_eye.height = 0.025
	_add_part(root, medal_eye, eye_mat, Vector3(0, 0.62, 0.155))

	# 4. Robed Sleeves & Wrapped Hands on Counter
	for x in [-0.24, 0.24]:
		var shoulder := SphereMesh.new()
		shoulder.radius = 0.08
		shoulder.height = 0.12
		_add_part(root, shoulder, dark_mat, Vector3(x, 0.62, 0.02))

		var sleeve := CylinderMesh.new()
		sleeve.top_radius = 0.06
		sleeve.bottom_radius = 0.075
		sleeve.height = 0.38
		_add_part(root, sleeve, dark_mat, Vector3(x, 0.35, 0.14), Vector3(48, -sign(x) * 12, 0))

		var cuff_trim := TorusMesh.new()
		cuff_trim.inner_radius = 0.06
		cuff_trim.outer_radius = 0.076
		_add_part(root, cuff_trim, gold_mat, Vector3(x, 0.2, 0.26), Vector3(48, -sign(x) * 12, 0))

		# Wrapped Palm on Counter
		var hand := BoxMesh.new()
		hand.size = Vector3(0.07, 0.03, 0.08)
		_add_part(root, hand, wrap_mat, Vector3(x * 0.88, 0.06, 0.34))

		# Carved Runes on Hands
		var rune := SphereMesh.new()
		rune.radius = 0.015
		rune.height = 0.015
		_add_part(root, rune, eye_mat, Vector3(x * 0.88, 0.078, 0.34))

# -----------------------------------------------------------------------------
# 2. 3D ITEMS (Curiosities)
# -----------------------------------------------------------------------------

func _build_item_model(root: Node3D, model_id: String) -> void:
	if model_id.contains("scroll"):
		_build_scroll_model(root)
	elif model_id.contains("tarot"):
		_build_tarot_model(root)
	elif model_id.contains("dagger") or model_id.contains("sword"):
		_build_dagger_model(root)
	elif model_id.contains("sickle") or model_id.contains("plowshare") or model_id.contains("scythe"):
		_build_sickle_model(root)
	elif model_id.contains("goblet") or model_id.contains("skull"):
		_build_skull_goblet_model(root)
	elif model_id.contains("book") or model_id.contains("grimoire"):
		_build_grimoire_model(root)
	elif model_id.contains("hourglass"):
		_build_hourglass_model(root)
	elif model_id.contains("ring") or model_id.contains("brooch") or model_id.contains("locket"):
		_build_jewelry_model(root, model_id)
	elif model_id.contains("coin"):
		_build_coin_model(root)
	elif model_id.contains("claw"):
		_build_claw_curio_model(root)
	elif model_id.contains("bone"):
		_build_bone_relic_model(root)
	elif model_id.contains("lantern"):
		_build_lantern_model(root)
	elif model_id.contains("censer"):
		_build_censer_model(root)
	elif model_id.contains("vial") or model_id.contains("bottle") or model_id.contains("jar") or model_id.contains("phial"):
		_build_potion_vial_model(root)
	elif model_id.contains("helm") or model_id.contains("mask"):
		_build_helmet_model(root)
	elif model_id.contains("keys"):
		_build_keys_model(root)
	elif model_id.contains("music_box"):
		_build_music_box_model(root)
	elif model_id.contains("poppet"):
		_build_poppet_model(root)
	elif model_id.contains("compass"):
		_build_compass_model(root)
	elif model_id.contains("crow") or model_id.contains("raven"):
		_build_crow_model(root)
	elif model_id.contains("shell") or model_id.contains("conch"):
		_build_shell_model(root)
	elif model_id.contains("spindle"):
		_build_spindle_model(root)
	elif model_id.contains("phylactery"):
		_build_phylactery_model(root)
	else:
		_build_relic_curio_model(root)

func _build_scroll_model(root: Node3D) -> void:
	var parchment = _create_mat(Color(0.88, 0.82, 0.68), 0.75, 0.0, Color.BLACK, 0.0, 1.0, true)
	var ivory = _create_mat(Color(0.92, 0.9, 0.82), 0.4, 0.1)
	var gold = _create_mat(Color(0.88, 0.72, 0.28), 0.3, 0.85)
	var seal_red = _create_mat(Color(0.85, 0.12, 0.18), 0.35, 0.1, Color(0.85, 0.12, 0.18), 1.2)

	# Main Rolled Parchment Cylinder
	var roll := CylinderMesh.new()
	roll.top_radius = 0.08
	roll.bottom_radius = 0.08
	roll.height = 0.44
	_add_part(root, roll, parchment, Vector3(0, 0, 0), Vector3(0, 0, 90))

	# Inner rolled layers
	var inner := CylinderMesh.new()
	inner.top_radius = 0.083
	inner.bottom_radius = 0.083
	inner.height = 0.42
	_add_part(root, inner, parchment, Vector3(0, 0.005, 0), Vector3(0, 0, 90))

	# Ivory Roller Rods
	var rod := CylinderMesh.new()
	rod.top_radius = 0.022
	rod.bottom_radius = 0.022
	rod.height = 0.58
	_add_part(root, rod, ivory, Vector3(0, 0, 0), Vector3(0, 0, 90))

	# Turned Ivory Knobs with Gold Caps at rod ends
	for x in [-0.3, 0.3]:
		var knob := SphereMesh.new()
		knob.radius = 0.045
		knob.height = 0.08
		_add_part(root, knob, ivory, Vector3(x, 0, 0))

		var cap := CylinderMesh.new()
		cap.top_radius = 0.025
		cap.bottom_radius = 0.028
		cap.height = 0.02
		_add_part(root, cap, gold, Vector3(x + (sign(x) * 0.035), 0, 0), Vector3(0, 0, 90))

	# Crimson Silk Ribbon & Wax Skull Seal
	var ribbon := CylinderMesh.new()
	ribbon.top_radius = 0.085
	ribbon.bottom_radius = 0.085
	ribbon.height = 0.06
	_add_part(root, ribbon, gold, Vector3(0, 0, 0), Vector3(0, 0, 90))

	var seal := CylinderMesh.new()
	seal.top_radius = 0.042
	seal.bottom_radius = 0.042
	seal.height = 0.025
	_add_part(root, seal, seal_red, Vector3(0, 0, 0.088), Vector3(90, 0, 0))

	var skull_stamp := SphereMesh.new()
	skull_stamp.radius = 0.02
	skull_stamp.height = 0.025
	_add_part(root, skull_stamp, seal_red, Vector3(0, 0, 0.098))

func _build_tarot_model(root: Node3D) -> void:
	var wood_box = _create_mat(Color(0.18, 0.1, 0.08), 0.55, 0.0, Color.BLACK, 0.0, 1.0, true)
	var card_black = _create_mat(Color(0.08, 0.06, 0.12), 0.6)
	var gold_leaf = _create_mat(Color(0.9, 0.78, 0.32), 0.25, 0.85)
	var demon_eye = _create_mat(Color(0.95, 0.15, 0.22), 0.1, 0.0, Color(0.95, 0.15, 0.22), 2.8)
	var ruby_velvet = _create_mat(Color(0.42, 0.08, 0.14), 0.85)

	# 1. Carved Wooden Casket Base
	var casket := BoxMesh.new()
	casket.size = Vector3(0.28, 0.09, 0.42)
	_add_part(root, casket, wood_box, Vector3(0, -0.01, 0))

	var lining := BoxMesh.new()
	lining.size = Vector3(0.25, 0.02, 0.39)
	_add_part(root, lining, ruby_velvet, Vector3(0, 0.038, 0))

	# 4 Ornate Brass Corner Clasps
	for x in [-0.135, 0.135]:
		for z in [-0.205, 0.205]:
			var corner := BoxMesh.new()
			corner.size = Vector3(0.035, 0.095, 0.035)
			_add_part(root, corner, gold_leaf, Vector3(x, -0.01, z))

	# 2. Stack of Gilded Cards Inside
	var deck := BoxMesh.new()
	deck.size = Vector3(0.22, 0.07, 0.34)
	_add_part(root, deck, card_black, Vector3(0, 0.05, 0))

	var gilded_rim := BoxMesh.new()
	gilded_rim.size = Vector3(0.224, 0.065, 0.344)
	_add_part(root, gilded_rim, gold_leaf, Vector3(0, 0.05, 0))

	# 3. Top Card Displayed Upright Angled (Dramatic Showcase)
	var top_card := BoxMesh.new()
	top_card.size = Vector3(0.21, 0.008, 0.33)
	_add_part(root, top_card, card_black, Vector3(0, 0.14, 0.04), Vector3(32, 0, 0))

	var card_border := BoxMesh.new()
	card_border.size = Vector3(0.19, 0.01, 0.31)
	_add_part(root, card_border, gold_leaf, Vector3(0, 0.142, 0.04), Vector3(32, 0, 0))

	# Glowing Demonic Pentagram Sigil on face of card
	var sigil := SphereMesh.new()
	sigil.radius = 0.045
	sigil.height = 0.015
	_add_part(root, sigil, demon_eye, Vector3(0, 0.155, 0.038), Vector3(32, 0, 0))

func _build_dagger_model(root: Node3D) -> void:
	var damascus_steel = _create_mat(Color(0.22, 0.24, 0.28), 0.25, 0.92, Color.BLACK, 0.0, 1.0, true)
	var rune_cyan = _create_mat(Color(0.15, 0.92, 1.0), 0.1, 0.0, Color(0.15, 0.92, 1.0), 2.6)
	var gold_crossguard = _create_mat(Color(0.85, 0.7, 0.28), 0.3, 0.85)
	var leather_grip = _create_mat(Color(0.25, 0.15, 0.1), 0.75)
	var blood_ruby = _create_mat(Color(0.95, 0.1, 0.2), 0.1, 0.3, Color(0.95, 0.1, 0.2), 3.0)

	# 1. Double-Edged Blade with Central Fuller
	var blade := PrismMesh.new()
	blade.size = Vector3(0.065, 0.44, 0.018)
	_add_part(root, blade, damascus_steel, Vector3(0, 0.24, 0))

	# Glowing Runic Fuller Channel
	var fuller := BoxMesh.new()
	fuller.size = Vector3(0.015, 0.34, 0.022)
	_add_part(root, fuller, rune_cyan, Vector3(0, 0.2, 0))

	# 2. Bat-Wing Ornate Gold Crossguard
	var guard_center := SphereMesh.new()
	guard_center.radius = 0.035
	guard_center.height = 0.05
	_add_part(root, guard_center, gold_crossguard, Vector3(0, 0.02, 0))

	for x in [-0.09, 0.09]:
		var wing := PrismMesh.new()
		wing.size = Vector3(0.04, 0.14, 0.025)
		_add_part(root, wing, gold_crossguard, Vector3(x, 0.03, 0), Vector3(0, 0, -sign(x) * 75))

	# 3. Braided Leather & Wire Grip
	var grip := CylinderMesh.new()
	grip.top_radius = 0.024
	grip.bottom_radius = 0.026
	grip.height = 0.16
	_add_part(root, grip, leather_grip, Vector3(0, -0.075, 0))

	for i in range(3):
		var wire := TorusMesh.new()
		wire.inner_radius = 0.025
		wire.outer_radius = 0.029
		_add_part(root, wire, gold_crossguard, Vector3(0, -0.04 - (i * 0.04), 0), Vector3(90, 0, 0))

	# 4. Claw Pommel with Glowing Blood Ruby
	var pommel_claw := CylinderMesh.new()
	pommel_claw.top_radius = 0.035
	pommel_claw.bottom_radius = 0.02
	pommel_claw.height = 0.04
	_add_part(root, pommel_claw, gold_crossguard, Vector3(0, -0.17, 0))

	var gem := SphereMesh.new()
	gem.radius = 0.032
	gem.height = 0.05
	_add_part(root, gem, blood_ruby, Vector3(0, -0.19, 0))

func _build_skull_goblet_model(root: Node3D) -> void:
	var dark_silver = _create_mat(Color(0.72, 0.75, 0.8), 0.25, 0.85, Color.BLACK, 0.0, 1.0, true)
	var gold_trim = _create_mat(Color(0.88, 0.74, 0.3), 0.3, 0.85)
	var bone_white = _create_mat(Color(0.85, 0.82, 0.74), 0.55, 0.0, Color.BLACK, 0.0, 1.0, true)
	var necro_wine = _create_mat(Color(0.55, 0.1, 0.75), 0.1, 0.0, Color(0.65, 0.15, 0.85), 2.4)
	var ruby_stud = _create_mat(Color(0.9, 0.1, 0.2), 0.1, 0.2, Color(0.9, 0.1, 0.2), 2.2)

	# 1. Stepped Hexagonal Silver Base
	var base := CylinderMesh.new()
	base.top_radius = 0.12
	base.bottom_radius = 0.14
	base.height = 0.035
	_add_part(root, base, dark_silver, Vector3(0, -0.16, 0))

	var base_trim := TorusMesh.new()
	base_trim.inner_radius = 0.12
	base_trim.outer_radius = 0.135
	_add_part(root, base_trim, gold_trim, Vector3(0, -0.15, 0))

	# 2. Baroque Baluster Stem with Knop
	var stem := CylinderMesh.new()
	stem.top_radius = 0.028
	stem.bottom_radius = 0.032
	stem.height = 0.16
	_add_part(root, stem, dark_silver, Vector3(0, -0.06, 0))

	var knop := SphereMesh.new()
	knop.radius = 0.045
	knop.height = 0.05
	_add_part(root, knop, gold_trim, Vector3(0, -0.06, 0))

	# 3. Carved Cranium Chalice Bowl
	var skull_cup := SphereMesh.new()
	skull_cup.radius = 0.13
	skull_cup.height = 0.2
	_add_part(root, skull_cup, bone_white, Vector3(0, 0.08, 0))

	# Hollow eye sockets on front of goblet
	for x in [-0.05, 0.05]:
		var socket := SphereMesh.new()
		socket.radius = 0.03
		socket.height = 0.03
		_add_part(root, socket, ruby_stud, Vector3(x, 0.07, 0.11))

	# Gilded Chalice Lip / Rim
	var rim := TorusMesh.new()
	rim.inner_radius = 0.11
	rim.outer_radius = 0.13
	_add_part(root, rim, gold_trim, Vector3(0, 0.17, 0))

	# Glowing Swirling Necro Wine surface
	var wine := CylinderMesh.new()
	wine.top_radius = 0.11
	wine.bottom_radius = 0.11
	wine.height = 0.02
	_add_part(root, wine, necro_wine, Vector3(0, 0.15, 0))

func _build_grimoire_model(root: Node3D) -> void:
	var dragon_leather = _create_mat(Color(0.22, 0.08, 0.1), 0.6, 0.0, Color.BLACK, 0.0, 1.0, true)
	var parchment_pages = _create_mat(Color(0.88, 0.82, 0.68), 0.8)
	var gilded_edge = _create_mat(Color(0.85, 0.72, 0.28), 0.3, 0.85)
	var bronze_clasp = _create_mat(Color(0.75, 0.58, 0.25), 0.35, 0.8)
	var dragon_eye = _create_mat(Color(1.0, 0.85, 0.15), 0.1, 0.0, Color(1.0, 0.85, 0.15), 3.2)
	var slit_pupil = _create_mat(Color(0.04, 0.02, 0.04), 0.9)

	# 1. Heavy Leather-Bound Cover
	var cover := BoxMesh.new()
	cover.size = Vector3(0.32, 0.44, 0.11)
	_add_part(root, cover, dragon_leather, Vector3(0, 0, 0))

	# 4 Raised Spinal Bands on Left Edge
	for i in range(4):
		var rib := CylinderMesh.new()
		rib.top_radius = 0.012
		rib.bottom_radius = 0.012
		rib.height = 0.115
		_add_part(root, rib, dragon_leather, Vector3(-0.16, 0.15 - (i * 0.1), 0), Vector3(90, 0, 0))

	# 2. Gilded Edge Page Block
	var page_block := BoxMesh.new()
	page_block.size = Vector3(0.29, 0.41, 0.09)
	_add_part(root, page_block, gilded_edge, Vector3(0.012, 0, 0))

	# 3. Four Heavy Bronze Corner Clasps
	for x in [-0.14, 0.14]:
		for y in [-0.19, 0.19]:
			var corner := BoxMesh.new()
			corner.size = Vector3(0.065, 0.065, 0.12)
			_add_part(root, corner, bronze_clasp, Vector3(x, y, 0))

	# Bronze Latch Buckle on Front Edge
	var latch := BoxMesh.new()
	latch.size = Vector3(0.05, 0.08, 0.125)
	_add_part(root, latch, bronze_clasp, Vector3(0.15, 0, 0))

	# 4. Glowing Dragon Eye Cabochon Setting on Front Cover
	var eye_socket := TorusMesh.new()
	eye_socket.inner_radius = 0.045
	eye_socket.outer_radius = 0.065
	_add_part(root, eye_socket, bronze_clasp, Vector3(0, 0, 0.058))

	var eyeball := SphereMesh.new()
	eyeball.radius = 0.048
	eyeball.height = 0.04
	_add_part(root, eyeball, dragon_eye, Vector3(0, 0, 0.062))

	var pupil := BoxMesh.new()
	pupil.size = Vector3(0.012, 0.06, 0.035)
	_add_part(root, pupil, slit_pupil, Vector3(0, 0, 0.075))

func _build_hourglass_model(root: Node3D) -> void:
	var carved_wood = _create_mat(Color(0.2, 0.12, 0.08), 0.6, 0.0, Color.BLACK, 0.0, 1.0, true)
	var brass_trim = _create_mat(Color(0.85, 0.7, 0.3), 0.3, 0.85)
	var clear_glass = _create_mat(Color(0.85, 0.95, 1.0), 0.1, 0.1, Color.BLACK, 0.0, 0.35)
	var ecto_sand = _create_mat(Color(0.15, 0.9, 1.0), 0.15, 0.0, Color(0.15, 0.9, 1.0), 2.5)

	# 1. Hexagonal Molded Base and Top Caps
	for y in [-0.22, 0.22]:
		var cap := CylinderMesh.new()
		cap.top_radius = 0.13
		cap.bottom_radius = 0.14
		cap.height = 0.03
		_add_part(root, cap, carved_wood, Vector3(0, y, 0))

		var trim := TorusMesh.new()
		trim.inner_radius = 0.12
		trim.outer_radius = 0.135
		_add_part(root, trim, brass_trim, Vector3(0, y + (sign(y) * -0.015), 0))

	# 2. Three Slender Twisted Brass Pillars
	for angle in [0.0, 2.094, 4.188]:
		var px: float = cos(angle) * 0.105
		var pz: float = sin(angle) * 0.105
		var pillar := CylinderMesh.new()
		pillar.top_radius = 0.016
		pillar.bottom_radius = 0.016
		pillar.height = 0.42
		_add_part(root, pillar, brass_trim, Vector3(px, 0, pz))

	# 3. Dual Bulb Glass Ampoules
	for y in [-0.1, 0.1]:
		var bulb := SphereMesh.new()
		bulb.radius = 0.095
		bulb.height = 0.18
		_add_part(root, bulb, clear_glass, Vector3(0, y, 0))

	# Narrow Glass Waist Ring
	var waist := TorusMesh.new()
	waist.inner_radius = 0.02
	waist.outer_radius = 0.035
	_add_part(root, waist, brass_trim, Vector3(0, 0, 0))

	# 4. Glowing Ectoplasm Sand & Trickling Stream
	var sand_pool := CylinderMesh.new()
	sand_pool.top_radius = 0.08
	sand_pool.bottom_radius = 0.06
	sand_pool.height = 0.07
	_add_part(root, sand_pool, ecto_sand, Vector3(0, -0.14, 0))

	var stream := CylinderMesh.new()
	stream.top_radius = 0.008
	stream.bottom_radius = 0.008
	stream.height = 0.22
	_add_part(root, stream, ecto_sand, Vector3(0, -0.02, 0))

func _build_jewelry_model(root: Node3D, model_id: String = "") -> void:
	var antiqued_silver = _create_mat(Color(0.82, 0.85, 0.9), 0.2, 0.9, Color.BLACK, 0.0, 1.0, true)
	var gold_bezel = _create_mat(Color(0.88, 0.74, 0.3), 0.25, 0.85, Color.BLACK, 0.0, 1.0, true)
	var blood_ruby = _create_mat(Color(0.98, 0.08, 0.18), 0.1, 0.2, Color(0.98, 0.08, 0.18), 3.2)
	var lapis_blue = _create_mat(Color(0.12, 0.35, 0.85), 0.2, 0.1, Color.BLACK, 0.0, 1.0, true)
	var soul_glow = _create_mat(Color(0.2, 0.9, 1.0), 0.1, 0.0, Color(0.2, 0.9, 1.0), 3.0)

	if model_id.contains("locket"):
		# Victorian Mourning Locket
		var shell := SphereMesh.new()
		shell.radius = 0.14
		shell.height = 0.08
		_add_part(root, shell, antiqued_silver, Vector3(0, 0, 0), Vector3(90, 0, 0))

		var suspension_ring := TorusMesh.new()
		suspension_ring.inner_radius = 0.03
		suspension_ring.outer_radius = 0.045
		_add_part(root, suspension_ring, gold_bezel, Vector3(0, 0.18, 0), Vector3(90, 0, 0))

		# Slightly ajar lid revealing glowing soul strand inside
		var lid := SphereMesh.new()
		lid.radius = 0.138
		lid.height = 0.05
		_add_part(root, lid, gold_bezel, Vector3(0.04, 0.02, 0.03), Vector3(80, 20, 0))

		var soul_wisp := SphereMesh.new()
		soul_wisp.radius = 0.04
		soul_wisp.height = 0.06
		_add_part(root, soul_wisp, soul_glow, Vector3(0.02, 0.01, 0.02))

	elif model_id.contains("brooch"):
		# Ancient Egyptian Scarab Brooch
		var thorax := SphereMesh.new()
		thorax.radius = 0.11
		thorax.height = 0.09
		_add_part(root, thorax, lapis_blue, Vector3(0, 0.04, 0))

		var head := SphereMesh.new()
		head.radius = 0.065
		head.height = 0.07
		_add_part(root, head, gold_bezel, Vector3(0, 0.04, 0.1))

		var gold_rim := TorusMesh.new()
		gold_rim.inner_radius = 0.12
		gold_rim.outer_radius = 0.15
		_add_part(root, gold_rim, gold_bezel, Vector3(0, 0.01, 0))

		# Carved Scarab Legs
		for x in [-0.14, 0.14]:
			for z in [-0.06, 0.0, 0.06]:
				var leg := BoxMesh.new()
				leg.size = Vector3(0.05, 0.015, 0.02)
				_add_part(root, leg, gold_bezel, Vector3(x, 0.01, z), Vector3(0, 0, sign(x) * 20))

	else:
		# Heavy Dragon-Scale / Poisoner Ring
		var band := TorusMesh.new()
		band.inner_radius = 0.12
		band.outer_radius = 0.18
		_add_part(root, band, antiqued_silver, Vector3(0, 0, 0), Vector3(90, 0, 0))

		# Elevated Gothic Claw Bezel Setting
		var setting := CylinderMesh.new()
		setting.top_radius = 0.08
		setting.bottom_radius = 0.05
		setting.height = 0.07
		_add_part(root, setting, gold_bezel, Vector3(0, 0.17, 0))

		# 4 Prongs
		for x in [-0.06, 0.06]:
			for z in [-0.06, 0.06]:
				var prong := PrismMesh.new()
				prong.size = Vector3(0.02, 0.08, 0.02)
				_add_part(root, prong, antiqued_silver, Vector3(x, 0.22, z))

		# Brilliant Cushion-Cut Blood Ruby
		var gem := SphereMesh.new()
		gem.radius = 0.075
		gem.height = 0.11
		_add_part(root, gem, blood_ruby, Vector3(0, 0.23, 0))

func _build_coin_model(root: Node3D) -> void:
	var cursed_silver = _create_mat(Color(0.68, 0.72, 0.78), 0.35, 0.85, Color.BLACK, 0.0, 1.0, true)
	var hollow_black = _create_mat(Color(0.06, 0.05, 0.08), 0.9)
	var blue_curse = _create_mat(Color(0.2, 0.9, 1.0), 0.1, 0.0, Color(0.2, 0.9, 1.0), 2.8)
	var gold_trim = _create_mat(Color(0.85, 0.7, 0.28), 0.3, 0.8)

	# 1. Thick Hammered Medallion Disc
	var disc := CylinderMesh.new()
	disc.top_radius = 0.18
	disc.bottom_radius = 0.18
	disc.height = 0.032
	_add_part(root, disc, cursed_silver, Vector3(0, 0, 0), Vector3(90, 0, 0))

	# Runic Outer Rim
	var rim := TorusMesh.new()
	rim.inner_radius = 0.16
	rim.outer_radius = 0.19
	_add_part(root, rim, gold_trim, Vector3(0, 0, 0.015))

	# 2. Screaming Skull Relic in Center
	var skull := SphereMesh.new()
	skull.radius = 0.08
	skull.height = 0.12
	_add_part(root, skull, cursed_silver, Vector3(0, 0.015, 0.022))

	# Brow & Jaw
	var brow := BoxMesh.new()
	brow.size = Vector3(0.09, 0.02, 0.03)
	_add_part(root, brow, cursed_silver, Vector3(0, 0.04, 0.035))

	var jaw := BoxMesh.new()
	jaw.size = Vector3(0.06, 0.03, 0.02)
	_add_part(root, jaw, cursed_silver, Vector3(0, -0.04, 0.03))

	# Wailing Mouth Cavity
	var mouth := BoxMesh.new()
	mouth.size = Vector3(0.035, 0.03, 0.02)
	_add_part(root, mouth, hollow_black, Vector3(0, -0.025, 0.035))

	# Piercing Cursed Soul Eyes
	for x in [-0.03, 0.03]:
		var socket := SphereMesh.new()
		socket.radius = 0.018
		socket.height = 0.03
		_add_part(root, socket, hollow_black, Vector3(x, 0.025, 0.035))

		var ember := SphereMesh.new()
		ember.radius = 0.01
		ember.height = 0.02
		_add_part(root, ember, blue_curse, Vector3(x, 0.025, 0.042))

func _build_claw_curio_model(root: Node3D) -> void:
	var stone_gray = _create_mat(Color(0.35, 0.34, 0.38), 0.75, 0.0, Color.BLACK, 0.0, 1.0, true)
	var moss_green = _create_mat(Color(0.2, 0.32, 0.18), 0.85)
	var obsidian_claw = _create_mat(Color(0.08, 0.08, 0.1), 0.2, 0.85)
	var mana_crystal = _create_mat(Color(0.15, 0.9, 1.0), 0.1, 0.1, Color(0.15, 0.9, 1.0), 3.0)

	# 1. Weathered Gothic Masonry Pedestal
	var base := BoxMesh.new()
	base.size = Vector3(0.24, 0.12, 0.24)
	_add_part(root, base, stone_gray, Vector3(0, -0.1, 0))

	var moss := BoxMesh.new()
	moss.size = Vector3(0.25, 0.03, 0.25)
	_add_part(root, moss, moss_green, Vector3(0, -0.05, 0))

	# 2. Three Curved Gargoyle Talons
	for angle in [-0.4, 0.0, 0.4]:
		var joint := CylinderMesh.new()
		joint.top_radius = 0.026
		joint.bottom_radius = 0.034
		joint.height = 0.15
		_add_part(root, joint, stone_gray, Vector3(sin(angle) * 0.07, 0.02, cos(angle) * 0.03), Vector3(32, -angle * 30, 0))

		var talon := PrismMesh.new()
		talon.size = Vector3(0.035, 0.12, 0.04)
		_add_part(root, talon, obsidian_claw, Vector3(sin(angle) * 0.07, 0.09, 0.06), Vector3(120, -angle * 30, 0))

	# 3. Floating Brilliant Azure Mana Crystal
	var crystal := PrismMesh.new()
	crystal.size = Vector3(0.09, 0.16, 0.09)
	_add_part(root, crystal, mana_crystal, Vector3(0, 0.08, 0.02), Vector3(15, 25, 0))

func _build_lantern_model(root: Node3D) -> void:
	var wrought_iron = _create_mat(Color(0.14, 0.14, 0.18), 0.65, 0.75, Color.BLACK, 0.0, 1.0, true)
	var glass = _create_mat(Color(0.85, 0.92, 1.0), 0.1, 0.1, Color.BLACK, 0.0, 0.35)
	var candle_wax = _create_mat(Color(0.88, 0.84, 0.72), 0.6)
	var candle_flame = _create_mat(Color(1.0, 0.75, 0.25), 0.1, 0.0, Color(1.0, 0.75, 0.25), 3.2)

	# 1. Wrought Iron Base & Steeple Roof
	var base := CylinderMesh.new()
	base.top_radius = 0.12
	base.bottom_radius = 0.13
	base.height = 0.03
	_add_part(root, base, wrought_iron, Vector3(0, -0.16, 0))

	var roof := CylinderMesh.new()
	roof.top_radius = 0.03
	roof.bottom_radius = 0.13
	roof.height = 0.08
	_add_part(root, roof, wrought_iron, Vector3(0, 0.18, 0))

	# Hanging Ring
	var ring := TorusMesh.new()
	ring.inner_radius = 0.035
	ring.outer_radius = 0.05
	_add_part(root, ring, wrought_iron, Vector3(0, 0.26, 0), Vector3(90, 0, 0))

	# 2. Four Iron Corner Posts
	for x in [-0.085, 0.085]:
		for z in [-0.085, 0.085]:
			var bar := CylinderMesh.new()
			bar.top_radius = 0.012
			bar.bottom_radius = 0.012
			bar.height = 0.31
			_add_part(root, bar, wrought_iron, Vector3(x, 0, z))

	# Glass Panes
	var glass_box := BoxMesh.new()
	glass_box.size = Vector3(0.16, 0.29, 0.16)
	_add_part(root, glass_box, glass, Vector3(0, 0, 0))

	# 3. Candle and Flame inside
	var candle := CylinderMesh.new()
	candle.top_radius = 0.032
	candle.bottom_radius = 0.032
	candle.height = 0.13
	_add_part(root, candle, candle_wax, Vector3(0, -0.075, 0))

	var flame := SphereMesh.new()
	flame.radius = 0.02
	flame.height = 0.05
	_add_part(root, flame, candle_flame, Vector3(0, 0.02, 0))

func _build_censer_model(root: Node3D) -> void:
	var dark_bronze = _create_mat(Color(0.65, 0.48, 0.22), 0.35, 0.8, Color.BLACK, 0.0, 1.0, true)
	var bone_white = _create_mat(Color(0.85, 0.8, 0.72), 0.55, 0.0, Color.BLACK, 0.0, 1.0, true)
	var spirit_smoke = _create_mat(Color(0.72, 0.2, 0.95), 0.1, 0.0, Color(0.72, 0.2, 0.95), 3.0)
	var burning_coal = _create_mat(Color(1.0, 0.35, 0.1), 0.1, 0.0, Color(1.0, 0.35, 0.1), 3.5)
	var dark_socket = _create_mat(Color(0.08, 0.06, 0.1), 0.9)

	# 1. Stepped Hexagonal Cast Bronze Pedestal
	var base := CylinderMesh.new()
	base.top_radius = 0.11
	base.bottom_radius = 0.135
	base.height = 0.035
	_add_part(root, base, dark_bronze, Vector3(0, -0.16, 0))

	# 3 Claw Feet
	for angle in [0.0, 2.094, 4.188]:
		var foot := BoxMesh.new()
		foot.size = Vector3(0.04, 0.03, 0.06)
		var fx: float = cos(angle) * 0.12
		var fz: float = sin(angle) * 0.12
		_add_part(root, foot, dark_bronze, Vector3(fx, -0.175, fz), Vector3(0, -rad_to_deg(angle), 0))

	# Turned Stem & Node
	var stem := CylinderMesh.new()
	stem.top_radius = 0.035
	stem.bottom_radius = 0.045
	stem.height = 0.08
	_add_part(root, stem, dark_bronze, Vector3(0, -0.11, 0))

	var node := TorusMesh.new()
	node.inner_radius = 0.035
	node.outer_radius = 0.06
	_add_part(root, node, dark_bronze, Vector3(0, -0.09, 0))

	# 2. Pierced Bronze Brazier Bowl
	var bowl := CylinderMesh.new()
	bowl.top_radius = 0.13
	bowl.bottom_radius = 0.065
	bowl.height = 0.09
	_add_part(root, bowl, dark_bronze, Vector3(0, -0.03, 0))

	# Glowing Coals inside bowl
	var coals := SphereMesh.new()
	coals.radius = 0.09
	coals.height = 0.04
	_add_part(root, coals, burning_coal, Vector3(0, 0.01, 0))

	# 3. Pierced Skull Thurible Dome
	var skull := SphereMesh.new()
	skull.radius = 0.11
	skull.height = 0.15
	_add_part(root, skull, bone_white, Vector3(0, 0.08, 0))

	# Hollow Eye Sockets on Skull
	for x in [-0.045, 0.045]:
		var eye := SphereMesh.new()
		eye.radius = 0.024
		eye.height = 0.02
		_add_part(root, eye, dark_socket, Vector3(x, 0.09, 0.1))

		# Embers glowing inside eye sockets
		var ember := SphereMesh.new()
		ember.radius = 0.014
		ember.height = 0.014
		_add_part(root, ember, burning_coal, Vector3(x, 0.09, 0.095))

	# Cranial Pierced Filigree Ring
	var crest_ring := TorusMesh.new()
	crest_ring.inner_radius = 0.06
	crest_ring.outer_radius = 0.085
	_add_part(root, crest_ring, dark_bronze, Vector3(0, 0.16, 0))

	# 4. Billowing Ethereal Violet Incense Smoke Plumes
	for i in range(3):
		var smoke := SphereMesh.new()
		smoke.radius = 0.045 + (i * 0.015)
		smoke.height = 0.08 + (i * 0.02)
		_add_part(root, smoke, spirit_smoke, Vector3(0, 0.18 + (i * 0.07), 0.02 * i))

	# 5. Three Brass Chains & Suspension Ring
	var ring := TorusMesh.new()
	ring.inner_radius = 0.025
	ring.outer_radius = 0.04
	_add_part(root, ring, dark_bronze, Vector3(0, 0.42, 0), Vector3(90, 0, 0))

	for angle in [0.0, 2.094, 4.188]:
		var cx: float = cos(angle) * 0.07
		var cz: float = sin(angle) * 0.07
		var chain := CylinderMesh.new()
		chain.top_radius = 0.007
		chain.bottom_radius = 0.007
		chain.height = 0.32
		_add_part(root, chain, dark_bronze, Vector3(cx, 0.26, cz), Vector3(0, 0, -cx * 25))

func _build_potion_vial_model(root: Node3D) -> void:
	var clear_glass = _create_mat(Color(0.85, 0.95, 1.0), 0.1, 0.1, Color.BLACK, 0.0, 0.38)
	var elixir_glow = _create_mat(Color(0.1, 0.85, 1.0), 0.1, 0.0, Color(0.1, 0.85, 1.0), 2.6)
	var bronze_cage = _create_mat(Color(0.78, 0.6, 0.28), 0.3, 0.82, Color.BLACK, 0.0, 1.0, true)
	var cork = _create_mat(Color(0.5, 0.35, 0.2), 0.8)
	var wax_seal = _create_mat(Color(0.85, 0.12, 0.18), 0.35, 0.1, Color(0.85, 0.12, 0.18), 1.4)

	# 1. Ornate Bronze Basket / Stand
	var base_stand := CylinderMesh.new()
	base_stand.top_radius = 0.09
	base_stand.bottom_radius = 0.11
	base_stand.height = 0.04
	_add_part(root, base_stand, bronze_cage, Vector3(0, -0.11, 0))

	for angle in [0.0, 1.57, 3.14, 4.71]:
		var px: float = cos(angle) * 0.085
		var pz: float = sin(angle) * 0.085
		var claw := PrismMesh.new()
		claw.size = Vector3(0.018, 0.08, 0.018)
		_add_part(root, claw, bronze_cage, Vector3(px, -0.06, pz))

	# 2. Teardrop Blown Glass Flask
	var flask := SphereMesh.new()
	flask.radius = 0.105
	flask.height = 0.17
	_add_part(root, flask, clear_glass, Vector3(0, -0.03, 0))

	# Glowing Swirling Elixir Core
	var liquid := SphereMesh.new()
	liquid.radius = 0.088
	liquid.height = 0.13
	_add_part(root, liquid, elixir_glow, Vector3(0, -0.045, 0))

	# 3. Fluted Glass Neck & Gold Ring
	var neck := CylinderMesh.new()
	neck.top_radius = 0.035
	neck.bottom_radius = 0.04
	neck.height = 0.09
	_add_part(root, neck, clear_glass, Vector3(0, 0.08, 0))

	var gold_ring := TorusMesh.new()
	gold_ring.inner_radius = 0.034
	gold_ring.outer_radius = 0.044
	_add_part(root, gold_ring, bronze_cage, Vector3(0, 0.11, 0))

	# 4. Cork Stopper with Dripping Wax Seal
	var cork_plug := CylinderMesh.new()
	cork_plug.top_radius = 0.032
	cork_plug.bottom_radius = 0.03
	cork_plug.height = 0.04
	_add_part(root, cork_plug, cork, Vector3(0, 0.14, 0))

	var wax_cap := SphereMesh.new()
	wax_cap.radius = 0.034
	wax_cap.height = 0.025
	_add_part(root, wax_cap, wax_seal, Vector3(0, 0.155, 0))

func _build_helmet_model(root: Node3D) -> void:
	var dark_bronze = _create_mat(Color(0.72, 0.54, 0.25), 0.35, 0.8, Color.BLACK, 0.0, 1.0, true)
	var horsehair_crest = _create_mat(Color(0.85, 0.12, 0.15), 0.75, 0.0, Color.BLACK, 0.0, 1.0, true)
	var iron_reinforce = _create_mat(Color(0.25, 0.25, 0.3), 0.4, 0.85)

	# 1. Hammered Bronze Bowl
	var bowl := SphereMesh.new()
	bowl.radius = 0.14
	bowl.height = 0.22
	_add_part(root, bowl, dark_bronze, Vector3(0, 0.04, 0))

	# Brow Rim & Nasal Guard
	var brow := TorusMesh.new()
	brow.inner_radius = 0.13
	brow.outer_radius = 0.15
	_add_part(root, brow, iron_reinforce, Vector3(0, 0.02, 0))

	var nasal := BoxMesh.new()
	nasal.size = Vector3(0.025, 0.1, 0.02)
	_add_part(root, nasal, iron_reinforce, Vector3(0, -0.02, 0.14))

	# Cheek Guards
	for x in [-0.11, 0.11]:
		var cheek := BoxMesh.new()
		cheek.size = Vector3(0.025, 0.12, 0.08)
		_add_part(root, cheek, dark_bronze, Vector3(x, -0.04, 0.06), Vector3(0, 0, -sign(x) * 12))

	# 2. Cascading Crimson Horsehair Plume Crest
	var crest_holder := BoxMesh.new()
	crest_holder.size = Vector3(0.03, 0.06, 0.22)
	_add_part(root, crest_holder, iron_reinforce, Vector3(0, 0.15, -0.02))

	var plume := PrismMesh.new()
	plume.size = Vector3(0.05, 0.18, 0.26)
	_add_part(root, plume, horsehair_crest, Vector3(0, 0.22, -0.02), Vector3(-12, 0, 0))

func _build_relic_curio_model(root: Node3D) -> void:
	var obsidian = _create_mat(Color(0.1, 0.08, 0.12), 0.25, 0.85, Color.BLACK, 0.0, 1.0, true)
	var gold_leaf = _create_mat(Color(0.88, 0.74, 0.3), 0.25, 0.85)
	var soul_rune = _create_mat(Color(0.15, 0.92, 1.0), 0.1, 0.0, Color(0.15, 0.92, 1.0), 2.8)

	# 1. Underworld Canopic Urn / Phylactery Obelisk
	var urn_body := CylinderMesh.new()
	urn_body.top_radius = 0.11
	urn_body.bottom_radius = 0.09
	urn_body.height = 0.28
	_add_part(root, urn_body, obsidian, Vector3(0, 0, 0))

	# Gold Leaf Bands
	for y in [-0.11, 0.11]:
		var band := TorusMesh.new()
		band.inner_radius = 0.1
		band.outer_radius = 0.12
		_add_part(root, band, gold_leaf, Vector3(0, y, 0))

	# 2. Sculpted Jackal / Skull Canopic Lid
	var lid_rim := CylinderMesh.new()
	lid_rim.top_radius = 0.125
	lid_rim.bottom_radius = 0.12
	lid_rim.height = 0.03
	_add_part(root, lid_rim, gold_leaf, Vector3(0, 0.15, 0))

	var skull_finial := SphereMesh.new()
	skull_finial.radius = 0.075
	skull_finial.height = 0.11
	_add_part(root, skull_finial, obsidian, Vector3(0, 0.21, 0))

	# 3. Glowing Hieroglyphic Soul Sigil
	var sigil := SphereMesh.new()
	sigil.radius = 0.035
	sigil.height = 0.02
	_add_part(root, sigil, soul_rune, Vector3(0, 0.02, 0.108))

func _build_sickle_model(root: Node3D) -> void:
	var rusted_iron = _create_mat(Color(0.38, 0.32, 0.3), 0.75, 0.6, Color.BLACK, 0.0, 1.0, true)
	var dried_blood = _create_mat(Color(0.48, 0.08, 0.1), 0.65, 0.1)
	var bone_hilt = _create_mat(Color(0.85, 0.82, 0.72), 0.55, 0.0, Color.BLACK, 0.0, 1.0, true)
	var leather_wrap = _create_mat(Color(0.25, 0.16, 0.1), 0.8)

	# 1. Carved Bone Handle & Leather Wraps
	var handle := CylinderMesh.new()
	handle.top_radius = 0.025
	handle.bottom_radius = 0.028
	handle.height = 0.34
	_add_part(root, handle, bone_hilt, Vector3(0, -0.08, 0), Vector3(0, 0, 15))

	for y in [-0.18, -0.12, -0.06, 0.0]:
		var wrap := TorusMesh.new()
		wrap.inner_radius = 0.026
		wrap.outer_radius = 0.034
		_add_part(root, wrap, leather_wrap, Vector3(-y * 0.25, y, 0), Vector3(0, 0, 15))

	# Heavy Iron Ferrule Collar
	var collar := CylinderMesh.new()
	collar.top_radius = 0.034
	collar.bottom_radius = 0.032
	collar.height = 0.05
	_add_part(root, collar, rusted_iron, Vector3(0.02, 0.09, 0), Vector3(0, 0, 15))

	# 2. Curved Crescent Harvesting Blade
	var blade_arc := TorusMesh.new()
	blade_arc.inner_radius = 0.14
	blade_arc.outer_radius = 0.18
	_add_part(root, blade_arc, rusted_iron, Vector3(0.08, 0.18, 0), Vector3(90, 0, -35))

	# Sharpened Jagged Tip
	var tip := PrismMesh.new()
	tip.size = Vector3(0.035, 0.14, 0.015)
	_add_part(root, tip, rusted_iron, Vector3(-0.04, 0.32, 0), Vector3(0, 0, 85))

	# Blood Patina on Edge
	var blood_edge := PrismMesh.new()
	blood_edge.size = Vector3(0.02, 0.16, 0.01)
	_add_part(root, blood_edge, dried_blood, Vector3(0.04, 0.28, 0.005), Vector3(0, 0, 60))

	# Skull Pommel End
	var pommel := SphereMesh.new()
	pommel.radius = 0.038
	pommel.height = 0.055
	_add_part(root, pommel, bone_hilt, Vector3(-0.06, -0.25, 0))

func _build_keys_model(root: Node3D) -> void:
	var wrought_iron = _create_mat(Color(0.22, 0.2, 0.24), 0.5, 0.8, Color.BLACK, 0.0, 1.0, true)
	var antique_brass = _create_mat(Color(0.82, 0.68, 0.28), 0.35, 0.85, Color.BLACK, 0.0, 1.0, true)
	var tarnished_silver = _create_mat(Color(0.72, 0.75, 0.8), 0.3, 0.85, Color.BLACK, 0.0, 1.0, true)

	# Heavy Wrought-Iron Keyring
	var main_ring := TorusMesh.new()
	main_ring.inner_radius = 0.08
	main_ring.outer_radius = 0.11
	_add_part(root, main_ring, wrought_iron, Vector3(0, 0.16, 0), Vector3(90, 0, 0))

	# Key 1: Master Skull Key (Antique Brass)
	var shaft1 := CylinderMesh.new()
	shaft1.top_radius = 0.012
	shaft1.bottom_radius = 0.012
	shaft1.height = 0.38
	_add_part(root, shaft1, antique_brass, Vector3(-0.04, -0.06, 0.02), Vector3(0, 0, 12))

	var bow1 := TorusMesh.new()
	bow1.inner_radius = 0.035
	bow1.outer_radius = 0.055
	_add_part(root, bow1, antique_brass, Vector3(-0.06, 0.12, 0.02), Vector3(90, 0, 0))

	var bit1 := BoxMesh.new()
	bit1.size = Vector3(0.06, 0.08, 0.015)
	_add_part(root, bit1, antique_brass, Vector3(-0.01, -0.22, 0.02))

	# Key 2: Gothic Crypt Key (Wrought Iron)
	var shaft2 := CylinderMesh.new()
	shaft2.top_radius = 0.01
	shaft2.bottom_radius = 0.01
	shaft2.height = 0.32
	_add_part(root, shaft2, wrought_iron, Vector3(0.03, -0.04, -0.01), Vector3(0, 0, -8))

	var bow2 := TorusMesh.new()
	bow2.inner_radius = 0.028
	bow2.outer_radius = 0.045
	_add_part(root, bow2, wrought_iron, Vector3(0.04, 0.11, -0.01), Vector3(90, 0, 0))

	var bit2 := BoxMesh.new()
	bit2.size = Vector3(0.05, 0.06, 0.012)
	_add_part(root, bit2, wrought_iron, Vector3(0.06, -0.17, -0.01))

	# Key 3: Runic Bone Key (Tarnished Silver)
	var shaft3 := CylinderMesh.new()
	shaft3.top_radius = 0.009
	shaft3.bottom_radius = 0.009
	shaft3.height = 0.26
	_add_part(root, shaft3, tarnished_silver, Vector3(0.08, -0.02, 0.02), Vector3(0, 0, -22))

	var bit3 := BoxMesh.new()
	bit3.size = Vector3(0.045, 0.05, 0.01)
	_add_part(root, bit3, tarnished_silver, Vector3(0.12, -0.12, 0.02))

func _build_music_box_model(root: Node3D) -> void:
	var mahogany = _create_mat(Color(0.24, 0.1, 0.06), 0.6, 0.0, Color.BLACK, 0.0, 1.0, true)
	var brass_gears = _create_mat(Color(0.88, 0.74, 0.28), 0.25, 0.85, Color.BLACK, 0.0, 1.0, true)
	var velvet_lining = _create_mat(Color(0.5, 0.06, 0.12), 0.85)
	var bone_dancer = _create_mat(Color(0.92, 0.9, 0.85), 0.45, 0.1)

	# 1. Carved Mahogany Casket Base
	var box := BoxMesh.new()
	box.size = Vector3(0.34, 0.16, 0.26)
	_add_part(root, box, mahogany, Vector3(0, -0.04, 0))

	# 4 Ornate Claw Feet
	for x in [-0.15, 0.15]:
		for z in [-0.11, 0.11]:
			var foot := SphereMesh.new()
			foot.radius = 0.025
			foot.height = 0.035
			_add_part(root, foot, brass_gears, Vector3(x, -0.12, z))

	# Crimson Velvet Interior
	var lining := BoxMesh.new()
	lining.size = Vector3(0.28, 0.08, 0.2)
	_add_part(root, lining, velvet_lining, Vector3(0, 0.02, 0))

	# Geared Chime Cylinder
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.03
	cylinder.bottom_radius = 0.03
	cylinder.height = 0.18
	_add_part(root, cylinder, brass_gears, Vector3(-0.04, 0.04, 0), Vector3(0, 0, 90))

	# Miniature Rotating Skeleton Dancer
	var dancer := CylinderMesh.new()
	dancer.top_radius = 0.015
	dancer.bottom_radius = 0.02
	dancer.height = 0.1
	_add_part(root, dancer, bone_dancer, Vector3(0.08, 0.08, 0))

	var dancer_skull := SphereMesh.new()
	dancer_skull.radius = 0.022
	dancer_skull.height = 0.03
	_add_part(root, dancer_skull, bone_dancer, Vector3(0.08, 0.14, 0))

	# 2. Hinged Propped-Open Lid
	var lid := BoxMesh.new()
	lid.size = Vector3(0.34, 0.03, 0.26)
	_add_part(root, lid, mahogany, Vector3(0, 0.14, -0.1), Vector3(-65, 0, 0))

	# Brass Corner Brackets
	for x in [-0.16, 0.16]:
		var bracket := BoxMesh.new()
		bracket.size = Vector3(0.03, 0.15, 0.03)
		_add_part(root, bracket, brass_gears, Vector3(x, -0.04, 0.12))

	# Side Winding Key
	var wind_shaft := CylinderMesh.new()
	wind_shaft.top_radius = 0.008
	wind_shaft.bottom_radius = 0.008
	wind_shaft.height = 0.06
	_add_part(root, wind_shaft, brass_gears, Vector3(0.19, -0.04, 0), Vector3(0, 0, 90))

	var wind_handle := TorusMesh.new()
	wind_handle.inner_radius = 0.018
	wind_handle.outer_radius = 0.032
	_add_part(root, wind_handle, brass_gears, Vector3(0.23, -0.04, 0), Vector3(0, 90, 0))

func _build_poppet_model(root: Node3D) -> void:
	var beeswax = _create_mat(Color(0.82, 0.75, 0.52), 0.75, 0.0, Color.BLACK, 0.0, 1.0, true)
	var hemp_twine = _create_mat(Color(0.45, 0.38, 0.28), 0.9)
	var bronze_pin = _create_mat(Color(0.75, 0.58, 0.25), 0.35, 0.85)
	var curse_blood = _create_mat(Color(0.9, 0.08, 0.15), 0.2, 0.1, Color(0.9, 0.08, 0.15), 3.0)

	# 1. Crude Molded Beeswax Effigy
	var head := SphereMesh.new()
	head.radius = 0.08
	head.height = 0.12
	_add_part(root, head, beeswax, Vector3(0, 0.16, 0))

	var torso := CylinderMesh.new()
	torso.top_radius = 0.06
	torso.bottom_radius = 0.075
	torso.height = 0.22
	_add_part(root, torso, beeswax, Vector3(0, 0, 0))

	# Crossed Twine Bindings around chest
	for y in [0.04, -0.02]:
		var bind := TorusMesh.new()
		bind.inner_radius = 0.065
		bind.outer_radius = 0.078
		_add_part(root, bind, hemp_twine, Vector3(0, y, 0))

	# Outstretched Wax Arms
	for x in [-0.14, 0.14]:
		var arm := CylinderMesh.new()
		arm.top_radius = 0.025
		arm.bottom_radius = 0.02
		arm.height = 0.16
		_add_part(root, arm, beeswax, Vector3(x, 0.06, 0), Vector3(0, 0, -sign(x) * 75))

	# Stitched Thread 'X' Eyes
	for x in [-0.03, 0.03]:
		var eye_stitch := BoxMesh.new()
		eye_stitch.size = Vector3(0.018, 0.018, 0.005)
		_add_part(root, eye_stitch, hemp_twine, Vector3(x, 0.17, 0.08))

	# 2. Long Tarnished Pins Piercing Heart & Head
	var pin1 := CylinderMesh.new()
	pin1.top_radius = 0.004
	pin1.bottom_radius = 0.004
	pin1.height = 0.24
	_add_part(root, pin1, bronze_pin, Vector3(0.02, 0.03, 0.06), Vector3(65, 0, 15))

	# Glass Blood Drop on Pin Head
	var bead1 := SphereMesh.new()
	bead1.radius = 0.018
	bead1.height = 0.025
	_add_part(root, bead1, curse_blood, Vector3(0.04, 0.12, 0.15))

	var pin2 := CylinderMesh.new()
	pin2.top_radius = 0.004
	pin2.bottom_radius = 0.004
	pin2.height = 0.22
	_add_part(root, pin2, bronze_pin, Vector3(-0.04, 0.2, 0.04), Vector3(50, 0, -25))

	var bead2 := SphereMesh.new()
	bead2.radius = 0.016
	bead2.height = 0.022
	_add_part(root, bead2, curse_blood, Vector3(-0.08, 0.28, 0.11))

func _build_compass_model(root: Node3D) -> void:
	var aged_brass = _create_mat(Color(0.85, 0.72, 0.3), 0.3, 0.85, Color.BLACK, 0.0, 1.0, true)
	var parchment_dial = _create_mat(Color(0.9, 0.86, 0.74), 0.75)
	var glass = _create_mat(Color(0.88, 0.95, 1.0), 0.1, 0.1, Color.BLACK, 0.0, 0.4)
	var needle_cyan = _create_mat(Color(0.1, 0.95, 1.0), 0.1, 0.0, Color(0.1, 0.95, 1.0), 3.5)
	var needle_violet = _create_mat(Color(0.8, 0.2, 1.0), 0.1, 0.0, Color(0.8, 0.2, 1.0), 3.5)

	# 1. Round Heavy Brass Pocket Case
	var case := CylinderMesh.new()
	case.top_radius = 0.18
	case.bottom_radius = 0.19
	case.height = 0.045
	_add_part(root, case, aged_brass, Vector3(0, 0, 0))

	# Top Glass Crystal Bezel
	var bezel := TorusMesh.new()
	bezel.inner_radius = 0.15
	bezel.outer_radius = 0.185
	_add_part(root, bezel, aged_brass, Vector3(0, 0.025, 0))

	# Dial Face
	var dial := CylinderMesh.new()
	dial.top_radius = 0.15
	dial.bottom_radius = 0.15
	dial.height = 0.01
	_add_part(root, dial, parchment_dial, Vector3(0, 0.015, 0))

	# Glass Lens
	var lens := CylinderMesh.new()
	lens.top_radius = 0.15
	lens.bottom_radius = 0.15
	lens.height = 0.01
	_add_part(root, lens, glass, Vector3(0, 0.03, 0))

	# 2. Dual-Pointed Floating Ethereal Needle
	var n_north := PrismMesh.new()
	n_north.size = Vector3(0.025, 0.13, 0.01)
	_add_part(root, n_north, needle_cyan, Vector3(0, 0.022, 0.06), Vector3(90, 0, 180))

	var n_south := PrismMesh.new()
	n_south.size = Vector3(0.025, 0.13, 0.01)
	_add_part(root, n_south, needle_violet, Vector3(0, 0.022, -0.06), Vector3(90, 0, 0))

	var pivot := SphereMesh.new()
	pivot.radius = 0.018
	pivot.height = 0.025
	_add_part(root, pivot, aged_brass, Vector3(0, 0.025, 0))

	# Brass Watch Loop / Suspension Ring
	var loop := TorusMesh.new()
	loop.inner_radius = 0.035
	loop.outer_radius = 0.05
	_add_part(root, loop, aged_brass, Vector3(0, 0, -0.22), Vector3(0, 0, 90))

func _build_crow_model(root: Node3D) -> void:
	var walnut_base = _create_mat(Color(0.2, 0.12, 0.08), 0.65, 0.0, Color.BLACK, 0.0, 1.0, true)
	var black_feathers = _create_mat(Color(0.08, 0.08, 0.12), 0.45, 0.1, Color.BLACK, 0.0, 1.0, true)
	var bird_bone = _create_mat(Color(0.88, 0.84, 0.74), 0.55, 0.0, Color.BLACK, 0.0, 1.0, true)
	var amber_eye = _create_mat(Color(1.0, 0.7, 0.1), 0.1, 0.0, Color(1.0, 0.7, 0.1), 3.5)
	var soul_eye = _create_mat(Color(0.2, 0.95, 1.0), 0.1, 0.0, Color(0.2, 0.95, 1.0), 3.5)

	# 1. Turned Walnut Display Base
	var base := CylinderMesh.new()
	base.top_radius = 0.15
	base.bottom_radius = 0.17
	base.height = 0.04
	_add_part(root, base, walnut_base, Vector3(0, -0.16, 0))

	var perch := CylinderMesh.new()
	perch.top_radius = 0.022
	perch.bottom_radius = 0.022
	perch.height = 0.18
	_add_part(root, perch, walnut_base, Vector3(0, -0.06, 0))

	# 2. Raven Body & Folded Wings
	var body := SphereMesh.new()
	body.radius = 0.1
	body.height = 0.22
	_add_part(root, body, black_feathers, Vector3(0, 0.08, -0.02), Vector3(35, 0, 0))

	# Wings
	for x in [-0.09, 0.09]:
		var wing := BoxMesh.new()
		wing.size = Vector3(0.025, 0.18, 0.12)
		_add_part(root, wing, black_feathers, Vector3(x, 0.08, -0.04), Vector3(30, -sign(x) * 15, 0))

	# Tail Feathers
	var tail := BoxMesh.new()
	tail.size = Vector3(0.08, 0.02, 0.18)
	_add_part(root, tail, black_feathers, Vector3(0, -0.02, -0.14), Vector3(-35, 0, 0))

	# 3. Head 1: Living Glossy Raven Head
	var head1 := SphereMesh.new()
	head1.radius = 0.06
	head1.height = 0.09
	_add_part(root, head1, black_feathers, Vector3(-0.06, 0.22, 0.06), Vector3(15, -20, 0))

	var beak1 := PrismMesh.new()
	beak1.size = Vector3(0.025, 0.1, 0.025)
	_add_part(root, beak1, black_feathers, Vector3(-0.08, 0.22, 0.14), Vector3(90, 0, 20))

	var eye1 := SphereMesh.new()
	eye1.radius = 0.012
	eye1.height = 0.012
	_add_part(root, eye1, amber_eye, Vector3(-0.09, 0.23, 0.08))

	# Head 2: Bleached Raven Skull Head
	var head2 := SphereMesh.new()
	head2.radius = 0.055
	head2.height = 0.085
	_add_part(root, head2, bird_bone, Vector3(0.06, 0.21, 0.04), Vector3(25, 30, 0))

	var beak2 := PrismMesh.new()
	beak2.size = Vector3(0.02, 0.09, 0.02)
	_add_part(root, beak2, bird_bone, Vector3(0.09, 0.21, 0.12), Vector3(90, 0, -30))

	var eye2 := SphereMesh.new()
	eye2.radius = 0.012
	eye2.height = 0.012
	_add_part(root, eye2, soul_eye, Vector3(0.08, 0.22, 0.07))

func _build_shell_model(root: Node3D) -> void:
	var pearlescent = _create_mat(Color(0.88, 0.85, 0.82), 0.25, 0.1, Color.BLACK, 0.0, 1.0, true)
	var abyssal_dark = _create_mat(Color(0.08, 0.04, 0.12), 0.6)
	var bio_cyan = _create_mat(Color(0.1, 0.95, 0.92), 0.1, 0.0, Color(0.1, 0.95, 0.92), 3.2)

	# 1. Spiral Nautilus / Conch Shell Coils
	for i in range(5):
		var r: float = 0.14 - (i * 0.022)
		var coil := TorusMesh.new()
		coil.inner_radius = r * 0.6
		coil.outer_radius = r
		var col = Color(0.88 - (i * 0.03), 0.82 - (i * 0.03), 0.78 + (i * 0.02))
		var mat = _create_mat(col, 0.3, 0.1, Color.BLACK, 0.0, 1.0, true)
		_add_part(root, coil, mat, Vector3(-i * 0.025, 0, i * 0.02), Vector3(90, 0, i * 25))

	# 2. Main Aperture Cavity
	var aperture := CylinderMesh.new()
	aperture.top_radius = 0.11
	aperture.bottom_radius = 0.07
	aperture.height = 0.14
	_add_part(root, aperture, pearlescent, Vector3(0.1, -0.02, 0.04), Vector3(35, 45, 0))

	# Inner Abyssal Void
	var inner_void := SphereMesh.new()
	inner_void.radius = 0.08
	inner_void.height = 0.1
	_add_part(root, inner_void, abyssal_dark, Vector3(0.1, -0.02, 0.04))

	# Bioluminescent Tentacle / Mist Swirl
	var tentacle := TorusMesh.new()
	tentacle.inner_radius = 0.025
	tentacle.outer_radius = 0.045
	_add_part(root, tentacle, bio_cyan, Vector3(0.14, 0.02, 0.08), Vector3(45, 0, 30))

func _build_spindle_model(root: Node3D) -> void:
	var sterling_silver = _create_mat(Color(0.86, 0.89, 0.94), 0.2, 0.88, Color.BLACK, 0.0, 1.0, true)
	var soul_yarn = _create_mat(Color(0.15, 0.95, 0.9), 0.25, 0.0, Color(0.15, 0.95, 0.9), 3.2)

	# 1. Tapered Sterling Silver Shaft
	var shaft := CylinderMesh.new()
	shaft.top_radius = 0.008
	shaft.bottom_radius = 0.014
	shaft.height = 0.44
	_add_part(root, shaft, sterling_silver, Vector3(0, 0, 0), Vector3(0, 0, 45))

	# Weighted Round Spindle Whorl
	var whorl := TorusMesh.new()
	whorl.inner_radius = 0.03
	whorl.outer_radius = 0.075
	_add_part(root, whorl, sterling_silver, Vector3(-0.08, -0.08, 0), Vector3(45, 45, 0))

	# Pointed Tips
	for end_pos in [Vector3(0.15, 0.15, 0), Vector3(-0.15, -0.15, 0)]:
		var tip := PrismMesh.new()
		tip.size = Vector3(0.015, 0.06, 0.015)
		_add_part(root, tip, sterling_silver, end_pos, Vector3(0, 0, -45))

	# 2. Glowing Soul-Yarn Skein
	var yarn_ball := SphereMesh.new()
	yarn_ball.radius = 0.065
	yarn_ball.height = 0.14
	_add_part(root, yarn_ball, soul_yarn, Vector3(0.02, 0.02, 0), Vector3(0, 0, 45))

	# Floating Ethereal Fiber Thread
	var thread := TorusMesh.new()
	thread.inner_radius = 0.075
	thread.outer_radius = 0.09
	_add_part(root, thread, soul_yarn, Vector3(0.04, 0.06, 0.02), Vector3(25, 60, 0))

func _build_phylactery_model(root: Node3D) -> void:
	var obsidian_base = _create_mat(Color(0.08, 0.06, 0.1), 0.25, 0.85, Color.BLACK, 0.0, 1.0, true)
	var bone_pillars = _create_mat(Color(0.85, 0.82, 0.72), 0.5, 0.0, Color.BLACK, 0.0, 1.0, true)
	var gold_filigree = _create_mat(Color(0.88, 0.74, 0.28), 0.25, 0.85, Color.BLACK, 0.0, 1.0, true)
	var emerald_soul = _create_mat(Color(0.1, 1.0, 0.45), 0.1, 0.0, Color(0.1, 1.0, 0.45), 3.8)

	# 1. Stepped Obsidian Base
	var base := CylinderMesh.new()
	base.top_radius = 0.14
	base.bottom_radius = 0.16
	base.height = 0.04
	_add_part(root, base, obsidian_base, Vector3(0, -0.16, 0))

	# 4 Gothic Bone Pillars
	for x in [-0.08, 0.08]:
		for z in [-0.08, 0.08]:
			var pillar := CylinderMesh.new()
			pillar.top_radius = 0.014
			pillar.bottom_radius = 0.016
			pillar.height = 0.26
			_add_part(root, pillar, bone_pillars, Vector3(x, -0.02, z))

	# Arched Bone Canopy Cupola
	var roof := CylinderMesh.new()
	roof.top_radius = 0.04
	roof.bottom_radius = 0.14
	roof.height = 0.08
	_add_part(root, roof, obsidian_base, Vector3(0, 0.14, 0))

	var gold_finial := SphereMesh.new()
	gold_finial.radius = 0.025
	gold_finial.height = 0.04
	_add_part(root, gold_finial, gold_filigree, Vector3(0, 0.2, 0))

	# 2. Pulsating Floating Emerald Soul Crystal
	var crystal_core := PrismMesh.new()
	crystal_core.size = Vector3(0.06, 0.14, 0.06)
	_add_part(root, crystal_core, emerald_soul, Vector3(0, -0.02, 0))

	var crystal_bottom := PrismMesh.new()
	crystal_bottom.size = Vector3(0.06, 0.08, 0.06)
	_add_part(root, crystal_bottom, emerald_soul, Vector3(0, -0.08, 0), Vector3(180, 0, 0))

	# Orbiting Soul Runes
	var rune_ring := TorusMesh.new()
	rune_ring.inner_radius = 0.065
	rune_ring.outer_radius = 0.078
	_add_part(root, rune_ring, emerald_soul, Vector3(0, -0.02, 0), Vector3(25, 45, 0))

func _build_bone_relic_model(root: Node3D) -> void:
	var mammoth_bone = _create_mat(Color(0.86, 0.82, 0.72), 0.55, 0.0, Color.BLACK, 0.0, 1.0, true)
	var iron_wire = _create_mat(Color(0.25, 0.24, 0.26), 0.45, 0.8)
	var rune_glow = _create_mat(Color(0.2, 0.95, 0.9), 0.1, 0.0, Color(0.2, 0.95, 0.9), 3.2)
	var amber_bead = _create_mat(Color(1.0, 0.65, 0.1), 0.2, 0.0, Color(1.0, 0.65, 0.1), 2.5)

	# 1. Carved Curved Mammoth Scrimshaw Bone
	var bone_shaft := CylinderMesh.new()
	bone_shaft.top_radius = 0.038
	bone_shaft.bottom_radius = 0.05
	bone_shaft.height = 0.38
	_add_part(root, bone_shaft, mammoth_bone, Vector3(0, 0, 0), Vector3(15, 0, 45))

	# Joint Condyle Ends
	var end1 := SphereMesh.new()
	end1.radius = 0.06
	end1.height = 0.08
	_add_part(root, end1, mammoth_bone, Vector3(-0.14, -0.14, 0))

	# 2. Bound Iron Wire Bands
	for pos in [Vector3(-0.06, -0.06, 0), Vector3(0.06, 0.06, 0)]:
		var wire := TorusMesh.new()
		wire.inner_radius = 0.042
		wire.outer_radius = 0.054
		_add_part(root, wire, iron_wire, pos, Vector3(15, 0, 45))

		# Amber Bead strung on wire
		var bead := SphereMesh.new()
		bead.radius = 0.016
		bead.height = 0.016
		_add_part(root, bead, amber_bead, pos + Vector3(0.03, 0.03, 0.04))

	# 3. Glowing Inscribed Archaic Rune Glyphs
	for i in range(3):
		var rune := SphereMesh.new()
		rune.radius = 0.015
		rune.height = 0.015
		_add_part(root, rune, rune_glow, Vector3(-0.03 + (i * 0.04), -0.03 + (i * 0.04), 0.048))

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
