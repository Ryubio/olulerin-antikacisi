extends Control
## Kara Büyü Grimoire (Skill Tree Scene)
## Six skills: Silver Tongue, Appraisal Eye, Lie Detector, Necro-Hypnosis, Wholesale, Restoration Mastery.

@onready var lbl_insight: Label = $Panel/VBox/LblInsight
@onready var skill_container: VBoxContainer = $Panel/VBox/Scroll/SkillList
@onready var btn_back: Button = $BtnBack

var skills: Array[Dictionary] = [
	{"id": "silver_tongue", "name": "Gümüş Dil (Silver Tongue)", "desc": "Müşteri sabır kaybını azaltır.", "lvl": 0, "costs": [10, 25, 50, 100, 200]},
	{"id": "appraisal_eye", "name": "Ekspertiz Gözü (Appraisal Eye)", "desc": "Kusurları parlatır ve gizli çarpanları açığa çıkarır.", "lvl": 0, "costs": [10, 25, 50, 100, 200]},
	{"id": "lie_detector", "name": "Yalan Dedektörü (Lie Detector)", "desc": "Müşteri yalan söylediğinde seğirme efekti gösterir.", "lvl": 0, "costs": [15, 30, 60, 120, 250]},
	{"id": "necro_hypnosis", "name": "Nekro-Hipnoz (Necro-Hypnosis)", "desc": "Günde 1 kez zoraki anlaşma yapmayı sağlar.", "lvl": 0, "costs": [20, 40, 80, 150, 300]},
	{"id": "wholesale", "name": "Toptan Alım İndirimi", "desc": "Müşteriden eşya alırken pasif indirim sağlar.", "lvl": 0, "costs": [10, 20, 40, 80, 160]},
	{"id": "restoration_mastery", "name": "Usta Restorasyon", "desc": "Atölyede eşya değerini daha fazla arttırır.", "lvl": 0, "costs": [15, 30, 60, 120, 240]}
]

func _ready() -> void:
	btn_back.pressed.connect(func(): get_tree().change_scene_to_file("res://src/scenes/NightSummary.tscn"))
	_render_skills()

func _render_skills() -> void:
	lbl_insight.text = "Kullanılabilir Sezgi Puanı: %d SP" % GameState.insight

	for ch in skill_container.get_children():
		ch.queue_free()

	for sk in skills:
		var panel := PanelContainer.new()
		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 20)

		var vbox := VBoxContainer.new()
		var lbl_name := Label.new()
		lbl_name.text = "%s (Seviye %d / 5)" % [sk["name"], sk["lvl"]]
		lbl_name.add_theme_font_size_override("font_size", 22)

		var lbl_desc := Label.new()
		lbl_desc.text = sk["desc"]
		lbl_desc.add_theme_font_size_override("font_size", 18)
		lbl_desc.modulate = Color(0.7, 0.7, 0.7)

		vbox.add_child(lbl_name)
		vbox.add_child(lbl_desc)

		var btn_up := Button.new()
		var cost: int = sk["costs"][sk["lvl"]] if sk["lvl"] < 5 else -1
		if cost > 0:
			btn_up.text = "Yükselt (%d SP)" % cost
			btn_up.disabled = (GameState.insight < cost)
			btn_up.pressed.connect(func(): _upgrade_skill(sk, cost))
		else:
			btn_up.text = "MAKSİMUM"
			btn_up.disabled = true

		btn_up.custom_minimum_size = Vector2(180, 60)

		hbox.add_child(vbox)
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(btn_up)
		panel.add_child(hbox)
		skill_container.add_child(panel)

func _upgrade_skill(sk: Dictionary, cost: int) -> void:
	if GameState.remove_insight(cost):
		sk["lvl"] += 1
		AudioEngine.play_sfx("register_ding")
		_render_skills()
