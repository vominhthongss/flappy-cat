# Software Design & Architecture Document (SDD) — Flappy Cat

> **Standard:** arc42 / IEEE 1016 · **Language:** English | [Tiếng Việt](../../vi/02-architecture-design/sdd.md)
> **Product:** Flappy Cat (`com.donutbitestudio.flappycat`) · **Engine:** Godot 4.7 (`GL Compatibility`)

---

## 1. Introduction & Architectural Goals

Flappy Cat is designed around four top-priority architectural quality goals:
1. **Single-Codebase Cross-Platform Parity:** One Godot 4 codebase (`GL Compatibility`) exports cleanly to Web, Android, and iOS without maintaining duplicated web/mobile logic.
2. **Deterministic, Decoupled Simulation:** Gameplay physics, collision, and state live in a scene-independent `RefCounted` engine (`GameEngine`), enabling exact tuning, easy testability, and offscreen store screenshot automation.
3. **Crisp Pixel Art + Native-Resolution Typography:** The game world renders at a low virtual resolution (`width × 270`, nearest-neighbor scaled) while HUD, modals, and floating score popups render at native screen resolution for crisp Vietnamese diacritics and CJK/Thai glyphs.
4. **Non-Intrusive Monetization & Store Compliance:** Dynamic AdMob plugin loading keeps Web/Desktop builds warning-free, while Banner visibility, Safe Area padding, audio auto-mute, UMP/GDPR, and iOS ATT are enforced centrally in `AdManager` and `Main`.

---

## 2. Context & Scope

```mermaid
flowchart LR
    Player["Player (Touch / Keyboard / Mouse)"] --> App["Flappy Cat Client (Godot 4)"]
    App --> LocalStore["Local Storage (user://flappy_cat_save.cfg / IndexedDB)"]
    App --> AdMob["Google AdMob SDK (Banner & Rewarded - Mobile Only)"]
    App --> UMP["Google UMP SDK (GDPR & iOS ATT - Mobile Only)"]
    App --> PolicyWeb["Static Privacy Policy URL (GitHub Pages)"]
```

- **No Backend Server:** The application never transmits user gameplay data to any first-party server.
- **External Network Traffic:** Strictly limited to Google AdMob/UMP SDKs on Android and iOS, plus external browser opening (`OS.shell_open`) when the player taps **Privacy**.

---

## 3. Building Block View

### 3.1 Layered Architecture
Flappy Cat follows a 4-layer architecture orchestrated by `Main` ([scenes/main.tscn](../../../scenes/main.tscn)):

```mermaid
flowchart TD
    subgraph Orchestration["Orchestration & UI Layer (Native Resolution)"]
        Main["Main (scripts/main.gd)"]
        Title["TitleOverlay + TitleLockup"]
        HUD["HudOverlay"]
        Modal["GameModal"]
        Popup["PopupLayer"]
        UiKit["UiFonts / UiStyles / PixelStyleBox / PixelIcon"]
    end

    subgraph Rendering["Pixel-Art Rendering Layer (SubViewport: W x 270)"]
        World["WorldRenderer (Node2D)"]
        Sprites["Sprites (Baked ImageTexture Cache)"]
    end

    subgraph Core["Pure Simulation Layer (RefCounted)"]
        Engine["GameEngine (State Machine, Physics, Pool)"]
        I18n["I18n (7 Languages)"]
    end

    subgraph Autoloads["Autoload Singletons"]
        Storage["Storage (ConfigFile)"]
        SoundFX["SoundFX (Procedural WAV Synth)"]
        AdManager["AdManager (Dynamic AdMob & UMP Wrapper)"]
    end

    Main --> Engine
    Main --> World
    Main --> Popup
    Main --> Title
    Main --> HUD
    Main --> Modal
    Main --> AdManager
    Main --> SoundFX
    World --> Engine
    World --> Sprites
    Popup --> Engine
    Engine --> Storage
    Engine --> SoundFX
    Engine --> I18n
    AdManager --> SoundFX
    Title --> UiKit
    HUD --> UiKit
    Modal --> UiKit
```

