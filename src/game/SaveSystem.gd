extends Node

func save_game() -> bool:
    var file = FileAccess.open("user://savegame.tmp", FileAccess.WRITE)
    if not file:
        return false
    var save_data = {
        "gold": gold,
        "insight": insight,
        "day": day,
        "is_night": is_night,
        "shop_tier": shop_tier,
        "strikes": strikes,
        "reputation": reputation,
        "inventory": [item.to_dict() for item in inventory],
        "pedestals": [item.to_dict() for item in pedestals],
        "daily_rent_due_day": daily_rent_due_day,
        "current_rent_amount": current_rent_amount
    }
    var json_string = JSON.print(save_data)
    file.store_string(json_string)
    file.close()
    var dir = DirAccess.open("user://")
    if not dir:
        return false
    dir.rename("user://savegame.tmp", "user://savegame.json")
    dir.close()
    return true

func load_game() -> bool:
    if not has_save_file():
        return false
    var file = FileAccess.open("user://savegame.json", FileAccess.READ)
    if not file:
        return false
    var json_string = file.get_as_text()
    file.close()
    var save_data = JSON.parse(json_string).result
    gold = save_data["gold"]
    insight = save_data["insight"]
    day = save_data["day"]
    is_night = save_data["is_night"]
    shop_tier = save_data["shop_tier"]
    strikes = save_data["strikes"]
    reputation = save_data["reputation"]
    inventory = [ItemData.from_dict(item) for item in save_data["inventory"]]
    pedestals = [ItemData.from_dict(item) for item in save_data["pedestals"]]
    daily_rent_due_day = save_data["daily_rent_due_day"]
    current_rent_amount = save_data["current_rent_amount"]
    return true

func has_save_file() -> bool:
    var dir = DirAccess.open("user://")
    if not dir:
        return false
    return dir.file_exists("user://savegame.json")

func delete_save() -> void:
    var dir = DirAccess.open("user://")
    if not dir:
        return
    dir.remove("user://savegame.json")
    dir.close()
