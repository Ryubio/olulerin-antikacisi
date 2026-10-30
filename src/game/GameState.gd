extends Node

@export var gold: float = 150.0
@export var insight: int = 0
@export var day: int = 1
@export var is_night: bool = false
@export var shop_tier: int = 1
@export var strikes: int = 0
@export var reputation: int = 50
@export var inventory: Array[ItemData] = []
@export var pedestals: Array[ItemData] = []
@export var daily_rent_due_day: int = 5
@export var current_rent_amount: float = 100.0

signal gold_changed(new_gold: float)
signal insight_changed(new_insight: int)
signal reputation_changed(new_reputation: int)

func add_gold(amount: float) -> void:
    gold += amount
    emit_signal("gold_changed", gold)

func remove_gold(amount: float) -> bool:
    if gold >= amount:
        gold -= amount
        emit_signal("gold_changed", gold)
        return true
    return false

func add_insight(amount: int) -> void:
    insight += amount
    emit_signal("insight_changed", insight)

func remove_insight(amount: int) -> bool:
    if insight >= amount:
        insight -= amount
        emit_signal("insight_changed", insight)
        return true
    return false

func add_to_inventory(item: ItemData) -> bool:
    if shop_tier == 1 and inventory.size() >= 10:
        return false
    if shop_tier == 2 and inventory.size() >= 20:
        return false
    if shop_tier == 3 and inventory.size() >= 30:
        return false
    inventory.append(item)
    return true

func remove_from_inventory(item: ItemData) -> bool:
    if inventory.contains(item):
        inventory.erase(item)
        return true
    return false

func advance_day() -> void:
    day += 1
    if day == daily_rent_due_day:
        if strikes < 3:
            strikes += 1
        else:
            emit_signal("eviction")
    emit_signal("day_changed", day)

func add_strike() -> void:
    if strikes < 3:
        strikes += 1
        emit_signal("strikes_changed", strikes)
