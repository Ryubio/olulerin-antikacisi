extends Control
## Main Shop Counter Scene (3D Diorama + UI) for "Ölülerin Antikacısı"

const ItemDataScript = preload("res://src/data/ItemData.gd")
const CustomerArchetypeScript = preload("res://src/data/CustomerArchetype.gd")

# 3D Node references
@onready var world_3d: Node3D = $SubViewportContainer/SubViewport/World3D
@onready var camera_3d: Camera3D = $SubViewportContainer/SubViewport/World3D/Camera3D
@onready var candle_light: OmniLight3D = $SubViewportContainer/SubViewport/World3D/Candle/OmniLight3D
@onready var customer_anchor: Node3D = $SubViewportContainer/SubViewport/World3D/CustomerAnchor
@onready var item_anchor: Node3D = $SubViewportContainer/SubViewport/World3D/ItemAnchor

# UI Node references
@onready var lbl_gold: Label = $UI/TopBar/GoldBox/Margin/LblGold
@onready var lbl_insight: Label = $UI/TopBar/InsightBox/Margin/LblInsight
@onready var lbl_day: Label = $UI/TopBar/DayBox/Margin/LblDay
@onready var lbl_reputation: Label = $UI/TopBar/RepBox/Margin/LblRep

@onready var dialogue_box: PanelContainer = $UI/DialoguePanel
@onready var lbl_dialogue: Label = $UI/DialoguePanel/Margin/VBox/LblText
@onready var lbl_speaker: Label = $UI/DialoguePanel/Margin/VBox/LblSpeaker
@onready var patience_bar: ProgressBar = $UI/DialoguePanel/Margin/VBox/PatienceBar

@onready var item_info_panel: PanelContainer = $UI/ItemPanel
@onready var lbl_item_name: Label = $UI/ItemPanel/Margin/HBox/LblItemName
@onready var lbl_item_price: Label = $UI/ItemPanel/Margin/HBox/LblPrice

# Action buttons
@onready var btn_accept: Button = $UI/ActionsBox/BtnAccept
@onready var btn_raise: Button = $UI/ActionsBox/BtnRaise
@onready var btn_discount: Button = $UI/ActionsBox/BtnDiscount
@onready var btn_inspect: Button = $UI/ActionsBox/BtnInspect
@onready var btn_pawn: Button = $UI/ActionsBox/BtnPawn

# Overlays
@onready var duel_overlay: Control = $UI/DuelOverlay
@onready var inspection_overlay: Control = $UI/InspectionOverlay

# Runtime State
var current_customer: CustomerArchetype
var current_item: ItemData
var current_price: float = 100.0
var real_fair_price: float = 100.0
var current_patience: float = 100.0
var customer_intent: String = "SELL" # or "BUY"
var customer_trait: String = "Greedy"
var customers_today: int = 0
var max_customers_today: int = 5
var has_inspected_current_item: bool = false
var _is_dragging_item: bool = false
var _drag_prev_pos: Vector2

func _ready() -> void:
	btn_accept.pressed.connect(_on_accept_pressed)
	btn_raise.pressed.connect(_on_raise_pressed)
	btn_discount.pressed.connect(_on_discount_pressed)
	btn_inspect.pressed.connect(_on_inspect_pressed)
	btn_pawn.pressed.connect(_on_pawn_pressed)

	if duel_overlay:
		duel_overlay.duel_completed.connect(_on_duel_completed)
	if inspection_overlay:
		inspection_overlay.inspection_closed.connect(_on_inspection_closed)

	_setup_counter_props()
	_update_topbar()
	_spawn_next_customer()

