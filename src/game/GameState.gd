extends Node
## Central GameState singleton for "Ölülerin Antikacısı"

const ItemDataScript = preload("res://src/data/ItemData.gd")

@export var gold: float = 150.0
@export var insight: int = 0
@export var day: int = 1
@export var is_night: bool = false
@export var shop_tier: int = 1 # 1: Humble Cellar, 2: Warm Heirloom Room, 3: Necro Palace
@export var strikes: int = 0   # Eviction strikes (3 strikes = game over)
@export var reputation: int = 50 # 0 to 100
@export var inventory: Array[ItemData] = []
@export var pedestals: Array[ItemData] = []
@export var daily_rent_due_day: int = 5
@export var current_rent_amount: float = 100.0

func _ready() -> void:
	pass

func add_gold(amount: float) -> void:
	gold += amount
	EventBus.gold_changed.emit(gold)

func remove_gold(amount: float) -> bool:
	if gold >= amount:
		gold -= amount
		EventBus.gold_changed.emit(gold)
		return true
	return false

func add_insight(amount: int) -> void:
	insight += amount
	EventBus.insight_changed.emit(insight)

func remove_insight(amount: int) -> bool:
	if insight >= amount:
		insight -= amount
		EventBus.insight_changed.emit(insight)
		return true
	return false

func add_reputation(amount: int) -> void:
	reputation = clampi(reputation + amount, 0, 100)
	EventBus.reputation_changed.emit(reputation)

func remove_reputation(amount: int) -> void:
	reputation = clampi(reputation - amount, 0, 100)
	EventBus.reputation_changed.emit(reputation)

func get_max_inventory_capacity() -> int:
	match shop_tier:
		1: return 10
		2: return 20
		3: return 35
		_: return 10

func add_to_inventory(item: ItemData) -> bool:
	if inventory.size() >= get_max_inventory_capacity():
		return false
	inventory.append(item)
	return true

func remove_from_inventory(item: ItemData) -> bool:
	if inventory.has(item):
		inventory.erase(item)
		return true
	return false

func advance_day() -> void:
	day += 1
	is_night = false
	EventBus.day_started.emit(day)
	if day % 5 == 0:
		EventBus.rent_due_warning.emit(0, current_rent_amount)

func add_strike() -> void:
	strikes += 1
	EventBus.strike_received.emit(strikes)
	if strikes >= 3:
		EventBus.game_over_triggered.emit("EVICTED_BY_REAPER")

func upgrade_shop_tier() -> bool:
	var cost: float = 500.0 if shop_tier == 1 else 1500.0
	if shop_tier < 3 and remove_gold(cost):
		shop_tier += 1
		EventBus.shop_tier_upgraded.emit(shop_tier)
		return true
	return false
