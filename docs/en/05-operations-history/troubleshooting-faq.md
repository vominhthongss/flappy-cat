# Troubleshooting & FAQ — Flappy Cat

> **Section:** Troubleshooting & FAQ · **Language:** English | [Tiếng Việt](../../vi/05-operations-history/troubleshooting-faq.md)

---

## 1. Advertising & Privacy (AdMob / UMP / ATT)

### Q: Why do I see a dark bar saying `AdMob Banner (debug) ...` in the Editor, and why is there no banner on Web?

- In desktop/editor debug builds (`OS.is_debug_build() == true` and not Web), `AdManager` renders a simulated banner (`SIMULATE_BANNER_IN_DEBUG = true`) and a 1.4 s simulated Rewarded Ad so you can inspect UI spacing without a phone.
- On **Web release** builds, `addons/*` is excluded and `AdManager` cleanly disables ads (`should_show_rewarded_button() == false`, no banner reservation).

### Q: Why does the Continue (Watch Ad) button not appear on Game Over?

Check all three conditions required by `GameEngine.can_revive()` and `GameModal.refresh()`:

1. `score >= 1` (the button intentionally hides at score `0`).
2. `revives_used < 1` (capped at 1 continue per run).
3. `AdManager.should_show_rewarded_button()` is `true` (automatically `false` on Web release).

### Q: Real ads do not load or show "Ad is loading" on Android/iOS release builds.

1. Verify you replaced the placeholder `lofi-garden` App IDs in `project.godot` (`[admob]`) and `PROD_IDS` in `scripts/ad_manager.gd` with **Flappy Cat's** own AdMob IDs.
2. Confirm `FORCE_TEST_IDS := false` in `scripts/ad_manager.gd`, and export **without** `Export With Debug`.
3. Ensure `https://donutbitestudio.com/app-ads.txt` is live and reachable; newly created AdMob units can take several hours to start serving live inventory.
4. Confirm the device has internet access and that UMP consent was completed (`AdManager.can_request_ads() == true`).

### Q: Apple App Review rejected the build under Guideline 5.1.2 (ATT / Tracking).

- Verify that in **AdMob → Privacy & messaging → IDFA explainer**, you created and **Published** the IDFA message for the iOS Flappy Cat app so the system ATT dialog appears before requesting ads.
- Verify `Info.plist` contains `NSUserTrackingUsageDescription` and `PrivacyInfo.xcprivacy` contains `NSPrivacyTracking = true` with all 6 AdMob data categories (auto-generated from `export_presets.cfg`).

### Q: Why is the "Ad Choices" button not visible in the Title Screen footer?

This is expected behavior outside EEA/UK regions. The button is bound to `AdManager.privacy_options_required()` and appears automatically only where UMP signals that a privacy options entry point is required.

---

## 2. Fonts, Localization & Rendering

### Q: Some Japanese, Chinese, or Korean characters appear as empty boxes (tofu `□`).

Because Flappy Cat uses minimal CJK subset fonts (`NotoSans*-Bold-subset.ttf`) generated from `scripts/i18n.gd`, any newly added CJK character must be pulled into the subset:

```bash
python3 tools/build_fonts.py
```

Then reopen Godot Editor so `.import` files refresh.

### Q: Thai tone marks or Vietnamese diacritics look clipped or misaligned.

Ensure `internationalization/locale/include_text_server_data=true` remains enabled in `project.godot` and `assets/fonts/NotoSansThai-Medium.ttf` is intact.

---

## 3. Build, Export & Tooling

### Q: Godot 4.7 headless crashes when reimporting `addons/admob/`.

Check that `.gdignore` files still exist inside `addons/admob/internal/translations/` and `addons/admob/gdscript/sample/`. They prevent Godot 4.7 headless CSV translation reimport crashes (see [ADR-0003](../../adr/0003-admob-banner-rewarded-and-ump.md)).

### Q: Android bottom banner overlaps the Android navigation bar.

Verify `screen/immersive_mode=false` is preserved in `export_presets.cfg` under `[preset.1.options]`.

### Q: `tools/make_store_screenshots.sh` fails on macOS or produces wrong dimensions.

- Ensure you pass the Godot 4.7 binary path if installed outside `/Applications/Godot.app`:
  ```bash
  GODOT=/path/to/Godot tools/make_store_screenshots.sh
  ```
- Never replace offscreen `SubViewport` capture with OS window capture, as macOS menu bar height clamps tall portrait windows (`1080×1878` instead of `1080×1920`).

### Q: Web build fails to open via `file://` in a browser.

Godot WebAssembly exports must be served over HTTP/HTTPS (CORS/Fetch restriction on `file://`). Run:

```bash
python3 -m http.server 8080 -d builds/web
```

and visit `http://localhost:8080`.
