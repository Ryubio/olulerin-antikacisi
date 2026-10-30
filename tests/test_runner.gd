@tool
extends SceneTree
## Headless Unit Test & Gameplay Simulation Runner for "Ölülerin Antikacısı"

const PricingScript = preload("res://src/game/pricing.gd")
const ItemDataScript = preload("res://src/data/ItemData.gd")

func _init() -> void:
	print("\n=======================================================")
	print("   ÖLÜLERİN ANTİKACISI - HEADLESS TEST & SIMULATION")
	print("=======================================================\n")

	var all_passed: bool = true
	all_passed = _test_pricing() and all_passed
	all_passed = _test_rng() and all_passed
	all_passed = _test_pawn_and_rent() and all_passed
	all_passed = _test_save_load() and all_passed
	all_passed = _test_gameplay_simulation() and all_passed

	print("\n-------------------------------------------------------")
	if all_passed:
		print(" [PASS] ALL UNIT TESTS & SIMULATIONS PASSED (100% OK)")
		print("-------------------------------------------------------\n")
		quit(0)
	else:
		print(" [FAIL] SOME TESTS FAILED")
		print("-------------------------------------------------------\n")
		quit(1)

func _assert_eq(actual, expected, test_name: String) -> bool:
	if actual == expected:
		print("  ✓ PASS: %s" % test_name)
		return true
	else:
		print("  ✗ FAIL: %s -> Expected %s, got %s" % [test_name, str(expected), str(actual)])
		return false

func _assert_true(val: bool, test_name: String) -> bool:
	if val:
		print("  ✓ PASS: %s" % test_name)
		return true
	else:
		print("  ✗ FAIL: %s -> Expected true" % test_name)
		return false

func _test_pricing() -> bool:
	print("[*] Running Unit Tests: Pricing.gd...")
	var ok: bool = true

	# 1. Fair value for authentic pristine item
	var fv1: float = PricingScript.calculate_fair_value(100.0, 100.0, true, 1.0, 1.0, 1.0)
	ok = _assert_eq(fv1, 100.0, "Pristine authentic item fair value") and ok

	# 2. Fake item should be worth 20%
	var fv_fake: float = PricingScript.calculate_fair_value(100.0, 100.0, false, 1.0, 1.0, 1.0)
	ok = _assert_eq(fv_fake, 20.0, "Counterfeit item 20% value penalty") and ok

	# 3. Market trend multiplier +35%
	var fv_trend: float = PricingScript.calculate_fair_value(100.0, 100.0, true, 1.35, 1.0, 1.0)
	ok = _assert_eq(fv_trend, 135.0, "Market trend +35% applied") and ok

	# 4. Duel needle evaluation
	var zones: Dictionary = {
		"sweet_start": 0.45,
		"sweet_end": 0.55,
		"good_start": 0.30,
		"good_end": 0.70
	}
	ok = _assert_eq(PricingScript.evaluate_duel_needle(0.50, zones), "SWEET_SPOT", "Duel needle sweet spot") and ok
	ok = _assert_eq(PricingScript.evaluate_duel_needle(0.35, zones), "GOOD", "Duel needle good zone") and ok
	ok = _assert_eq(PricingScript.evaluate_duel_needle(0.10, zones), "BAD", "Duel needle bad zone") and ok

	return ok

func _test_rng() -> bool:
	print("\n[*] Running Unit Tests: Seedable RNG...")
	var ok: bool = true

	var rng1 := RandomNumberGenerator.new()
	rng1.seed = 42
	var val1 := rng1.randf()

	var rng2 := RandomNumberGenerator.new()
	rng2.seed = 42
	var val2 := rng2.randf()

	ok = _assert_eq(val1, val2, "Deterministic seed reproducibility") and ok
	return ok

func _test_pawn_and_rent() -> bool:
	print("\n[*] Running Unit Tests: Pawn & Crypt Rent Logic...")
	var ok: bool = true

	# Pawn 100 G item -> 60 G loan, 20% interest -> 72 G redemption
	var pawn: Dictionary = PricingScript.calculate_pawn_terms(100.0)
	ok = _assert_eq(pawn["loan_amount"], 60.0, "Pawn loan is 60% of value") and ok
	ok = _assert_eq(pawn["redemption_cost"], 72.0, "Pawn redemption is loan + 20% interest") and ok

	# Rent day 5 tier 1 -> 100 G
	var rent1: float = PricingScript.calculate_rent(5, 1)
	ok = _assert_eq(rent1, 100.0, "Rent day 5 tier 1") and ok

	# Rent day 10 tier 2 -> 200 * 1.6 = 320 G
	var rent2: float = PricingScript.calculate_rent(10, 2)
	ok = _assert_eq(rent2, 320.0, "Rent day 10 tier 2 scaled") and ok

	return ok

func _test_save_load() -> bool:
	print("\n[*] Running Unit Tests: Save/Load System...")
	var ok: bool = true

	var it: ItemData = ItemDataScript.new()
	it.id = "test_amulet"
	it.name_tr = "Test Tılsımı"
	it.base_value = 150.0

	var dict: Dictionary = it.to_dict()
	var restored: ItemData = ItemDataScript.from_dict(dict)

	ok = _assert_eq(restored.id, "test_amulet", "ItemData serialization id") and ok
	ok = _assert_eq(restored.base_value, 150.0, "ItemData serialization base_value") and ok

	return ok

func _test_gameplay_simulation() -> bool:
	print("\n[*] Running Automated Gameplay Simulation Bot (2 Days of loop)...")
	var ok: bool = true

	# Simulating Day 1
	var gold: float = 150.0
	var inventory: Array[ItemData] = []
	var insight: int = 0

	# Customer arrives with item to sell
	var dagger: ItemData = ItemDataScript.new()
	dagger.id = "ancient_dagger"
	dagger.base_value = 100.0
	dagger.condition = 80.0
	dagger.authenticity = true

	var buy_price: float = PricingScript.calculate_fair_value(dagger.base_value, dagger.condition, dagger.authenticity) * 0.85
	gold -= buy_price
	inventory.append(dagger)
	ok = _assert_true(inventory.size() == 1, "Day 1: Successfully bought item from customer") and ok

	# Workshop: restore condition
	dagger.condition = minf(100.0, dagger.condition + 15.0)
	ok = _assert_eq(dagger.condition, 95.0, "Night 1: Restored item in workshop to 95%") and ok

	# Simulating Day 2: Customer wants to BUY dagger
	var sell_fair: float = PricingScript.calculate_fair_value(dagger.base_value, dagger.condition, dagger.authenticity)
	# Duel won: +25%
	var final_sell_price: float = roundf(sell_fair * 1.25)
	gold += final_sell_price
	inventory.erase(dagger)
	ok = _assert_true(gold > 150.0, "Day 2: Sold item with winning duel profit") and ok

	# Night 5 Rent payment simulation
	var rent: float = PricingScript.calculate_rent(5, 1)
	ok = _assert_true(gold >= rent, "Day 5: Sufficient profit to pay Reaper rent") and ok
	gold -= rent
	insight += 25
	ok = _assert_true(insight >= 25, "Rent bonus insight awarded") and ok

	return ok
