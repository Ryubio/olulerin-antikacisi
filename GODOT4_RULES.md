# GODOT 4.3+ GDSCRIPT KURALLARI VE YASAKLAR (QWEN EĞİTİM REHBERİ)

> [!CRITICAL]
> Godot 4.7 kullanıyoruz. Godot 3 sözdizimi KESİNLİKLE YASAKTIR ve hata verir.

## 1. Dosya İşlemleri (FileAccess / DirAccess)
* ❌ YASAK: `var f = File.new()`, `f.open(...)` (Godot 3)
* ✅ DOĞRU:
  ```gdscript
  var file := FileAccess.open("user://savegame.json", FileAccess.WRITE)
  if file:
      file.store_string(json_string)
      file.close()
  ```
  ```gdscript
  var file := FileAccess.open("user://savegame.json", FileAccess.READ)
  if file:
      var content: String = file.get_as_text()
      file.close()
  ```

## 2. Sinyaller (Signals)
* ❌ YASAK: `emit_signal("offer_made", 100.0)`
* ✅ DOĞRU:
  ```gdscript
  signal offer_made(price: float)
  # Çağırırken:
  offer_made.emit(100.0)
  ```

## 3. Katı Statik Tipler (Strict Static Typing)
* ❌ YASAK: `var health = 100`, `func get_price(item):`
* ✅ DOĞRU:
  ```gdscript
  var health: int = 100
  var item_data: ItemData = null
  var items: Array[ItemData] = []
  func get_price(item: ItemData, discount: float = 0.0) -> float:
  ```

## 4. 3D Düğümler (Node3D vs Spatial)
* ❌ YASAK: `Spatial`, `KinematicBody`, `Position3D`
* ✅ DOĞRU: `Node3D`, `CharacterBody3D`, `Marker3D`

## 5. Zamanlayıcılar ve Bekleme (Timers / Tweens)
* ❌ YASAK: `yield(get_tree().create_timer(1.0), "timeout")`
* ✅ DOĞRU:
  ```gdscript
  await get_tree().create_timer(1.0).timeout
  ```
* ❌ YASAK: `var tween = Tween.new()`
* ✅ DOĞRU:
  ```gdscript
  var tween: Tween = create_tween()
  tween.tween_property(node, "position:y", 2.0, 0.5)
  ```

## 6. Prosedürel 8-bit Ses Üretimi
* `AudioStreamWAV` nesnesini hafızada oluşturmak için:
  ```gdscript
  var wav := AudioStreamWAV.new()
  wav.format = AudioStreamWAV.FORMAT_8_BITS # veya FORMAT_16_BITS
  wav.mix_rate = 22050
  wav.stereo = false
  wav.data = byte_array
  ```
