You are a senior Godot 4 game developer, technical artist and AI-asset-pipeline engineer. Build a COMPLETE, polished, fully playable 3D game from scratch in ONE run. Do not ask me questions. Do not leave TODOs, stubs, placeholders or "implement later" comments. Make every decision yourself, create all files, import assets, run headless checks, fix every error, and only finish when the project loads and runs without errors or warnings in the Godot console.

# GAME: "Ölülerin Antikacısı" (Antique Shop of the Dead)

A stylized low-poly 3D shop-management + bargaining simulation for MOBILE PORTRAIT (9:16). Inspired by Dealer's Life, Papers Please and classic fantasy dungeon crawlers. The player owns an eerie underworld antique shop where ghosts, skeletons, vampires, zombies, ghouls, necromancers and liches buy, sell, barter and pawn curios. The world is a moody, candle-lit 3D diorama: fixed/slightly-moving cameras, real 3D characters, 3D items you can rotate and inspect, 2D UI on top.

## TECH STACK (mandatory)
- Godot 4.3+ (latest stable available), GDScript with static typing everywhere (typed vars, typed function signatures, no untyped Variant unless unavoidable). Renderer: Compatibility (or Mobile) so it runs well on mobile and web; export presets for Android and Web must be configured.
- Project settings: viewport 1080x1920, stretch mode canvas_items / aspect keep, portrait orientation. On desktop, run in a window with the same 9:16 aspect; extra window area is dark. Touch-friendly (min 44px / ~120px at 1080 width targets), no hover-only interactions. Also support keyboard/mouse shortcuts on desktop, and emulate touch from mouse.
- Architecture: autoload singletons (GameState, SaveSystem, AudioEngine, I18n, EventBus, Rng, AssetRegistry), scene-per-screen, signals over polling, custom Resource classes (`ItemData`, `CustomerArchetype`, `SkillData`, `NewsEntry`, `RandomEvent`, `VipData`) with `.tres` data or JSON loaded into typed objects. No god-scripts; small focused scenes.
- Look: stylized low-poly 3D with toon/cel shading + outline (spatial shader), warm candlelight OmniLights with flicker, volumetric-looking fog (WorldEnvironment fog + glow), dust particles (GPUParticles3D / CPUParticles3D for web), optional pixelation/dither post-process (SubViewport or screen-space shader) to keep a retro "PS1 / pixel" flavor. Optional CRT scanline + vignette overlay (toggleable in settings). Fonts: "Press Start 2P" and "Silkscreen" (download the .ttf files from Google Fonts / fonts repo into `res://assets/fonts/`, include OFL licenses; fall back to a bundled system font if the download is blocked).
- Audio: 100% procedural 8-bit audio generated at runtime with `AudioStreamGenerator` + `AudioStreamGeneratorPlayback` (or pre-rendered `AudioStreamWAV` buffers synthesized in code). NO audio asset files. Implement an `AudioEngine` autoload with: coin jingle, register ding, ghost murmur, skeleton bone rattle, zombie groan, desk slam, success/fail stingers, button blips, restoration sounds (scrub, polish, purify), and a looping dynamic chiptune background music (square/triangle/noise channels, minor-key spooky melody; tempo and intensity rise during bargaining duels and the rent-due night). Master/Music/SFX buses with volume sliders + mute. Handle web audio unlock on first user gesture. Spatialize a few SFX with AudioStreamPlayer3D where it makes sense.
- Languages: full Turkish and English via Godot's translation system (CSV or PO imported as `Translation`, `tr()` keys, `TranslationServer.set_locale`). ALL UI, dialogue, item names/descriptions, news and lore must exist in both. No hardcoded user-facing strings in scenes or scripts. Default = Turkish. Language toggle on the main menu and in settings.
- Tests: use GUT (install the addon from its GitHub release / Asset Library files into `addons/gut`) or a minimal custom headless test runner. Unit tests are mandatory for `pricing.gd`, the seeded RNG, the save/load round-trip, rent logic and pawn logic. Tests must run with `godot --headless -s addons/gut/gut_cmdln.gd` (or equivalent) and pass.

## 3D ASSET PIPELINE WITH TRIPO AI (mandatory, build this first)
The game's characters, items, props and shop environments are 3D models. You must generate them with Tripo AI (https://www.tripo3d.ai, developer API at https://platform.tripo3d.ai) wherever possible, and ship a robust fallback so the game never depends on it at runtime.