### 3.2 Module Responsibilities
| Component | Type | Responsibility |
| --- | --- | --- |
| `Main` (`scripts/main.gd`) | `Control` | Root coordinator: builds scene tree programmatically, computes portrait stage & mobile Safe Area + banner margins, routes keyboard/touch/lifecycle events, subscribes to `GameEngine.snapshot_changed` and `AdManager` signals. |
| `GameEngine` (`scripts/game_engine.gd`) | `RefCounted` | Pure gameplay simulation: 5-state machine, physics, pipe & Gold Fish spawning, difficulty ramp, AABB/radius collisions, 120-slot particle pool, revive mechanic, and unidirectional snapshot emission (`snapshot_changed`). |
| `WorldRenderer` (`scripts/world_renderer.gd`) | `Node2D` | Read-only pixel-art renderer inside `SubViewport` (`W × 270`, nearest filter): 3 sky/parallax biomes, celestial bodies, pagodas, segmented bamboo pipes, moving-pipe telegraphs, ground scrolling, cat sprite & invincibility halo, and particles. |
| `PopupLayer` (`scripts/ui/popup_layer.gd`) | `Control` | Renders floating score popups (`+2 GOLD FISH!`, `10 PTS!`) and collision hit-flash in native screen resolution mapped from virtual world coordinates via `world_scale`. |
| `Sprites` (`scripts/sprites.gd`) | `RefCounted` | Compiles ASCII pixel-art matrices (5 cat animation frames × 3 skin palettes + Gold Fish) into cached `Image` and `ImageTexture` instances. |
| `I18n` (`scripts/i18n.gd`) | `RefCounted` | Holds 7-language dictionary (42 keys each), OS locale detection (`detect_system_language`), and persistence helpers. |
| `Storage` (`scripts/storage.gd`) | Autoload `Node` | Persistent key/value wrapper over `ConfigFile` (`user://flappy_cat_save.cfg`). |
| `SoundFX` (`scripts/sound_fx.gd`) | Autoload `Node` | Offline procedural retro synthesizer (triangle, polyBLEP square/sawtooth, biquad low-pass noise) rendered progressively into 44.1 kHz 16-bit mono `AudioStreamWAV` streams played via a 10-player pool; separates user mute from `_ad_muted`. |
| `AdManager` (`scripts/ad_manager.gd`) | Autoload `Node` | Dynamic-loading facade over Poing AdMob v5.1.0 & UMP: consent/ATT, PG content cap, Anchored Adaptive Banner lifecycle & safe height calculation, Rewarded Ad preloading/retry (30 s backoff), and desktop debug simulation. |
| `scripts/ui/*` | `Control` / `StyleBox` | Programmatic pixel-art UI (`TitleOverlay`, `TitleLockup`, `HudOverlay`, `GameModal`, `UiFonts`, `UiStyles`, `PixelStyleBox`, `PixelIcon`). |

---

## 4. Runtime View

### 4.1 Game State Machine
```mermaid
stateDiagram-v2
    [*] --> TITLE_MENU
    TITLE_MENU --> READY : "start_new_game()"
    READY --> PLAYING : "trigger_jump_input()"
    READY --> TITLE_MENU : "Android Back"
    PLAYING --> PAUSED : "toggle_pause() / focus out"
    PAUSED --> PLAYING : "toggle_pause()"
    PAUSED --> READY : "start_new_game()"
    PAUSED --> TITLE_MENU : "return_to_title()"
    PLAYING --> GAME_OVER : "collision -> tumble -> _finish_game_over()"
    GAME_OVER --> READY : "revive_current_run() (max 1/run) OR start_new_game()"
    GAME_OVER --> TITLE_MENU : "return_to_title()"
```

**Banner Visibility Invariant (enforced in `Main._sync_ui()`):**
- `TITLE_MENU`, `PAUSED`, `GAME_OVER` → `AdManager.show_banner()`
- `READY`, `PLAYING` → `AdManager.hide_banner()`

