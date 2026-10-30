extends Resource
class_name CustomerArchetype
## Customer archetype and personality configuration

@export var id: String = ""
@export var name_tr: String = ""
@export var name_en: String = ""
@export var model_id: String = ""
@export var base_patience: float = 100.0
@export var preferred_categories: Array = []
@export var preferred_eras: Array = []

# Dialog tables: Dictionary of Array[String]
# keys: greeting, haggle, accept, refuse, angry, lie
@export var dialog_tr: Dictionary = {}
@export var dialog_en: Dictionary = {}

func get_display_name(lang: String = "tr") -> String:
	return name_tr if lang == "tr" else name_en

func get_dialog(situation: String, lang: String = "tr") -> String:
	var dict: Dictionary = dialog_tr if lang == "tr" else dialog_en
	if dict.has(situation):
		var list: Array = dict[situation]
		if not list.is_empty():
			var idx: int = randi() % list.size()
			return list[idx]
	return "..."