func _process(delta: float) -> void:
	# 1. Subtle camera breathing
	var t: float = Time.get_ticks_msec() / 1000.0
	camera_3d.position.y = 0.72 + sin(t * 1.5) * 0.012
	# 2. Candle flicker
	candle_light.light_energy = 1.6 + sin(t * 12.0) * 0.15 + (randf() - 0.5) * 0.08
	# 3. Customer idle bobbing, breathing & patience reaction
	if customer_anchor.get_child_count() > 0:
		var c_node = customer_anchor.get_child(0)
		c_node.position.y = sin(t * 2.0) * 0.025
		c_node.rotation.z = sin(t * 1.0) * 0.015
		if current_patience < 35.0:
			c_node.position.x = sin(t * 25.0) * 0.015
		else:
			c_node.position.x = 0.0
	# 4. Item subtle display rotation when not dragged
	if item_anchor.get_child_count() > 0 and not _is_dragging_item:
		item_anchor.get_child(0).rotate_y(delta * 0.5)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_is_dragging_item = event.pressed
			_drag_prev_pos = event.position
	elif event is InputEventMouseMotion and _is_dragging_item:
		var delta: Vector2 = event.position - _drag_prev_pos
		_drag_prev_pos = event.position
		if item_anchor.get_child_count() > 0:
			var it_node = item_anchor.get_child(0)
			it_node.rotate_y(delta.x * 0.01)
			it_node.rotate_x(delta.y * 0.01)

func _update_topbar() -> void:
	lbl_gold.text = "🪙 %d G" % int(GameState.gold)
	lbl_insight.text = "💎 %d SP" % GameState.insight
	lbl_day.text = "📜 %s %d" % [tr("LABEL_DAY"), GameState.day]
	lbl_reputation.text = "💀 %d%%" % GameState.reputation

func _spawn_next_customer() -> void:
	if customers_today >= max_customers_today:
		_end_day()
		return

	customers_today += 1
	var archetypes: Array[CustomerArchetype] = ContentDatabase.get_all_archetypes()
	current_customer = archetypes[randi() % archetypes.size()]

	var traits: Array[String] = ["Greedy", "Impatient", "Skeptical", "Generous"]
	customer_trait = traits[randi() % traits.size()]
	current_patience = current_customer.base_patience

	# Determine intent
	if GameState.inventory.is_empty():
		customer_intent = "SELL"
	else:
		customer_intent = "SELL" if randf() < 0.5 else "BUY"

	# Select item
	var all_items: Array[ItemData] = ContentDatabase.get_all_items()
	if customer_intent == "BUY":
		current_item = GameState.inventory[randi() % GameState.inventory.size()]
	else:
		current_item = all_items[randi() % all_items.size()].duplicate_item()

	real_fair_price = Pricing.calculate_fair_value(current_item.base_value, current_item.condition, current_item.authenticity)
	has_inspected_current_item = false

	if customer_intent == "SELL":
		# The seller wants as much gold as possible!
		# If fake, seller claims 100% authentic condition
		var perceived_base: float = current_item.base_value * clampf(current_item.condition / 100.0, 0.1, 1.0)
		var asking_multiplier: float = 1.30
		match customer_trait:
			"Greedy": asking_multiplier = randf_range(1.50, 1.80)
			"Skeptical": asking_multiplier = randf_range(1.25, 1.45)
			"Impatient": asking_multiplier = randf_range(1.15, 1.30)
			"Generous": asking_multiplier = randf_range(0.95, 1.10)
		current_price = roundf(perceived_base * asking_multiplier)
	else:
		# Buyer wants a steep discount!
		var buyer_discount: float = 0.65
		match customer_trait:
			"Greedy": buyer_discount = randf_range(0.45, 0.60)
			"Skeptical": buyer_discount = randf_range(0.55, 0.68)
			"Impatient": buyer_discount = randf_range(0.65, 0.75)
			"Generous": buyer_discount = randf_range(0.80, 0.90)
		current_price = roundf(real_fair_price * buyer_discount)

	_setup_3d_models()
	_update_ui()
	_play_dialogue(current_customer.get_dialog("greeting", I18n.current_language))

