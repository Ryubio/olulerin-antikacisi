extends Control
## Night Black Market Scene (Kara Borsa)
## High risk / high reward stock purchases with risk of buying fakes.

const ItemDataScript = preload("res://src/data/ItemData.gd")

@onready var market_list: VBoxContainer = $Panel/VBox/Scroll/ItemList
@onready var lbl_gold: Label = $Panel/VBox/LblGold
@onready var btn_back: Button = $BtnBack

var market_items: Array[ItemData] = []

func _ready() -> void:
	btn_back.pressed.connect(func(): get_tree().change_scene_to_file("res://src/scenes/NightSummary.tscn"))
	_generate_stock()
	_render_stock()

func _generate_stock() -> void:
	var all_items: Array[ItemData] = ContentDatabase.get_all_items()
	market_items.clear()
	for i in range(4):
		var it: ItemData = all_items[randi() % all_items.size()].duplicate_item()
		# 35% chance to be a counterfeit sold as real
		if randf() < 0.35:
			it.authenticity = false
		market_items.append(it)

func _render_stock() -> void:
	lbl_gold.text = "Mevcut Altın: %d G" % int(GameState.gold)

	for ch in market_list.get_children():
		ch.queue_free()

	for it in market_items:
		var panel := PanelContainer.new()
		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 20)

		var cost: float = roundf(it.base_value * 0.70) # Discounted price

		var lbl := Label.new()
		lbl.text = "%s (%s) - %d G" % [it.get_display_name(I18n.current_language), it.rarity, int(cost)]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 22)

		var btn_buy := Button.new()
		btn_buy.text = "Satın Al"
		btn_buy.custom_minimum_size = Vector2(140, 50)
		btn_buy.disabled = (GameState.gold < cost)
		btn_buy.pressed.connect(func(): _buy_item(it, cost, panel))

		hbox.add_child(lbl)
		hbox.add_child(btn_buy)
		panel.add_child(hbox)
		market_list.add_child(panel)

func _buy_item(it: ItemData, cost: float, panel: Node) -> void:
	if GameState.remove_gold(cost):
		GameState.add_to_inventory(it)
		market_items.erase(it)
		panel.queue_free()
		AudioEngine.play_sfx("coin_jingle")
		_render_stock()