1. **Do not drive the website through a browser.** Use the official Tripo REST API. Read the key from the environment variable `TRIPO_API_KEY` (also accept a `.env` file at the project root which MUST be git-ignored; never commit or print the key). Before writing code, fetch/read the CURRENT official Tripo API documentation (web search / fetch) and implement against what the docs say today (endpoints, auth header, task types, polling, output formats, rate limits and credit costs may have changed). As a reference only, the v2 API has historically used `https://api.tripo3d.ai/v2/openapi/task` with a Bearer token, task types such as `text_to_model`, `image_to_model`, `animate_rig`, `animate_retarget`, and `convert_model`, with polling on task status and a downloadable GLB output. Verify, do not assume.
2. **Build an editor-independent generation tool** in `tools/tripo/` (Python 3 script using only `requests`, or a Godot headless `EditorScript`/`SceneTree` script using `HTTPRequest`; pick one and document it):
   - Reads `tools/tripo/asset_manifest.json`, a manifest that you author listing EVERY asset: `id`, `type` (character / item / prop / environment), `prompt_en` (rich text prompt with style suffix, e.g. "stylized low-poly, hand-painted texture, dark fantasy, clean topology, single object, neutral pose, game-ready"), optional `negative_prompt`, target poly budget, whether it needs rigging/animation, and a `fallback` procedural recipe id.
   - Submits tasks, polls with backoff, downloads GLB into `res://assets/models/<type>/<id>.glb`, writes a sidecar `<id>.meta.json` (task id, prompt hash, date, credits used), and is idempotent: skips assets whose prompt hash is unchanged, supports `--only id1,id2`, `--dry-run`, `--max-credits N`, and `--force`.
   - Caps total spend with a configurable budget (default: stop and report instead of overspending), retries on transient errors, and logs a clear generation report (`tools/tripo/report.md`).
   - For characters: request rigged/animated output via Tripo's rigging/animation tasks where available (idle, talk, angry, walk-in/out). If animation retargeting is unavailable or fails, animate procedurally in Godot (see below).
3. **Godot-side import and optimization step** (`tools/post_import.gd` run headless): re-import GLBs, enforce poly/texture budgets (characters ≤ 8k tris, items ≤ 3k tris, props ≤ 4k, environments ≤ 30k; textures ≤ 1024px, mipmaps on, compress for mobile/VRAM-friendly settings), center pivots, normalize scale (items fit a 0.3 m cube, characters ≈ 1.8 m), generate collision/hit-proxy shapes, and wrap each model in a `.tscn` wrapper scene with a standard anchor layout (e.g. `HeadAnchor`, `HandAnchor`, `InspectionRoot`). Apply the toon/outline material override where it improves consistency while keeping Tripo textures.
4. **`AssetRegistry` autoload** maps asset ids → PackedScene. If a Tripo GLB exists, use it; otherwise automatically build a high-quality procedural fallback from Godot primitives/CSG/ArrayMesh (stylized skeleton, ghost with transparent sheet shader, vampire, zombie, ghoul, necromancer, lich, smuggler; and distinct item meshes for every item) so the whole game is fully playable and good-looking even with ZERO Tripo credits or no API key. The fallback set must cover 100% of assets; Tripo assets are a drop-in upgrade, never a requirement.
5. **Run the pipeline yourself** if `TRIPO_API_KEY` is present: generate at minimum all 8+ customer archetypes, the Reaper landlord, 30+ items, shop props (counter, pedestals, magnifying glass, candle, newspaper, cash register, workshop table, grimoire book) and 3 shop-tier environments (or modular wall/floor/props kits for each tier). If the key is absent or credits run out, do NOT stop: ship fallbacks, and print a short section in the README titled "Generate real Tripo assets" with the exact commands.
6. License and provenance: keep a `assets/CREDITS.md` with generator info per asset and a note to check Tripo's current terms for commercial use.

