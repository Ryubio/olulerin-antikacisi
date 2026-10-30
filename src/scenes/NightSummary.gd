extends Control
## Night Summary Scene (Gün Sonu Özeti)

@onready var lbl_title: Label = $Panel/VBox/LblTitle
@onready var lbl_gold: Label = $Panel/VBox/LblGold
@onready var lbl_rent_info: Label = $Panel/VBox/LblRentInfo
@onready var btn_workshop: Button = $Panel/VBox/Actions/BtnWorkshop
@onready var btn_grimoire: Button = $Panel/VBox/Actions/BtnGrimoire
@onready var btn_black_market: Button = $Panel/VBox/Actions/BtnBlackMarket
@onready var btn_upgrade: Button = $Panel/VBox/Actions/BtnUpgrade
@onready var btn_next_day: Button = $Panel/VBox/BtnNextDay

func _ready() -> void:
	btn_workshop.pressed.connect(func(): get_tree().change_scene_to_file("res://src/scenes/Workshop.tscn"))
	btn_grimoire.pressed.connect(func(): get_tree().change_scene_to_file("res://src/scenes/Grimoire.tscn"))
	btn_black_market.pressed.connect(func(): get_tree().change_scene_to_file("res://src/scenes/BlackMarket.tscn"))
	btn_upgrade.pressed.connect(_on_upgrade_pressed)
	btn_next_day.pressed.connect(_on_next_day_pressed)

	_refresh_summary()

func _refresh_summary() -> void:
	lbl_title.text = "GÜN %d TAMAMLANDI" % GameState.day
	lbl_gold.text = "Mevcut Kasa: %d G | Sezgi: %d SP" % [int(GameState.gold), GameState.insight]

	var days_to_rent: int = 5 - (GameState.day % 5)
	if days_to_rent == 5:
		days_to_rent = 0
	lbl_rent_info.text = "Kira Gününe Kalan: %d Gün | Ceza (Strike): %d / 3" % [days_to_rent, GameState.strikes]

	btn_upgrade.text = "Dükkanı Yükselt (Kademe %d -> %d)" % [GameState.shop_tier, GameState.shop_tier + 1]
	btn_upgrade.disabled = (GameState.shop_tier >= 3)

func _on_upgrade_pressed() -> void:
	if GameState.upgrade_shop_tier():
		AudioEngine.play_sfx("success_stinger")
		_refresh_summary()
	else:
		AudioEngine.play_sfx("fail_stinger")

func _on_next_day_pressed() -> void:
	AudioEngine.play_sfx("button_blip")
	if GameState.day % 5 == 0:
		# Reaper Rent night!
		get_tree().change_scene_to_file("res://src/scenes/ReaperRent.tscn")
	else:
		GameState.advance_day()
		SaveSystem.save_game()
		get_tree().change_scene_to_file("res://src/scenes/Newspaper.tscn")
