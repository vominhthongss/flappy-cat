# Codebase & Module API Reference — Flappy Cat

> **Diátaxis Quadrant:** Reference · **Language:** English | [Tiếng Việt](../../vi/04-reference/codebase-api.md)

This reference documents every public class, Autoload singleton, signal, method, and gameplay tuning constant across `scripts/`.

---

## 1. Autoload Singletons (`project.godot`)

### 1.1 `Storage` ([scripts/storage.gd](../../../scripts/storage.gd))
Persistent key/value wrapper over Godot `ConfigFile` (`user://flappy_cat_save.cfg`, section `"save"`).
| Method | Signature | Description |
| --- | --- | --- |
| `get_value` | `(key: String, default_value: Variant = null) -> Variant` | Reads persisted key or returns `default_value`. |
| `set_value` | `(key: String, value: Variant) -> void` | Writes key and immediately saves `SAVE_PATH`. |

### 1.2 `SoundFX` ([scripts/sound_fx.gd](../../../scripts/sound_fx.gd))
Procedural retro audio synthesizer (`44100 Hz`, 16-bit mono `AudioStreamWAV`, 10-player round-robin pool, progressive 1-effect-per-frame rendering).
| Method | Signature | Description |
| --- | --- | --- |
| `is_muted` | `() -> bool` | Returns user mute state. |
| `set_muted` | `(mute: bool) -> void` | Persists user mute state under `bamboo_cat_muted`. |
| `toggle_mute` | `() -> bool` | Toggles user mute; plays `click` if unmuted; returns new state. |
| `set_ad_mute` | `(mute: bool) -> void` | Temporary mute during fullscreen ads (stops active players when `true`; does not overwrite user mute). |
| `play_jump` / `play_fish_bonus` / `play_milestone` / `play_crash` / `play_click` | `() -> void` | Plays the named synthesized effect. |
| `play_score` | `(streak_score: int) -> void` | Plays pentatonic score chime (`PENTATONIC[streak_score % 6]`). |

### 1.3 `AdManager` ([scripts/ad_manager.gd](../../../scripts/ad_manager.gd))
Dynamic-loading facade over Poing Studios AdMob v5.1.0 & UMP.
- **Signals:**
  - `rewarded_finished(tag: String, earned: bool)`
  - `privacy_status_changed`
  - `toast_requested(key: String)`
- **Key Constants:** `FORCE_TEST_IDS := false`, `BANNER_ENABLED := true`, `BANNER_GAP := 20.0`, `BANNER_FALLBACK_DP := Vector2(320, 50)`, `SIMULATE_BANNER_IN_DEBUG := true`, `MAX_AD_CONTENT_RATING := "PG"`.
- **Key Methods:**
  | Method | Signature | Description |
  | --- | --- | --- |
  | `use_test_ids` | `static () -> bool` | Returns `FORCE_TEST_IDS or OS.is_debug_build()`. |
  | `privacy_policy_url` | `static () -> String` | Combines `app_info/website` + `app_info/privacy_policy_path`. |
  | `update_layout_bounds` | `(stage_rect: Rect2, safe_bottom: float) -> void` | Updates stage bounds for fake banner positioning. |
  | `can_request_ads` | `() -> bool` | Checks UMP consent permission to request ads. |
  | `privacy_options_required` | `() -> bool` | Whether the **Ad Choices** footer button must be displayed (EEA/UK). |
  | `show_privacy_options` | `() -> void` | Opens UMP privacy options form (emits toast on non-mobile/error). |
  | `should_show_rewarded_button` | `() -> bool` | `true` on mobile or non-web debug builds; `false` on Web release. |
  | `is_rewarded_ready` | `() -> bool` | Whether a rewarded ad is loaded (or simulated in desktop debug). |
  | `is_showing_rewarded` | `() -> bool` | `true` while fullscreen rewarded ad / simulation is active. |
  | `show_rewarded` | `(tag: String, callback := Callable(), lang := "en") -> void` | Displays rewarded ad; always invokes `callback(earned: bool)` once. |
  | `banner_size_dp` | `() -> Vector2` | Anchored adaptive banner size in dp. |
  | `banner_reserved_height` | `() -> float` | Virtual-px bottom reservation (`banner_dp.y -> virtual px + BANNER_GAP`). |
  | `show_banner` / `hide_banner` | `() -> void` | Shows or hides the bottom banner (or debug fake banner). |

