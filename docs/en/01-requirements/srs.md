# Software Requirements Specification (SRS) — Flappy Cat

> **Standard:** ISO/IEC/IEEE 29148 · **Language:** English | [Tiếng Việt](../../vi/01-requirements/srs.md)
> **Product:** Flappy Cat (`com.donutbitestudio.flappycat`) · **Version:** `1.0.0` · **Engine:** Godot 4.7 (`GL Compatibility`)

---

## 1. Introduction

### 1.1 Purpose
This document defines the functional, non-functional, interface, and compliance requirements for **Flappy Cat**, a cross-platform 2D pixel-art arcade game built with Godot 4. It serves as the authoritative specification for engineering, QA, localization, and store release audits across **Web**, **Android (Google Play)**, and **iOS (App Store)**.

### 1.2 Scope
Flappy Cat is a single-player, offline-capable one-tap arcade game in which the player guides a pixel-art cat through procedurally spawned bamboo pipes, collects bonus Gold Fish, progresses through dynamic time-of-day biomes, and earns score-based medals.

- **In Scope:** Core arcade loop, physics and difficulty scaling, 3 cat skins, 3 visual biomes, 4 medal tiers, procedural retro audio, local persistence, 7-language localization with CJK/Thai font support, Google AdMob monetization (Anchored Adaptive Banner + optional Rewarded Continue), UMP/GDPR & iOS ATT privacy compliance, and automated store asset generation.
- **Out of Scope:** User accounts/authentication, cloud saves, multiplayer/leaderboards, chat/UGC, in-app purchases (IAP), interstitial or app-open ads, and custom backend servers.

### 1.3 Definitions & Acronyms
| Term | Meaning |
| --- | --- |
| **Virtual Resolution** | Internal pixel-art coordinate space (`width × 270`, where playable sky is `236` and ground is `34`). |
| **Rewarded Continue** | Optional opt-in rewarded ad flow allowing a player to revive once per run while preserving score. |
| **UMP / GDPR** | Google User Messaging Platform for European Economic Area (EEA) / UK consent management. |
| **ATT / IDFA** | Apple App Tracking Transparency framework and Identifier for Advertisers on iOS. |
| **Safe Area** | Non-obstructed screen area excluding device notches, Dynamic Island, rounded corners, and system bars. |

---

## 2. Overall Description

### 2.1 Product Perspective
Flappy Cat is a standalone client application with zero proprietary backend dependencies:
- **Game State & Preferences:** Persisted locally via Godot `ConfigFile` at `user://flappy_cat_save.cfg` (mapped to IndexedDB on Web).
- **External SDKs (Mobile only):** Google Mobile Ads SDK (via Poing Studios AdMob plugin v5.1.0) and Google UMP SDK for consent and iOS ATT explainer.

### 2.2 User Classes & Characteristics
1. **Casual Mobile Players (Android / iOS):** Primary audience (aged 13+), playing short portrait one-handed sessions with touch input.
2. **Desktop / Web Players:** Secondary audience playing via browser or desktop build using keyboard (`Space`, `Up`, `W`, `P`, `Esc`, `M`) or mouse click.
3. **Maintainers / Release Engineers:** Developers updating translations, regenerating CJK subset fonts, exporting multi-platform packages, and preparing store submissions.

### 2.3 Operating Environment
| Platform | Minimum Requirement | Orientation / Viewport | Renderer |
| --- | --- | --- | --- |
| **Android** | API 24 (Android 7.0), `target_sdk = 36`, `arm64-v8a` & `armeabi-v7a` | Portrait (`orientation = 1`), edge-to-edge, `immersive_mode = false` | GL Compatibility |
| **iOS** | iOS 14.0+, `arm64`, iPhone family (`targeted_device_family = 0`) | Portrait (`orientation = 1`), Safe Area aware | GL Compatibility |
| **Web** | Modern browser with WebGL 2 & IndexedDB (`threads = false`) | Responsive; clamped to 9:16 portrait stage on wide screens | GL Compatibility |