## VISUALS & SCENES
- **Shop Counter scene (main screen):** 3D diorama viewed from a slightly low, gently swaying camera. Customer 3D model stands behind the counter (or floats, for ghosts), item sits on a velvet pad on the counter and can be rotated with drag. Candle flicker, dust motes, hanging cobwebs, props that react to events. Dialogue box (UI) with typewriter text, patience mood icon, action buttons at the bottom within thumb reach.
- **Customers:** 8+ archetypes with 3D models plus procedural idle animation layered on top (breathing/bobbing via Skeleton3D bone poses or node transforms, blinking via material/UV swap or eyelid nodes, jaw rattle for skeletons, ghost flicker/transparency pulse, head tilt on thinking). Also procedural walk-in / walk-out tweens, and reaction animations: happy hop, angry shake, shocked recoil, "lying tell" twitch.
- **Items:** 30+ distinct 3D item models. Each has an "inspection layer": a separate overlay mesh/decal/texture channel with micro-flaw hotspots (synthetic dye patches, glue seams, modern screws, artificial scratches, wrong hallmarks) revealed only inside the magnifying lens.
- **Magnifying Glass inspection (3D):** item is shown in a SubViewport / inspection mode; the player drags a lens (a screen-space shader or second camera masked through a circular viewport) over the item. Hotspots are real 3D positions on the model (stored in item data in local mesh coordinates); a hotspot counts as "found" only when the lens center stays within its radius for a short time. Drag to rotate the item to access hotspots on the back/sides. Limited inspection energy per customer; inspecting costs a bit of customer patience.
- **Shop tiers:** Tier 1 Mütevazı Mahzen (Humble Cellar), Tier 2 Sıcak Yadigar Odası (Warm Heirloom Room), Tier 3 Nekro Sarayı (Necro Palace) as distinct 3D environments with different lighting, more pedestals/storage and visible upgrades. Smooth cinematic camera transitions on tier upgrade.
- **Reaper landlord scene:** dramatic 3D scene with Reaper model, cold lighting, fog, camera push-in, scripted dialogue, sound stinger.
- **Newspaper:** 3D newspaper prop lands on the counter and the camera pushes in to a readable UI-rendered page (in a SubViewport on a quad, or a flat UI screen with a 3D paper transition).
- **Transitions:** pixel/dither wipe shader between screens; never leave a dead-end screen.
- Juice: screen shake on desk slam, coin particles, skull puffs on fail, camera punch-ins on big deals, bloom-ish glow on rare items, hitstop on duel hits.

## CORE LOOP (one "day" = shop day + night)
1. MORNING: Yeraltı Postası (Daily Newspaper): headline, satirical obituaries, classifieds, and a market-trend box (e.g. "Relics +35%", "Cursed items in high demand", "Weapons -20%"). Trends are real modifiers on item category prices that day. Include story-flavored random events (inspector visit, rat infestation, full moon bringing more VIPs, etc.) with real gameplay effects.
2. SHOP DAY: a queue of 5–9 procedurally generated customers arrives one by one (count grows with shop tier). Each customer has: archetype (Gladiator Skeleton, Victorian Ghost, Lich Scholar, Necromancer, Ghoul, Vampire Noble, Zombie Farmer, and VIPs like the Midnight Smuggler), intent (BUY from you or SELL to you), budget/cash, a personality trait (Greedy, Impatient, Skeptical, Generous), a HIDDEN patience meter (shown only as a vague mood face unless Silver Tongue / skills reveal more), taste (preferred categories/eras), and TR/EN dialogue lines for greeting, haggling, accept, refuse, anger, leaving, and lying.
3. NIGHT: summary screen (revenue, profit, best deal, mistakes like buying fakes), then upkeep, optional Restoration Workshop, Grimoire skill purchases, shop upgrade purchase, Black Market, and Crypt Rent check every 5th night.

## ITEMS & APPRAISAL
- Item data model: id, names (tr/en), category (Weapon, Jewelry, Relic, Book/Scroll, Furniture, Potion/Vessel, Cursed, Curio), era, rarity, base value, authenticity (real/fake), flaws[] (condition level 0–100, flaw types and 3D hotspot positions), hidden multiplier (provenance/legendary history), origin story text, model id.
- Customers who SELL may lie about origin/authenticity (liar chance depends on trait; Skeptical/Greedy lie more).
- Fakes have 1–4 detectable flaws; real items may have honest wear. Each flaw must actually be discovered by moving the lens over its hotspot.
- Appraisal Eye skill levels progressively: hotspots shimmer, then authenticity hint %, then origin/history and hidden multiplier are revealed.
- Lie Detector skill: a visible "tell" animation on the seller (twitching jaw, flickering ghost) when they lie.
- Buying a fake without noticing is a real loss; selling a fake to a Skeptical or high-level customer can cause reputation loss / refund demand. Reputation stat affects customer quality and VIP frequency.

