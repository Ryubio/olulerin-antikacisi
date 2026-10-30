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

# Array of flaws: [{ "name_tr": "...", "name_en": "...", "pos_x": 0.0, "pos_y": 0.0, "pos_z": 0.0, "radius": 0.2, "discovered": false }]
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

func to_dict() -> Dictionary:
	return {
		"id": id,
		"name_tr": name_tr,
		"name_en": name_en,
		"category": category,
		"era": era,
		"rarity": rarity,
		"base_value": base_value,
		"authenticity": authenticity,
		"condition": condition,
		"hidden_multiplier": hidden_multiplier,
		"origin_story_tr": origin_story_tr,
		"origin_story_en": origin_story_en,
		"model_id": model_id,
		"is_restored": is_restored,
		"flaws": flaws,
		"is_pawned": is_pawned,
		"pawn_days_left": pawn_days_left,
		"pawn_loan_amount": pawn_loan_amount,
		"pawn_interest_rate": pawn_interest_rate
	}

static func from_dict(d: Dictionary) -> ItemData:
	var it: ItemData = ItemData.new()
	it.id = d.get("id", "")
	it.name_tr = d.get("name_tr", "")
	it.name_en = d.get("name_en", "")
	it.category = d.get("category", "Curio")
	it.era = d.get("era", "Ancient")
	it.rarity = d.get("rarity", "Common")
	it.base_value = float(d.get("base_value", 50.0))
	it.authenticity = bool(d.get("authenticity", true))
	it.condition = float(d.get("condition", 80.0))
	it.hidden_multiplier = float(d.get("hidden_multiplier", 1.0))
	it.origin_story_tr = d.get("origin_story_tr", "")
	it.origin_story_en = d.get("origin_story_en", "")
	it.model_id = d.get("model_id", "")
	it.is_restored = bool(d.get("is_restored", false))
	it.flaws = d.get("flaws", [])
	it.is_pawned = bool(d.get("is_pawned", false))
	it.pawn_days_left = int(d.get("pawn_days_left", 0))
	it.pawn_loan_amount = float(d.get("pawn_loan_amount", 0.0))
	it.pawn_interest_rate = float(d.get("pawn_interest_rate", 0.20))
	return it
