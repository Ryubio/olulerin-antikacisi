# Ölülerin Antikacısı (Antique Shop of the Dead)

A stylized low-poly 3D shop-management + bargaining simulation built for **Godot 4.3+ (Godot 4.7.2 Compatibility Renderer)**.

---

## 🎮 How to Play / Run the Game

### 1. Launch with Godot
```bash
# Run directly from terminal:
godot --path /home/ryubio/Masaüstü/olulerin-antikacisi

# Or open in Godot Editor:
godot -e --path /home/ryubio/Masaüstü/olulerin-antikacisi
```

### 2. Run Headless Unit Tests & Bot Simulation
```bash
cd /home/ryubio/Masaüstü/olulerin-antikacisi
godot --headless -s tests/test_runner.gd
```

---

## 🎨 Generate Real Tripo AI 3D Assets

The project includes an automatic Tripo AI REST API pipeline (`v2/openapi/task`).
The API key is securely loaded from `.env` (`TRIPO_API_KEY=...`).

If no API key is provided or offline, **the game dynamically synthesizes procedural 3D low-poly fallbacks via `AssetRegistry.gd`**, ensuring 100% playable zero-crash execution.

### To generate/refresh Tripo 3D models:
```bash
cd /home/ryubio/Masaüstü/olulerin-antikacisi

# 1. Preview manifest tasks (Dry-run)
python3 tools/tripo/generate.py --dry-run

# 2. Generate a single item (e.g. ancient dagger)
python3 tools/tripo/generate.py --only ancient_dagger

# 3. Generate all items and characters from manifest
python3 tools/tripo/generate.py --max-items 40

# 4. Godot-side post-import check
godot --headless -s tools/post_import.gd
```

---

## 🏗️ Architecture & Singletons

* **`EventBus`** (`src/game/EventBus.gd`): Decoupled global signal dispatcher.
* **`Rng`** (`src/game/Rng.gd`): Seedable deterministic random number generator.
* **`GameState`** (`src/game/GameState.gd`): Tracks gold, insight, day, reputation, shop tiers, and inventory.
* **`SaveSystem`** (`src/game/SaveSystem.gd`): Atomic JSON save/load with temp-file rename (`user://savegame.json`).
* **`I18n`** (`src/game/I18n.gd`): Turkish / English runtime localization manager.
* **`AssetRegistry`** (`src/game/AssetRegistry.gd`): Dynamic model loader (Tripo GLB with procedural fallback).
* **`AudioEngine`** (`src/audio/AudioEngine.gd`): 100% procedural 8-bit sound synthesis and dynamic chiptune background music.

---

## 📂 Project Layout

* `src/scenes/`: 3D and 2D scenes (`MainMenu`, `ShopCounter`, `Newspaper`, `Workshop`, `Grimoire`, `ReaperRent`, `NightSummary`, `BlackMarket`, `Codex`, `Settings`).
* `src/ui/`: Interactive overlays (`DuelOverlay` bargaining minigame, `InspectionView` magnifying glass).
* `src/shaders/`: Custom shaders (`toon_cel.gdshader`, `lens_inspection.gdshader`, `dither_wipe.gdshader`, `crt_vignette.gdshader`).
* `src/data/`: `ItemData.gd`, `CustomerArchetype.gd`, `ContentDatabase.gd`, `translations.csv`.
* `src/game/pricing.gd`: Pure mathematical pricing and duel calculation module.
* `tools/tripo/`: Tripo AI REST generation scripts and asset manifest.
* `tests/`: Headless test suite and automated simulation bot.
