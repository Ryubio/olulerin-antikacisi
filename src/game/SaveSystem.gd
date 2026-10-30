extends Node
## Atomic SaveSystem singleton for "Ölülerin Antikacısı"

const SAVE_PATH: String = "user://savegame.json"
const TEMP_PATH: String = "user://savegame.tmp"
const ItemDataScript = preload("res://src/data/ItemData.gd")

func save_game() -> bool:
	var inv_list: Array = []
	for it in GameState.inventory:
		if it:
			inv_list.append(it.to_dict())

	var ped_list: Array = []
	for it in GameState.pedestals:
		if it:
			ped_list.append(it.to_dict())

	var save_data: Dictionary = {
		"version": 1,
		"gold": GameState.gold,
		"insight": GameState.insight,
		"day": GameState.day,
		"is_night": GameState.is_night,
		"shop_tier": GameState.shop_tier,
		"strikes": GameState.strikes,
		"reputation": GameState.reputation,
		"inventory": inv_list,
		"pedestals": ped_list,
		"daily_rent_due_day": GameState.daily_rent_due_day,
		"current_rent_amount": GameState.current_rent_amount
	}

	var json_string: String = JSON.stringify(save_data, "\t")
	var file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if not file:
		return false
	file.store_string(json_string)
	file.close()

	var dir := DirAccess.open("user://")
	if not dir:
		return false

	if dir.file_exists("savegame.json"):
		dir.remove("savegame.json")

	var err := dir.rename("savegame.tmp", "savegame.json")
	return err == OK

func load_game() -> bool:
	if not has_save_file():
		return false

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return false

	var json_text: String = file.get_as_text()
	file.close()

	var parsed = JSON.parse_string(json_text)
	if not parsed or typeof(parsed) != TYPE_DICTIONARY:
		return false

	var data: Dictionary = parsed
	GameState.gold = float(data.get("gold", 150.0))
	GameState.insight = int(data.get("insight", 0))
	GameState.day = int(data.get("day", 1))
	GameState.is_night = bool(data.get("is_night", false))
	GameState.shop_tier = int(data.get("shop_tier", 1))
	GameState.strikes = int(data.get("strikes", 0))
	GameState.reputation = int(data.get("reputation", 50))
	GameState.daily_rent_due_day = int(data.get("daily_rent_due_day", 5))
	GameState.current_rent_amount = float(data.get("current_rent_amount", 100.0))

	GameState.inventory.clear()
	var raw_inv: Array = data.get("inventory", [])
	for item_dict in raw_inv:
		if typeof(item_dict) == TYPE_DICTIONARY:
			GameState.inventory.append(ItemDataScript.from_dict(item_dict))

	GameState.pedestals.clear()
	var raw_ped: Array = data.get("pedestals", [])
	for item_dict in raw_ped:
		if typeof(item_dict) == TYPE_DICTIONARY:
			GameState.pedestals.append(ItemDataScript.from_dict(item_dict))

	return true

func has_save_file() -> bool:
	var dir := DirAccess.open("user://")
	if not dir:
		return false
	return dir.file_exists("savegame.json")

func delete_save() -> void:
	var dir := DirAccess.open("user://")
	if dir and dir.file_exists("savegame.json"):
		dir.remove("savegame.json")
