extends Resource
class_name NewsEntry
## Newspaper article, satirical obituaries, and market modifiers

@export var headline_tr: String = ""
@export var headline_en: String = ""
@export var obituary_tr: String = ""
@export var obituary_en: String = ""
@export var category_modifier: String = "" # e.g. "Relic", "Weapon"
@export var trend_multiplier: float = 1.0  # e.g. 1.35 (+35%)
