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
@onready var lbl_gold: Label = $UI/TopBar/GoldBox/LblGold
@onready var lbl_insight: Label = $UI/TopBar/InsightBox/LblInsight
@onready var lbl_day: Label = $UI/TopBar/DayBox/LblDay
@onready var lbl_reputation: Label = $UI/TopBar/RepBox/LblRep

@onready var dialogue_box: PanelContainer = $UI/DialoguePanel
@onready var lbl_dialogue: Label = $UI/DialoguePanel/Margin/VBox/LblText
@onready var lbl_speaker: Label = $UI/DialoguePanel/Margin/VBox/LblSpeaker
@onready var patience_bar: ProgressBar = $UI/DialoguePanel/Margin/VBox/PatienceBar

@onready var item_info_panel: PanelContainer = $UI/ItemPanel
@onready var lbl_item_name: Label = $UI/ItemPanel/Margin/VBox/LblItemName
@onready var lbl_item_price: Label = $UI/ItemPanel/Margin/VBox/LblPrice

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
var current_patience: float = 100.0
var customer_intent: String = "SELL" # or "BUY"
var customer_trait: String = "Greedy"
var customers_today: int = 0
var max_customers_today: int = 5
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

	_update_topbar()
	_spawn_next_customer()

func _process(delta: float) -> void:
	# 1. Subtle camera breathing
	var t: float = Time.get_ticks_msec() / 1000.0
	camera_3d.position.y = 1.35 + sin(t * 1.5) * 0.02
	# 2. Candle flicker
	candle_light.light_energy = 1.2 + sin(t * 12.0) * 0.15 + (randf() - 0.5) * 0.08
	# 3. Customer idle bobbing
	if customer_anchor.get_child_count() > 0:
		var c_node = customer_anchor.get_child(0)
		c_node.position.y = sin(t * 2.0) * 0.03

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
	lbl_gold.text = "%d G" % int(GameState.gold)
	lbl_insight.text = "%d SP" % GameState.insight
	lbl_day.text = "%s %d" % [tr("LABEL_DAY"), GameState.day]
	lbl_reputation.text = "%s %d%%" % [tr("LABEL_REPUTATION"), GameState.reputation]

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
	customer_intent = "SELL" if randf() < 0.6 else "BUY"

	# Select item
	var all_items: Array[ItemData] = ContentDatabase.get_all_items()
	if customer_intent == "BUY" and not GameState.inventory.is_empty():
		current_item = GameState.inventory[randi() % GameState.inventory.size()]
	else:
		customer_intent = "SELL"
		current_item = all_items[randi() % all_items.size()].duplicate_item()

	current_price = Pricing.calculate_fair_value(current_item.base_value, current_item.condition, current_item.authenticity)
	if customer_intent == "SELL":
		current_price = roundf(current_price * 0.85)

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

func _update_ui() -> void:
	_update_topbar()
	lbl_speaker.text = "%s (%s)" % [current_customer.get_display_name(I18n.current_language), customer_trait]
	lbl_item_name.text = current_item.get_display_name(I18n.current_language)
	lbl_item_price.text = "%d G" % int(current_price)
	patience_bar.value = current_patience

func _play_dialogue(text: String) -> void:
	lbl_dialogue.text = text
	AudioEngine.play_sfx("button_blip")

func _on_accept_pressed() -> void:
	if customer_intent == "SELL":
		if GameState.remove_gold(current_price):
			GameState.add_to_inventory(current_item)
			AudioEngine.play_sfx("coin_jingle")
			_play_dialogue(current_customer.get_dialog("accept", I18n.current_language))
			await get_tree().create_timer(1.2).timeout
			_spawn_next_customer()
		else:
			_play_dialogue("Yeterli altının yok!")
	else:
		GameState.add_gold(current_price)
		GameState.remove_from_inventory(current_item)
		AudioEngine.play_sfx("coin_jingle")
		_play_dialogue(current_customer.get_dialog("accept", I18n.current_language))
		await get_tree().create_timer(1.2).timeout
		_spawn_next_customer()

func _on_raise_pressed() -> void:
	# Trigger bargaining duel to raise price
	if duel_overlay:
		duel_overlay.start_duel(current_price, 1.25, customer_trait)

func _on_discount_pressed() -> void:
	current_price = roundf(current_price * 0.80)
	current_patience = clampf(current_patience + 15.0, 0.0, 100.0)
	_update_ui()
	_play_dialogue(current_customer.get_dialog("haggle", I18n.current_language))

func _on_duel_completed(success: bool, multiplier: float) -> void:
	if success:
		current_price = roundf(current_price * multiplier)
		AudioEngine.play_sfx("success_stinger")
		_play_dialogue("Pekala... Bu fiyata razıyım.")
	else:
		current_patience -= 30.0
		AudioEngine.play_sfx("desk_slam")
		_play_dialogue(current_customer.get_dialog("refuse", I18n.current_language))
		if current_patience <= 0.0:
			await get_tree().create_timer(1.0).timeout
			_spawn_next_customer()
			return
	_update_ui()

func _on_inspect_pressed() -> void:
	if inspection_overlay:
		inspection_overlay.open_inspection(current_item)
		current_patience -= 10.0
		_update_ui()

func _on_inspection_closed(flaws_found: int) -> void:
	if flaws_found > 0:
		GameState.add_insight(flaws_found * 5)
		_play_dialogue("Kusurları fark ettin! (Sezgi Puanı kazanıldı)")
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
