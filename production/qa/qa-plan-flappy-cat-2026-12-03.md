# QA Test Plan — Flappy Cat (`flappy-cat-full`)

- **Date**: `2026-12-03`
- **Project**: Flappy Cat (`com.donutbitestudio.flappycat`, Godot 4.7 GL Compatibility)
- **Scope**: 5 core systems (`core-gameplay`, `ui-hud`, `admob-revive`, `i18n-fonts`, `storage-audio`)
- **QA Config**: `qa.level: minimal` | `team.size: individual` | `automation: collaborative` | `review_mode: solo`
- **Smoke Check**: `UNKNOWN (no report found)` — proceeding with caution; recommend running `/smoke-check` before sign-off.
- **Open bugs in scope**: `none on file`

## 1. Story Classification Table

| Story / System | Type | Automated Required | Manual Required | Blocker? |
| :--- | :--- | :--- | :--- | :--- |
| **core-gameplay** (`game_engine.gd`, `world_renderer.gd`, `sprites.gd`, `main.gd`) | `Logic` + `Visual/Feel` | `WAIVED` (`qa.level: minimal`) | **Yes** — AC walk + retained screenshots (`production/qa/evidence/core-gameplay/`) | No |
| **ui-hud** (`scripts/ui/*`) | `UI` + `Visual/Feel` | `No` | **Yes** — AC walk + retained screenshots (`production/qa/evidence/ui-hud/`) | No |
| **admob-revive** (`ad_manager.gd`, ADR-0003, ADR-0004) | `Integration` + `Logic` | `WAIVED` (`qa.level: minimal`) | **Yes** — AC walk (Desktop/Web sim + Android/iOS real devices) | No *(note `PROD_IDS` release blocker)* |
| **i18n-fonts** (`i18n.gd`, `ui_fonts.gd`, ADR-0005) | `Config/Data` + `UI` | `WAIVED` (`qa.level: minimal`) | **Yes** — AC walk 7 languages + retained screenshots (`production/qa/evidence/i18n-fonts/`) | No |
| **storage-audio** (`storage.gd`, `sound_fx.gd`) | `Integration` + `Config/Data` | `WAIVED` (`qa.level: minimal`) | **Yes** — AC walk persistence & SFX/mute separation | No |

## 2. Automated Test Requirements

- None required in this cycle (`qa.level: minimal`).
- Logic, Integration, and Config/Data systems (`core-gameplay`, `admob-revive`, `i18n-fonts`, `storage-audio`) are marked `WAIVED` and verified via manual acceptance-criteria walkthroughs below.

## 3. Manual QA Scope

1. **`core-gameplay`** (`scripts/game_engine.gd`, `world_renderer.gd`, `sprites.gd`, `main.gd`):
   - Flap/gravity physics, input buffer, bamboo pipe and ground collision hitboxes, score increment, golden fish pickup & shimmer VFX.
   - 12-point biome transition cycle (morning / sunset / night), cat skin switching (`ginger`, `calico`, `tuxedo`).
   - Auto-pause on focus loss / app backgrounding; crisp pixel-art nearest filtering on Desktop 9:16 clamp and mobile dynamic `virtual_width`.
   - **Required evidence**: retained screenshots in `production/qa/evidence/core-gameplay/`.
2. **`ui-hud`** (`scripts/ui/*`):
   - `TitleOverlay`, `HudOverlay`, `GameModal` (Pause & Game Over), `PopupLayer` aligned to `world_scale`.
   - Notch / gesture bar safe-area handling, banner clearance (`BANNER_GAP = 20.0`), touch targets ≥ 44px, Android hardware Back button.
   - **Required evidence**: retained screenshots in `production/qa/evidence/ui-hud/`.
3. **`admob-revive`** (`scripts/ad_manager.gd`, ADR-0003, ADR-0004):
   - Banner visible only in Menu / Pause / Game Over and strictly hidden in `READY` / `PLAYING`.
   - UMP consent & Privacy/Ad Choices on Android/iOS (Test IDs).
   - Rewarded Continue: only offered when `score >= 1` and max once per run; hidden on Web (`should_show_rewarded_button() == false`); revive clears pipes within `cat_anchor_x + 115.0` and grants 1.5s invincibility (`invincible_ring`).
4. **`i18n-fonts`** (`scripts/i18n.gd`, `scripts/ui/ui_fonts.gd`, ADR-0005):
   - Live switching across all 7 languages (`en`, `vi`, `ja`, `zh_TW`, `zh_CN`, `ko`, `th`), zero missing glyphs (tofu), zero button/label overflow across Title, HUD, Modals, Popups, and AdMob toasts.
   - **Required evidence**: retained screenshots in `production/qa/evidence/i18n-fonts/`.
5. **`storage-audio`** (`scripts/storage.gd`, `scripts/sound_fx.gd`):
   - Save and restore `high_score`, `skin`, `lang`, `muted` in `user://flappy_cat_save.cfg` across app restart and Web reload (IndexedDB), plus overwrite existing save and corrupt/unreadable save file handling.
   - Progressive SFX synthesis (10-player pool, no stutter on immediate rapid input) and separation between `set_ad_mute(true/false)` and saved user mute preference.

## 4. Out of Scope

- **Production AdMob IDs & live ad monetization**: `FORCE_TEST_IDS := true` and `PROD_IDS` still contain TODO placeholders; tracked separately as a store release blocker.
- **Store console submission & metadata**: covered by `docs/AUDIT-PHAT-HANH.md` and `docs/app-store-audit-2026-12-02.md`.
- **Automated GdUnit4 test suite**: waived under `qa.level: minimal`.

## 5. Entry Criteria

1. Smoke check report (`PASS` or `PASS WITH WARNINGS`) exists at `production/qa/smoke-*.md` *(currently `UNKNOWN` — proceeding with caution)*.
2. Build is stable with no crashes on launch.
3. All 5 in-scope systems are implemented in `scripts/` and ready for QA review.
4. Minimum Desktop / Godot 4.7 environment available; Android/iOS real devices and Web export recommended for full AdMob/UMP and IndexedDB verification.

## 6. Exit Criteria

1. Every in-scope system has a recorded QA result (`PASS`, `PASS WITH NOTES`, or `FAIL` with bug filed in `production/qa/bugs/BUG-NNNN.md`).
2. `UI` and `Visual/Feel` systems (`core-gameplay`, `ui-hud`, `i18n-fonts`) have retained screenshots in `production/qa/evidence/<system>/` and matching evidence docs.
3. Phase 6 QA Sign-Off Report is generated by `qa-lead` and approved.
