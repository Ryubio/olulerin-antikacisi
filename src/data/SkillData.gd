extends Resource
class_name SkillData
## Grimoire skill representation

@export var id: String = ""
@export var name_tr: String = ""
@export var name_en: String = ""
@export var desc_tr: String = ""
@export var desc_en: String = ""
@export var max_level: int = 5
@export var current_level: int = 0
@export var costs: Array[int] = [10, 25, 50, 100, 200]

func get_next_cost() -> int:
	if current_level >= max_level:
		return -1
	return costs[current_level]

func can_upgrade(available_insight: int) -> bool:
	var cost: int = get_next_cost()
	return cost > 0 and available_insight >= cost
