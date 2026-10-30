extends Node
## Global decoupled EventBus singleton for "Ölülerin Antikacısı"

signal customer_arrived(customer_data: Dictionary)
signal customer_left(reason: String)
signal offer_made(price: float)
signal deal_accepted(item_id: String, final_price: float, is_player_buying: bool)
signal deal_rejected(reason: String)

signal duel_started(initial_price: float, target_ratio: float)
signal duel_ended(success: bool, final_multiplier: float)

signal flaw_discovered(item_id: String, flaw_name: String)
signal patience_changed(current_patience: float, max_patience: float)

signal day_started(day_number: int)
signal night_started(day_number: int)
signal rent_due_warning(days_left: int, amount: float)
signal rent_paid(amount: float)
signal strike_received(current_strikes: int)
signal game_over_triggered(reason: String)

signal gold_changed(new_gold: float)
signal insight_changed(new_insight: int)
signal reputation_changed(new_rep: int)
signal shop_tier_upgraded(new_tier: int)
signal language_changed(new_locale: String)
