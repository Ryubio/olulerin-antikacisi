extends Node
## Internationalization singleton for "Ölülerin Antikacısı"

@export var current_language: String = "tr"

func _ready() -> void:
	set_language(current_language)

func set_language(locale: String) -> void:
	current_language = locale
	TranslationServer.set_locale(locale)
	EventBus.language_changed.emit(locale)

func get_current_language() -> String:
	return current_language

func get_tr(key: String) -> String:
	return tr(key)