### 2.4 Design & Implementation Constraints
- **CON-01:** Godot 4 (`GL Compatibility`) is the sole primary source of truth (see [ADR-0001](../../adr/0001-godot-4-as-primary-source.md)).
- **CON-02:** Only **Banner** and **Rewarded** ad formats are permitted; **Interstitial** and **App Open** ads are strictly forbidden (see [ADR-0003](../../adr/0003-admob-banner-rewarded-and-ump.md)).
- **CON-03:** Target audience is **13+** (not directed at children under 13); maximum ad content rating is capped at `PG`.
- **CON-04:** `builds/` must remain tracked in Git (never added to `.gitignore`), while `export_presets.cfg` excludes `builds/*`, `docs/*`, `store/*`, and `tools/*` from exported binaries.
- **CON-05:** Mainland China App Store storefront is excluded (requires Banhao game license).

---

## 3. Functional Requirements

### 3.1 Game State Lifecycle
| ID | Priority | Requirement |
| --- | --- | --- |
| **FR-001** | Must | The game shall operate as a deterministic 5-state machine: `TITLE_MENU`, `READY`, `PLAYING`, `PAUSED`, and `GAME_OVER`. |
| **FR-002** | Must | On launch, the game shall enter `TITLE_MENU` with an animated idle cat, scrolling bamboo grove backdrop, skin selector, language picker, best score badge (when `high_score > 0`), and `START GAME` CTA. |
| **FR-003** | Must | Selecting `START GAME` (or pressing `Space`/`Enter` on `TITLE_MENU`) shall reset run metrics and transition to `READY`, waiting for the player's first jump input before spawning active obstacles. |
| **FR-004** | Must | During `PLAYING`, the player shall be able to pause/resume via the HUD pause button, `P`/`Esc` key, or Android Back button; losing app focus or backgrounding (`NOTIFICATION_APPLICATION_FOCUS_OUT`, `NOTIFICATION_APPLICATION_PAUSED`) shall automatically pause active gameplay. |
| **FR-005** | Must | Upon collision, the game shall play a brief impact freeze (`55 ms` hitstop), screen shake, flash overlay, crash burst particles, and cat tumble animation before entering `GAME_OVER`, with a `0.35 s` restart input lock to prevent accidental restarts. |

### 3.2 Controls, Physics & Gameplay Mechanics
| ID | Priority | Requirement |
| --- | --- | --- |
| **FR-010** | Must | Tapping/clicking the stage or pressing `Space` / `Up` / `W` during `READY` or `PLAYING` shall trigger a jump impulse (`JUMP_VELOCITY = -210.0` virtual px/s) with a `100 ms` input buffer (`jump_buffer_timer = 0.1`). |
| **FR-011** | Must | The cat shall experience constant downward gravity (`690.0` px/s²), clamped at `MAX_FALL_SPEED = 320.0` px/s, with squash-and-stretch recovery and velocity-driven pitch rotation. |
| **FR-012** | Must | Bamboo pipes (`width = 26` virtual px) shall spawn continuously with dynamic difficulty scaling based on current score: scroll speed ramps from `92` to `148` px/s (over score 0–38), gap height tightens from `76` to `58` px (over score 0–35), and horizontal spacing tightens from `142` to `124` px (over score 0–35). |
| **FR-013** | Must | At `score >= 6`, newly spawned pipes shall have an increasing probability (20% up to 50%) of oscillating vertically (`is_moving`), visually telegraphed with a pulsing rim indicator. |
| **FR-014** | Must | At `score >= 2`, newly spawned pipe gaps shall have a `35%` chance to contain a bobbing **Gold Fish** collectible awarding `+2` bonus points when collected within a `15`-pixel radius. |
| **FR-015** | Must | Passing the center of a bamboo pipe shall award `+1` point and increment `pipes_cleared`. Reaching every 10-point milestone shall trigger a milestone sound effect and floating popup. |
| **FR-016** | Must | The cat hitbox shall be a forgiving axis-aligned box (`half_w = 6.5`, `half_h = 5.5`) tested against pipe shafts (with 1 px horizontal forgiveness) and the ground (`y >= 236`). Touching the ceiling (`y < 8`) shall gently clamp vertical position without causing death. |

