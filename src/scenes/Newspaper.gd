extends Control
## Daily Newspaper Scene (Yeraltı Postası)

@onready var lbl_day: Label = $Paper/Margin/VBox/Header/LblDay
@onready var lbl_headline: Label = $Paper/Margin/VBox/LblHeadline
@onready var lbl_obituary: Label = $Paper/Margin/VBox/LblObituary
@onready var lbl_trend: Label = $Paper/Margin/VBox/TrendPanel/LblTrend
@onready var btn_open_shop: Button = $BtnOpenShop

var current_trend_category: String = "Relic"
var current_trend_mult: float = 1.35

func _ready() -> void:
	btn_open_shop.pressed.connect(_on_open_shop_pressed)
	_generate_daily_paper()

func _generate_daily_paper() -> void:
	lbl_day.text = "SAYI: %d - YERALTI POSTASI" % GameState.day

	var headlines_tr: Array[String] = [
		"KRALİYET MEZARLIĞINDA ŞOK SOYGUN! Antika kaçakçıları alarmda.",
		"KARA VEBA YILDÖNÜMÜ: Lanetli kadehler revaçta!",
		"LİÇ AKADEMİSİ MEZUNİYET TÖRENİ: Kadim kitap talebi patladı.",
		"BÜYÜK ARAF SİSİ: Hayalet eşyaların değeri fırladı!"
	]
	var obituaries_tr: Array[String] = [
		"Tefeci Mortis nihayet huzura erdi (alacaklıları hariç).",
		"Simyacı Ignis patlayan iksir deneyi sonrası havaya uçtu.",
		"Gladyatör Brutus arenadaki 100. ölümünü kutladı."
	]

	var trends: Array[Dictionary] = [
		{"cat": "Relic", "desc": "Kutsal Kalıntılar: +%35 Değer Kazandı", "mult": 1.35},
		{"cat": "Weapon", "desc": "Savaş Silahları: -%20 Fiyat Düşüşü", "mult": 0.80},
		{"cat": "Cursed", "desc": "Lanetli Curio'lar: +%40 Talep Artışı", "mult": 1.40},
		{"cat": "Jewelry", "desc": "Antika Mücevherler: +%25 Fiyat Artışı", "mult": 1.25}
	]

	var idx: int = randi() % headlines_tr.size()
	lbl_headline.text = headlines_tr[idx]
	lbl_obituary.text = "Vefat & İlan: " + obituaries_tr[randi() % obituaries_tr.size()]

	var t: Dictionary = trends[randi() % trends.size()]
	current_trend_category = t["cat"]
	current_trend_mult = t["mult"]
	lbl_trend.text = "PİYASA TRENDİ:\n" + t["desc"]

func _on_open_shop_pressed() -> void:
	AudioEngine.play_sfx("button_blip")
	get_tree().change_scene_to_file("res://src/scenes/ShopCounter.tscn")
