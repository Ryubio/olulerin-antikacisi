extends Resource
class_name RandomEvent
## Daily story events and gameplay modifiers

@export var id: String = ""
@export var title_tr: String = ""
@export var title_en: String = ""
@export var desc_tr: String = ""
@export var desc_en: String = ""
@export var effect_type: String = "" # "gold", "patience_mod", "vip_chance", "cost_mod"
@export var effect_value: float = 0.0
