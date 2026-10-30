extends Control
## Settings Scene (Ayarlar)

@onready var slider_master: HSlider = $Panel/VBox/Grid/SliderMaster
@onready var slider_music: HSlider = $Panel/VBox/Grid/SliderMusic
@onready var slider_sfx: HSlider = $Panel/VBox/Grid/SliderSFX
@onready var btn_lang_tr: Button = $Panel/VBox/LangBox/BtnTR
@onready var btn_lang_en: Button = $Panel/VBox/LangBox/BtnEN
@onready var check_motion: CheckBox = $Panel/VBox/CheckMotion
@onready var check_crt: CheckBox = $Panel/VBox/CheckCRT
@onready var btn_reset_save: Button = $Panel/VBox/BtnResetSave
@onready var btn_back: Button = $BtnBack

func _ready() -> void:
	btn_back.pressed.connect(func(): get_tree().change_scene_to_file("res://src/scenes/MainMenu.tscn"))

	slider_master.value = db_to_linear(AudioServer.get_bus_volume_db(0))
	slider_music.value = db_to_linear(AudioServer.get_bus_volume_db(1))
	slider_sfx.value = db_to_linear(AudioServer.get_bus_volume_db(2))

	slider_master.value_changed.connect(func(val): AudioServer.set_bus_volume_db(0, linear_to_db(val)))
	slider_music.value_changed.connect(func(val): AudioServer.set_bus_volume_db(1, linear_to_db(val)))
	slider_sfx.value_changed.connect(func(val): AudioServer.set_bus_volume_db(2, linear_to_db(val)))

	btn_lang_tr.pressed.connect(func(): I18n.set_language("tr"))
	btn_lang_en.pressed.connect(func(): I18n.set_language("en"))

	btn_reset_save.pressed.connect(_on_reset_save_pressed)

func _on_reset_save_pressed() -> void:
	SaveSystem.delete_save()
	AudioEngine.play_sfx("fail_stinger")
	btn_reset_save.text = "Kayıt Sıfırlandı!"
	btn_reset_save.disabled = true
