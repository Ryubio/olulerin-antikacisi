extends Control
## Main Menu for "Ölülerin Antikacısı"

@onready var title_label: Label = $UI/TitleBox/TitleLabel
@onready var btn_new_game: Button = $UI/MenuBox/BtnNewGame
@onready var btn_continue: Button = $UI/MenuBox/BtnContinue
@onready var btn_settings: Button = $UI/MenuBox/BtnSettings
@onready var btn_codex: Button = $UI/MenuBox/BtnCodex
@onready var btn_exit: Button = $UI/MenuBox/BtnExit
@onready var btn_lang_tr: Button = $UI/LangBox/BtnTR
@onready var btn_lang_en: Button = $UI/LangBox/BtnEN
@onready var center_relic: Node3D = $SubViewportContainer/SubViewport/World3D/CenterRelic

func _ready() -> void:
	btn_new_game.pressed.connect(_on_new_game_pressed)
	btn_continue.pressed.connect(_on_continue_pressed)
	btn_settings.pressed.connect(_on_settings_pressed)
	btn_codex.pressed.connect(_on_codex_pressed)
	btn_exit.pressed.connect(_on_exit_pressed)

	btn_lang_tr.pressed.connect(func(): I18n.set_language("tr"); _refresh_texts())
	btn_lang_en.pressed.connect(func(): I18n.set_language("en"); _refresh_texts())

	btn_continue.disabled = not SaveSystem.has_save_file()
	_refresh_texts()

func _process(delta: float) -> void:
	if center_relic:
		center_relic.rotate_y(delta * 0.7)

func _refresh_texts() -> void:
	title_label.text = tr("APP_TITLE")
	btn_new_game.text = tr("BTN_NEW_GAME")
	btn_continue.text = tr("BTN_CONTINUE")
	btn_settings.text = tr("BTN_SETTINGS")
	btn_codex.text = tr("BTN_CODEX")
	btn_exit.text = tr("BTN_EXIT")

func _on_new_game_pressed() -> void:
	AudioEngine.play_sfx("button_blip")
	GameState.gold = 150.0
	GameState.insight = 0
	GameState.day = 1
	GameState.is_night = false
	GameState.shop_tier = 1
	GameState.strikes = 0
	GameState.reputation = 50
	GameState.inventory.clear()

	var all_items: Array[ItemData] = ContentDatabase.get_all_items()
	if all_items.size() >= 3:
		GameState.add_to_inventory(all_items[0].duplicate_item())
		GameState.add_to_inventory(all_items[6].duplicate_item()) # sickle
		GameState.add_to_inventory(all_items[9].duplicate_item()) # vial

	SaveSystem.save_game()
	get_tree().change_scene_to_file("res://src/scenes/Newspaper.tscn")

func _on_continue_pressed() -> void:
	AudioEngine.play_sfx("button_blip")
	if SaveSystem.load_game():
		if GameState.is_night:
			get_tree().change_scene_to_file("res://src/scenes/NightSummary.tscn")
		else:
			get_tree().change_scene_to_file("res://src/scenes/ShopCounter.tscn")

func _on_settings_pressed() -> void:
	AudioEngine.play_sfx("button_blip")
	get_tree().change_scene_to_file("res://src/scenes/Settings.tscn")

func _on_codex_pressed() -> void:
	AudioEngine.play_sfx("button_blip")
	get_tree().change_scene_to_file("res://src/scenes/Codex.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()
