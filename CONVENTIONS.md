# Developer & Architecture Conventions: Ölülerin Antikacısı

This document trains and guides any AI model working in this repository on Godot 4.3+ GDScript rules, project structure, and technical requirements.

## 1. Engine & Language Rules
- **Engine:** Godot 4.3+ (installed: 4.7.2 stable) with Compatibility renderer (`gl_compatibility`).
- **Language:** GDScript with **strict static typing everywhere**.
  - All variables MUST have explicit types: `var price: float = 100.0`, `var item: ItemData = null`.
  - All function parameters and return types MUST be typed: `func calculate_tax(amount: float) -> float:`.
  - Use typed collections where possible: `Array[ItemData]`, `Dictionary` with clear keys.
  - Never use untyped `Variant` unless interfacing with dynamic Godot internals.
  - In Godot 4, use `FileAccess` (e.g., `FileAccess.open(...)`) and `DirAccess`, NOT Godot 3's `File.new()`.
  - In Godot 4, use `Callable` and `signal.emit(...)`, NOT `emit_signal(...)`.
  - In Godot 4, use `@export`, `@onready`, `@icon` annotations.

## 2. Singleton Autoloads
Seven singletons are registered in `project.godot`:
1. `EventBus` (`res://src/game/EventBus.gd`): Decoupled signal dispatch across scenes.
2. `Rng` (`res://src/game/Rng.gd`): Seedable random number generator for reproducible games & tests.
3. `GameState` (`res://src/game/GameState.gd`): In-game player stats (gold, insight, day, night phase, inventory, shop tier, strikes).
4. `SaveSystem` (`res://src/game/SaveSystem.gd`): Atomic JSON save/load with temp file rename in `user://savegame.json`.
5. `I18n` (`res://src/game/I18n.gd`): Turkish & English localization helper.
6. `AssetRegistry` (`res://src/game/AssetRegistry.gd`): Loads Tripo GLBs if present, otherwise procedurally generates high quality 3D stylized fallbacks.
7. `AudioEngine` (`res://src/audio/AudioEngine.gd`): 100% procedural 8-bit sound synthesizers + dynamic chiptune background music.

## 3. Directory Layout
- `res://src/game/`: Singletons, state, pure math (`pricing.gd`), seedable RNG.
- `res://src/data/`: Custom Resource classes (`ItemData.gd`, `CustomerArchetype.gd`, `SkillData.gd`, `NewsEntry.gd`, `RandomEvent.gd`, `VipData.gd`) and content databases.
- `res://src/audio/`: Procedural audio generation and dynamic chiptune synth.
- `res://src/scenes/`: 3D and 2D scenes (`MainMenu.tscn`, `ShopCounter.tscn`, `Newspaper.tscn`, `Workshop.tscn`, `Grimoire.tscn`, `ReaperRent.tscn`, `NightSummary.tscn`, `BlackMarket.tscn`, `Codex.tscn`, `Settings.tscn`).
- `res://src/ui/`: UI overlay components (`DuelOverlay.tscn`, `InspectionView.tscn`).
- `res://src/shaders/`: Custom GLSL shaders (`toon_cel.gdshader`, `lens_inspection.gdshader`, `dither_wipe.gdshader`, `crt_vignette.gdshader`).
- `res://assets/`: Fonts, models, materials, icons.
- `res://tools/tripo/`: Tripo AI REST API tool (`generate.py`, `asset_manifest.json`, `report.md`).
- `res://tests/`: Headless unit tests and automated simulation bot.

## 4. 3D Diorama & Visual Philosophy
- Target resolution: 1080x1920 (Portrait 9:16 mobile).
- Low-poly 3D diorama with warm candlelight flicker (`OmniLight3D`), soft fog, dust motes.
- Toon/cel shading with dark outlines.
- Pixel/dither transition wipes between screens.

## 5. Economy & Bargaining Philosophy
- Counter actions: [Accept], [+25% Raise], [-20% Discount], [Offer Another Item], [Barter], [Pawn].
- Pure pricing formula in `res://src/game/pricing.gd`.
- Bargaining duel: delta-time sweep needle minigame with sweet/good/bad zones.
- Crypt rent collected every 5th night by the Reaper. 3 strikes = Eviction ending.

## 6. Procedural Fallback Guarantee
- Game NEVER breaks if Tripo AI models or internet are unavailable.
- `AssetRegistry` generates procedural low-poly CSG/ArrayMesh 3D models with distinct shapes and toon materials.
