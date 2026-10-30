extends Node

class_name Pricing

# Temel fiyat hesaplamaları için statik fonksiyonlar
static func calculate_item_cost(item_type: String, quantity: int) -> float:
    var base_cost = 0.0
    if item_type == "sword":
        base_cost = 10.0
    elif item_type == "shield":
        base_cost = 5.0
    elif item_type == "potion":
        base_cost = 3.0
    return base_cost * quantity

static func calculate_discounted_price(price: float, discount_percentage: float) -> float:
    return price * (1 - discount_percentage / 100.0)

static func calculate_taxed_price(price: float, tax_percentage: float) -> float:
    return price * (1 + tax_percentage / 100.0)
