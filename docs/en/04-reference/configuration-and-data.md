# Configuration, Persistence & Assets Reference — Flappy Cat

> **Diátaxis Quadrant:** Reference · **Language:** English | [Tiếng Việt](../../vi/04-reference/configuration-and-data.md)

---

## 1. Engine Configuration ([project.godot](../../../project.godot))

| Section / Key                                          | Current Value                       | Purpose                                                                        |
| ------------------------------------------------------ | ----------------------------------- | ------------------------------------------------------------------------------ |
| `application/config/name`                              | `"Flappy Cat"`                      | App display name                                                               |
| `application/config/version`                           | `"1.0.0"`                           | Semantic version                                                               |
| `application/run/main_scene`                           | `"res://scenes/main.tscn"`          | Entry scene                                                                    |
| `application/config/quit_on_go_back`                   | `false`                             | Handled manually in `Main._notification()` (`NOTIFICATION_WM_GO_BACK_REQUEST`) |
| `application/config/features`                          | `["4.7", "GL Compatibility"]`       | Target Godot version & renderer                                                |
| `display/window/size/viewport_width` × `height`        | `390 × 844`                         | Mobile-first portrait base viewport                                            |
| `display/window/stretch/mode` / `aspect`               | `"canvas_items"` / `"expand"`       | Crisp UI scaling across portrait ratios                                        |
| `display/window/handheld/orientation`                  | `1` (Portrait)                      | Locks handheld orientation                                                     |
| `internationalization/locale/fallback`                 | `"en"`                              | Fallback locale                                                                |
| `internationalization/locale/include_text_server_data` | `true`                              | Includes ICU/HarfBuzz data for Thai/Vietnamese shaping                         |
| `rendering/renderer/rendering_method` (+ `.mobile`)    | `"gl_compatibility"`                | Unified OpenGL ES 3 / WebGL 2 renderer                                         |
| `rendering/environment/defaults/default_clear_color`   | `#122117`                           | Dark forest outer backdrop                                                     |
| `app_info/developer`                                   | `"donutbitestudio"`                 | Developer handle                                                               |
| `app_info/website`                                     | `"https://donutbitestudio.com"`     | Base URL for Privacy Policy & `app-ads.txt`                                    |
| `app_info/privacy_policy_path`                         | `"/flappy-cat/policy.html"`         | Relative privacy policy path                                                   |
| `editor_plugins/enabled`                               | `["res://addons/admob/plugin.cfg"]` | Enables Poing AdMob plugin                                                     |
| `admob/general/android/enabled` & `ios/enabled`        | `true`                              | Enables native AdMob mobile integration                                        |

---

## 2. Local Persistence Schema (`user://flappy_cat_save.cfg`)

Stored in Godot `ConfigFile` format under `[save]` (automatically persisted to IndexedDB on Web builds):

| Key                        | Type     | Default       | Owner        | Valid Values                                                 |
| -------------------------- | -------- | ------------- | ------------ | ------------------------------------------------------------ |
| `bamboo_cat_high_score_v1` | `int`    | `0`           | `GameEngine` | Non-negative integer (`>= 0`)                                |
| `bamboo_cat_skin_v1`       | `String` | `"ginger"`    | `GameEngine` | `"ginger"`, `"calico"`, `"tuxedo"`                           |
| `bamboo_cat_lang_v1`       | `String` | Auto-detected | `I18n`       | `"en"`, `"vi"`, `"ja"`, `"zh_TW"`, `"zh_CN"`, `"ko"`, `"th"` |
| `bamboo_cat_muted`         | `String` | `"false"`     | `SoundFX`    | `"true"` or `"false"`                                        |

---

## 3. Export Presets Summary ([export_presets.cfg](../../../export_presets.cfg))

| Parameter                 | Web (`preset.0`)                                     | Android (`preset.1`)                                                                          | iOS (`preset.2`)                                                                                        |
| ------------------------- | ---------------------------------------------------- | --------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| **Output Path**           | `builds/web/index.html`                              | `builds/android/flappy-cat.aab`                                                               | `builds/ios/flappy-cat.xcodeproj`                                                                       |
| **Bundle / Package ID**   | N/A                                                  | `com.donutbitestudio.flappycat`                                                               | `com.donutbitestudio.flappycat`                                                                         |
| **Version**               | N/A                                                  | `code=1`, `name="1.0.0"`                                                                      | `version="1"`, `short_version="1.0.0"`                                                                  |
| **Architectures**         | WebAssembly (no threads)                             | `armeabi-v7a`, `arm64-v8a`                                                                    | `arm64`                                                                                                 |
| **Min / Target OS**       | WebGL 2 browser                                      | `min_sdk=24`, `target_sdk=36`                                                                 | `min_ios_version=14.0`, iPhone only (`family=0`)                                                        |
| **Excluded Paths**        | `tools/*, store/*, docs/*, builds/*, *.md, addons/*` | `tools/*, store/*, docs/*, builds/*, *.md`, AdMob samples/csharp/skills/music, GMPShared menu | Same as Android                                                                                         |
| **Permissions / Privacy** | N/A                                                  | `INTERNET`, `ACCESS_NETWORK_STATE`; `immersive_mode=false`, `edge_to_edge=true`               | `NSUserTrackingUsageDescription`, `tracking_enabled=true`, 6 AdMob `PrivacyInfo.xcprivacy` data entries |