func _setup_3d_models() -> void:
	# Clear previous
	for ch in customer_anchor.get_children():
		ch.queue_free()
	for ch in item_anchor.get_children():
		ch.queue_free()

	# Instance customer
	var c_scene: PackedScene = AssetRegistry.get_model_scene(current_customer.model_id)
	if c_scene:
		customer_anchor.add_child(c_scene.instantiate())

	# Instance item
	var it_scene: PackedScene = AssetRegistry.get_model_scene(current_item.model_id)
	if it_scene:
		item_anchor.add_child(it_scene.instantiate())

func _setup_counter_props() -> void:
	# 1. Gothic Candelabra on left of counter
	var candelabra = AssetRegistry.get_model_scene("prop_candle")
	if candelabra:
		var c_inst = candelabra.instantiate()
		c_inst.position = Vector3(-0.42, 0.33, 0.08)
		c_inst.scale = Vector3(0.75, 0.75, 0.75)
		world_3d.add_child(c_inst)

	# 2. Antique Desk Bell on right of counter
	var bell = AssetRegistry.get_model_scene("prop_bell")
	if bell:
		var b_inst = bell.instantiate()
		b_inst.position = Vector3(0.44, 0.33, 0.14)
		b_inst.scale = Vector3(0.85, 0.85, 0.85)
		world_3d.add_child(b_inst)

	# 3. Open Ledger & Quill on right
	var ledger = AssetRegistry.get_model_scene("prop_ledger")
	if ledger:
		var l_inst = ledger.instantiate()
		l_inst.position = Vector3(0.42, 0.33, -0.06)
		l_inst.rotation_degrees = Vector3(0, -18, 0)
		l_inst.scale = Vector3(0.8, 0.8, 0.8)
		world_3d.add_child(l_inst)

	# 4. Shelf decors in background
	var shelf_l = AssetRegistry.get_model_scene("prop_shelf")
	if shelf_l:
		var s_inst = shelf_l.instantiate()
		s_inst.position = Vector3(-1.3, 0.75, -0.9)
		s_inst.scale = Vector3(0.9, 0.9, 0.9)
		world_3d.add_child(s_inst)

	var shelf_r = AssetRegistry.get_model_scene("prop_shelf")
	if shelf_r:
		var s_inst2 = shelf_r.instantiate()
		s_inst2.position = Vector3(1.3, 0.75, -0.9)
		s_inst2.rotation_degrees = Vector3(0, 180, 0)
		s_inst2.scale = Vector3(0.9, 0.9, 0.9)
		world_3d.add_child(s_inst2)

	# 5. Floating Dust Motes (CPUParticles3D)
	var dust := CPUParticles3D.new()
	dust.amount = 30
	dust.lifetime = 5.0
	dust.preprocess = 2.5
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(0.7, 0.4, 0.3)
	dust.gravity = Vector3(0, 0.008, 0)
	dust.initial_velocity_min = 0.005
	dust.initial_velocity_max = 0.015

	var dust_mat := StandardMaterial3D.new()
	dust_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dust_mat.albedo_color = Color(1.0, 0.82, 0.4, 0.35)
	dust_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var dust_mesh := SphereMesh.new()
	dust_mesh.radius = 0.003
	dust_mesh.height = 0.006
	dust_mesh.material = dust_mat
	dust.mesh = dust_mesh
	dust.position = Vector3(0, 0.65, -0.15)
	world_3d.add_child(dust)