### 4.2 Rewarded Continue Sequence
```mermaid
sequenceDiagram
    actor Player
    participant Modal as GameModal
    participant Main
    participant Ad as AdManager
    participant Audio as SoundFX
    participant Engine as GameEngine

    Player->>Modal: Tap "CONTINUE (WATCH AD)"
    Modal->>Main: emit continue_ad_pressed
    Main->>Engine: can_revive() -> true
    Main->>Ad: show_rewarded("continue_run", callback, lang)
    alt Ad Ready (Mobile) or Debug Simulation
        Ad->>Audio: set_ad_mute(true)
        Ad-->>Player: Present Fullscreen Rewarded Ad
        Player-->>Ad: Completes Ad (on_user_earned_reward)
        Ad-->>Ad: FullScreenContentCallback dismissed
        Ad->>Audio: set_ad_mute(false)
        Ad->>Ad: Preload next Rewarded Ad
        Ad->>Main: callback(earned = true)
        Main->>Engine: revive_current_run()
        Note over Engine: revives_used += 1, invincible_timer = 1.5s,<br/>clear pipes/fish < anchor_x + 115, state = READY
        Engine->>Main: emit snapshot_changed
        Main->>Ad: hide_banner()
    else Ad Not Ready / Dismissed Early
        Ad->>Main: toast_requested("adLoading" / "adNotReady")
        Ad->>Main: callback(earned = false)
        Note over Main: Remain on GAME_OVER
    end
```

### 4.3 Startup Consent & AdMob Initialization Sequence (Mobile)
```mermaid
sequenceDiagram
    participant Ad as AdManager
    participant UMP as Google UMP
    participant SDK as Google MobileAds
    participant Main

    Ad->>Ad: _detect_plugin() via global_class_list
    Ad->>UMP: consent_information.update(params)
    UMP-->>Ad: _on_consent_updated()
    Ad->>Main: emit privacy_status_changed
    alt Consent Form Required
        Ad->>UMP: load_consent_form() & form.show()
        UMP-->>Ad: _on_form_dismissed()
        Ad->>Main: emit privacy_status_changed
    end
    Ad->>Ad: can_request_ads() == true
    Ad->>SDK: set_request_configuration(PG) & initialize()
    SDK-->>Ad: _on_sdk_ready()
    Ad->>SDK: _load_rewarded()
    opt _banner_wanted == true
        Ad->>SDK: show_banner() (Anchored Adaptive BOTTOM)
    end
```

---

## 5. Deployment View

| Target | Export Path | Key Build Characteristics |
| --- | --- | --- |
| **Web** | `builds/web/index.html` | `addons/*` excluded, `thread_support = false` (no COOP/COEP headers required), works on any static host (GitHub Pages, Netlify, local HTTP). |
| **Android** | `builds/android/flappy-cat.aab` | Gradle build, AAB format (`export_format = 1`), `arm64-v8a` + `armeabi-v7a`, `min_sdk = 24`, `target_sdk = 36`, `INTERNET` & `ACCESS_NETWORK_STATE` permissions, `immersive_mode = false`. |
| **iOS** | `builds/ios/flappy-cat.xcodeproj` | Export Xcode project (`export_project_only = true`), `arm64`, `min_ios_version = 14.0`, iPhone-only (`targeted_device_family = 0`), auto-generated `PrivacyInfo.xcprivacy` + `NSUserTrackingUsageDescription`. |

All three presets exclude `tools/*`, `store/*`, `docs/*`, `builds/*`, and `*.md`.

---

## 6. Crosscutting Concepts

### 6.1 Dual-Resolution Viewport & Safe-Area Layout
- **Window Base:** `390×844` with `stretch/mode = "canvas_items"` and `stretch/aspect = "expand"`.
- **Stage Clamping:** On mobile/narrow viewports (`aspect <= 0.62`), `_stage` fills the viewport edge-to-edge. On wide desktop screens (`aspect > 0.62`), `_stage` clamps to a centered `9:16` (`0.5625`) phone frame flanked by `#122117`.
- **Pixel World Scaling:** `GameEngine.resize()` fixes `virtual_height = 270` and sets `virtual_width = clamp(round(270 * aspect), 110, 660)`. `SubViewport` renders at `(virtual_width, 270)` and scales up via a `TEXTURE_FILTER_NEAREST` `TextureRect`.
- **Safe Area + Banner Reservation:** `Main._apply_safe_area()` maps `DisplayServer.get_display_safe_area()` into viewport coordinates and adds `AdManager.banner_reserved_height()` (`banner_dp.y -> virtual px + 20.0`) to the bottom margin of `TitleOverlay` and `GameModal`.