---

## 4. AdMob Configuration & Test vs Production IDs

- **Test IDs (Official Google Test Units — used when `FORCE_TEST_IDS == true` or `OS.is_debug_build()`):**
  - Android Banner: `ca-app-pub-3940256099942544/6300978111`
  - Android Rewarded: `ca-app-pub-3940256099942544/5224354917`
  - iOS Banner: `ca-app-pub-3940256099942544/2934735716`
  - iOS Rewarded: `ca-app-pub-3940256099942544/1712485313`
- **Production IDs (`PROD_IDS` in `scripts/ad_manager.gd` & `[admob]` in `project.godot`):**
  > **Warning:** Current values are placeholders borrowed from `lofi-garden` (`pub-4353954491556133`). Replace all 2 App IDs and 4 Ad Unit IDs with dedicated Flappy Cat IDs before public store submission.
- **Publisher `app-ads.txt` ([store/app-ads.txt](../../../store/app-ads.txt)):**
  ```text
  google.com, pub-4353954491556133, DIRECT, f08c47fec0942fa0
  ```

---

## 5. Fonts & Assets Reference

### 5.1 Embedded Fonts (`assets/fonts/`)

| File                                                   | Role                                  | Notes                                                            |
| ------------------------------------------------------ | ------------------------------------- | ---------------------------------------------------------------- |
| `ChakraPetch-Medium.ttf` / `SemiBold.ttf` / `Bold.ttf` | Primary UI font (Latin + Vietnamese)  | SIL OFL (`OFL-ChakraPetch.txt`)                                  |
| `JetBrainsMono-Variable.ttf`                           | Numeric scores & best badges          | Variable `wght` OpenType axis; SIL OFL (`OFL-JetBrainsMono.txt`) |
| `NotoSansJP-Bold-subset.ttf`                           | Japanese fallback (~88 KB)            | Generated via `tools/build_fonts.py`                             |
| `NotoSansTC-Bold-subset.ttf`                           | Traditional Chinese fallback (~52 KB) | Generated via `tools/build_fonts.py`                             |
| `NotoSansSC-Bold-subset.ttf`                           | Simplified Chinese fallback (~49 KB)  | Generated via `tools/build_fonts.py`                             |
| `NotoSansKR-Bold-subset.ttf`                           | Korean fallback (~35 KB)              | Generated via `tools/build_fonts.py`                             |
| `NotoSansThai-Medium.ttf`                              | Thai fallback (~37 KB)                | Full Thai glyph set (`NotoSans-Thai-Khmer-LICENSE.txt`)          |

### 5.2 Icons & Store Visual Assets

| Asset Path                                                                  | Dimensions         | Purpose                                         |
| --------------------------------------------------------------------------- | ------------------ | ----------------------------------------------- |
| `assets/icons/icon_1024.png`                                                | `1024×1024`        | Project icon & iOS App Store icon               |
| `assets/icons/icon_192.png`                                                 | `192×192`          | Legacy Android launcher icon                    |
| `assets/icons/android_fg.png` / `android_bg.png` / `android_monochrome.png` | `432×432`          | Android Adaptive & Android 13+ monochrome icons |
| `store/play_store_icon_512.png`                                             | `512×512` (opaque) | Google Play Store listing icon                  |
| `store/feature_graphic_1024x500.png`                                        | `1024×500`         | Google Play Feature Graphic                     |
| `store/screenshots/play/{vi,en}/`                                           | `1080×1920` (5×2)  | Google Play phone screenshots                   |
| `store/screenshots/iphone_6.3/{vi,en}/`                                     | `1206×2622` (5×2)  | App Store iPhone 6.3" (mandatory)               |
| `store/screenshots/iphone_6.9/{vi,en}/`                                     | `1290×2796` (5×2)  | App Store iPhone 6.9" (optional)                |
