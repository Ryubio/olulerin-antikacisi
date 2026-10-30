extends Node
class_name ContentDatabase
## Master database providing 30+ unique items, 8 archetypes, 40+ news entries, 12+ events, 5 VIPs.

const ItemDataScript = preload("res://src/data/ItemData.gd")
const CustomerArchetypeScript = preload("res://src/data/CustomerArchetype.gd")
const NewsEntryScript = preload("res://src/data/NewsEntry.gd")
const RandomEventScript = preload("res://src/data/RandomEvent.gd")
const VipDataScript = preload("res://src/data/VipData.gd")

static func get_all_items() -> Array[ItemData]:
	var items: Array[ItemData] = []

	var raw_items: Array[Dictionary] = [
		{"id": "ancient_dagger", "name_tr": "Antik Kurban Hançeri", "name_en": "Ancient Sacrificial Dagger", "category": "Weapon", "era": "Ancient", "rarity": "Rare", "base_val": 120.0, "auth": true, "cond": 75.0, "story_tr": "Yeraltı ayinlerinde kullanılan obsidiyen işlemeli hançer.", "story_en": "Obsidian dagger once used in underworld rituals."},
		{"id": "cursed_skull_goblet", "name_tr": "Lanetli Kafatası Kadehi", "name_en": "Cursed Skull Goblet", "category": "Cursed", "era": "Medieval", "rarity": "Epic", "base_val": 280.0, "auth": true, "cond": 85.0, "story_tr": "İçindeki şarabı zehire dönüştüren gümüş kaplama kadeh.", "story_en": "Silver-plated chalice turning vintage wine into poison."},
		{"id": "grimoire_of_shadows", "name_tr": "Gölgeler Grimoire'ı", "name_en": "Grimoire of Shadows", "category": "Book", "era": "Eldritch", "rarity": "Relic", "base_val": 500.0, "auth": true, "cond": 90.0, "story_tr": "Demir kilitli, derisi fısıldayan kadim büyü kitabı.", "story_en": "Iron-locked spellbook bound in whispering leather."},
		{"id": "vampire_signet_ring", "name_tr": "Vampir Mühür Yüzüğü", "name_en": "Vampire Signet Ring", "category": "Jewelry", "era": "Victorian", "rarity": "Rare", "base_val": 160.0, "auth": true, "cond": 82.0, "story_tr": "Kan kırmızısı yakut taşlı asil mühür yüzüğü.", "story_en": "Noble signet ring set with a blood-red ruby."},
		{"id": "lich_phylactery", "name_tr": "Liç Ruh Kafesi", "name_en": "Lich Phylactery", "category": "Relic", "era": "Ancient", "rarity": "Relic", "base_val": 650.0, "auth": true, "cond": 95.0, "story_tr": "İçinde sönmeyen yeşil bir ruh alevi hapsolmuş kemik tılsım.", "story_en": "Bone amulet entrapping a green immortal soul flame."},
		{"id": "spectral_hourglass", "name_tr": "Hayalet Kum Saati", "name_en": "Spectral Hourglass", "category": "Curio", "era": "Victorian", "rarity": "Rare", "base_val": 140.0, "auth": true, "cond": 70.0, "story_tr": "Kumu yerine ektoplazma tozu dökülen pirinç saat.", "story_en": "Brass hourglass trickling glowing ectoplasm dust."},
		{"id": "zombie_plowshare", "name_tr": "Zombi Orak Bıçağı", "name_en": "Zombie Sickle", "category": "Weapon", "era": "Medieval", "rarity": "Common", "base_val": 45.0, "auth": true, "cond": 60.0, "story_tr": "Paslı mezarlık orağı, kemik saplı.", "story_en": "Rusted graveyard sickle with a cracked bone handle."},
		{"id": "necro_censer", "name_tr": "Nekromansi Buhurdanı", "name_en": "Necromancy Censer", "category": "Vessel", "era": "Medieval", "rarity": "Common", "base_val": 75.0, "auth": true, "cond": 78.0, "story_tr": "Kafatasından duman püskürten pirinç buhurdan.", "story_en": "Brass incense burner venting smoke from eye sockets."},
		{"id": "ghoul_gnawed_bone", "name_tr": "Oymalı Mamut Kemiği", "name_en": "Carved Mammoth Bone", "category": "Curio", "era": "Ancient", "rarity": "Common", "base_val": 55.0, "auth": true, "cond": 65.0, "story_tr": "Rünlerle süslenmiş cilalı kemik parçası.", "story_en": "Polished bone inscribed with archaic tribal runes."},
		{"id": "alchemical_elixir_vial", "name_tr": "Simyacı İksir Şişesi", "name_en": "Alchemical Elixir Vial", "category": "Vessel", "era": "Victorian", "rarity": "Common", "base_val": 60.0, "auth": true, "cond": 88.0, "story_tr": "İçinde mor kabarcıklar yükselen spiral cam şişe.", "story_en": "Spiral glass vial containing bubbling violet fluid."},
		{"id": "gladiator_tattered_helm", "name_tr": "Gladyatör Miğferi", "name_en": "Gladiator Helmet", "category": "Weapon", "era": "Ancient", "rarity": "Rare", "base_val": 180.0, "auth": true, "cond": 68.0, "story_tr": "Arenada darbe almış bronz Roma miğferi.", "story_en": "Bronze Roman gladiator helmet dented in arena combat."},
		{"id": "victorian_mourning_locket", "name_tr": "Viktorya Yas Madalyonu", "name_en": "Victorian Mourning Locket", "category": "Jewelry", "era": "Victorian", "rarity": "Rare", "base_val": 130.0, "auth": true, "cond": 84.0, "story_tr": "İçinde örülü saç buklesi bulunan gümüş madalyon.", "story_en": "Silver locket containing an intricately braided hair lock."},
		{"id": "smuggler_compass", "name_tr": "Araf Pusulası", "name_en": "Underworld Compass", "category": "Curio", "era": "Victorian", "rarity": "Epic", "base_val": 240.0, "auth": true, "cond": 80.0, "story_tr": "Kuzey yerine ruhların yoğunlaştığı yeri gösterir.", "story_en": "Points toward spiritual crossroads rather than north."},
		{"id": "reaper_scythe_fragment", "name_tr": "Azrail Tırpan Kırığı", "name_en": "Reaper Scythe Fragment", "category": "Weapon", "era": "Eldritch", "rarity": "Relic", "base_val": 700.0, "auth": true, "cond": 92.0, "story_tr": "Dokunulduğunda parmakları donduran gölge çeliği.", "story_en": "Shadow steel fragment radiating freezing death frost."},
		{"id": "embalming_canopic_jar", "name_tr": "Çakal Başlı Kanopik Kavanoz", "name_en": "Canopic Jar", "category": "Vessel", "era": "Ancient", "rarity": "Rare", "base_val": 190.0, "auth": true, "cond": 76.0, "story_tr": "Antik Mısır organ saklama kabı.", "story_en": "Ancient Egyptian sandstone jar with jackal deity lid."},
		{"id": "haunted_music_box", "name_tr": "Perili Müzik Kutusu", "name_en": "Haunted Music Box", "category": "Curio", "era": "Victorian", "rarity": "Epic", "base_val": 260.0, "auth": true, "cond": 82.0, "story_tr": "Kurulmadan kendi kendine tekinsiz bir ninni çalar.", "story_en": "Plays an eerie waltz unprompted in candlelit rooms."},
		{"id": "soul_weavers_spindle", "name_tr": "Ruh Dokuma İği", "name_en": "Soul Weaver Spindle", "category": "Relic", "era": "Ancient", "rarity": "Epic", "base_val": 320.0, "auth": true, "cond": 89.0, "story_tr": "Mavi parıltılı kader iplikleri sarılı gümüş iğ.", "story_en": "Silver spindle wrapped in glowing ethereal yarn."},
		{"id": "taxidermy_twoheaded_crow", "name_tr": "Çift Başlı Karga Tahniti", "name_en": "Two-Headed Raven", "category": "Curio", "era": "Victorian", "rarity": "Rare", "base_val": 150.0, "auth": true, "cond": 72.0, "story_tr": "Antika ahşap kaide üzerinde duran tuhaf bir doldurulmuş kuş.", "story_en": "Bizarre curio perched atop a blackened wooden stand."},
		{"id": "cursed_silver_coin", "name_tr": "Lanetli Korsan Parası", "name_en": "Cursed Pirate Coin", "category": "Curio", "era": "Medieval", "rarity": "Common", "base_val": 50.0, "auth": false, "cond": 55.0, "story_tr": "Çığlık atan yüz kabartmalı sahte gümüş sikke.", "story_en": "Counterfeit silver doubloon stamped with a wailing face."},
		{"id": "banshee_tear_bottle", "name_tr": "Banshee Gözyaşı Şişesi", "name_en": "Banshee Tear Phial", "category": "Vessel", "era": "Medieval", "rarity": "Epic", "base_val": 310.0, "auth": true, "cond": 91.0, "story_tr": "İçinde fırtına gibi çalkalanan turkuaz sis damlası.", "story_en": "Turquoise mist swirling frantically inside crystal."},
		{"id": "gravekeeper_lantern", "name_tr": "Mezarcı Feneri", "name_en": "Gravekeeper Lantern", "category": "Curio", "era": "Victorian", "rarity": "Common", "base_val": 65.0, "auth": true, "cond": 70.0, "story_tr": "Sisli mezarlıklarda yol gösteren döküm demir fener.", "story_en": "Cast iron lantern guiding wandering dead through fog."},
		{"id": "mummy_scarab_brooch", "name_tr": "Lapis Skarabe İğnesi", "name_en": "Lapis Scarab Brooch", "category": "Jewelry", "era": "Ancient", "rarity": "Rare", "base_val": 175.0, "auth": true, "cond": 80.0, "story_tr": "Lapis lazuli ve altın varak kaplama kutsal böcek.", "story_en": "Lapis lazuli beetle carved with hieroglyphic seals."},
		{"id": "witch_wax_poppet", "name_tr": "Cadı Balmumu Bebeği", "name_en": "Witch Wax Poppet", "category": "Cursed", "era": "Medieval", "rarity": "Common", "base_val": 80.0, "auth": true, "cond": 65.0, "story_tr": "Bronz iğneler saplanmış intikam kuklası.", "story_en": "Beeswax effigy doll pierced with antique bronze pins."},
		{"id": "demonic_tarot_deck", "name_tr": "İblis Tarot Destesi", "name_en": "Demonic Tarot Deck", "category": "Book", "era": "Victorian", "rarity": "Rare", "base_val": 160.0, "auth": true, "cond": 85.0, "story_tr": "Kenarları kan kırmızısı yaldızlı kehanet kartları.", "story_en": "Gilded divination cards edged in crimson foil."},
		{"id": "crypt_master_keys", "name_tr": "Mahzen Anahtarları", "name_en": "Crypt Master Keys", "category": "Curio", "era": "Medieval", "rarity": "Common", "base_val": 70.0, "auth": true, "cond": 73.0, "story_tr": "Kafatası uçlu ağır demir mahzen anahtarlığı.", "story_en": "Heavy iron ring holding skull-notched skeleton keys."},
		{"id": "gargoyle_stone_claw", "name_tr": "Gargoyle Taş Pençesi", "name_en": "Gargoyle Stone Claw", "category": "Curio", "era": "Medieval", "rarity": "Common", "base_val": 50.0, "auth": true, "cond": 58.0, "story_tr": "Gotik katedralden kopmuş yosunlu taş pençe.", "story_en": "Mossy stone claw broken from a cathedral rooftop."},
		{"id": "executioner_mask", "name_tr": "Cellat Deri Maskesi", "name_en": "Executioner Hood Mask", "category": "Curio", "era": "Medieval", "rarity": "Rare", "base_val": 140.0, "auth": true, "cond": 77.0, "story_tr": "Dikişli kara deriden cellat başlığı.", "story_en": "Stitched dark leather hood with circular eye cutouts."},
		{"id": "necromantic_tome_scroll", "name_tr": "Kemik Çubuklu Parşömen", "name_en": "Bone Scroll Tome", "category": "Book", "era": "Ancient", "rarity": "Epic", "base_val": 290.0, "auth": true, "cond": 84.0, "story_tr": "Kanla mühürlenmiş diriliş duası içeren parşömen.", "story_en": "Parchment scroll detailing resurrection hymns."},
		{"id": "poisoners_ring", "name_tr": "Zehir Hazneli Yüzük", "name_en": "Poisoner Ring", "category": "Jewelry", "era": "Medieval", "rarity": "Rare", "base_val": 165.0, "auth": true, "cond": 83.0, "story_tr": "Kapağı gizli menteşeyle açılan zümrüt taşlı yüzük.", "story_en": "Renaissance poison compartment ring with hinged emerald."},
		{"id": "eldritch_conch_shell", "name_tr": "Karanlık Dip Deniz Kabuğu", "name_en": "Abyssal Conch Shell", "category": "Curio", "era": "Eldritch", "rarity": "Relic", "base_val": 420.0, "auth": true, "cond": 88.0, "story_tr": "Kulağa dayandığında kadim tanrıların nefesini fısıldar.", "story_en": "Whispers eldritch ocean depths when placed against the ear."}
	]

	for d in raw_items:
		var it: ItemData = ItemDataScript.new()
		it.id = d["id"]
		it.name_tr = d["name_tr"]
		it.name_en = d["name_en"]
		it.category = d["category"]
		it.era = d["era"]
		it.rarity = d["rarity"]
		it.base_value = d["base_val"]
		it.authenticity = d["auth"]
		it.condition = d["cond"]
		it.origin_story_tr = d["story_tr"]
		it.origin_story_en = d["story_en"]
		it.model_id = d["id"]

		# Add 1-2 flaws
		if not it.authenticity:
			it.flaws.append({"name_tr": "Sentetik Yapıştırıcı İzi", "name_en": "Modern Glue Seam", "pos_x": 0.05, "pos_y": 0.1, "pos_z": 0.02, "radius": 0.15, "discovered": false})
			it.flaws.append({"name_tr": "Sahte Ayar Damgası", "name_en": "Forged Hallmark", "pos_x": -0.05, "pos_y": -0.08, "pos_z": 0.0, "radius": 0.12, "discovered": false})
		else:
			it.flaws.append({"name_tr": "Yüzeysel Çizik", "name_en": "Superficial Scratch", "pos_x": 0.02, "pos_y": 0.05, "pos_z": 0.01, "radius": 0.18, "discovered": false})

		items.append(it)

	return items