### 3.3 Visual Biomes, Skins & Medals
| ID | Priority | Requirement |
| --- | --- | --- |
| **FR-020** | Must | The background shall cycle across 3 visual biomes every 12 points (`floor(score / 12) % 3`): **Morning Bamboo Mist** (0), **Golden Hour Sunset** (1), and **Moonlit Lantern Night** (2). |
| **FR-021** | Must | Players shall be able to select from 3 pixel-art cat skins on the Title Screen: `ginger` (Ginger Tabby), `calico` (Calico Cat), and `tuxedo` (Tuxedo Cat). The chosen skin shall persist across sessions. |
| **FR-022** | Must | On `GAME_OVER`, the scoreboard modal shall display score, best score (with `NEW!` badge if beaten), pipes cleared, Gold Fish collected, and a medal tier: **Bronze** (`>= 5`), **Silver** (`>= 15`), **Gold** (`>= 30`), or **Platinum** (`>= 50`). |

### 3.4 Rewarded Continue (Streak Revive)
| ID | Priority | Requirement |
| --- | --- | --- |
| **FR-030** | Must | On `GAME_OVER`, an optional **Continue (Watch Ad)** button shall appear if and only if `revives_used < 1`, `score >= 1`, and the runtime supports rewarded ads (`AdManager.should_show_rewarded_button()`). |
| **FR-031** | Must | Completing the rewarded ad (`earned == true`) shall revive the current run: incrementing `revives_used`, preserving `score`, `pipes_cleared`, `fish_collected`, and `is_new_best`, clearing pipes/fish ahead of the cat (`x < cat_anchor_x + 115`), returning to `READY` with a dedicated prompt, and granting `1.5 s` of post-revive invincibility (with visual halo/blink and gentle ground bounce). |
| **FR-032** | Must | If a rewarded ad is not ready, fails to load, or is dismissed before reward completion, the game shall display a localized toast message (`adLoading` / `adNotReady`) and remain on `GAME_OVER` without granting a revive. |

### 3.5 Audio & Local Persistence
| ID | Priority | Requirement |
| --- | --- | --- |
| **FR-040** | Must | All sound effects (`jump`, `score` pentatonic scale, `fish`, `milestone`, `crash`, `click`) shall be synthesized procedurally into 44.1 kHz 16-bit mono `AudioStreamWAV` buffers rendered progressively (one per frame) to avoid startup hitches. |
| **FR-041** | Must | Players shall be able to mute/unmute audio via the top-right HUD button or `M` key; user mute state shall persist locally. |
| **FR-042** | Must | Audio shall automatically mute (`set_ad_mute(true)`) while a fullscreen rewarded ad is playing and restore upon dismissal without altering the user's saved mute preference. |
| **FR-043** | Must | High score, selected cat skin, language code, and mute flag shall persist locally in `user://flappy_cat_save.cfg`. |

### 3.6 Localization (i18n)
| ID | Priority | Requirement |
| --- | --- | --- |
| **FR-050** | Must | The game shall support 7 languages with 100% key parity: `en`, `vi`, `ja`, `zh_TW`, `zh_CN`, `ko`, and `th`. |
| **FR-051** | Must | On first launch (no saved language), the game shall auto-detect the OS locale and map it to the closest supported language (distinguishing Traditional Chinese `TW`/`HK`/`MO`/`Hant` from Simplified Chinese), defaulting to `en`. |
| **FR-052** | Must | Switching language via the Title Screen language modal shall update all UI labels, window title, and the dynamic CJK/Thai font fallback order immediately without restarting. |

### 3.7 Advertising & Privacy Compliance
| ID | Priority | Requirement |
| --- | --- | --- |
| **FR-060** | Must | On mobile builds, an Anchored Adaptive Banner shall be displayed at the bottom edge **only** in `TITLE_MENU`, `PAUSED`, and `GAME_OVER`, and **strictly hidden** during `READY` and `PLAYING`. |
| **FR-061** | Must | Interactive UI elements on `TITLE_MENU` and `GameModal` shall reserve bottom safe spacing equal to `safe_bottom + banner_height + 20 px` (`BANNER_GAP`) to prevent accidental ad taps. |
| **FR-062** | Must | Before initializing the Google Mobile Ads SDK, the app shall run the Google UMP consent flow (GDPR + iOS ATT explainer) and set `MAX_AD_CONTENT_RATING = "PG"`. |
| **FR-063** | Must | The Title Screen footer shall always expose a **Privacy** button opening the hosted privacy policy URL, and shall conditionally display an **Ad Choices** button whenever `AdManager.privacy_options_required()` is true. |
| **FR-064** | Must | Debug/editor builds shall automatically use Google official `TEST_IDS`; production store builds (`FORCE_TEST_IDS = false` and non-debug export) shall use `PROD_IDS`. |