---

## 2. Core Gameplay & Rendering Classes

### 2.1 `GameEngine` ([scripts/game_engine.gd](../../../scripts/game_engine.gd))
- **Inheritance:** `RefCounted`
- **Signal:** `snapshot_changed(snap: Dictionary)`
- **Enums:**
  - `State { TITLE_MENU, READY, PLAYING, PAUSED, GAME_OVER }`
  - `PK { DUST, LEAF, SPARKLE, STAR, FIREFLY }`
- **Tuning Constants:**
  | Constant | Value | Meaning |
  | --- | --- | --- |
  | `VIRTUAL_HEIGHT` | `270` | Fixed virtual canvas height (px) |
  | `GROUND_HEIGHT` | `34` | Ground strip height (px) |
  | `PLAYABLE_HEIGHT` | `236` | Sky playable height (`270 - 34`) |
  | `MIN_VIRTUAL_WIDTH` / `MAX_VIRTUAL_WIDTH` | `110` / `660` | Dynamic virtual width clamp |
  | `GRAVITY` | `690.0` | Downward acceleration (px/s²) |
  | `JUMP_VELOCITY` | `-210.0` | Upward jump impulse (px/s) |
  | `MAX_FALL_SPEED` | `320.0` | Terminal fall velocity (px/s) |
  | `PIPE_WIDTH` | `26` | Bamboo pipe shaft width (px) |
  | `CAT_HITBOX_HALF_W` / `CAT_HITBOX_HALF_H` | `6.5` / `5.5` | Cat collision half-extents (px) |
  | `PARTICLE_POOL_SIZE` | `120` | Pre-allocated reusable particles |
  | `MAX_REVIVES_PER_RUN` | `1` | Maximum rewarded continues per run |
  | `REVIVE_INVINCIBLE_DURATION` | `1.5` | Post-revive invincibility window (s) |
- **Difficulty Formulas:**
  - Scroll speed: `92 + min(1.0, score / 38.0) * 56` (`92` → `148` px/s)
  - Pipe gap height: `round(76 - min(1.0, score / 35.0) * 18)` (`76` → `58` px)
  - Pipe horizontal spacing: `round(142 - min(1.0, score / 35.0) * 18)` (`142` → `124` px)
  - Moving pipe chance (`score >= 6`): `min(0.5, 0.2 + (score - 6) * 0.018)`
  - Moving pipe amplitude: `12.0 + min(12, floor(score / 5.0))` px
  - Gold Fish spawn (`score >= 2`): `35%` chance per pipe, pickup radius `15` px (`+2` pts)
- **Public Methods:** `resize(w, h)`, `update(dt)`, `start_new_game()`, `return_to_title()`, `can_revive()`, `revive_current_run()`, `toggle_pause()`, `pause_if_playing()`, `trigger_jump_input()`, `can_restart_from_game_over()`, `get_cat_skin()`, `set_cat_skin(skin)`, `set_language(lang)`, `get_game_state()`, `get_snapshot()`.
- **Snapshot Dictionary Contract (`get_snapshot()`):**
  ```gdscript
  {
    "gameState": GameEngine.State,
    "score": int,
    "highScore": int,
    "fishCollected": int,
    "pipesCleared": int,
    "isNewBest": bool,
    "canRevive": bool,
    "revivesUsed": int,
  }
  ```

### 2.2 `WorldRenderer` ([scripts/world_renderer.gd](../../../scripts/world_renderer.gd))
- **Inheritance:** `Node2D`
- **Property:** `engine: GameEngine`
- **Biomes (`BIOMES`):** 3 palettes cycled via `BIOMES[int(floor(engine.score / 12.0)) % 3]` (`0`: Morning Bamboo Mist, `1`: Golden Hour Sunset, `2`: Moonlit Lantern Night).