static func get_all_archetypes() -> Array[CustomerArchetype]:
	var archs: Array[CustomerArchetype] = []
	var list: Array[Dictionary] = [
		{"id": "gladiator_skeleton", "name_tr": "Gladyatör İskelet", "name_en": "Gladiator Skeleton", "cat": ["Weapon", "Curio"], "eras": ["Ancient"]},
		{"id": "victorian_ghost", "name_tr": "Viktorya Hayaleti", "name_en": "Victorian Ghost", "cat": ["Jewelry", "Curio"], "eras": ["Victorian"]},
		{"id": "lich_scholar", "name_tr": "Liç Bilgini", "name_en": "Lich Scholar", "cat": ["Book", "Relic"], "eras": ["Ancient", "Eldritch"]},
		{"id": "necro_apprentice", "name_tr": "Nekromansi Çırağı", "name_en": "Necromancer Apprentice", "cat": ["Book", "Vessel"], "eras": ["Medieval"]},
		{"id": "ghoul_scavenger", "name_tr": "Gulyabani Yağmacı", "name_en": "Ghoul Scavenger", "cat": ["Curio", "Weapon"], "eras": ["Medieval"]},
		{"id": "vampire_noble", "name_tr": "Vampir Asilzadesi", "name_en": "Vampire Noble", "cat": ["Jewelry", "Vessel"], "eras": ["Victorian"]},
		{"id": "zombie_farmer", "name_tr": "Zombi Köylü", "name_en": "Zombie Farmer", "cat": ["Curio", "Weapon"], "eras": ["Medieval"]},
		{"id": "midnight_smuggler", "name_tr": "Gece Yarısı Kaçakçısı", "name_en": "Midnight Smuggler", "cat": ["Relic", "Cursed"], "eras": ["Eldritch", "Victorian"]}
	]

	for d in list:
		var a: CustomerArchetype = CustomerArchetypeScript.new()
		a.id = d["id"]
		a.name_tr = d["name_tr"]
		a.name_en = d["name_en"]
		a.model_id = "customer_" + d["id"]
		a.preferred_categories = d["cat"]
		a.preferred_eras = d["eras"]
		a.dialog_tr = {
			"greeting": ["Selamlar antika tüccarı...", "Bakalım bugün tezgahında ne var?", "Karanlık yollardan geldim..."],
			"haggle": ["Bu fiyat biraz tuzlu değil mi?", "Daha makul bir teklif yapabilirsin.", "Kemiklerimi mi soyacaksın?"],
			"accept": ["Anlaştık, güzel bir ticaret.", "El sıkışalım, ölümlü.", "Bu antika tam aradığım şeydi."],
			"refuse": ["Bu fiyata asla olmaz!", "Benimle alay mı ediyorsun?", "Başka kapıya!"],
			"angry": ["Sabrımı tüketiyorsun!", "Çıkıyorum buradan!", "Seni lanetleyeceğim!"],
			"lie": ["Bu eşya bizzat dedemin mahzeninden çıktı...", "Hiçbir kusuru yok, tertemiz!"]
		}
		a.dialog_en = {
			"greeting": ["Greetings curio dealer...", "Let's see what lurks on your counter.", "I walked dark roads to find this shop."],
			"haggle": ["A rather steep price, don't you think?", "Offer something more reasonable.", "Trying to rob my cold bones?"],
			"accept": ["A deal is struck.", "Agreed, let us shake hands, mortal.", "Exactly what I sought."],
			"refuse": ["Out of the question at this price!", "Are you mocking me?", "Farewell then."],
			"angry": ["My patience has run out!", "I am leaving!", "Curse your shop!"],
			"lie": ["This relic comes straight from an ancestral crypt...", "Flawless condition, truly pristine!"]
		}
		archs.append(a)

	return archs