func _update_ui() -> void:
	_update_topbar()
	var intent_label = "[SATICI]" if customer_intent == "SELL" else "[ALICI]"
	lbl_speaker.text = "%s %s (%s)" % [intent_label, current_customer.get_display_name(I18n.current_language), customer_trait]
	
	var fake_tag = " [SAHTE!]" if (has_inspected_current_item and not current_item.authenticity) else ""
	lbl_item_name.text = "%s%s (Kondisyon: %%%d)" % [current_item.get_display_name(I18n.current_language), fake_tag, int(current_item.condition)]
	
	var price_tag = "İstenen: 🪙 %d G" if customer_intent == "SELL" else "Teklif: 🪙 %d G"
	lbl_item_price.text = price_tag % int(current_price)
	patience_bar.value = current_patience

	# Dynamic color styling for patience bar
	var bar_sb := StyleBoxFlat.new()
	bar_sb.corner_radius_top_left = 4
	bar_sb.corner_radius_top_right = 4
	bar_sb.corner_radius_bottom_right = 4
	bar_sb.corner_radius_bottom_left = 4
	if current_patience > 60.0:
		bar_sb.bg_color = Color(0.2, 0.85, 0.4, 0.9)
	elif current_patience > 30.0:
		bar_sb.bg_color = Color(0.95, 0.75, 0.2, 0.9)
	else:
		bar_sb.bg_color = Color(0.9, 0.2, 0.2, 0.9)
	patience_bar.add_theme_stylebox_override("fill", bar_sb)

func _play_dialogue(text: String) -> void:
	lbl_dialogue.text = text
	AudioEngine.play_sfx("button_blip")

func _on_accept_pressed() -> void:
	if customer_intent == "SELL":
		if not GameState.remove_gold(current_price):
			_play_dialogue("Yeterli altının yok! Satıcı kaşlarını çatıyor.")
			AudioEngine.play_sfx("desk_slam")
			return

		GameState.add_to_inventory(current_item)
		AudioEngine.play_sfx("coin_jingle")

		if not current_item.authenticity:
			# Player got scammed by buying a fake at high price!
			_play_dialogue(current_customer.get_display_name(I18n.current_language) + ": (Sinsi sinsi sırıttı!) DİKKAT: Sahte antikayı fahiş fiyata aldın!")
			AudioEngine.play_sfx("fail_stinger")
		elif current_price <= real_fair_price * 0.85:
			_play_dialogue(current_customer.get_display_name(I18n.current_language) + ": 'Harika bir pazarlık oldu, altınlar için teşekkürler!'")
		else:
			_play_dialogue(current_customer.get_dialog("accept", I18n.current_language))

		await get_tree().create_timer(1.3).timeout
		_spawn_next_customer()
	else:
		# Player is selling to customer. Check if item is fake!
		if not current_item.authenticity:
			var catch_chance = 0.85 if customer_trait == "Skeptical" else 0.45
			if randf() < catch_chance:
				AudioEngine.play_sfx("desk_slam")
				GameState.add_gold(-25.0)
				GameState.reputation = clampi(GameState.reputation - 15, 0, 100)
				EventBus.reputation_changed.emit(GameState.reputation)
				_play_dialogue(current_customer.get_display_name(I18n.current_language) + ": 'Bu antika SAHTE! Bizi aptal mı sandın?!' (-15 İtibar, -25 G Ceza)")
				await get_tree().create_timer(2.0).timeout
				_spawn_next_customer()
				return

		GameState.add_gold(current_price)
		GameState.remove_from_inventory(current_item)
		AudioEngine.play_sfx("coin_jingle")

		if current_price >= real_fair_price * 1.15:
			_play_dialogue(current_customer.get_display_name(I18n.current_language) + ": 'Pahalıya geldi ama koleksiyonum için değer!'")
		else:
			_play_dialogue(current_customer.get_dialog("accept", I18n.current_language))

		await get_tree().create_timer(1.3).timeout
		_spawn_next_customer()

func _on_raise_pressed() -> void:
	if customer_intent == "SELL":
		_play_dialogue(current_customer.get_display_name(I18n.current_language) + ": 'Zaten ben satıyorum, bana zam mı yapacaksın?! İndirim iste!'")
		AudioEngine.play_sfx("button_blip")
		return

	# Trigger bargaining duel to raise selling price
	if duel_overlay:
		duel_overlay.start_duel(current_price, 1.25, customer_trait)

