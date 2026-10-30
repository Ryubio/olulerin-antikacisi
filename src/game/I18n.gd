extends Node

@export var current_language: String = "tr"

func set_language(locale: String) -> void:
    current_language = locale

func get_current_language() -> String:
    return current_language

func get_tr(key: String) -> String:
    if current_language == "tr":
        return TR[key]
    elif current_language == "en":
        return EN[key]
    return key
