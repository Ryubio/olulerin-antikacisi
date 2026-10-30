extends Node
class_name Pricing
## Pure mathematical pricing, bargaining, duel zones, pawn, and rent engine.
## No scene or node dependencies; 100% unit-testable.

const ItemDataScript = preload("res://src/data/ItemData.gd")

# 1. Fair Value Calculation
static func calculate_fair_value(
	base_value: float,
	condition: float,
	is_authentic: bool,
	trend_multiplier: float = 1.0,
	hidden_multiplier: float = 1.0,
	era_taste_multiplier: float = 1.0
) -> float:
	var condition_factor: float = clampf(condition / 100.0, 0.1, 1.0)
	var auth_factor: float = 1.0 if is_authentic else 0.20 # Fakes are worth only 20%
	var fair_val: float = base_value * condition_factor * auth_factor * trend_multiplier * hidden_multiplier * era_taste_multiplier
	return maxf(roundf(fair_val * 10.0) / 10.0, 1.0)

# 2. Customer Offer Evaluation
# Returns a Dictionary: { "accepted": bool, "counter_offer": float, "patience_penalty": float, "is_deal_off": bool }
static func evaluate_offer(
	proposed_price: float,
	fair_value: float,
	customer_intent: String, # "BUY" or "SELL"
	customer_trait: String,  # "Greedy", "Impatient", "Skeptical", "Generous"
	current_patience: float,
	customer_budget: float = 99999.0
) -> Dictionary:
	var ratio: float = proposed_price / maxf(fair_value, 1.0)
	var accepted: bool = false
	var counter: float = proposed_price
	var patience_loss: float = 0.0
	var deal_off: bool = false

	# Trait modifiers
	var tolerance_buy: float = 1.15
	var tolerance_sell: float = 0.85

	match customer_trait:
		"Generous":
			tolerance_buy = 1.30
			tolerance_sell = 0.75
		"Greedy":
			tolerance_buy = 0.95
			tolerance_sell = 1.15
		"Impatient":
			tolerance_buy = 1.10
			tolerance_sell = 0.90
		"Skeptical":
			tolerance_buy = 1.05
			tolerance_sell = 0.95

	if customer_intent == "BUY": # Player is selling to customer
		if proposed_price <= customer_budget and ratio <= tolerance_buy:
			accepted = true
			counter = proposed_price
		else:
			patience_loss = 15.0 if customer_trait != "Impatient" else 25.0
			counter = minf(customer_budget, fair_value * (1.0 + (tolerance_buy - 1.0) * 0.5))
	else: # Customer is selling to player
		if ratio >= tolerance_sell:
			accepted = true
			counter = proposed_price
		else:
			patience_loss = 15.0 if customer_trait != "Impatient" else 25.0
			counter = fair_value * tolerance_sell

	if current_patience - patience_loss <= 0.0:
		deal_off = true

	return {
		"accepted": accepted,
		"counter_offer": roundf(counter),
		"patience_penalty": patience_loss,
		"is_deal_off": deal_off
	}

# 3. Bargaining Duel Zones
# Returns zone boundaries (0.0 to 1.0): { "sweet_start": float, "sweet_end": float, "good_start": float, "good_end": float, "speed": float }
static func calculate_duel_zones(
	customer_trait: String,
	silver_tongue_level: int = 0,
	is_vip: bool = false
) -> Dictionary:
	var sweet_width: float = 0.15 + (silver_tongue_level * 0.03)
	var speed: float = 1.2

	match customer_trait:
		"Impatient":
			speed = 1.8
		"Skeptical":
			sweet_width = maxf(0.08, sweet_width - 0.04)
			speed = 1.4
		"Generous":
			sweet_width += 0.05
			speed = 0.9
		"Greedy":
			speed = 1.5

	if is_vip:
		speed += 0.3
		sweet_width = maxf(0.06, sweet_width - 0.02)

	var sweet_center: float = 0.50
	var sweet_start: float = clampf(sweet_center - (sweet_width * 0.5), 0.1, 0.8)
	var sweet_end: float = sweet_start + sweet_width

	var good_start: float = maxf(0.05, sweet_start - 0.15)
	var good_end: float = minf(0.95, sweet_end + 0.15)

	return {
		"sweet_start": sweet_start,
		"sweet_end": sweet_end,
		"good_start": good_start,
		"good_end": good_end,
		"speed": speed
	}

# Evaluates needle stop position (0.0 to 1.0)
static func evaluate_duel_needle(needle_pos: float, zones: Dictionary) -> String:
	if needle_pos >= zones["sweet_start"] and needle_pos <= zones["sweet_end"]:
		return "SWEET_SPOT"
	elif needle_pos >= zones["good_start"] and needle_pos <= zones["good_end"]:
		return "GOOD"
	else:
		return "BAD"

# 4. Pawn Terms (Rehin)
static func calculate_pawn_terms(item_value: float, duration_days: int = 5) -> Dictionary:
	var loan_amount: float = roundf(item_value * 0.60) # 60% loan against item value
	var interest_rate: float = 0.20 # 20% interest fee
	var redemption_cost: float = roundf(loan_amount * (1.0 + interest_rate))
	return {
		"loan_amount": loan_amount,
		"redemption_cost": redemption_cost,
		"duration_days": duration_days
	}

# 5. Crypt Rent Calculation
static func calculate_rent(day: int, shop_tier: int) -> float:
	var period: int = int(ceil(float(day) / 5.0))
	var base_rent: float = 100.0 * float(period)
	match shop_tier:
		1: return base_rent
		2: return base_rent * 1.6
		3: return base_rent * 2.5
		_: return base_rent
