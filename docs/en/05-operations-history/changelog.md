# Changelog — Flappy Cat

> **Format:** [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) · **Language:** English | [Tiếng Việt](../../vi/05-operations-history/changelog.md)

All notable changes to **Flappy Cat** (`com.donutbitestudio.flappycat`) are documented in this file.

---

## [Unreleased]

### Added
- Standardized bilingual engineering documentation suite under `docs/en/` and `docs/vi/` covering IEEE 29148 SRS, arc42/IEEE 1016 SDD, Diátaxis Guides & Reference, Operations/Compliance Runbook, Troubleshooting/FAQ, and Changelog.

### Pending Before Public Store Release
- Replace placeholder `lofi-garden` AdMob App IDs (`project.godot`) and Ad Unit IDs (`scripts/ad_manager.gd`) with dedicated Flappy Cat production IDs.
- Publish live Privacy Policy (`policy.html`), Support page, and `app-ads.txt` on `https://donutbitestudio.github.io/`, and attach physical-device demo video URL to `docs/REVIEW-NOTES.md`.

---

## [1.0.0] — 2026-11-29

### Added
- **Architecture Decision Records (`docs/adr/`):** Recorded ADR-0001 through ADR-0006 covering engine migration, decoupled architecture, AdMob + UMP, Rewarded Continue, 7-language i18n/font subsetting, and store release automation.
- **Google AdMob & UMP Integration (`scripts/ad_manager.gd`, `addons/admob/`):** Integrated Poing Studios AdMob v5.1.0 with dynamic class loading, Anchored Adaptive Banner (Menu/Pause/Game Over only, hidden during active flight), Rewarded Ad preloading, UMP/GDPR consent, iOS ATT readiness, `PG` content rating cap, and desktop debug simulation.
- **Rewarded Continue Revive Mechanic (`scripts/game_engine.gd`, `scripts/ui/game_modal.gd`):** Added optional 1×-per-run streak revive (`score >= 1`) with forward obstacle clearing, `READY` re-entry, and 1.5 s post-revive invincibility with visual halo and ground bounce.
- **7-Language Localization & Automated CJK Font Subsetting (`scripts/i18n.gd`, `scripts/ui/ui_fonts.gd`, `tools/build_fonts.py`):** Expanded from 2 to 7 languages (`en`, `vi`, `ja`, `zh_TW`, `zh_CN`, `ko`, `th`), dynamic language-ordered font fallback chain, and ~261 KB subsetted CJK + Thai fonts.
- **Store Release Pipeline & Compliance (`export_presets.cfg`, `STORE_RELEASE.md`, `store/`, `tools/`):**
  - Configured Android AAB (`target_sdk = 36`, adaptive + Android 13 monochrome icons, `immersive_mode = false`), iOS Xcode (`min_ios_version = 14.0`, `NSUserTrackingUsageDescription`, 6-category `PrivacyInfo.xcprivacy`), and compact Web preset (`builds/web/`).
  - Automated generation of 512×512 Play icon, 1024×500 Feature Graphic, and 30 pixel-exact offscreen screenshots (Play `1080×1920`, iPhone 6.3" `1206×2622`, iPhone 6.9" `1290×2796` in VI & EN).
  - Authored release audit checklist (`docs/AUDIT-PHAT-HANH.md`), privacy disclosure guide (`docs/KHAI-BAO-QUYEN-RIENG-TU.md`), App Review notes (`docs/REVIEW-NOTES.md`), store listing copy, privacy policy template, and `app-ads.txt`.

### Changed
- **2026-11-28 — Unified Godot 4 Primary Source:** Removed legacy React/TypeScript web prototype from repository root and promoted the Godot 4.7 (`GL Compatibility`) project to root with 1:1 gameplay physics parity and decoupled Engine–Renderer–UI layers.

### Initial Release Foundation
- **2026-11-27 — Project Initialization:** Initialized the Bamboo Cat / Flappy Cat 2D pixel-art arcade game with 3 cat skins (`ginger`, `calico`, `tuxedo`), 3 dynamic biomes (Morning, Sunset, Night), Gold Fish `+2` bonus collectibles, moving bamboo pipes, 4 medal tiers, procedural retro audio synthesis, and local high-score persistence.
