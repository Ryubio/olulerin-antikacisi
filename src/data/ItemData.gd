extends Resource
class_name ItemData
## Item data representation for "Ölülerin Antikacısı"

@export var id: String = ""
@export var name_tr: String = ""
@export var name_en: String = ""
@export var category: String = "Curio" # Weapon, Jewelry, Relic, Book, Vessel, Curio, Cursed
@export var era: String = "Ancient"    # Ancient, Medieval, Victorian, Eldritch
@export var rarity: String = "Common"  # Common, Rare, Epic, Relic
@export var base_value: float = 50.0
@export var authenticity: bool = true  # true = original, false = counterfeit
@export var condition: float = 80.0    # 0 to 100
@export var hidden_multiplier: float = 1.0 # Provenance / secret lore multiplier
@export var origin_story_tr: String = ""
@export var origin_story_en: String = ""
@export var model_id: String = ""
@export var is_restored: bool = false

# Array of flaws: [{ "name_tr": "...", "name_en": "...", "pos": Vector3(x,y,z), "radius": 0.2, "discovered": false }]
@export var flaws: Array[Dictionary] = []

# Pawn fields
@export var is_pawned: bool = false
@export var pawn_days_left: int = 0
@export var pawn_loan_amount: float = 0.0
@export var pawn_interest_rate: float = 0.20

func get_display_name(lang: String = "tr") -> String:
	return name_tr if lang == "tr" else name_en

func get_origin_story(lang: String = "tr") -> String:
	return origin_story_tr if lang == "tr" else origin_story_en

func duplicate_item() -> ItemData:
	var copy: ItemData = ItemData.new()
	copy.id = id
	copy.name_tr = name_tr
	copy.name_en = name_en
	copy.category = category
	copy.era = era
	copy.rarity = rarity
	copy.base_value = base_value
	copy.authenticity = authenticity
	copy.condition = condition
	copy.hidden_multiplier = hidden_multiplier
	copy.origin_story_tr = origin_story_tr
	copy.origin_story_en = origin_story_en
	copy.model_id = model_id
	copy.is_restored = is_restored
	copy.flaws = flaws.duplicate(true)
	copy.is_pawned = is_pawned
	copy.pawn_days_left = pawn_days_left
	copy.pawn_loan_amount = pawn_loan_amount
	copy.pawn_interest_rate = pawn_interest_rate
	return copy
