# Asset Provenance and Credits

## 3D Assets
- **Primary Generator:** [Tripo AI](https://www.tripo3d.ai) via official REST API v2.
  - License/Commercial use: Assets generated through paid/developer plans are subject to Tripo 3D's Terms of Service.
- **Procedural Engine:** In-engine procedural fallback builder (`AssetRegistry.gd`).
  - Procedural CSG/ArrayMesh low-poly models generated dynamically with Godot's built-in geometry engines.

## Audio
- **100% Procedural 8-bit Audio:** Synthesized at runtime directly from mathematical wave functions (Square, Triangle, Noise, Sine) via `res://src/audio/AudioEngine.gd`.
- No third-party copyright sound clips or audio assets.

## Fonts
- **Press Start 2P** (CodeMan38, SIL Open Font License 1.1)
- **Silkscreen** (Jason Kottke, SIL Open Font License 1.1)
- System fallbacks supported for headless environments.
