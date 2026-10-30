# QWEN GELİŞTİRME MÜFREDATI VE GÖREV ADIMLARI

Bu dosya, Qwen 2.5 Coder'ın projeyi parça parça, hatasız ve yüksek kalitede geliştirmesi için hazırlanmış adım adım müfredattır.

---

### ADIM 1: Autoload Tekilleri (GameState.gd & SaveSystem.gd & I18n.gd)
* **Hedef:** Oyun durumunu (altın, sezgi, gün, kira cezaları, envanter) ve atomik JSON kaydetme sistemini oluşturmak.
* **Kurallar:** Godot 4 `FileAccess` kullanılacak (`File.new()` YASAK). Katı statik tip tanımları.

---

### ADIM 2: Fiyatlandırma ve Düello Matematiği (src/game/pricing.gd)
* **Hedef:** Tamamen saf statik fonksiyonlardan oluşan, bağımsız matematik motoru.
* **Fonksiyonlar:**
  * `calculate_fair_value(item: ItemData, trend_multiplier: float) -> float`
  * `evaluate_customer_offer(...) -> Dictionary`
  * `calculate_duel_zones(customer_trait: String, skill_level: int) -> Dictionary`
  * `calculate_pawn_terms(item: ItemData) -> Dictionary`
  * `calculate_rent(day: int, shop_tier: int) -> float`

---

### ADIM 3: Prosedürel 8-bit Ses Motoru (src/audio/AudioEngine.gd)
* **Hedef:** Hiçbir harici `.wav`/`.mp3` dosyasına ihtiyaç duymadan hafızada dalga boyu üreten ses sistemi.
* **Üretilecek Sesler:**
  * Para şıngırtısı, kasa çınlaması, iskelet kemik tıkırtısı, hayalet fısıltısı, zombi inlemesi, masa yumruklama, düğme tıkırtısı, başarı/başarısızlık stinger'ları, restorasyon sesleri.
  * Dinamik chiptune fon müziği döngüsü.

---

### ADIM 4: Prosedürel 3D Varlık Motoru (src/game/AssetRegistry.gd)
* **Hedef:** Tripo GLB modeli yoksa oyunun anında düşük poligonlu stilize 3D fallback modeller (CSG/ArrayMesh) üretmesi.
* **Üretilecekler:** 30+ eşya için 3D modeller, 8 müşteri için stilize karakter modelleri, tezgah ve şamdan.

---

### ADIM 5: Görsel Shader'lar (src/shaders/)
* `toon_cel.gdshader`: 3D stilize toon aydınlatma ve siyah dış hat (outline).
* `lens_inspection.gdshader`: Büyüteç ekran uzayı büyütme ve kusur tarama efekti.
* `dither_wipe.gdshader`: Retro piksel dither geçiş efekti.
* `crt_vignette.gdshader`: CRT tarama çizgisi ve kenar karartma.

---

### ADIM 6: İçerik Veritabanı ve Çeviriler (ContentDatabase.gd & translations.csv)
* 30+ benzersiz eşya (kusurları ve 3D koordinatları ile).
* 8 müşteri arketipi + 4 kişilik özelliği + Türkçe ve İngilizce diyalog ağaçları.
* 40+ gazete haberi ve piyasa trendi.
* 12+ rastgele olay ve 5 VIP karakter.

---

### ADIM 7: 3D Sahneler ve Tezgah (ShopCounter, Inspection, Duel, vb.)
* 3D diorama tezgah sahnesi, müşteri karşılama, animasyon tween'leri, diyalog kutusu, büyüteç inceleme modu ve düello arayüzü.

---

### ADIM 8: Testler ve Doğrulama
* `res://tests/test_runner.gd` ile headless testler (fiyatlandırma, save/load, kira, piyon).
* `godot --headless` ile 0 hata/uyarı doğrulaması.
