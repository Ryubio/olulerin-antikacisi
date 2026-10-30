extends Control
## Reaper Landlord Rent Collection Scene (Azrail Ev Sahibi & Kira Gecesi)

@onready var reaper_anchor: Node3D = $SubViewportContainer/SubViewport/World3D/ReaperAnchor
@onready var lbl_dialogue: Label = $UI/Panel/Margin/VBox/LblDialogue
@onready var lbl_cost: Label = $UI/Panel/Margin/VBox/LblCost
@onready var btn_pay: Button = $UI/Panel/Margin/VBox/BtnPay
@onready var btn_cannot_pay: Button = $UI/Panel/Margin/VBox/BtnCannotPay

var rent_amount: float = 100.0

func _ready() -> void:
	rent_amount = Pricing.calculate_rent(GameState.day, GameState.shop_tier)
	lbl_cost.text = "Gereken Mahzen Kirası: %d G (Mevcut Altın: %d G)" % [int(rent_amount), int(GameState.gold)]

	# Instance 3D Reaper Model
	var packed: PackedScene = AssetRegistry.get_model_scene("npc_reaper_landlord")
	if packed and reaper_anchor:
		reaper_anchor.add_child(packed.instantiate())

	btn_pay.pressed.connect(_on_pay_pressed)
	btn_cannot_pay.pressed.connect(_on_cannot_pay_pressed)

	btn_pay.disabled = (GameState.gold < rent_amount)
	AudioEngine.play_sfx("skeleton_bone_rattle")

func _process(delta: float) -> void:
	if reaper_anchor and reaper_anchor.get_child_count() > 0:
		var t: float = Time.get_ticks_msec() / 1000.0
		reaper_anchor.get_child(0).position.y = sin(t * 1.5) * 0.03

func _on_pay_pressed() -> void:
	if GameState.remove_gold(rent_amount):
		GameState.add_insight(25)
		AudioEngine.play_sfx("coin_jingle")
		lbl_dialogue.text = "Azrail: 'Bu gecelik canını ve dükkanını bağışlıyorum ölümlü... 5 gün sonra tekrar görüşeceğiz.'"
		btn_pay.disabled = true
		btn_cannot_pay.disabled = true
		await get_tree().create_timer(2.0).timeout
		GameState.advance_day()
		SaveSystem.save_game()
		get_tree().change_scene_to_file("res://src/scenes/Newspaper.tscn")

func _on_cannot_pay_pressed() -> void:
	GameState.add_strike()
	AudioEngine.play_sfx("fail_stinger")
	if GameState.strikes >= 3:
		lbl_dialogue.text = "Azrail: '3 ceza hakkın doldu! Dükkanına ve ruhuna el konuldu! OYUN BİTTİ!'"
		btn_pay.disabled = true
		btn_cannot_pay.disabled = true
		await get_tree().create_timer(2.5).timeout
		get_tree().change_scene_to_file("res://src/scenes/MainMenu.tscn")
	else:
		lbl_dialogue.text = "Azrail: 'Kiranı ödeyemedin! Bu sana %d. ceza puanın. 3 olunca ruhunu alırım!'" % GameState.strikes
		btn_pay.disabled = true
		btn_cannot_pay.disabled = true
		await get_tree().create_timer(2.0).timeout
		GameState.advance_day()
		SaveSystem.save_game()
		get_tree().change_scene_to_file("res://src/scenes/Newspaper.tscn")
