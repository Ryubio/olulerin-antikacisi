extends Control
## Codex & Curiosity Collection Scene
## 3D rotatable viewer for all discovered curiosities and customer lore.

const ItemDataScript = preload("res://src/data/ItemData.gd")

@onready var item_list_box: VBoxContainer = $Panel/HBox/LeftPanel/Scroll/ItemList
@onready var lbl_name: Label = $Panel/HBox/RightPanel/LblName
@onready var lbl_story: Label = $Panel/HBox/RightPanel/LblStory
@onready var item_anchor: Node3D = $Panel/HBox/RightPanel/ViewportContainer/SubViewport/World/ItemAnchor
@onready var btn_back: Button = $BtnBack

var all_items: Array[ItemData] = []
var _is_dragging: bool = false
var _prev_pos: Vector2

func _ready() -> void:
	btn_back.pressed.connect(func(): get_tree().change_scene_to_file("res://src/scenes/MainMenu.tscn"))
	all_items = ContentDatabase.get_all_items()
	_populate_list()

func _process(delta: float) -> void:
	if item_anchor.get_child_count() > 0 and not _is_dragging:
		item_anchor.get_child(0).rotate_y(delta * 0.8)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_is_dragging = event.pressed
			_prev_pos = event.position
	elif event is InputEventMouseMotion and _is_dragging:
		var delta: Vector2 = event.position - _prev_pos
		_prev_pos = event.position
		if item_anchor.get_child_count() > 0:
			item_anchor.get_child(0).rotate_y(delta.x * 0.01)

func _populate_list() -> void:
	for ch in item_list_box.get_children():
		ch.queue_free()

	for it in all_items:
		var btn := Button.new()
		btn.text = it.get_display_name(I18n.current_language)
		btn.custom_minimum_size = Vector2(0, 50)
		btn.pressed.connect(func(): _show_item(it))
		item_list_box.add_child(btn)

	if not all_items.is_empty():
		_show_item(all_items[0])

func _show_item(it: ItemData) -> void:
	lbl_name.text = "%s (%s)" % [it.get_display_name(I18n.current_language), it.rarity]
	lbl_story.text = it.get_origin_story(I18n.current_language)

	for ch in item_anchor.get_children():
		ch.queue_free()

	var packed: PackedScene = AssetRegistry.get_model_scene(it.model_id)
	if packed:
		item_anchor.add_child(packed.instantiate())