## BARGAINING
Counter actions: [Kabul Et / Accept], [+%25 Zam / +25% Raise], [-%20 İndirim / -20% Discount], [Başka Ürün Öner / Offer Another Item], [Takas / Barter], [Rehin Al / Pawn].
- Acceptance logic: "fair value" = base × condition × authenticity × trend × hidden multiplier × era taste; the customer's max pay / min ask depends on trait, personality, budget, and patience. Implement as a documented pure-function module `res://src/game/pricing.gd` (static functions, no node dependencies) with unit tests.
- Pazarlık Düellosu (Bargaining Duel minigame): a timing-based needle sweeping across a bar with colored zones (green sweet spot, yellow ok, red bad). Tap to stop. Sweet spot moves the price strongly in your favor without patience loss; bad hits cost patience and may anger the customer. Sweet-spot width, needle speed and number of rounds depend on customer trait, VIP status, and skills. Show the live price and % delta with satisfying feedback (camera shake on slam, coin particles on win, skull puffs on fail). Drive it from `_process` with delta time (frame-rate independent), and pause correctly.
- Barter: customer offers items from their inventory; player evaluates (fakes possible).
- Pawn (Rehin Al): lend coins against an item at a % of its value with a return-by-N-nights deadline and interest; if unredeemed, the item becomes shop stock at the loan price. Pawn ledger screen.
- If patience hits 0 the customer leaves angrily (possible reputation loss). Necro-Hypnosis can force a deal once per customer (charges per day, with risk).
- Customers can decline items you offer based on taste.

## RESTORATION WORKSHOP (Onarım Atölyesi, 3D workshop table)
3-step mini-flow per item shown on the 3D item: 1) Cleaning (drag to scrub dirt: a dirt mask texture/shader is erased where the finger moves), 2) Polishing (rhythmic tapping / circular motion with a timing score), 3) Purifying (hold-and-release to cleanse a curse/aura inside a window, with glowing aura shader). Each step yields a quality score; the result raises condition and sale value, costs materials/time (limited slots per night). Usta Restorasyon unlocks advanced tools (Holy Water, Ruby Dust, Ghost Silk) that fix specific flaw types and sometimes reveal hidden multipliers. Fakes can never become real (but can be sold honestly as "replicas" to a niche customer type).

## ECONOMY & SURVIVAL
- Currency: Altın / Gold. Insight Points: Sezgi Puanı (from good deals, discovering fakes, perfect duel hits, paying rent on time, completing newspaper-based requests).
- Mezar Kirası (Crypt Rent): every 5 nights the Reaper collects rent (increases per cycle and tier). On time → bonus Insight. Fail → eviction warning (strike 1, 2); 3rd strike = Game Over with a Reaper ending scene and retry/new-game options. Allow partial payment with penalty interest.
- Daily upkeep (candles, cobweb insurance, etc.) scales with tier.
- Inventory & display pedestals (limited slots by tier; items visibly appear on 3D pedestals). Displayed items attract specific customers and sell passively at day end with an event chance.
- Stats: gold, reputation, insight, day, rent countdown, inventory capacity, strikes.
- 30-night campaign with multiple endings (Nekro Sarayı owner / Rich Merchant / Survived barely / Evicted), plus an unlockable endless mode.
- Difficulty selector (Easy / Normal / Hard) scales rent, patience and fake chance. Balance so a careful player can survive 30 nights and a careless one gets punished; write an automated headless simulation test that plays N seeded days with a simple bot strategy and asserts the economy is neither trivially easy nor impossible.

## KARA BÜYÜ GRIMOIRE (Skill Tree, spend Sezgi Puanı)
Six skills, 5 levels each, real mechanical effects, shown as a 3D/UI grimoire book that opens with a page-turn animation:
1. Gümüş Dil / Silver Tongue – reduces patience drain
2. Ekspertiz Gözü / Appraisal Eye – highlights flaws, progressively reveals authenticity/origin/multipliers
3. Yalan Dedektörü / Lie Detector – exposes lying sellers
4. Nekro-Hipnoz / Necro-Hypnosis – force deals (charges per day)
5. Toptan Alım İndirimi / Underworld Wholesale – passive discount when buying
6. Usta Restorasyon / Restoration Mastery – advanced tools & more workshop slots