### 6.2 Dynamic CJK/Thai Font Fallback Chain
- Primary Latin/Vietnamese fonts: `ChakraPetch` (500/600/700) and `JetBrainsMono-Variable`.
- Subset CJK fonts (`NotoSansJP/TC/SC/KR-Bold-subset.ttf`) + full `NotoSansThai-Medium.ttf` (~261 KB total) are dynamically re-ordered on `UiFonts.set_language(lang)` so the active language's Han glyph standard takes top priority.
- `locale/include_text_server_data = true` ensures proper HarfBuzz/ICU shaping for Thai tone marks and Vietnamese diacritics.

### 6.3 Dynamic AdMob Plugin Isolation
`AdManager` never uses static class references to `MobileAds`, `AdView`, or `UserMessagingPlatform`. Instead, `_detect_plugin()` inspects `ProjectSettings.get_global_class_list()` and loads scripts dynamically via `load(path)` only on `Android` and `iOS`. Consequently, the same codebase runs cleanly on Web and desktop editors even when `addons/*` is stripped.

---

## 7. Architecture Decision Records (ADRs)

All major architectural trade-offs are formally recorded in [docs/adr/README.md](../../adr/README.md):

| ADR | Decision Summary |
| --- | --- |
| [ADR-0001](../../adr/0001-godot-4-as-primary-source.md) | Godot 4 (`GL Compatibility`) as sole source of truth; keep `builds/` tracked in Git. |
| [ADR-0002](../../adr/0002-decoupled-game-architecture.md) | Decoupled `GameEngine` – `WorldRenderer` – UI architecture on a mobile-first virtual viewport. |
| [ADR-0003](../../adr/0003-admob-banner-rewarded-and-ump.md) | Google AdMob (Banner + Rewarded only), dynamic loading, and UMP/GDPR compliance. |
| [ADR-0004](../../adr/0004-rewarded-continue-revive-mechanic.md) | Rewarded Continue streak-revive mechanic (1×/run, obstacle clearing, `READY` re-entry, 1.5 s invincibility). |
| [ADR-0005](../../adr/0005-i18n-7-languages-and-font-subsetting.md) | 7-language i18n and automated CJK font subsetting strategy. |
| [ADR-0006](../../adr/0006-store-release-pipeline-and-compliance.md) | App Store / Google Play export pipeline and pixel-exact offscreen store screenshot automation. |

---

## 8. Risks & Technical Debt

| Risk / Debt | Impact | Mitigation / Action Required |
| --- | --- | --- |
| **Temporary AdMob IDs** | `project.godot` (`[admob]`) and `scripts/ad_manager.gd` (`PROD_IDS`) currently borrow `lofi-garden` IDs. | Replace with dedicated **Flappy Cat** Android & iOS App IDs and Ad Unit IDs before store submission. |
| **Dynamic Reflection in `AdManager`** | Upgrading Poing AdMob plugin could rename script methods without compile-time errors. | Guarded by `_script_has()` checks; verify on real Android & iOS hardware after any plugin upgrade. |
| **CJK Subset Font Drift** | Adding new Japanese/Chinese/Korean characters in `scripts/i18n.gd` without regenerating fonts causes missing glyphs (tofu). | Always run `python3 tools/build_fonts.py` after editing CJK strings in `scripts/i18n.gd`. |
| **Snapshot Dictionary Contract** | `GameEngine.get_snapshot()` uses string keys consumed by `Main`. | Keep snapshot keys documented in [Codebase API Reference](../04-reference/codebase-api.md) and update `Main._sync_ui()` atomically. |
| **Godot 4.7 Headless Reimport Workaround** | `.gdignore` files inside `addons/admob/internal/translations/` and `addons/admob/gdscript/sample/` prevent headless CSV reimport crashes. | Do not delete these `.gdignore` files unless verified after upgrading Godot/plugin versions. |
