extends Control
## Bargaining Duel Minigame Overlay (Pazarlık Düellosu)

signal duel_completed(success: bool, final_multiplier: float)

@onready var bar_rect: ColorRect = $Panel/Bar
@onready var needle_rect: ColorRect = $Panel/Bar/Needle
@onready var zone_sweet: ColorRect = $Panel/Bar/ZoneSweet
@onready var zone_good: ColorRect = $Panel/Bar/ZoneGood
@onready var lbl_feedback: Label = $Panel/LblFeedback
@onready var btn_stop: Button = $Panel/BtnStop

var needle_pos: float = 0.0 # 0.0 to 1.0
var needle_speed: float = 1.2
var needle_dir: float = 1.0
var is_active: bool = false
var zones: Dictionary = {}
var target_multiplier: float = 1.25

func _ready() -> void:
	visible = false
	btn_stop.pressed.connect(_on_stop_pressed)

func start_duel(initial_price: float, desired_mult: float, customer_trait: String) -> void:
	target_multiplier = desired_mult
	zones = Pricing.calculate_duel_zones(customer_trait, 0)
	needle_speed = zones["speed"]
	needle_pos = 0.0
	needle_dir = 1.0
	is_active = true
	lbl_feedback.text = ""
	visible = true

	# Update visual zones on bar
	var bar_w: float = bar_rect.size.x
	zone_sweet.position.x = zones["sweet_start"] * bar_w
	zone_sweet.size.x = (zones["sweet_end"] - zones["sweet_start"]) * bar_w

	zone_good.position.x = zones["good_start"] * bar_w
	zone_good.size.x = (zones["good_end"] - zones["good_start"]) * bar_w

func _process(delta: float) -> void:
	if not is_active:
		return

	needle_pos += needle_speed * needle_dir * delta
	if needle_pos >= 1.0:
		needle_pos = 1.0
		needle_dir = -1.0
	elif needle_pos <= 0.0:
		needle_pos = 0.0
		needle_dir = 1.0

	needle_rect.position.x = needle_pos * bar_rect.size.x

func _on_stop_pressed() -> void:
	if not is_active:
		return
	is_active = false

	var outcome: String = Pricing.evaluate_duel_needle(needle_pos, zones)
	match outcome:
		"SWEET_SPOT":
			lbl_feedback.text = "MÜKEMMEL PAZARLIK! (+%25)"
			lbl_feedback.modulate = Color.GREEN
			await get_tree().create_timer(0.8).timeout
			visible = false
			duel_completed.emit(true, target_multiplier)
		"GOOD":
			lbl_feedback.text = "İYİ TEKLİF! (+%10)"
			lbl_feedback.modulate = Color.YELLOW
			await get_tree().create_timer(0.8).timeout
			visible = false
			duel_completed.emit(true, 1.10)
		_:
			lbl_feedback.text = "KÖTÜ ANLAŞMA! Müşteri Kızdı."
			lbl_feedback.modulate = Color.RED
			await get_tree().create_timer(0.8).timeout
			visible = false
			duel_completed.emit(false, 1.0)