---

## 4. Non-Functional Requirements

| ID | Category | Requirement |
| --- | --- | --- |
| **NFR-001** | Performance | Maintain smooth 60 FPS gameplay across WebGL 2, mid/low-end Android (API 24+), and iOS 14+ devices. Clamp frame delta `dt` to `[0.0, 0.05] s` to prevent physics tunneling on frame spikes. |
| **NFR-002** | Memory | Pre-allocate a fixed pool of `120` particles (`PARTICLE_POOL_SIZE`) and cache baked `ImageTexture` sprites and `AudioStreamWAV` streams to minimize runtime GC/allocation spikes. |
| **NFR-003** | Bundle Size | Keep CJK/Thai fallback fonts subsetted (~261 KB total across 5 fonts) and exclude `docs/*`, `store/*`, `tools/*`, and `builds/*` from exports so Web `.pck` stays compact (~5 MB). |
| **NFR-004** | Responsiveness | Support portrait aspect ratios from 9:16 (`1080×1920`) through 9:19.5 (`1290×2796`) edge-to-edge with Safe Area insets, while clamping wide desktop viewports (`aspect > 0.62`) to a centered `9:16` stage (`0.5625`). |
| **NFR-005** | Offline Resilience | Core gameplay, skin selection, high score saving, and localization must function 100% offline. Ad failures or network outages must degrade gracefully without crashing or blocking gameplay. |
| **NFR-006** | Accessibility / Touch | All primary interactive HUD controls (Mute, Pause) shall have minimum touch targets of `44×44` virtual px; pixel-art world rendering shall use `TEXTURE_FILTER_NEAREST` while UI text renders at native resolution for crisp diacritics and CJK legibility. |
| **NFR-007** | Privacy & Security | Zero personal data collection by first-party code. All third-party AdMob/UMP traffic uses TLS; iOS `PrivacyInfo.xcprivacy` and Google Play Data Safety declarations must match SDK behavior 1:1. |

---

## 5. Traceability Matrix

| Requirement Group | Primary Implementation | Related ADR / Audit Doc |
| --- | --- | --- |
| FR-001 – FR-016 (State, Physics, Pipes, Fish) | [scripts/game_engine.gd](../../../scripts/game_engine.gd), [scripts/main.gd](../../../scripts/main.gd) | [ADR-0002](../../adr/0002-decoupled-game-architecture.md) |
| FR-020 – FR-022 (Biomes, Skins, Medals) | [scripts/world_renderer.gd](../../../scripts/world_renderer.gd), [scripts/sprites.gd](../../../scripts/sprites.gd), [scripts/ui/game_modal.gd](../../../scripts/ui/game_modal.gd) | [ADR-0002](../../adr/0002-decoupled-game-architecture.md) |
| FR-030 – FR-032 (Rewarded Continue) | [scripts/game_engine.gd](../../../scripts/game_engine.gd), [scripts/ad_manager.gd](../../../scripts/ad_manager.gd), [scripts/ui/game_modal.gd](../../../scripts/ui/game_modal.gd) | [ADR-0004](../../adr/0004-rewarded-continue-revive-mechanic.md) |
| FR-040 – FR-043 (Audio & Storage) | [scripts/sound_fx.gd](../../../scripts/sound_fx.gd), [scripts/storage.gd](../../../scripts/storage.gd) | [ADR-0002](../../adr/0002-decoupled-game-architecture.md) |
| FR-050 – FR-052 (7-Language i18n) | [scripts/i18n.gd](../../../scripts/i18n.gd), [scripts/ui/ui_fonts.gd](../../../scripts/ui/ui_fonts.gd), [tools/build_fonts.py](../../../tools/build_fonts.py) | [ADR-0005](../../adr/0005-i18n-7-languages-and-font-subsetting.md) |
| FR-060 – FR-064 (AdMob & Privacy) | [scripts/ad_manager.gd](../../../scripts/ad_manager.gd), [scripts/ui/title_overlay.gd](../../../scripts/ui/title_overlay.gd), [export_presets.cfg](../../../export_presets.cfg) | [ADR-0003](../../adr/0003-admob-banner-rewarded-and-ump.md), [ADR-0006](../../adr/0006-store-release-pipeline-and-compliance.md) |
