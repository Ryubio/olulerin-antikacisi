extends Control
## 3D Magnifying Glass Inspection Mode (Ekspertiz & Büyüteç İnceleme)

signal inspection_closed(flaws_discovered: int)

const ItemDataScript = preload("res://src/data/ItemData.gd")

@onready var lens_rect: ColorRect = $LensRect
@onready var lbl_status: Label = $TopInfo/LblStatus
@onready var lbl_flaws_found: Label = $TopInfo/LblFlawsFound
@onready var btn_close: Button = $BtnClose
@onready var item_3d_anchor: Node3D = $SubViewportContainer/SubViewport/World/ItemAnchor

var current_item: ItemData
var flaws_found_count: int = 0
var _is_dragging_lens: bool = false

func _ready() -> void:
	visible = false
	btn_close.pressed.connect(_on_close_pressed)

func open_inspection(item: ItemData) -> void:
	current_item = item
	flaws_found_count = 0
	visible = true

	# Clear previous model
	for ch in item_3d_anchor.get_children():
		ch.queue_free()

	var packed: PackedScene = AssetRegistry.get_model_scene(current_item.model_id)
	if packed:
		var inst = packed.instantiate()
		item_3d_anchor.add_child(inst)

	_update_text()

func _update_text() -> void:
	lbl_status.text = "%s - İnceleme Modu" % current_item.get_display_name(I18n.current_language)
	lbl_flaws_found.text = "Tespit Edilen Kusurlar: %d / %d" % [flaws_found_count, current_item.flaws.size()]

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_is_dragging_lens = event.pressed
	elif event is InputEventMouseMotion and _is_dragging_lens:
		lens_rect.position = event.position - (lens_rect.size * 0.5)
		_check_hotspots_under_lens(event.position)

func _check_hotspots_under_lens(mouse_pos: Vector2) -> void:
	if not current_item:
		return
	# Check if near center of screen where 3D item is located
	var screen_center: Vector2 = size * 0.5
	var dist_to_center: float = mouse_pos.distance_to(screen_center)

	if dist_to_center < 120.0:
		for flaw in current_item.flaws:
			if not flaw.get("discovered", false):
				flaw["discovered"] = true
				flaws_found_count += 1
				AudioEngine.play_sfx("register_ding")
				_update_text()

func _on_close_pressed() -> void:
	visible = false
	inspection_closed.emit(flaws_found_count)
