extends Control
## Restoration Workshop Scene (Restorasyon Atölyesi)

const ItemDataScript = preload("res://src/data/ItemData.gd")

@onready var item_list_container: VBoxContainer = $Panel/HBox/LeftPanel/Scroll/ItemList
@onready var lbl_selected_info: Label = $Panel/HBox/RightPanel/LblSelectedInfo
@onready var btn_scrub: Button = $Panel/HBox/RightPanel/BtnScrub
@onready var btn_polish: Button = $Panel/HBox/RightPanel/BtnPolish
@onready var btn_purify: Button = $Panel/HBox/RightPanel/BtnPurify
@onready var progress_bar: ProgressBar = $Panel/HBox/RightPanel/ConditionProgress
@onready var btn_back: Button = $BtnBack

var selected_item: ItemData

func _ready() -> void:
	btn_back.pressed.connect(func(): get_tree().change_scene_to_file("res://src/scenes/NightSummary.tscn"))
	btn_scrub.pressed.connect(_on_scrub_pressed)
	btn_polish.pressed.connect(_on_polish_pressed)
	btn_purify.pressed.connect(_on_purify_pressed)

	_populate_item_list()

func _populate_item_list() -> void:
	for ch in item_list_container.get_children():
		ch.queue_free()

	for it in GameState.inventory:
		var btn := Button.new()
		btn.text = "%s (Kondisyon: %d%%)" % [it.get_display_name(I18n.current_language), int(it.condition)]
		btn.custom_minimum_size = Vector2(0, 50)
		btn.pressed.connect(func(): _select_item(it))
		item_list_container.add_child(btn)

	if not GameState.inventory.is_empty():
		_select_item(GameState.inventory[0])
	else:
		lbl_selected_info.text = "Envanterde tamir edilecek eşya yok."
		btn_scrub.disabled = true
		btn_polish.disabled = true
		btn_purify.disabled = true

func _select_item(it: ItemData) -> void:
	selected_item = it
	btn_scrub.disabled = (it.condition >= 90.0)
	btn_polish.disabled = (it.condition < 80.0 or it.condition >= 100.0)
	btn_purify.disabled = (not it.category == "Cursed" or it.is_restored)

	progress_bar.value = it.condition
	lbl_selected_info.text = "%s\nKategori: %s\nKondisyon: %d%%\nTemel Değer: %d G" % [
		it.get_display_name(I18n.current_language),
		it.category,
		int(it.condition),
		int(it.base_value)
	]

func _on_scrub_pressed() -> void:
	if not selected_item:
		return
	AudioEngine.play_sfx("restoration_scrub")
	selected_item.condition = minf(100.0, selected_item.condition + 15.0)
	_select_item(selected_item)

func _on_polish_pressed() -> void:
	if not selected_item:
		return
	AudioEngine.play_sfx("restoration_polish")
	selected_item.condition = minf(100.0, selected_item.condition + 10.0)
	_select_item(selected_item)

func _on_purify_pressed() -> void:
	if not selected_item:
		return
	AudioEngine.play_sfx("curse_purify")
	selected_item.is_restored = true
	selected_item.base_value = roundf(selected_item.base_value * 1.5)
	_select_item(selected_item)