func _on_discount_pressed() -> void:
	if customer_intent == "SELL":
		# Player asks seller for discount
		var target_price = roundf(current_price * 0.80)
		var eval_res = Pricing.evaluate_offer(target_price, real_fair_price, "SELL", customer_trait, current_patience)
		current_patience -= eval_res["patience_penalty"]

		if eval_res["accepted"]:
			current_price = target_price
			_play_dialogue(current_customer.get_display_name(I18n.current_language) + ": 'Pekala... %d G'ye düşüyorum, anlaştık mı?'" % int(current_price))
		else:
			current_price = eval_res["counter_offer"]
			_play_dialogue(current_customer.get_display_name(I18n.current_language) + ": 'O kadar inemem! En son %d G olur.'" % int(current_price))
			AudioEngine.play_sfx("desk_slam")

		if current_patience <= 0.0:
			_play_dialogue(current_customer.get_display_name(I18n.current_language) + ": 'Sabrımı tükettin! Malımı başkasına satarım!'")
			AudioEngine.play_sfx("desk_slam")
			await get_tree().create_timer(1.2).timeout
			_spawn_next_customer()
			return
		_update_ui()
	else:
		current_price = roundf(current_price * 0.90)
		current_patience = clampf(current_patience + 20.0, 0.0, 100.0)
		_play_dialogue(current_customer.get_display_name(I18n.current_language) + ": 'İndirim için sağ ol! Bu fiyata daha sıcağım.'")
		_update_ui()

func _on_duel_completed(success: bool, multiplier: float) -> void:
	if success:
		current_price = roundf(current_price * multiplier)
		AudioEngine.play_sfx("success_stinger")
		_play_dialogue(current_customer.get_display_name(I18n.current_language) + ": 'Pekala... Etkileyici bir pazarlık, %d G olsun.'" % int(current_price))
	else:
		current_patience -= 35.0
		AudioEngine.play_sfx("desk_slam")
		_play_dialogue(current_customer.get_dialog("refuse", I18n.current_language))
		if current_patience <= 0.0:
			await get_tree().create_timer(1.2).timeout
			_spawn_next_customer()
			return
	_update_ui()

func _on_inspect_pressed() -> void:
	if inspection_overlay:
		inspection_overlay.open_inspection(current_item)
		current_patience -= 12.0
		_update_ui()

func _on_inspection_closed(flaws_found: int) -> void:
	has_inspected_current_item = true
	if flaws_found > 0:
		GameState.add_insight(flaws_found * 10)
		if not current_item.authenticity:
			current_price = roundf(real_fair_price * 0.85)
			_play_dialogue("Kusurları yakaladın: 'Bu parça sahte!' Satıcı kekeleyerek fiyatı %d G'ye kırdı!" % int(current_price))
			AudioEngine.play_sfx("success_stinger")
		else:
			_play_dialogue("Kusurları inceledin (+%d SP). Gerçek Değer: ~%d G." % [flaws_found * 10, int(real_fair_price)])
	else:
		_play_dialogue("İncelemeyi tamamladın. Tahmini piyasa değeri: ~%d G." % int(real_fair_price))
	_update_ui()

func _on_pawn_pressed() -> void:
	var terms = Pricing.calculate_pawn_terms(current_price)
	current_item.is_pawned = true
	current_item.pawn_days_left = terms["duration_days"]
	current_item.pawn_loan_amount = terms["loan_amount"]
	GameState.add_to_inventory(current_item)
	GameState.remove_gold(terms["loan_amount"])
	AudioEngine.play_sfx("coin_jingle")
	_spawn_next_customer()

func _end_day() -> void:
	GameState.is_night = true
	SaveSystem.save_game()
	get_tree().change_scene_to_file("res://src/scenes/NightSummary.tscn")