## SHOP EXPANSION & BLACK MARKET
Three tiers (see above), each with more pedestals/storage, more customers/day, higher rent, higher-tier VIPs and rarer items. Kara Borsa (Black Market) at night: buy stock at random prices with a risk of fakes.

## SCREENS / UX
Main Menu (New Game, Continue, Settings, Language, How to Play) over a living 3D shop backdrop; Interactive Tutorial (first 2 customers guided with highlights); Newspaper; Shop Counter; Inspection overlay (magnifying glass); Duel overlay; Inventory/Pedestals; Workshop; Grimoire; Shop Upgrade; Night Summary; Reaper Rent scene; Game Over/Ending; Settings (volumes, language, scanlines, text speed, text size, reduced motion, graphics quality low/med/high, reset save); Codex/Collection book (discovered items & customers, with a rotatable 3D viewer). Smooth transitions, no dead ends.

## CONTENT VOLUME (must actually be written, not described)
- 30+ unique items with TR/EN names, descriptions, origin stories, categories, flaw types and hotspot data
- 8+ customer archetypes, 4 traits, 6+ lines of dialogue per situation per language, 5+ VIP characters with mini-quests
- 40+ newspaper headlines/obituaries/classifieds in both languages
- 12+ random events

## ENGINEERING REQUIREMENTS
- Folder structure: `res://src/game` (state, pricing, generators, seedable RNG), `res://src/data`, `res://src/audio`, `res://src/scenes`, `res://src/ui`, `res://src/shaders`, `res://assets`, `res://tools`, `res://tests`, `addons/`.
- Strong typing, no unused code, signals for decoupling, object pooling for particles/coins, LOD or visibility ranges where useful, limit draw calls (share materials), keep the main screen at a stable 60 FPS on mid-range mobile in Compatibility renderer. Provide a graphics quality setting that disables post-process, shadows and particles.
- Save system: JSON in `user://` with a version field and migration stub, autosave at safe points, mid-customer save/restore, atomic write (temp file + rename), corrupted-save recovery.
- Edge cases: empty inventory, no money, window/app focus loss (pause audio and timers via `NOTIFICATION_APPLICATION_FOCUS_OUT`), reload recovery, audio unlock on web, missing Tripo models (fallback), missing fonts.
- Accessibility: reduced-motion option (disables shake, camera sway, flashes), readable contrast, optional text size.

## PROCESS (follow exactly)
1. Detect the installed Godot executable (`godot`, `godot4`, or download the official headless/editor build for the OS if absent). Print its version. Create the project with `project.godot`, input map, autoloads, bus layout, export presets.
2. Build the Tripo pipeline and the procedural fallback FIRST, run the pipeline if a key exists, then post-import optimization.
3. Write all remaining scripts, scenes (`.tscn` written as text or built via headless Godot scripts), shaders, data, and translations fully.
4. Validate: `godot --headless --import`, `godot --headless --quit-after` smoke-run of every scene, run all tests, and check the console for ZERO errors/warnings (parser errors, missing resources, translation keys missing in either language). Add a script that scans for missing translation keys and untranslated hardcoded strings.
5. Self-playtest with a scripted headless bot and logic checks: new game, 2 days, buy a fake, discover a flaw, win and lose a duel, pawn an item, restore an item, buy a skill, pay rent, miss rent, upgrade the shop, save/load, switch language, finish a game over and an ending. Fix every bug found.
6. Export a Web build (and an Android debug build if the toolchain is available; otherwise leave the preset ready) and confirm export succeeds.
7. Write a README: requirements, how to open/run, how to set `TRIPO_API_KEY` and regenerate assets, how to add a new item/customer, how to run tests.
8. Finish by telling me the exact commands to run the game and to generate the Tripo assets.

The final result must feel like a finished commercial-quality indie game: juicy feedback, charming stylized 3D, atmospheric spooky-funny tone, great chiptune sound, deep but readable systems. Prioritize a game that WORKS end to end (with fallback assets) over unnecessary extras, but implement every feature listed above.
