# Developer Setup & Workflow Guide — Flappy Cat

> **Diátaxis Quadrant:** Tutorial & How-to Guide · **Language:** English | [Tiếng Việt](../../vi/03-guides/developer-setup.md)

---

## 1. Prerequisites

| Tool | Recommended Version | Required For |
| --- | --- | --- |
| **Godot Engine** | `4.7.x` (Standard GDScript build, tested with `4.7.2`) | Running, editing, and exporting the game |
| **Python 3** | `3.9+` (standard library only, no pip packages) | Regenerating CJK subset fonts (`tools/build_fonts.py`) & local Web HTTP server |
| **JDK 17 + Android SDK** | Android API 36 (for `target_sdk = 36`), `keytool` | Exporting signed Android `.aab` bundles |
| **Xcode** | Latest App Store SDK (macOS only) | Signing and uploading iOS archives |
| **Bash** | macOS default Bash 3.2+ or Linux Bash (+ optional `xvfb-run`) | Running `tools/make_store_screenshots.sh` |

---

## 2. Clone & Run Locally

1. **Open the project in Godot 4.7:**
   - Launch Godot 4.7 and import `project.godot` at the repository root.
   - Or run directly from the terminal (macOS):
     ```bash
     /Applications/Godot.app/Contents/MacOS/Godot --path .
     ```
2. **Verify debug simulation behavior:**
   - On desktop/editor debug runs, `AdManager` automatically enables a simulated bottom banner (`AdMob Banner (debug)`) on Menu/Pause/Game Over and a 1.4-second simulated Rewarded Ad overlay so you can test the full layout and revive flow without a mobile device.
   - Keyboard shortcuts: `Space`/`Up`/`W` to jump, `P`/`Esc` to pause, `M` to mute.

3. **Preview the pre-built Web export locally:**
   ```bash
   python3 -m http.server 8080 -d builds/web
   ```
   Open `http://localhost:8080` in your browser.

---

## 3. Repository Layout

```text
flappy-cat/
├── project.godot          # Engine config, autoloads, viewport, [admob], [app_info]
├── export_presets.cfg     # Web, Android (AAB), and iOS (Xcode) export presets
├── scenes/main.tscn       # Root Control scene attaching scripts/main.gd
├── scripts/               # Core engine, renderer, autoloads, i18n, sprites
│   └── ui/                # Programmatic pixel-art overlays, modals, fonts, styles
├── assets/
│   ├── fonts/             # ChakraPetch, JetBrainsMono, CJK subsets, Thai font & licenses
│   └── icons/             # App icon (1024/192) & Android Adaptive icons (fg/bg/monochrome)
├── addons/                # Poing Studios AdMob v5.1.0 + GMPShared
├── tools/                 # Font subsetter, store icon/feature/screenshot generators
├── store/                 # Store listings, privacy policy template, app-ads.txt, screenshots
├── builds/                # Exported outputs (tracked in Git; excluded from exports)
└── docs/                  # Bilingual docs (en/, vi/), ADRs (adr/), and release checklists
```

> **Important Repository Rules:**
> - **Never add `builds/` to `.gitignore`** (see [ADR-0001](../../adr/0001-godot-4-as-primary-source.md)).
> - **Never delete `.gdignore`** inside `store/`, `addons/admob/internal/translations/`, or `addons/admob/gdscript/sample/`.
> - **Never commit `.jks` or `.keystore` files** (already ignored by `.gitignore`).

---

## 4. Common Developer Workflows

### 4.1 Editing or Adding Translations
1. Edit `TRANSLATIONS` in [scripts/i18n.gd](../../../scripts/i18n.gd) for all 7 locales (`en`, `vi`, `ja`, `zh_TW`, `zh_CN`, `ko`, `th`), keeping all keys 100% symmetric.
2. **Mandatory when changing Japanese, Chinese, or Korean text:** regenerate the subset `.ttf` files so no newly added characters render as missing-glyph squares (tofu):
   ```bash
   python3 tools/build_fonts.py
   ```
   This script parses `scripts/i18n.gd`, downloads minimal TrueType subsets from Google Fonts directly into `assets/fonts/`, and verifies TTF/OTF magic bytes.
3. Open Godot Editor (or run a headless import) so Godot refreshes `.import` metadata for the updated fonts.

### 4.2 Regenerating Store Icons & Feature Graphic
- **Google Play 512×512 icon + Android 13+ 432×432 monochrome icon:**
  ```bash
  /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script res://tools/gen_store_icons.gd
  ```
- **Google Play Feature Graphic (`1024×500`):**
  ```bash
  /Applications/Godot.app/Contents/MacOS/Godot --path . --rendering-driver opengl3 --resolution 1024x500 res://tools/store_feature_graphic.tscn -- store/feature_graphic_1024x500.png
  ```

### 4.3 Regenerating All 30 Pixel-Exact Store Screenshots
Run the automated offscreen `SubViewport` capture script (outputs 5 scenes × 2 languages VI/EN for Play `1080×1920`, iPhone 6.3" `1206×2622`, and iPhone 6.9" `1290×2796`):
```bash
GODOT=/Applications/Godot.app/Contents/MacOS/Godot tools/make_store_screenshots.sh
```
To regenerate only one device set (e.g., `play`, `iphone_6.3`, or `iphone_6.9`):
```bash
ONLY=play tools/make_store_screenshots.sh
```

### 4.4 Tuning Gameplay Constants
All physics, pipe difficulty curves, hitbox sizes, and revive timers are centralized at the top of [scripts/game_engine.gd](../../../scripts/game_engine.gd). Because `GameEngine` is decoupled from rendering and UI, modifying constants immediately takes effect across desktop, web, and mobile without scene edits.
