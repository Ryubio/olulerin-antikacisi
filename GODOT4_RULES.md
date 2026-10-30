# GODOT 4.3+ GDSCRIPT KURALLARI VE YASAKLAR (QWEN EĞİTİM REHBERİ)

> [!CRITICAL]
> Godot 4.7 kullanıyoruz. Python sözdizimi ve Godot 3 sözdizimi KESİNLİKLE YASAKTIR.

## 1. Dizi (Array) Fonksiyonları
* ❌ YASAK: `array.contains(item)` (Böyle bir fonksiyon yoktur!)
* ✅ DOĞRU: `array.has(item)`
* ❌ YASAK: Python List Comprehension: `[x for x in list]` (GDScript'te DESTEKLENMEZ, sözdizimi hatası verir!)
* ✅ DOĞRU: Standart `for` döngüsü veya `.map()` kullanın:
  ```gdscript
  var result: Array = []
  for item in source_array:
      result.append(item.to_dict())
  ```

## 2. JSON İşlemleri (Godot 4)
* ❌ YASAK: `JSON.print(...)`, `JSON.parse(...).result` (Godot 3 sözdizimidir!)
* ✅ DOĞRU:
  ```gdscript
  var json_str: String = JSON.stringify(data, "\t")
  var data = JSON.parse_string(json_str)
  ```

## 3. Dosya ve Dizin İşlemleri (FileAccess / DirAccess)
* ❌ YASAK: `var f = File.new()`, `f.open(...)`
* ✅ DOĞRU:
  ```gdscript
  var file := FileAccess.open("user://savegame.tmp", FileAccess.WRITE)
  if file:
      file.store_string(json_str)
      file.close()

  var dir := DirAccess.open("user://")
  if dir:
      dir.rename("savegame.tmp", "savegame.json")
  ```

## 4. Çeviri ve Yerelleştirme (I18n)
* ❌ YASAK: `TR[key]` veya `EN[key]`
* ✅ DOĞRU:
  ```gdscript
  TranslationServer.set_locale("tr")
  var text: String = tr(key)
  ```

## 5. Sınıf Bağımlılıkları ve Preload
* `ItemData` sınıfını kullanırken başına:
  ```gdscript
  const ItemDataScript = preload("res://src/data/ItemData.gd")
  ```
  veya doğrudan `ItemData` kullanın.