### 2.3 `Sprites` ([scripts/sprites.gd](../../../scripts/sprites.gd))
- **Inheritance:** `RefCounted`
- **Static API:**
  - `get_cat_image(skin: String, frame: String) -> Image`
  - `get_cat_sprite(skin: String, frame: String) -> ImageTexture`
  - `get_golden_fish_sprite() -> ImageTexture`
- **Valid Skins:** `"ginger"`, `"calico"`, `"tuxedo"`.
- **Valid Cat Frames:** `"flap"`, `"glide"`, `"fall"`, `"blink"`, `"bonk"`.

### 2.4 `I18n` ([scripts/i18n.gd](../../../scripts/i18n.gd))
- **Inheritance:** `RefCounted`
- **Supported Codes:** `["en", "vi", "ja", "zh_TW", "zh_CN", "ko", "th"]`
- **Static API:** `detect_system_language()`, `load_saved_language()`, `save_language(lang)`, `t(lang, key)`, `milestone_popup(lang, score)`, `medal(lang, id)`, `cat_skin(lang, id)`, `native_name(lang)`, `short_code(lang)`.

---

## 3. UI & Scene Controller Classes (`scripts/main.gd`, `scripts/ui/*`)

| Class | File | Signals / Primary Methods |
| --- | --- | --- |
| `Main` | [scripts/main.gd](../../../scripts/main.gd) | Root controller (`PORTRAIT_MAX_ASPECT := 0.5625`, `DESKTOP_CLAMP_THRESHOLD := 0.62`); wires `GameEngine`, `WorldRenderer`, `PopupLayer`, `TitleOverlay`, `HudOverlay`, `GameModal`, and toast notifications. |
| `TitleOverlay` | [scripts/ui/title_overlay.gd](../../../scripts/ui/title_overlay.gd) | Signals: `language_selected(lang)`, `skin_selected(skin)`, `start_pressed`, `privacy_policy_pressed`, `ad_options_pressed`. Methods: `set_safe_margins(...)`, `update_state(...)`, `close_popups()`, `refresh()`. |
| `HudOverlay` | [scripts/ui/hud_overlay.gd](../../../scripts/ui/hud_overlay.gd) | Signals: `mute_toggled`, `pause_toggled`. Methods: `set_safe_margins(...)`, `update_state(...)`, `refresh()`. |
| `GameModal` | [scripts/ui/game_modal.gd](../../../scripts/ui/game_modal.gd) | Signals: `resume_pressed`, `continue_ad_pressed`, `restart_pressed`, `return_title_pressed`. Methods: `set_safe_margins(...)`, `update_state(...)`, `refresh()`. Medal thresholds: `>=5` Bronze, `>=15` Silver, `>=30` Gold, `>=50` Platinum. |
| `PopupLayer` | [scripts/ui/popup_layer.gd](../../../scripts/ui/popup_layer.gd) | Properties: `engine: GameEngine`, `world_scale: float`. Renders native-res score popups and white/cream impact flash. |
| `TitleLockup` | [scripts/ui/title_lockup.gd](../../../scripts/ui/title_lockup.gd) | Properties: `text`, `font_px`. Draws bamboo-scroll title banner (360×88 viewBox). |
| `UiFonts` | [scripts/ui/ui_fonts.gd](../../../scripts/ui/ui_fonts.gd) | Static API: `set_language(lang)`, `chakra(weight := 500)`, `mono(weight := 700)`. Dynamically reorders CJK/Thai fallback fonts. |
| `UiStyles` | [scripts/ui/ui_styles.gd](../../../scripts/ui/ui_styles.gd) | Static factories: `panel_box`, `badge_light`, `badge_dark`, `apply_primary_btn`, `apply_secondary_btn`, `apply_ghost_btn`, `make_label`. |
| `PixelStyleBox` | [scripts/ui/pixel_style_box.gd](../../../scripts/ui/pixel_style_box.gd) | Custom `StyleBox` with builder methods: `make(...)`, `with_shadow(...)`, `with_insets(...)`, `with_ring(...)`. |
| `PixelIcon` | [scripts/ui/pixel_icon.gd](../../../scripts/ui/pixel_icon.gd) | `Kind { VOLUME, VOLUME_X, PAUSE, PLAY, MEDAL, NO_MEDAL }`; method `setup(p_kind, p_medal := {})`. |
